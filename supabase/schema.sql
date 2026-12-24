-- =============================================================================
-- Skema Database Online — Klinik Sehati (Kelompok 5 · Jalur Supabase)
-- Mengacu pada ERD Figma (10 entitas) & Modul Minggu 11 Supabase (wajib GRANT + RLS)
-- Catatan: Gunakan dengan Supabase Auth (auth.users) untuk produksi.
-- =============================================================================

create extension if not exists "pgcrypto";

-- 1. USERS (profil pengguna terhubung ke auth.users)
create table if not exists public.users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  email text not null unique,
  nama text not null,
  telepon text not null default '',
  role text not null check (role in ('admin', 'pasien')) default 'pasien',
  created_at timestamptz not null default now()
);

-- 2. PASIEN (1:1 opsional dengan users; admin tidak wajib punya profil pasien)
create table if not exists public.pasien (
  pasien_id uuid primary key default gen_random_uuid(),
  user_id uuid unique references public.users(user_id) on delete set null,
  nomor_rm text not null unique,
  nama text not null,
  nik text,
  telepon text not null default '',
  email text not null default '',
  tanggal_lahir date,
  jenis_kelamin text check (jenis_kelamin in ('Laki-laki', 'Perempuan')),
  alamat text not null default '',
  created_at timestamptz not null default now()
);

-- 3. POLI (F2: data referensi, hanya ditampilkan)
create table if not exists public.poli (
  poli_id uuid primary key default gen_random_uuid(),
  nama text not null unique,
  deskripsi text not null default '',
  kode_antrian text not null unique,
  aktif boolean not null default true
);

-- 4. DOKTER (F2: data master 1, CRUD penuh admin)
create table if not exists public.dokter (
  dokter_id uuid primary key default gen_random_uuid(),
  poli_id uuid not null references public.poli(poli_id) on delete restrict,
  nama text not null,
  spesialisasi text not null default '',
  nomor_sip text not null,
  pengalaman_tahun integer not null default 1 check (pengalaman_tahun >= 0),
  telepon text not null default '',
  email text not null default '',
  biaya integer not null default 50000 check (biaya >= 0),
  aktif boolean not null default true,
  created_at timestamptz not null default now()
);

-- 5. JADWAL_PRAKTIK (F2: data master 2, CRUD penuh admin)
create table if not exists public.jadwal_praktik (
  jadwal_id uuid primary key default gen_random_uuid(),
  dokter_id uuid not null references public.dokter(dokter_id) on delete cascade,
  hari text not null default 'Senin–Sabtu',
  tanggal date not null,
  jam_mulai text not null,
  jam_selesai text not null,
  kuota integer not null check (kuota >= 0),
  aktif boolean not null default true,
  created_at timestamptz not null default now()
);

-- 6. RESERVASI (F3: transaksi utama / antrean)
create table if not exists public.reservasi (
  reservasi_id uuid primary key default gen_random_uuid(),
  pasien_id uuid not null references public.pasien(pasien_id) on delete restrict,
  jadwal_id uuid not null references public.jadwal_praktik(jadwal_id) on delete restrict,
  tanggal date not null,
  jam text not null,
  nomor_antrean text not null,
  keluhan text not null default '',
  penjamin text not null check (penjamin in ('umum', 'bpjs')) default 'umum',
  status text not null check (status in ('terdaftar', 'dipanggil', 'selesai')) default 'terdaftar',
  status_obat text not null check (
    status_obat in ('belum_disiapkan', 'sedang_disiapkan', 'siap_diambil', 'diserahkan')
  ) default 'belum_disiapkan',
  ditutup_at timestamptz,
  created_at timestamptz not null default now(),
  unique (jadwal_id, nomor_antrean)
);

-- 7. TAGIHAN (1:1 opsional per reservasi; untuk pasien Umum setelah Selesai)
create table if not exists public.tagihan (
  tagihan_id uuid primary key default gen_random_uuid(),
  nomor_tagihan text not null unique,
  reservasi_id uuid not null unique references public.reservasi(reservasi_id) on delete cascade,
  biaya_periksa integer not null check (biaya_periksa >= 0),
  biaya_obat integer not null default 35000 check (biaya_obat >= 0),
  total integer not null check (total >= 0),
  status_bayar text not null check (
    status_bayar in (
      'belum_dibayar',
      'menunggu_pembayaran',
      'menunggu_verifikasi',
      'ditolak',
      'lunas',
      'bpjs'
    )
  ) default 'belum_dibayar',
  terbit_at timestamptz not null default now()
);

-- 8. PERCOBAAN_PEMBAYARAN (1:N dari tagihan; unggah ulang membuat baris baru, tidak menimpa)
create table if not exists public.percobaan_pembayaran (
  percobaan_id uuid primary key default gen_random_uuid(),
  tagihan_id uuid not null references public.tagihan(tagihan_id) on delete cascade,
  metode text not null check (metode in ('qris', 'tunai')),
  bukti_path text,
  status text not null check (
    status in ('menunggu_verifikasi', 'menunggu_pembayaran', 'ditolak', 'lunas')
  ),
  alasan_penolakan text,
  diverifikasi_oleh uuid references public.users(user_id) on delete set null,
  created_at timestamptz not null default now(),
  diverifikasi_at timestamptz
);

-- Pastikan maksimal 1 percobaan lunas per tagihan
create unique index if not exists idx_satu_lunas_per_tagihan
  on public.percobaan_pembayaran (tagihan_id)
  where status = 'lunas';

-- 9. PENGINGAT_LOKAL (F6: 1:1 opsional dengan reservasi)
create table if not exists public.pengingat_lokal (
  pengingat_id uuid primary key default gen_random_uuid(),
  reservasi_id uuid not null unique references public.reservasi(reservasi_id) on delete cascade,
  waktu_pengingat timestamptz not null,
  notification_id integer not null,
  aktif boolean not null default true,
  terkirim_at timestamptz
);

-- 10. RIWAYAT_STATUS (audit perubahan status reservasi)
create table if not exists public.riwayat_status (
  riwayat_id uuid primary key default gen_random_uuid(),
  reservasi_id uuid not null references public.reservasi(reservasi_id) on delete cascade,
  diubah_oleh uuid references public.users(user_id) on delete set null,
  status_awal text,
  status_akhir text not null,
  diubah_at timestamptz not null default now()
);

-- =============================================================================
-- FUNGSI BANTU ROLE
-- =============================================================================
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
as $$
  select exists (
    select 1 from public.users
    where user_id = auth.uid() and role = 'admin'
  );
$$;

-- =============================================================================
-- ROW LEVEL SECURITY + GRANT (Wajib di Supabase sejak Oktober 2026)
-- =============================================================================
alter table public.users enable row level security;
alter table public.pasien enable row level security;
alter table public.poli enable row level security;
alter table public.dokter enable row level security;
alter table public.jadwal_praktik enable row level security;
alter table public.reservasi enable row level security;
alter table public.tagihan enable row level security;
alter table public.percobaan_pembayaran enable row level security;
alter table public.pengingat_lokal enable row level security;
alter table public.riwayat_status enable row level security;

grant usage on schema public to anon, authenticated;
grant select on public.poli, public.dokter, public.jadwal_praktik to anon, authenticated;
grant select, insert, update on public.users, public.pasien to authenticated;
grant insert, update, delete on public.dokter, public.jadwal_praktik to authenticated;
grant select, insert, update on public.reservasi, public.tagihan, public.percobaan_pembayaran, public.pengingat_lokal to authenticated;
grant select, insert on public.riwayat_status to authenticated;

-- Policy referensi & master (baca semua, ubah hanya admin)
create policy "poli_read_all" on public.poli for select using (true);
create policy "dokter_read_all" on public.dokter for select using (true);
create policy "dokter_admin_write" on public.dokter for all to authenticated
  using (public.is_admin()) with check (public.is_admin());
create policy "jadwal_read_all" on public.jadwal_praktik for select using (true);
create policy "jadwal_admin_write" on public.jadwal_praktik for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- Policy users
create policy "users_select_own_or_admin" on public.users for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
create policy "users_insert_self_pasien" on public.users for insert to authenticated
  with check (user_id = auth.uid() and role = 'pasien');
create policy "users_update_own_or_admin" on public.users for update to authenticated
  using (user_id = auth.uid() or public.is_admin())
  with check (user_id = auth.uid() or public.is_admin());

-- Policy pasien
create policy "pasien_select_own_or_admin" on public.pasien for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
create policy "pasien_insert_own_or_admin" on public.pasien for insert to authenticated
  with check (user_id = auth.uid() or public.is_admin());
create policy "pasien_update_own_or_admin" on public.pasien for update to authenticated
  using (user_id = auth.uid() or public.is_admin())
  with check (user_id = auth.uid() or public.is_admin());

-- Policy reservasi (pasien lihat & buat miliknya; admin lihat & ubah semua)
create policy "reservasi_select_own_or_admin" on public.reservasi for select to authenticated
  using (
    public.is_admin()
    or exists (select 1 from public.pasien p where p.pasien_id = reservasi.pasien_id and p.user_id = auth.uid())
  );
create policy "reservasi_insert_own_or_admin" on public.reservasi for insert to authenticated
  with check (
    public.is_admin()
    or exists (select 1 from public.pasien p where p.pasien_id = reservasi.pasien_id and p.user_id = auth.uid())
  );
create policy "reservasi_update_admin_only" on public.reservasi for update to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- Policy tagihan & percobaan pembayaran
create policy "tagihan_select_own_or_admin" on public.tagihan for select to authenticated
  using (
    public.is_admin()
    or exists (
      select 1 from public.reservasi r
      join public.pasien p on p.pasien_id = r.pasien_id
      where r.reservasi_id = tagihan.reservasi_id and p.user_id = auth.uid()
    )
  );
create policy "tagihan_write_authenticated" on public.tagihan for insert to authenticated with check (true);
create policy "tagihan_update_admin_or_owner" on public.tagihan for update to authenticated
  using (
    public.is_admin()
    or exists (
      select 1 from public.reservasi r
      join public.pasien p on p.pasien_id = r.pasien_id
      where r.reservasi_id = tagihan.reservasi_id and p.user_id = auth.uid()
    )
  );

create policy "percobaan_select_own_or_admin" on public.percobaan_pembayaran for select to authenticated
  using (
    public.is_admin()
    or exists (
      select 1 from public.tagihan t
      join public.reservasi r on r.reservasi_id = t.reservasi_id
      join public.pasien p on p.pasien_id = r.pasien_id
      where t.tagihan_id = percobaan_pembayaran.tagihan_id and p.user_id = auth.uid()
    )
  );
create policy "percobaan_insert_own_or_admin" on public.percobaan_pembayaran for insert to authenticated
  with check (
    public.is_admin()
    or exists (
      select 1 from public.tagihan t
      join public.reservasi r on r.reservasi_id = t.reservasi_id
      join public.pasien p on p.pasien_id = r.pasien_id
      where t.tagihan_id = percobaan_pembayaran.tagihan_id and p.user_id = auth.uid()
    )
  );
create policy "percobaan_update_admin_only" on public.percobaan_pembayaran for update to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- Policy pengingat lokal
create policy "pengingat_own_or_admin" on public.pengingat_lokal for all to authenticated
  using (
    public.is_admin()
    or exists (
      select 1 from public.reservasi r
      join public.pasien p on p.pasien_id = r.pasien_id
      where r.reservasi_id = pengingat_lokal.reservasi_id and p.user_id = auth.uid()
    )
  )
  with check (
    public.is_admin()
    or exists (
      select 1 from public.reservasi r
      join public.pasien p on p.pasien_id = r.pasien_id
      where r.reservasi_id = pengingat_lokal.reservasi_id and p.user_id = auth.uid()
    )
  );

-- Policy riwayat status
create policy "riwayat_select_own_or_admin" on public.riwayat_status for select to authenticated
  using (
    public.is_admin()
    or exists (
      select 1 from public.reservasi r
      join public.pasien p on p.pasien_id = r.pasien_id
      where r.reservasi_id = riwayat_status.reservasi_id and p.user_id = auth.uid()
    )
  );
create policy "riwayat_insert_auth" on public.riwayat_status for insert to authenticated
  with check (diubah_oleh = auth.uid() or public.is_admin());

-- =============================================================================
-- DATA REFERENSI & MASTER AWAL (sesuai Figma Klinik Sehati)
-- =============================================================================
insert into public.poli (nama, deskripsi, kode_antrian) values
  ('Poli Umum', 'Pemeriksaan kesehatan menyeluruh', 'U'),
  ('Poli Anak', 'Tumbuh kembang dan kesehatan anak', 'A'),
  ('Poli Gigi', 'Kesehatan gigi dan mulut', 'G'),
  ('Poli Kandungan', 'Kesehatan ibu dan kehamilan', 'K')
on conflict (kode_antrian) do nothing;

insert into public.dokter (poli_id, nama, spesialisasi, nomor_sip, pengalaman_tahun, telepon, email, biaya)
select p.poli_id, d.nama, d.spesialisasi, d.nomor_sip, d.pengalaman, d.telepon, d.email, d.biaya
from (values
  ('U', 'dr. Maya Lestari', 'Dokter Umum', 'SIP-3273-2026-001', 10, '0812 8888 1200', 'maya@klinikku.id', 50000),
  ('U', 'dr. Andi Pratama', 'Dokter Umum', 'SIP-3273-2026-002', 8, '0812 8888 1201', 'andi@klinikku.id', 50000),
  ('A', 'dr. Bima Saputra, Sp.A', 'Spesialis Anak', 'SIP-3273-2026-003', 9, '0812 8888 1202', 'bima@klinikku.id', 75000),
  ('G', 'drg. Rina Putri', 'Dokter Gigi', 'SIP-3273-2026-004', 7, '0812 8888 1203', 'rina@klinikku.id', 65000),
  ('K', 'dr. Nisa Putri, Sp.OG', 'Spesialis Kandungan', 'SIP-3273-2026-005', 11, '0812 8888 1204', 'nisa@klinikku.id', 90000)
) as d(kode, nama, spesialisasi, nomor_sip, pengalaman, telepon, email, biaya)
join public.poli p on p.kode_antrian = d.kode
where not exists (select 1 from public.dokter existing where existing.nomor_sip = d.nomor_sip);

insert into public.jadwal_praktik (dokter_id, hari, tanggal, jam_mulai, jam_selesai, kuota)
select doc.dokter_id, 'Senin–Sabtu', current_date, j.mulai, j.selesai, j.kuota
from (values
  ('SIP-3273-2026-001', '08:00', '12:00', 24),
  ('SIP-3273-2026-002', '13:00', '17:00', 20),
  ('SIP-3273-2026-003', '13:00', '17:00', 18),
  ('SIP-3273-2026-004', '09:00', '14:00', 16),
  ('SIP-3273-2026-005', '08:30', '12:30', 14)
) as j(sip, mulai, selesai, kuota)
join public.dokter doc on doc.nomor_sip = j.sip
where not exists (
  select 1 from public.jadwal_praktik existing
  where existing.dokter_id = doc.dokter_id and existing.tanggal = current_date and existing.jam_mulai = j.mulai
);

-- =============================================================================
-- CARA MEMBUAT AKUN ADMIN (jalankan manual setelah membuat user di Auth):
-- 1. Supabase Dashboard -> Authentication -> Users -> Add user:
--    email: admin@klinikku.id | password: <password kuat>
-- 2. Jalankan SQL berikut (ganti UUID dengan UID dari langkah 1):
--    insert into public.users (user_id, email, nama, telepon, role)
--    values ('<AUTH_UID>', 'admin@klinikku.id', 'Rani Permatasari', '0812 9999 1200', 'admin')
--    on conflict (user_id) do update set role = 'admin';
-- =============================================================================
