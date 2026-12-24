# Spesifikasi Data & UI/UX — Klinik Sehati (Kelompok 5)

Sumber utama: Figma [`Klinik Sehati · UI/UX & Analisis · Kelompok 5`](https://www.figma.com/design/W2dhJJbYQvSc4NSub4f8R3/Klinik-Sehati-%C2%B7-UI-UX---Analisis-%C2%B7-Kelompok-5?node-id=2111-910) (fileKey `W2dhJJbYQvSc4NSub4f8R3`, halaman `02 · Dokumentasi lengkap · Klinik Sehati` `2111:910`).

---

## 1. Identitas & Design System

- **Nama Aplikasi**: Klinik Sehati
- **Tagline**: *"Lebih dekat dengan sehat."* / *"Hangat di mata. Jelas untuk semua."*
- **Simbol Logo**: Hati + plester yang menyatu (`Sehati/Logo/Icon`, `Sehati/Logo/Wordmark`)
- **Viewport Referensi**: `390 × 844` (mobile), responsif `maxWidth` di layar lebar
- **Radius & Spacing**: Card `16`, Kontrol/Input/Button `12`, Spasi `8 / 16 / 24`

### Palet Warna Dasar
| Token | Nama | Hex | Kegunaan |
| :--- | :--- | :--- | :--- |
| `ivoryBg` | Ivory | `#FFF8E8` | Latar utama yang hangat |
| `warmWhite` | Putih hangat | `#FFFEFA` | Kartu, input, dialog, navbar |
| `leafGreen` | Hijau daun | `#17645B` | Tombol utama, aksen aktif, navigasi |
| `softMint` | Mint lembut | `#DDF1E9` | Pilihan aktif, latar sukses |
| `sage` | Sage | `#A8D8CC` | Aksen logo & ilustrasi |
| `forestInk` | Arang hijau | `#18332F` | Judul & teks utama (kontras 12.8:1 di ivory) |
| `slateGreen` | Hijau abu | `#48665E` | Teks pendukung |
| `sageBorder` | Garis sage | `#768E84` | Batas input & kontrol |

### Palet Status Semantik (wajib ikon + teks, bukan warna saja)
| Status | Simbol | Warna Teks/Ikon | Latar | Contoh Penggunaan |
| :--- | :--- | :--- | :--- | :--- |
| Informasi | `i` | `#245C85` | `#E6F0F7` | Terdaftar, Menunggu verifikasi |
| Berhasil | `✓` | `#17645B` | `#DDF1E9` | Selesai, Lunas, Obat siap/diserahkan |
| Perhatian | `!` | `#805500` | `#FFF0CC` | Dipanggil, Belum dibayar, Menunggu pembayaran |
| Error / Hapus | `×` | `#9A3E30` | `#FFF0EC` | Hapus, Bukti QRIS ditolak, Validasi gagal |

### Tipografi (`Poppins` — Regular 400, Medium 500, SemiBold 600)
| Role | Bobot | Size / Line-Height | Contoh |
| :--- | :--- | :--- | :--- |
| Page Title | SemiBold (600) | 24 / 36 px | Kesehatan Anda, prioritas kami. |
| Section Title | SemiBold (600) | 18 / 28 px | Jadwal kunjungan |
| Body | Regular (400) | 16 / 24 px | Pilih dokter dan waktu yang nyaman. |
| Body Strong | SemiBold (600) | 16 / 24 px | Antrean A-028 · Rp85.000 |
| Label | Medium (500) | 14 / 22 px | Alamat surel |
| Button | SemiBold (600) | 14 / 22 px | Simpan perubahan |
| Caption | Regular (400) | 14 / 22 px | Data Anda tersimpan dengan aman. |

---

## 2. Aturan Bisnis & Proses Utama

1. **Autentikasi & Hak Akses (F1, T4)**:
   - Hanya **Pasien** yang dapat mendaftar akun baru (Register).
   - Akun **Admin** disiapkan langsung di database (tidak ada pendaftaran admin).
   - Sesi login tetap tersimpan saat aplikasi dibuka kembali (T4).
   - Pasien tidak dapat mengubah data master (`dokter`, `jadwal_praktik`), mengubah status antrean, atau membuka ringkasan/laporan admin.
2. **Data Master & Referensi (F2)**:
   - Master 1 (CRUD penuh Admin + swipe-to-delete + konfirmasi): **`dokter`**
   - Master 2 (CRUD penuh Admin + swipe-to-delete + konfirmasi): **`jadwal_praktik`**
   - Referensi (tampil saja): **`poli`**
3. **Alur Reservasi & Antrean (F3)**:
   - 6 langkah reservasi pasien: (1) Status pasien (`baru` / `lama` + verifikasi No. RM) → (2) Pilih `poli` → (3) Pilih `dokter` → (4) Pilih tanggal & jam `jadwal_praktik` (validasi kuota > 0) → (5) Pilih penjamin (`Umum` / `BPJS Kesehatan`) → (6) Tinjau & konfirmasi.
   - Nomor antrean unik per poli & tanggal (format: `U-001`, `A-001`, `G-001`, `K-001`).
   - Status antrean maju **1 tahap oleh Admin saja**: `terdaftar → dipanggil → selesai`.
   - Setiap perubahan status dicatat ke `riwayat_status`.
   - Pasien hanya melihat antrean & riwayat miliknya; Admin melihat semua.
4. **Pencarian (F4)**:
   - Cari dokter (Pasien Pilih Dokter & Admin Data Dokter), cari jadwal praktik (Admin Jadwal Praktik), cari pasien by nama/No. RM (Admin Data Pasien).
   - Menampilkan jumlah hasil dan empty state yang berbeda (daftar kosong vs pencarian tidak ketemu).
5. **Ringkasan Admin (F5)**:
   - Dasbor Admin menampilkan angka total reservasi dan jumlah per status (`Terdaftar`, `Dipanggil`, `Selesai`), serta Laporan rekap per poli (`Kunjungan`, `Umum`, `BPJS`, `Selesai`).
6. **Pengingat Lokal (F6)**:
   - Notifikasi lokal terjadwal di perangkat terkait reservasi (tanpa server push).
   - Di platform non-mobile (web/desktop), status pengingat tetap tersimpan di `pengingat_lokal` dan memberi pesan fallback yang jelas.
7. **Simulasi Pembayaran, Obat & Penutupan Kunjungan (Modul Pendukung Figma)**:
   - **Status antrean tidak berubah karena pembayaran.**
   - Tagihan (`TRX-YYMMDD-NNN`) diterbitkan setelah pemeriksaan `selesai` untuk pasien **`Umum`** (Pemeriksaan Rp50.000 + Obat Rp35.000 = Rp85.000).
   - Pasien **`BPJS Kesehatan`** aktif dilewati (tidak ada tagihan loket).
   - **Cabang QRIS (simulasi, QR tidak aktif)**: Pilih foto bukti dari galeri / kamera → pratinjau → kirim bukti (`menunggu_verifikasi`) → Admin verifikasi (`lunas`) atau tolak + alasan (`ditolak`). **Unggah ulang tidak menimpa baris lama**: setiap kirim ulang membuat baris baru di `percobaan_pembayaran`!
   - **Cabang Tunai**: Pasien bayar di loket (`menunggu_pembayaran`) → Admin konfirmasi uang diterima → `lunas` (mencatat waktu & admin penerima).
   - **Persiapan Obat & Tutup Kunjungan**: `status_obat`: `belum_disiapkan → sedang_disiapkan → siap_diambil → diserahkan`, lalu Admin menutup kunjungan (`ditutup_at`).

---

## 3. Model Data (ERD Lengkap — 10 Entitas)

1. `users`: `user_id (PK)`, `email`, `nama`, `telepon`, `role ('admin'|'pasien')`, `created_at` *(catatan: autentikasi password dikelola Supabase Auth / hash lokal)*
2. `pasien`: `pasien_id (PK)`, `user_id (FK 1:1 opsional)`, `nomor_rm (UQ)`, `nik`, `tanggal_lahir`, `jenis_kelamin`, `alamat`
3. `poli`: `poli_id (PK)`, `nama`, `deskripsi`, `kode_antrian`, `aktif`
4. `dokter`: `dokter_id (PK)`, `poli_id (FK)`, `nama`, `spesialisasi`, `nomor_sip`, `pengalaman_tahun`, `telepon`, `email`, `biaya`, `aktif`
5. `jadwal_praktik`: `jadwal_id (PK)`, `dokter_id (FK)`, `hari`, `tanggal`, `jam_mulai`, `jam_selesai`, `kuota`, `aktif`
6. `reservasi`: `reservasi_id (PK)`, `pasien_id (FK)`, `jadwal_id (FK)`, `tanggal`, `jam`, `nomor_antrean`, `keluhan`, `penjamin ('umum'|'bpjs')`, `status ('terdaftar'|'dipanggil'|'selesai')`, `status_obat ('belum_disiapkan'|'sedang_disiapkan'|'siap_diambil'|'diserahkan')`, `ditutup_at`, `created_at`
7. `tagihan`: `tagihan_id (PK)`, `nomor_tagihan (UQ)`, `reservasi_id (FK 1:1)`, `biaya_periksa`, `biaya_obat`, `total`, `status_bayar ('belum_dibayar'|'menunggu_pembayaran'|'menunggu_verifikasi'|'ditolak'|'lunas'|'bpjs')`, `terbit_at`
8. `percobaan_pembayaran`: `percobaan_id (PK)`, `tagihan_id (FK)`, `metode ('qris'|'tunai')`, `bukti_path`, `status ('menunggu_verifikasi'|'menunggu_pembayaran'|'ditolak'|'lunas')`, `alasan_penolakan`, `diverifikasi_oleh (FK users?)`, `created_at`, `diverifikasi_at`
9. `pengingat_lokal`: `pengingat_id (PK)`, `reservasi_id (FK 1:1)`, `waktu_pengingat`, `notification_id`, `aktif`, `terkirim_at`
10. `riwayat_status`: `riwayat_id (PK)`, `reservasi_id (FK)`, `diubah_oleh (FK users)`, `status_awal`, `status_akhir`, `diubah_at`

---

## 4. Data Awal (Seed Data dari Figma)

### Info Klinik
- Nama: **Klinik Sehati**
- Alamat: `Jl. Sehat No. 10, Solo`
- Jam operasional: `Senin–Sabtu : 08.00–20.00` (Pagi `08.00–12.00`, Siang `13.00–17.00`)
- Telepon: `(0271) 7654 3210` · Darurat: `119`

### Akun Awal
- **Admin**: `Rani Permatasari` — `admin@klinikku.id` — `0812 9999 1200` (password demo: `admin1234`)
- **Pasien 1**: `Subiartini` — `subartini@gmail.com` — `0812 3456 7890` — `RM-2026-00124` — `3273015105800004` — `11 Mei 1978` (48 thn, Perempuan) — `Jl. Melati No. 12, Solo` (password demo: `pasien1234`)
- **Pasien 2**: `Ahmad Fauzi` — `RM-2026-00125` — `20 Juni 2018` — `0812 3456 7891`
- **Pasien 3**: `Dewi Anggraini` — `RM-2026-00126` — `7 Juli 1992` — `0812 3456 7892`
- **Pasien 4**: `Rizky Pratama` — `RM-2026-00127` — `5 Maret 1985` — `0812 3456 7893`

### Referensi Poli (4)
1. **Poli Umum** (`U`) — Pemeriksaan kesehatan menyeluruh
2. **Poli Anak** (`A`) — Tumbuh kembang dan kesehatan anak
3. **Poli Gigi** (`G`) — Kesehatan gigi dan mulut
4. **Poli Kandungan** (`K`) — Kesehatan ibu dan kehamilan

### Dokter (5)
1. `dr. Maya Lestari` — Poli Umum — `SIP-3273-2026-001` — 10 thn — `0812 8888 1200` — `maya@klinikku.id` — Rp50.000
2. `dr. Andi Pratama` — Poli Umum — `SIP-3273-2026-002` — 8 thn — `0812 8888 1201` — `andi@klinikku.id` — Rp50.000
3. `dr. Bima Saputra, Sp.A` — Poli Anak — `SIP-3273-2026-003` — 9 thn — `0812 8888 1202` — `bima@klinikku.id` — Rp75.000
4. `drg. Rina Putri` — Poli Gigi — `SIP-3273-2026-004` — 7 thn — `0812 8888 1203` — `rina@klinikku.id` — Rp65.000
5. `dr. Nisa Putri, Sp.OG` — Poli Kandungan — `SIP-3273-2026-005` — 11 thn — `0812 8888 1204` — `nisa@klinikku.id` — Rp90.000

---

## 5. Inventaris Layar Figma (72 Layar + 7 Dialog)

- **Pasien (41 layar, 5 tab bawah: Beranda · Reservasi · Antrean · Riwayat · Profil)**:
  - P01–P06: Pembuka & Onboarding (3 slide: Perkenalan, Reservasi mudah, Pantau antrean)
  - P07–P09, P34–P35: Masuk (toggle Pasien/Admin), Daftar pasien, Lupa kata sandi, Validasi
  - P10, P36: Beranda pasien & Tentang Klinik
  - P11–P19, P28: Alur Reservasi 6 langkah (Status pasien → Data baru / Verifikasi RM → Poli → Dokter + cari → Jadwal → Penjamin Umum/BPJS → Konfirmasi → Tiket berhasil)
  - P20, P26–P27, P33: Antrean (Terdaftar → Dipanggil → Selesai) & Pengingat kunjungan lokal
  - P29–P32, P38–P41: Tagihan & Pembayaran (Detail tagihan → QRIS / Tunai → Galeri / Pilih bukti → Pratinjau → Menunggu verifikasi / Ditolak + alasan → Lunas)
  - P21–P22: Riwayat (filter Semua/Selesai/Dibatalkan) & Detail kunjungan
  - P23–P25, P37: Profil, Ubah profil, Pengaturan, Bantuan

- **Admin (31 layar & 7 dialog, 5 tab bawah: Beranda · Dokter · Jadwal · Reservasi · Lainnya)**:
  - A01–A02, A15, A19: Masuk Admin, Dasbor Admin (ringkasan F5), Menu Admin (Kelola klinik), Notifikasi Admin
  - A03, A18, A24–A25: Data pasien, pencarian + hasil/kosong, Detail pasien
  - A04–A06, A20, Dialog A26: CRUD Dokter + cari + swipe-to-delete + konfirmasi hapus
  - A07–A08, A21, Dialog A27: CRUD Jadwal praktik + cari + swipe-to-delete + konfirmasi hapus
  - A09: Referensi Data Poli (read-only)
  - A10, A12, A17, Dialog A28–A31: Data reservasi, Detail reservasi, Antrean admin (filter poli/dokter/tanggal, tombol Panggil/Selesai)
  - A11, A16, A33–A35: Daftar transaksi, Verifikasi / Tolak bukti QRIS + alasan, Pembayaran lunas, Catat pembayaran tunai
  - A36–A38: Persiapan obat, Penutupan kunjungan, Kunjungan ditutup
  - A13–A14, A22–A23, Dialog A32: Laporan per poli, Profil admin, Ubah profil admin, Pengaturan admin, Dialog validasi
