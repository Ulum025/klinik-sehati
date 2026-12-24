# Klinik Sehati — Aplikasi Reservasi & Antrean Klinik (Kelompok 5)

Tugas Akhir Pemrograman Mobile (Flutter) · Kelas A · Kelompok 5.

## Penyimpanan Data: **SQLite Asli (`klinik_sehati.db`)**
Aplikasi menggunakan **SQLite relasional 10 tabel** (sesuai ERD Figma Klinik Sehati) secara *out-of-the-box* di semua platform:
- **Android / iOS**: `sqflite` native (`klinik_sehati.db`)
- **Web (Chrome / Edge)**: `sqflite_common_ffi_web` + `web/sqlite3.wasm` + `web/sqflite_sw.js`
- **Windows / Linux / macOS & Unit Test**: `sqflite_common_ffi`
- **Realtime**: `KlinikController` + `StreamController.broadcast()` memancarkan pembaruan instan ke seluruh halaman Pasien & Admin setiap kali tabel SQLite berubah.
- **Referensi Opsional Cloud**: skema SQL PostgreSQL/Supabase tetap tersimpan di [`supabase/schema.sql`](supabase/schema.sql).

### 10 Tabel SQLite
`users` · `pasien` · `poli` · `dokter` · `jadwal_praktik` · `reservasi` · `tagihan` · `percobaan_pembayaran` · `pengingat_lokal` · `riwayat_status` *(dengan `PRAGMA foreign_keys = ON`)*

## Dokumentasi & Desain Rujukan
- **Spesifikasi Figma & Aturan Bisnis**: [`docs/figma_spec_klinik_sehati.md`](docs/figma_spec_klinik_sehati.md)
- **Desain Figma**: [Klinik Sehati · UI/UX & Analisis · Kelompok 5](https://www.figma.com/design/W2dhJJbYQvSc4NSub4f8R3/Klinik-Sehati-%C2%B7-UI-UX---Analisis-%C2%B7-Kelompok-5?node-id=2111-910)

## Cakupan Requirement & Penyempurnaan UI/UX
- **F1 & T4 (Autentikasi & Sesi)**: Register (khusus Pasien), Login (toggle Pasien/Admin), Lupa kata sandi simulasi, Logout, sesi persisten saat aplikasi dibuka kembali.
- **F2 (Data Master & Referensi)**: CRUD **Dokter** & **Jadwal Praktik** oleh Admin dengan geser kartu, konfirmasi hapus/nonaktifkan aman (menjaga *foreign key* SQLite!), tombol **Batal/Undo**, serta **Poli** referensi (read-only).
- **F3 (Transaksi Utama)**: Alur reservasi 6 langkah, nomor antrean unik per poli/tanggal, status ketat `Terdaftar → Dipanggil → Selesai` (hanya Admin, 1 tahap), riwayat per pasien vs semua.
- **F4 (Pencarian)**: Cari dokter, jadwal praktik, pasien (nama/No. RM), riwayat pasien, reservasi admin, dan transaksi admin dengan *empty state* yang dibedakan.
- **F5 (Ringkasan Admin)**: Dashboard Admin lengkap berisi jumlah **Pasien**, **Dokter**, **Jadwal**, **Reservasi per status**, **Transaksi per status**, dan **Pendapatan lunas**.
- **F6 (Notifikasi Lokal)**: Pengingat jadwal lokal (`flutter_local_notifications` + `timezone`) + tombol uji notifikasi langsung.
- **Pemeriksaan & Pembayaran Simulasi**: Detail pemeriksaan lengkap, rincian biaya (`Pemeriksaan + Obat = Total`), pengecualian BPJS, QRIS simulasi (unggah foto galeri/kamera -> pratinjau `Image.memory` base64 tersimpan di SQLite -> verifikasi/tolak dengan alasan; unggah ulang menambah baris `percobaan_pembayaran` baru), Tunai di loket, persiapan obat, dan penutupan kunjungan.
- **Desain Seragam & Aksesibel**: Warna hangat Figma (`#FFF8E8`, `#FFFEFA`, `#17645B`, `#DDF1E9`, `#A8D8CC`, `#18332F`, `#48665E`, `#768E84`), tipografi **Poppins**, badge status ikon + teks, `SehatiFormField` seragam, `LiveSyncChip`, serta *reset data demo SQLite* di menu Pengaturan/Profil.

## Akun Demo
| Role | Email | Kata Sandi |
| :--- | :--- | :--- |
| **Admin** | `admin@klinikku.id` | `admin1234` |
| **Pasien** | `subartini@gmail.com` | `pasien1234` |

*(Tersedia tombol **Isi Pasien** dan **Isi Admin** langsung di layar Login.)*

## Menjalankan & Pengujian
```bash
flutter pub get
flutter run -d chrome
flutter analyze
flutter test
flutter build web --release
flutter build apk --release
```
