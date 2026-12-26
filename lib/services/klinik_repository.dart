import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/klinik_models.dart';
import 'formatters.dart';
import 'session_storage.dart';

String hashPassword(String raw) {
  final bytes = utf8.encode('klinik_sehati::$raw');
  return sha256.convert(bytes).toString();
}

/// Kontrak repository (pola Minggu 9 Pendalaman) agar aplikasi bisa berganti
/// antara penyimpanan lokal persisten (T2/T4 langsung jalan) dan Supabase online.
abstract class KlinikRepository {
  Future<ClinicDatabaseState> loadAll();
  Future<void> saveAll(ClinicDatabaseState state);
  Future<String?> loadSessionUserId();
  Future<void> saveSessionUserId(String? userId);
  Future<bool> loadHasSeenOnboarding();
  Future<void> saveHasSeenOnboarding(bool value);
  String get modeLabel;
}

class LocalKlinikRepository implements KlinikRepository {
  static const String _dbKey = 'klinik_sehati_db_v1';
  static const String _sessionKey = 'klinik_sehati_session_user_id_v1';
  static const String _onboardingKey = 'klinik_sehati_onboarding_done_v1';

  @override
  String get modeLabel => 'Lokal Persisten (siap dihubungkan ke Supabase)';

  @override
  Future<ClinicDatabaseState> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_dbKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        return ClinicDatabaseState.fromJson(decoded);
      } catch (_) {
        // Jika skema korup, bangun ulang data awal.
      }
    }
    final seeded = buildSeedData();
    await saveAll(seeded);
    return seeded;
  }

  @override
  Future<void> saveAll(ClinicDatabaseState state) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dbKey, jsonEncode(state.toJson()));
  }

  @override
  Future<String?> loadSessionUserId() => readTabSession(_sessionKey);

  @override
  Future<void> saveSessionUserId(String? userId) =>
      writeTabSession(_sessionKey, userId);

  @override
  Future<bool> loadHasSeenOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingKey) ?? false;
  }

  @override
  Future<void> saveHasSeenOnboarding(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, value);
  }

  /// Data awal lengkap sesuai Figma Klinik Sehati · Kelompok 5.
  static ClinicDatabaseState buildSeedData() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final day2 = today.add(const Duration(days: 2));
    final day3 = today.add(const Duration(days: 3));
    final pastDate = today.subtract(const Duration(days: 14));

    final users = [
      AppUser(
        userId: 'u-admin-1',
        email: 'admin@klinikku.id',
        nama: 'Rani Permatasari',
        telepon: '0812 9999 1200',
        role: UserRole.admin,
        passwordHash: hashPassword('admin1234'),
        createdAt: today.subtract(const Duration(days: 90)),
      ),
      AppUser(
        userId: 'u-pasien-1',
        email: 'subartini@gmail.com',
        nama: 'Subiartini',
        telepon: '0812 3456 7890',
        role: UserRole.pasien,
        passwordHash: hashPassword('pasien1234'),
        createdAt: today.subtract(const Duration(days: 60)),
      ),
      AppUser(
        userId: 'u-pasien-2',
        email: 'ahmad@gmail.com',
        nama: 'Ahmad Fauzi',
        telepon: '0812 3456 7891',
        role: UserRole.pasien,
        passwordHash: hashPassword('pasien1234'),
        createdAt: today.subtract(const Duration(days: 55)),
      ),
      AppUser(
        userId: 'u-pasien-3',
        email: 'dewi@gmail.com',
        nama: 'Dewi Anggraini',
        telepon: '0812 3456 7892',
        role: UserRole.pasien,
        passwordHash: hashPassword('pasien1234'),
        createdAt: today.subtract(const Duration(days: 45)),
      ),
      AppUser(
        userId: 'u-pasien-4',
        email: 'rizky@gmail.com',
        nama: 'Rizky Pratama',
        telepon: '0812 3456 7893',
        role: UserRole.pasien,
        passwordHash: hashPassword('pasien1234'),
        createdAt: today.subtract(const Duration(days: 30)),
      ),
    ];

    final pasien = [
      PasienProfile(
        pasienId: 'p-1',
        userId: 'u-pasien-1',
        nomorRm: 'RM-2026-00124',
        nama: 'Subiartini',
        nik: '3273015105800004',
        telepon: '0812 3456 7890',
        email: 'subartini@gmail.com',
        tanggalLahir: DateTime(1978, 5, 11),
        jenisKelamin: 'Perempuan',
        alamat: 'Jl. Melati No. 12, Solo',
      ),
      PasienProfile(
        pasienId: 'p-2',
        userId: 'u-pasien-2',
        nomorRm: 'RM-2026-00125',
        nama: 'Ahmad Fauzi',
        nik: '3273012006180002',
        telepon: '0812 3456 7891',
        email: 'ahmad@gmail.com',
        tanggalLahir: DateTime(2018, 6, 20),
        jenisKelamin: 'Laki-laki',
        alamat: 'Jl. Kenanga No. 5, Solo',
      ),
      PasienProfile(
        pasienId: 'p-3',
        userId: 'u-pasien-3',
        nomorRm: 'RM-2026-00126',
        nama: 'Dewi Anggraini',
        nik: '3273010707920003',
        telepon: '0812 3456 7892',
        email: 'dewi@gmail.com',
        tanggalLahir: DateTime(1992, 7, 7),
        jenisKelamin: 'Perempuan',
        alamat: 'Jl. Mawar No. 8, Solo',
      ),
      PasienProfile(
        pasienId: 'p-4',
        userId: 'u-pasien-4',
        nomorRm: 'RM-2026-00127',
        nama: 'Rizky Pratama',
        nik: '3273010503850001',
        telepon: '0812 3456 7893',
        email: 'rizky@gmail.com',
        tanggalLahir: DateTime(1985, 3, 5),
        jenisKelamin: 'Laki-laki',
        alamat: 'Jl. Dahlia No. 17, Solo',
      ),
    ];

    const poli = [
      Poli(
        poliId: 'poli-umum',
        nama: 'Poli Umum',
        deskripsi: 'Pemeriksaan kesehatan menyeluruh',
        kodeAntrian: 'U',
      ),
      Poli(
        poliId: 'poli-anak',
        nama: 'Poli Anak',
        deskripsi: 'Tumbuh kembang dan kesehatan anak',
        kodeAntrian: 'A',
      ),
      Poli(
        poliId: 'poli-gigi',
        nama: 'Poli Gigi',
        deskripsi: 'Kesehatan gigi dan mulut',
        kodeAntrian: 'G',
      ),
      Poli(
        poliId: 'poli-kandungan',
        nama: 'Poli Kandungan',
        deskripsi: 'Kesehatan ibu dan kehamilan',
        kodeAntrian: 'K',
      ),
    ];

    const dokter = [
      Dokter(
        dokterId: 'dr-maya',
        poliId: 'poli-umum',
        nama: 'dr. Maya Lestari',
        spesialisasi: 'Dokter Umum',
        nomorSip: 'SIP-3273-2026-001',
        pengalamanTahun: 10,
        telepon: '0812 8888 1200',
        email: 'maya@klinikku.id',
        biaya: 50000,
      ),
      Dokter(
        dokterId: 'dr-andi',
        poliId: 'poli-umum',
        nama: 'dr. Andi Pratama',
        spesialisasi: 'Dokter Umum',
        nomorSip: 'SIP-3273-2026-002',
        pengalamanTahun: 8,
        telepon: '0812 8888 1201',
        email: 'andi@klinikku.id',
        biaya: 50000,
      ),
      Dokter(
        dokterId: 'dr-bima',
        poliId: 'poli-anak',
        nama: 'dr. Bima Saputra, Sp.A',
        spesialisasi: 'Spesialis Anak',
        nomorSip: 'SIP-3273-2026-003',
        pengalamanTahun: 9,
        telepon: '0812 8888 1202',
        email: 'bima@klinikku.id',
        biaya: 50000,
      ),
      Dokter(
        dokterId: 'drg-rina',
        poliId: 'poli-gigi',
        nama: 'drg. Rina Putri',
        spesialisasi: 'Dokter Gigi',
        nomorSip: 'SIP-3273-2026-004',
        pengalamanTahun: 7,
        telepon: '0812 8888 1203',
        email: 'rina@klinikku.id',
        biaya: 50000,
      ),
      Dokter(
        dokterId: 'dr-nisa',
        poliId: 'poli-kandungan',
        nama: 'dr. Nisa Putri, Sp.OG',
        spesialisasi: 'Spesialis Kandungan',
        nomorSip: 'SIP-3273-2026-005',
        pengalamanTahun: 11,
        telepon: '0812 8888 1204',
        email: 'nisa@klinikku.id',
        biaya: 50000,
      ),
    ];

    final jadwal = [
      JadwalPraktik(
        jadwalId: 'j-1',
        dokterId: 'dr-maya',
        hari: 'Senin–Sabtu',
        tanggal: today,
        jamMulai: '08.00',
        jamSelesai: '12.00',
        kuota: 24,
      ),
      JadwalPraktik(
        jadwalId: 'j-2',
        dokterId: 'dr-andi',
        hari: 'Senin–Sabtu',
        tanggal: today,
        jamMulai: '13.00',
        jamSelesai: '17.00',
        kuota: 20,
      ),
      JadwalPraktik(
        jadwalId: 'j-3',
        dokterId: 'dr-bima',
        hari: 'Senin–Sabtu',
        tanggal: today,
        jamMulai: '13.00',
        jamSelesai: '17.00',
        kuota: 18,
      ),
      JadwalPraktik(
        jadwalId: 'j-4',
        dokterId: 'drg-rina',
        hari: 'Senin–Sabtu',
        tanggal: today,
        jamMulai: '09.00',
        jamSelesai: '14.00',
        kuota: 16,
      ),
      JadwalPraktik(
        jadwalId: 'j-5',
        dokterId: 'dr-nisa',
        hari: 'Senin–Sabtu',
        tanggal: today,
        jamMulai: '08.30',
        jamSelesai: '12.30',
        kuota: 14,
      ),
      JadwalPraktik(
        jadwalId: 'j-6',
        dokterId: 'dr-maya',
        hari: 'Besok',
        tanggal: tomorrow,
        jamMulai: '08.00',
        jamSelesai: '12.00',
        kuota: 24,
      ),
      JadwalPraktik(
        jadwalId: 'j-7',
        dokterId: 'dr-bima',
        hari: 'Lusa',
        tanggal: day2,
        jamMulai: '13.00',
        jamSelesai: '17.00',
        kuota: 18,
      ),
      JadwalPraktik(
        jadwalId: 'j-8',
        dokterId: 'drg-rina',
        hari: 'Mendatang',
        tanggal: day3,
        jamMulai: '09.00',
        jamSelesai: '14.00',
        kuota: 16,
      ),
    ];

    final reservasi = [
      // Aktif hari ini milik Subiartini — U-001 (siap didemokan!)
      Reservasi(
        reservasiId: 'r-1',
        pasienId: 'p-1',
        jadwalId: 'j-1',
        tanggal: today,
        jam: '08.00',
        nomorAntrean: 'U-001',
        keluhan: 'Kontrol kesehatan rutin',
        penjamin: PenjaminType.umum,
        status: AntreanStatus.terdaftar,
        createdAt: today.add(const Duration(hours: 6, minutes: 30)),
      ),
      // Ahmad Fauzi — BPJS — Terdaftar
      Reservasi(
        reservasiId: 'r-2',
        pasienId: 'p-2',
        jadwalId: 'j-3',
        tanggal: today,
        jam: '13.00',
        nomorAntrean: 'A-001',
        keluhan: 'Pemeriksaan tumbuh kembang',
        penjamin: PenjaminType.bpjs,
        status: AntreanStatus.terdaftar,
        createdAt: today.add(const Duration(hours: 7)),
      ),
      // Dewi Anggraini — Umum — Selesai & Lunas
      Reservasi(
        reservasiId: 'r-3',
        pasienId: 'p-3',
        jadwalId: 'j-4',
        tanggal: today,
        jam: '09.00',
        nomorAntrean: 'G-001',
        keluhan: 'Pembersihan karang gigi',
        diagnosis: 'Kalkulus supragingiva ringan',
        hasilPemeriksaan:
            'Pembersihan karang gigi rahang atas & bawah selesai, gusi sedikit sensitif tanpa perdarahan aktif.',
        catatanDokter:
            'Hindari makanan/minuman terlalu panas atau dingin selama 24 jam. Kontrol rutin 6 bulan lagi.',
        penjamin: PenjaminType.umum,
        status: AntreanStatus.selesai,
        statusObat: StatusObat.diserahkan,
        ditutupAt: today.add(const Duration(hours: 10, minutes: 15)),
        createdAt: today.add(const Duration(hours: 6, minutes: 45)),
      ),
      // Rizky Pratama — Umum — Dipanggil
      Reservasi(
        reservasiId: 'r-4',
        pasienId: 'p-4',
        jadwalId: 'j-5',
        tanggal: today,
        jam: '08.30',
        nomorAntrean: 'K-001',
        keluhan: 'Konsultasi keluarga',
        penjamin: PenjaminType.umum,
        status: AntreanStatus.dipanggil,
        createdAt: today.add(const Duration(hours: 7, minutes: 10)),
      ),
      // Riwayat lampau Subiartini — Poli Gigi — Selesai & Lunas
      Reservasi(
        reservasiId: 'r-5',
        pasienId: 'p-1',
        jadwalId: 'j-4',
        tanggal: pastDate,
        jam: '09.30',
        nomorAntrean: 'G-012',
        keluhan: 'Pemeriksaan gigi berkala',
        diagnosis: 'Gingivitis ringan',
        hasilPemeriksaan:
            'Pemeriksaan plak & karies berkala selesai. Tidak ditemukan lubang gigi baru.',
        catatanDokter:
            'Sikat gigi dua kali sehari dengan bulu lembut dan gunakan obat kumur sesuai aturan.',
        penjamin: PenjaminType.umum,
        status: AntreanStatus.selesai,
        statusObat: StatusObat.diserahkan,
        ditutupAt: pastDate.add(const Duration(hours: 11)),
        createdAt: pastDate.add(const Duration(hours: 8)),
      ),
    ];

    final tagihan = [
      Tagihan(
        tagihanId: 't-3',
        nomorTagihan:
            'TRX-${today.year.toString().substring(2)}${today.month.toString().padLeft(2, '0')}${today.day.toString().padLeft(2, '0')}-001',
        reservasiId: 'r-3',
        biayaPeriksa: 50000,
        biayaObat: 35000,
        total: 85000,
        statusBayar: StatusBayar.lunas,
        terbitAt: today.add(const Duration(hours: 9, minutes: 40)),
      ),
      Tagihan(
        tagihanId: 't-5',
        nomorTagihan:
            'TRX-${pastDate.year.toString().substring(2)}${pastDate.month.toString().padLeft(2, '0')}${pastDate.day.toString().padLeft(2, '0')}-012',
        reservasiId: 'r-5',
        biayaPeriksa: 50000,
        biayaObat: 35000,
        total: 85000,
        statusBayar: StatusBayar.lunas,
        terbitAt: pastDate.add(const Duration(hours: 10, minutes: 20)),
      ),
    ];

    final percobaan = [
      PercobaanPembayaran(
        percobaanId: 'pay-1',
        tagihanId: 't-3',
        metode: MetodeBayar.tunai,
        buktiLabel: 'Diterima tunai di loket',
        status: StatusBayar.lunas,
        diverifikasiOleh: 'u-admin-1',
        createdAt: today.add(const Duration(hours: 9, minutes: 45)),
        diverifikasiAt: today.add(const Duration(hours: 9, minutes: 46)),
      ),
      PercobaanPembayaran(
        percobaanId: 'pay-2',
        tagihanId: 't-5',
        metode: MetodeBayar.qris,
        buktiLabel: 'bukti-qris-g012.jpg',
        status: StatusBayar.lunas,
        diverifikasiOleh: 'u-admin-1',
        createdAt: pastDate.add(const Duration(hours: 10, minutes: 25)),
        diverifikasiAt: pastDate.add(const Duration(hours: 10, minutes: 35)),
      ),
    ];

    final pengingat = [
      PengingatLokal(
        pengingatId: 'rem-1',
        reservasiId: 'r-1',
        waktuPengingat: today.add(const Duration(hours: 7, minutes: 45)),
        notificationId: 1001,
        aktif: true,
        catatan: 'Giliran U-001 semakin dekat. Silakan bersiap di klinik.',
      ),
    ];

    final riwayat = [
      RiwayatStatus(
        riwayatId: SehatiFormat.generateId('hist-1'),
        reservasiId: 'r-1',
        diubahOleh: 'u-pasien-1',
        statusAwal: null,
        statusAkhir: 'terdaftar',
        diubahAt: today.add(const Duration(hours: 6, minutes: 30)),
      ),
      RiwayatStatus(
        riwayatId: SehatiFormat.generateId('hist-2'),
        reservasiId: 'r-4',
        diubahOleh: 'u-admin-1',
        statusAwal: 'terdaftar',
        statusAkhir: 'dipanggil',
        diubahAt: today.add(const Duration(hours: 8, minutes: 25)),
      ),
      RiwayatStatus(
        riwayatId: SehatiFormat.generateId('hist-3'),
        reservasiId: 'r-3',
        diubahOleh: 'u-admin-1',
        statusAwal: 'dipanggil',
        statusAkhir: 'selesai',
        diubahAt: today.add(const Duration(hours: 9, minutes: 38)),
      ),
    ];

    final notifikasi = [
      AppNotifikasi(
        notifId: 'notif-admin-1',
        targetRole: 'admin',
        judul: 'Reservasi baru U-001',
        pesan: 'Subiartini mendaftar ke Poli Umum bersama dr. Maya Lestari.',
        tipe: 'reservasi',
        refId: 'r-1',
        isRead: false,
        createdAt: today.add(const Duration(hours: 6, minutes: 30)),
      ),
      AppNotifikasi(
        notifId: 'notif-pasien-1',
        targetRole: 'pasien',
        targetUserId: 'u-pasien-1',
        judul: 'Nomor antrean U-001 aktif',
        pesan: 'Jadwal Poli Umum bersama dr. Maya Lestari pukul 08.00.',
        tipe: 'antrean',
        refId: 'r-1',
        isRead: false,
        createdAt: today.add(const Duration(hours: 6, minutes: 31)),
      ),
    ];

    final obatResep = [
      ObatResep(
        obatId: 'ob-1',
        reservasiId: 'r-3',
        namaObat: 'Obat Kumur Chlorhexidine 0.12%',
        jumlah: 1,
        dosis: '100 ml',
        aturanPakai: '2x sehari berkumur 30 detik setelah sikat gigi',
        hargaSatuan: 20000,
        createdAt: today.add(const Duration(hours: 9, minutes: 38)),
      ),
      ObatResep(
        obatId: 'ob-2',
        reservasiId: 'r-3',
        namaObat: 'Ibuprofen 400 mg',
        jumlah: 1,
        dosis: '1 strip (10 tablet)',
        aturanPakai: '3x1 tablet bila gusi nyeri sesudah makan',
        hargaSatuan: 15000,
        createdAt: today.add(const Duration(hours: 9, minutes: 39)),
      ),
      ObatResep(
        obatId: 'ob-3',
        reservasiId: 'r-5',
        namaObat: 'Asam Mefenamat 500 mg',
        jumlah: 1,
        dosis: '1 strip (10 tablet)',
        aturanPakai: '3x1 tablet sesudah makan bila nyeri',
        hargaSatuan: 15000,
        createdAt: pastDate.add(const Duration(hours: 10, minutes: 18)),
      ),
      ObatResep(
        obatId: 'ob-4',
        reservasiId: 'r-5',
        namaObat: 'Vitamin C 500 mg',
        jumlah: 2,
        dosis: '1 strip (10 kaplet)',
        aturanPakai: '1x1 kaplet sehari setelah makan pagi',
        hargaSatuan: 10000,
        createdAt: pastDate.add(const Duration(hours: 10, minutes: 19)),
      ),
    ];

    final ulasan = [
      Ulasan(
        ulasanId: 'ul-1',
        reservasiId: 'r-3',
        pasienId: 'p-3',
        dokterId: 'drg-rina',
        rating: 5,
        komentar:
            'Pelayanan ramah, antrean tertib, dan penjelasan perawatan gigi sangat jelas.',
        createdAt: today.add(const Duration(hours: 10, minutes: 30)),
      ),
    ];

    return ClinicDatabaseState(
      users: users,
      pasien: pasien,
      poli: poli,
      dokter: dokter,
      jadwal: jadwal,
      reservasi: reservasi,
      tagihan: tagihan,
      percobaan: percobaan,
      pengingat: pengingat,
      riwayat: riwayat,
      notifikasi: notifikasi,
      obatResep: obatResep,
      ulasan: ulasan,
    );
  }
}
