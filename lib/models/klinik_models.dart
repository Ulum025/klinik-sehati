// Model data immutable Klinik Sehati (13 entitas SQLite):
// users, pasien, poli, dokter, jadwal_praktik, reservasi, tagihan,
// percobaan_pembayaran, pengingat_lokal, riwayat_status, notifikasi, obat_resep, ulasan.

enum UserRole { admin, pasien }

enum PenjaminType { umum, bpjs }

enum AntreanStatus { terdaftar, dipanggil, selesai }

enum StatusObat { belumDisiapkan, sedangDisiapkan, siapDiambil, diserahkan }

enum StatusBayar {
  belumDibayar,
  menungguPembayaran,
  menungguVerifikasi,
  ditolak,
  lunas,
  bpjs,
}

enum MetodeBayar { qris, tunai }

extension UserRoleExt on UserRole {
  String get code => name;
  String get label => this == UserRole.admin ? 'Admin' : 'Pasien';
  static UserRole fromCode(String? v) =>
      v == 'admin' ? UserRole.admin : UserRole.pasien;
}

extension PenjaminTypeExt on PenjaminType {
  String get code => name;
  String get label => this == PenjaminType.bpjs ? 'BPJS Kesehatan' : 'Umum';
  String get shortLabel => this == PenjaminType.bpjs ? 'BPJS' : 'Umum';
  static PenjaminType fromCode(String? v) =>
      v == 'bpjs' ? PenjaminType.bpjs : PenjaminType.umum;
}

extension AntreanStatusExt on AntreanStatus {
  String get code => name;
  String get label => switch (this) {
        AntreanStatus.terdaftar => 'Terdaftar',
        AntreanStatus.dipanggil => 'Dipanggil',
        AntreanStatus.selesai => 'Selesai',
      };

  AntreanStatus? get next => switch (this) {
        AntreanStatus.terdaftar => AntreanStatus.dipanggil,
        AntreanStatus.dipanggil => AntreanStatus.selesai,
        AntreanStatus.selesai => null,
      };

  String? get actionLabel => switch (this) {
        AntreanStatus.terdaftar => 'Panggil',
        AntreanStatus.dipanggil => 'Selesaikan',
        AntreanStatus.selesai => null,
      };

  static AntreanStatus fromCode(String? v) => switch (v) {
        'dipanggil' => AntreanStatus.dipanggil,
        'selesai' => AntreanStatus.selesai,
        _ => AntreanStatus.terdaftar,
      };
}

extension StatusObatExt on StatusObat {
  String get code => switch (this) {
        StatusObat.belumDisiapkan => 'belum_disiapkan',
        StatusObat.sedangDisiapkan => 'sedang_disiapkan',
        StatusObat.siapDiambil => 'siap_diambil',
        StatusObat.diserahkan => 'diserahkan',
      };

  String get label => switch (this) {
        StatusObat.belumDisiapkan => 'Belum disiapkan',
        StatusObat.sedangDisiapkan => 'Sedang disiapkan',
        StatusObat.siapDiambil => 'Siap diambil',
        StatusObat.diserahkan => 'Sudah diserahkan',
      };

  static StatusObat fromCode(String? v) => switch (v) {
        'sedang_disiapkan' => StatusObat.sedangDisiapkan,
        'siap_diambil' => StatusObat.siapDiambil,
        'diserahkan' => StatusObat.diserahkan,
        _ => StatusObat.belumDisiapkan,
      };
}

extension StatusBayarExt on StatusBayar {
  String get code => switch (this) {
        StatusBayar.belumDibayar => 'belum_dibayar',
        StatusBayar.menungguPembayaran => 'menunggu_pembayaran',
        StatusBayar.menungguVerifikasi => 'menunggu_verifikasi',
        StatusBayar.ditolak => 'ditolak',
        StatusBayar.lunas => 'lunas',
        StatusBayar.bpjs => 'bpjs',
      };

  String get label => switch (this) {
        StatusBayar.belumDibayar => 'Belum dibayar',
        StatusBayar.menungguPembayaran => 'Menunggu pembayaran',
        StatusBayar.menungguVerifikasi => 'Menunggu verifikasi',
        StatusBayar.ditolak => 'Bukti ditolak',
        StatusBayar.lunas => 'Lunas',
        StatusBayar.bpjs => 'Ditanggung BPJS',
      };

  static StatusBayar fromCode(String? v) => switch (v) {
        'menunggu_pembayaran' => StatusBayar.menungguPembayaran,
        'menunggu_verifikasi' => StatusBayar.menungguVerifikasi,
        'ditolak' => StatusBayar.ditolak,
        'lunas' => StatusBayar.lunas,
        'bpjs' => StatusBayar.bpjs,
        _ => StatusBayar.belumDibayar,
      };
}

extension MetodeBayarExt on MetodeBayar {
  String get code => name;
  String get label => this == MetodeBayar.qris ? 'QRIS' : 'Tunai di loket';
  static MetodeBayar fromCode(String? v) =>
      v == 'tunai' ? MetodeBayar.tunai : MetodeBayar.qris;
}

class AppUser {
  const AppUser({
    required this.userId,
    required this.email,
    required this.nama,
    required this.telepon,
    required this.role,
    required this.passwordHash,
    this.fotoPath,
    required this.createdAt,
  });

  final String userId;
  final String email;
  final String nama;
  final String telepon;
  final UserRole role;
  final String passwordHash;
  final String? fotoPath;
  final DateTime createdAt;

  AppUser copyWith({
    String? email,
    String? nama,
    String? telepon,
    String? passwordHash,
    String? fotoPath,
    bool clearFoto = false,
  }) =>
      AppUser(
        userId: userId,
        email: email ?? this.email,
        nama: nama ?? this.nama,
        telepon: telepon ?? this.telepon,
        role: role,
        passwordHash: passwordHash ?? this.passwordHash,
        fotoPath: clearFoto ? null : (fotoPath ?? this.fotoPath),
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'email': email,
        'nama': nama,
        'telepon': telepon,
        'role': role.code,
        'password_hash': passwordHash,
        'foto_path': fotoPath,
        'created_at': createdAt.toIso8601String(),
      };

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        userId: j['user_id'] as String,
        email: j['email'] as String,
        nama: j['nama'] as String,
        telepon: (j['telepon'] as String?) ?? '',
        role: UserRoleExt.fromCode(j['role'] as String?),
        passwordHash: (j['password_hash'] as String?) ?? '',
        fotoPath: j['foto_path'] as String?,
        createdAt: DateTime.tryParse((j['created_at'] as String?) ?? '') ??
            DateTime.now(),
      );
}

class PasienProfile {
  const PasienProfile({
    required this.pasienId,
    this.userId,
    required this.nomorRm,
    required this.nama,
    this.nik = '',
    this.telepon = '',
    this.email = '',
    this.tanggalLahir,
    this.jenisKelamin = 'Perempuan',
    this.alamat = '',
  });

  final String pasienId;
  final String? userId;
  final String nomorRm;
  final String nama;
  final String nik;
  final String telepon;
  final String email;
  final DateTime? tanggalLahir;
  final String jenisKelamin;
  final String alamat;

  PasienProfile copyWith({
    String? userId,
    String? nama,
    String? nik,
    String? telepon,
    String? email,
    DateTime? tanggalLahir,
    String? jenisKelamin,
    String? alamat,
  }) =>
      PasienProfile(
        pasienId: pasienId,
        userId: userId ?? this.userId,
        nomorRm: nomorRm,
        nama: nama ?? this.nama,
        nik: nik ?? this.nik,
        telepon: telepon ?? this.telepon,
        email: email ?? this.email,
        tanggalLahir: tanggalLahir ?? this.tanggalLahir,
        jenisKelamin: jenisKelamin ?? this.jenisKelamin,
        alamat: alamat ?? this.alamat,
      );

  Map<String, dynamic> toJson() => {
        'pasien_id': pasienId,
        'user_id': userId,
        'nomor_rm': nomorRm,
        'nama': nama,
        'nik': nik,
        'telepon': telepon,
        'email': email,
        'tanggal_lahir': tanggalLahir?.toIso8601String(),
        'jenis_kelamin': jenisKelamin,
        'alamat': alamat,
      };

  factory PasienProfile.fromJson(Map<String, dynamic> j) => PasienProfile(
        pasienId: j['pasien_id'] as String,
        userId: j['user_id'] as String?,
        nomorRm: j['nomor_rm'] as String,
        nama: j['nama'] as String,
        nik: (j['nik'] as String?) ?? '',
        telepon: (j['telepon'] as String?) ?? '',
        email: (j['email'] as String?) ?? '',
        tanggalLahir: j['tanggal_lahir'] != null
            ? DateTime.tryParse(j['tanggal_lahir'] as String)
            : null,
        jenisKelamin: (j['jenis_kelamin'] as String?) ?? 'Perempuan',
        alamat: (j['alamat'] as String?) ?? '',
      );
}

class Poli {
  const Poli({
    required this.poliId,
    required this.nama,
    required this.deskripsi,
    required this.kodeAntrian,
    this.aktif = true,
  });

  final String poliId;
  final String nama;
  final String deskripsi;
  final String kodeAntrian;
  final bool aktif;

  Map<String, dynamic> toJson() => {
        'poli_id': poliId,
        'nama': nama,
        'deskripsi': deskripsi,
        'kode_antrian': kodeAntrian,
        'aktif': aktif,
      };

  factory Poli.fromJson(Map<String, dynamic> j) => Poli(
        poliId: j['poli_id'] as String,
        nama: j['nama'] as String,
        deskripsi: (j['deskripsi'] as String?) ?? '',
        kodeAntrian: j['kode_antrian'] as String,
        aktif: (j['aktif'] as bool?) ?? true,
      );
}

class Dokter {
  const Dokter({
    required this.dokterId,
    required this.poliId,
    required this.nama,
    required this.spesialisasi,
    required this.nomorSip,
    this.pengalamanTahun = 5,
    this.telepon = '',
    this.email = '',
    this.biaya = 50000,
    this.fotoPath,
    this.aktif = true,
  });

  final String dokterId;
  final String poliId;
  final String nama;
  final String spesialisasi;
  final String nomorSip;
  final int pengalamanTahun;
  final String telepon;
  final String email;
  final int biaya;
  final String? fotoPath;
  final bool aktif;

  Dokter copyWith({
    String? poliId,
    String? nama,
    String? spesialisasi,
    String? nomorSip,
    int? pengalamanTahun,
    String? telepon,
    String? email,
    int? biaya,
    String? fotoPath,
    bool clearFoto = false,
    bool? aktif,
  }) =>
      Dokter(
        dokterId: dokterId,
        poliId: poliId ?? this.poliId,
        nama: nama ?? this.nama,
        spesialisasi: spesialisasi ?? this.spesialisasi,
        nomorSip: nomorSip ?? this.nomorSip,
        pengalamanTahun: pengalamanTahun ?? this.pengalamanTahun,
        telepon: telepon ?? this.telepon,
        email: email ?? this.email,
        biaya: biaya ?? this.biaya,
        fotoPath: clearFoto ? null : (fotoPath ?? this.fotoPath),
        aktif: aktif ?? this.aktif,
      );

  Map<String, dynamic> toJson() => {
        'dokter_id': dokterId,
        'poli_id': poliId,
        'nama': nama,
        'spesialisasi': spesialisasi,
        'nomor_sip': nomorSip,
        'pengalaman_tahun': pengalamanTahun,
        'telepon': telepon,
        'email': email,
        'biaya': biaya,
        'foto_path': fotoPath,
        'aktif': aktif,
      };

  factory Dokter.fromJson(Map<String, dynamic> j) => Dokter(
        dokterId: j['dokter_id'] as String,
        poliId: j['poli_id'] as String,
        nama: j['nama'] as String,
        spesialisasi: (j['spesialisasi'] as String?) ?? '',
        nomorSip: (j['nomor_sip'] as String?) ?? '',
        pengalamanTahun: (j['pengalaman_tahun'] as num?)?.toInt() ?? 1,
        telepon: (j['telepon'] as String?) ?? '',
        email: (j['email'] as String?) ?? '',
        biaya: (j['biaya'] as num?)?.toInt() ?? 50000,
        fotoPath: j['foto_path'] as String?,
        aktif: (j['aktif'] as bool?) ?? true,
      );
}

class JadwalPraktik {
  const JadwalPraktik({
    required this.jadwalId,
    required this.dokterId,
    required this.hari,
    required this.tanggal,
    required this.jamMulai,
    required this.jamSelesai,
    required this.kuota,
    this.aktif = true,
  });

  final String jadwalId;
  final String dokterId;
  final String hari;
  final DateTime tanggal;
  final String jamMulai;
  final String jamSelesai;
  final int kuota;
  final bool aktif;

  String get rentangJam => '$jamMulai–$jamSelesai';

  JadwalPraktik copyWith({
    String? dokterId,
    String? hari,
    DateTime? tanggal,
    String? jamMulai,
    String? jamSelesai,
    int? kuota,
    bool? aktif,
  }) =>
      JadwalPraktik(
        jadwalId: jadwalId,
        dokterId: dokterId ?? this.dokterId,
        hari: hari ?? this.hari,
        tanggal: tanggal ?? this.tanggal,
        jamMulai: jamMulai ?? this.jamMulai,
        jamSelesai: jamSelesai ?? this.jamSelesai,
        kuota: kuota ?? this.kuota,
        aktif: aktif ?? this.aktif,
      );

  Map<String, dynamic> toJson() => {
        'jadwal_id': jadwalId,
        'dokter_id': dokterId,
        'hari': hari,
        'tanggal': tanggal.toIso8601String(),
        'jam_mulai': jamMulai,
        'jam_selesai': jamSelesai,
        'kuota': kuota,
        'aktif': aktif,
      };

  factory JadwalPraktik.fromJson(Map<String, dynamic> j) => JadwalPraktik(
        jadwalId: j['jadwal_id'] as String,
        dokterId: j['dokter_id'] as String,
        hari: (j['hari'] as String?) ?? 'Senin–Sabtu',
        tanggal: DateTime.tryParse((j['tanggal'] as String?) ?? '') ??
            DateTime.now(),
        jamMulai: (j['jam_mulai'] as String?) ?? '08.00',
        jamSelesai: (j['jam_selesai'] as String?) ?? '12.00',
        kuota: (j['kuota'] as num?)?.toInt() ?? 20,
        aktif: (j['aktif'] as bool?) ?? true,
      );
}

class Reservasi {
  const Reservasi({
    required this.reservasiId,
    required this.pasienId,
    required this.jadwalId,
    required this.tanggal,
    required this.jam,
    required this.nomorAntrean,
    this.keluhan = '',
    this.diagnosis = '',
    this.hasilPemeriksaan = '',
    this.catatanDokter = '',
    required this.penjamin,
    required this.status,
    this.statusObat = StatusObat.belumDisiapkan,
    this.ditutupAt,
    required this.createdAt,
  });

  final String reservasiId;
  final String pasienId;
  final String jadwalId;
  final DateTime tanggal;
  final String jam;
  final String nomorAntrean;
  final String keluhan;
  final String diagnosis;
  final String hasilPemeriksaan;
  final String catatanDokter;
  final PenjaminType penjamin;
  final AntreanStatus status;
  final StatusObat statusObat;
  final DateTime? ditutupAt;
  final DateTime createdAt;

  bool get sudahDitutup => ditutupAt != null;
  bool get adaHasilPemeriksaan =>
      diagnosis.trim().isNotEmpty ||
      hasilPemeriksaan.trim().isNotEmpty ||
      catatanDokter.trim().isNotEmpty;

  Reservasi copyWith({
    String? keluhan,
    String? diagnosis,
    String? hasilPemeriksaan,
    String? catatanDokter,
    AntreanStatus? status,
    StatusObat? statusObat,
    DateTime? ditutupAt,
  }) =>
      Reservasi(
        reservasiId: reservasiId,
        pasienId: pasienId,
        jadwalId: jadwalId,
        tanggal: tanggal,
        jam: jam,
        nomorAntrean: nomorAntrean,
        keluhan: keluhan ?? this.keluhan,
        diagnosis: diagnosis ?? this.diagnosis,
        hasilPemeriksaan: hasilPemeriksaan ?? this.hasilPemeriksaan,
        catatanDokter: catatanDokter ?? this.catatanDokter,
        penjamin: penjamin,
        status: status ?? this.status,
        statusObat: statusObat ?? this.statusObat,
        ditutupAt: ditutupAt ?? this.ditutupAt,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'reservasi_id': reservasiId,
        'pasien_id': pasienId,
        'jadwal_id': jadwalId,
        'tanggal': tanggal.toIso8601String(),
        'jam': jam,
        'nomor_antrean': nomorAntrean,
        'keluhan': keluhan,
        'diagnosis': diagnosis,
        'hasil_pemeriksaan': hasilPemeriksaan,
        'catatan_dokter': catatanDokter,
        'penjamin': penjamin.code,
        'status': status.code,
        'status_obat': statusObat.code,
        'ditutup_at': ditutupAt?.toIso8601String(),
        'created_at': createdAt.toIso8601String(),
      };

  factory Reservasi.fromJson(Map<String, dynamic> j) => Reservasi(
        reservasiId: j['reservasi_id'] as String,
        pasienId: j['pasien_id'] as String,
        jadwalId: j['jadwal_id'] as String,
        tanggal: DateTime.tryParse((j['tanggal'] as String?) ?? '') ??
            DateTime.now(),
        jam: (j['jam'] as String?) ?? '08.00',
        nomorAntrean: j['nomor_antrean'] as String,
        keluhan: (j['keluhan'] as String?) ?? '',
        diagnosis: (j['diagnosis'] as String?) ?? '',
        hasilPemeriksaan: (j['hasil_pemeriksaan'] as String?) ?? '',
        catatanDokter: (j['catatan_dokter'] as String?) ?? '',
        penjamin: PenjaminTypeExt.fromCode(j['penjamin'] as String?),
        status: AntreanStatusExt.fromCode(j['status'] as String?),
        statusObat: StatusObatExt.fromCode(j['status_obat'] as String?),
        ditutupAt: j['ditutup_at'] != null
            ? DateTime.tryParse(j['ditutup_at'] as String)
            : null,
        createdAt: DateTime.tryParse((j['created_at'] as String?) ?? '') ??
            DateTime.now(),
      );
}

class Tagihan {
  const Tagihan({
    required this.tagihanId,
    required this.nomorTagihan,
    required this.reservasiId,
    required this.biayaPeriksa,
    required this.biayaObat,
    required this.total,
    required this.statusBayar,
    required this.terbitAt,
  });

  final String tagihanId;
  final String nomorTagihan;
  final String reservasiId;
  final int biayaPeriksa;
  final int biayaObat;
  final int total;
  final StatusBayar statusBayar;
  final DateTime terbitAt;

  Tagihan copyWith({
    int? biayaPeriksa,
    int? biayaObat,
    int? total,
    StatusBayar? statusBayar,
  }) =>
      Tagihan(
        tagihanId: tagihanId,
        nomorTagihan: nomorTagihan,
        reservasiId: reservasiId,
        biayaPeriksa: biayaPeriksa ?? this.biayaPeriksa,
        biayaObat: biayaObat ?? this.biayaObat,
        total: total ?? this.total,
        statusBayar: statusBayar ?? this.statusBayar,
        terbitAt: terbitAt,
      );

  Map<String, dynamic> toJson() => {
        'tagihan_id': tagihanId,
        'nomor_tagihan': nomorTagihan,
        'reservasi_id': reservasiId,
        'biaya_periksa': biayaPeriksa,
        'biaya_obat': biayaObat,
        'total': total,
        'status_bayar': statusBayar.code,
        'terbit_at': terbitAt.toIso8601String(),
      };

  factory Tagihan.fromJson(Map<String, dynamic> j) => Tagihan(
        tagihanId: j['tagihan_id'] as String,
        nomorTagihan: j['nomor_tagihan'] as String,
        reservasiId: j['reservasi_id'] as String,
        biayaPeriksa: (j['biaya_periksa'] as num?)?.toInt() ?? 50000,
        biayaObat: (j['biaya_obat'] as num?)?.toInt() ?? 0,
        total: (j['total'] as num?)?.toInt() ?? 50000,
        statusBayar: StatusBayarExt.fromCode(j['status_bayar'] as String?),
        terbitAt: DateTime.tryParse((j['terbit_at'] as String?) ?? '') ??
            DateTime.now(),
      );
}

class PercobaanPembayaran {
  const PercobaanPembayaran({
    required this.percobaanId,
    required this.tagihanId,
    required this.metode,
    this.buktiPath,
    this.buktiLabel,
    required this.status,
    this.alasanPenolakan,
    this.diverifikasiOleh,
    required this.createdAt,
    this.diverifikasiAt,
  });

  final String percobaanId;
  final String tagihanId;
  final MetodeBayar metode;
  final String? buktiPath;
  final String? buktiLabel;
  final StatusBayar status;
  final String? alasanPenolakan;
  final String? diverifikasiOleh;
  final DateTime createdAt;
  final DateTime? diverifikasiAt;

  PercobaanPembayaran copyWith({
    StatusBayar? status,
    String? alasanPenolakan,
    String? diverifikasiOleh,
    DateTime? diverifikasiAt,
  }) =>
      PercobaanPembayaran(
        percobaanId: percobaanId,
        tagihanId: tagihanId,
        metode: metode,
        buktiPath: buktiPath,
        buktiLabel: buktiLabel,
        status: status ?? this.status,
        alasanPenolakan: alasanPenolakan ?? this.alasanPenolakan,
        diverifikasiOleh: diverifikasiOleh ?? this.diverifikasiOleh,
        createdAt: createdAt,
        diverifikasiAt: diverifikasiAt ?? this.diverifikasiAt,
      );

  Map<String, dynamic> toJson() => {
        'percobaan_id': percobaanId,
        'tagihan_id': tagihanId,
        'metode': metode.code,
        'bukti_path': buktiPath,
        'bukti_label': buktiLabel,
        'status': status.code,
        'alasan_penolakan': alasanPenolakan,
        'diverifikasi_oleh': diverifikasiOleh,
        'created_at': createdAt.toIso8601String(),
        'diverifikasi_at': diverifikasiAt?.toIso8601String(),
      };

  factory PercobaanPembayaran.fromJson(Map<String, dynamic> j) =>
      PercobaanPembayaran(
        percobaanId: j['percobaan_id'] as String,
        tagihanId: j['tagihan_id'] as String,
        metode: MetodeBayarExt.fromCode(j['metode'] as String?),
        buktiPath: j['bukti_path'] as String?,
        buktiLabel: j['bukti_label'] as String?,
        status: StatusBayarExt.fromCode(j['status'] as String?),
        alasanPenolakan: j['alasan_penolakan'] as String?,
        diverifikasiOleh: j['diverifikasi_oleh'] as String?,
        createdAt: DateTime.tryParse((j['created_at'] as String?) ?? '') ??
            DateTime.now(),
        diverifikasiAt: j['diverifikasi_at'] != null
            ? DateTime.tryParse(j['diverifikasi_at'] as String)
            : null,
      );
}

class PengingatLokal {
  const PengingatLokal({
    required this.pengingatId,
    required this.reservasiId,
    required this.waktuPengingat,
    required this.notificationId,
    this.aktif = true,
    this.terkirimAt,
    this.catatan = 'Giliran Anda segera tiba. Silakan bersiap di klinik.',
  });

  final String pengingatId;
  final String reservasiId;
  final DateTime waktuPengingat;
  final int notificationId;
  final bool aktif;
  final DateTime? terkirimAt;
  final String catatan;

  PengingatLokal copyWith({
    DateTime? waktuPengingat,
    bool? aktif,
    DateTime? terkirimAt,
    String? catatan,
  }) =>
      PengingatLokal(
        pengingatId: pengingatId,
        reservasiId: reservasiId,
        waktuPengingat: waktuPengingat ?? this.waktuPengingat,
        notificationId: notificationId,
        aktif: aktif ?? this.aktif,
        terkirimAt: terkirimAt ?? this.terkirimAt,
        catatan: catatan ?? this.catatan,
      );

  Map<String, dynamic> toJson() => {
        'pengingat_id': pengingatId,
        'reservasi_id': reservasiId,
        'waktu_pengingat': waktuPengingat.toIso8601String(),
        'notification_id': notificationId,
        'aktif': aktif,
        'terkirim_at': terkirimAt?.toIso8601String(),
        'catatan': catatan,
      };

  factory PengingatLokal.fromJson(Map<String, dynamic> j) => PengingatLokal(
        pengingatId: j['pengingat_id'] as String,
        reservasiId: j['reservasi_id'] as String,
        waktuPengingat:
            DateTime.tryParse((j['waktu_pengingat'] as String?) ?? '') ??
                DateTime.now(),
        notificationId: (j['notification_id'] as num?)?.toInt() ?? 1001,
        aktif: (j['aktif'] as bool?) ?? true,
        terkirimAt: j['terkirim_at'] != null
            ? DateTime.tryParse(j['terkirim_at'] as String)
            : null,
        catatan: (j['catatan'] as String?) ??
            'Giliran Anda segera tiba. Silakan bersiap di klinik.',
      );
}

class RiwayatStatus {
  const RiwayatStatus({
    required this.riwayatId,
    required this.reservasiId,
    required this.diubahOleh,
    this.statusAwal,
    required this.statusAkhir,
    required this.diubahAt,
  });

  final String riwayatId;
  final String reservasiId;
  final String diubahOleh;
  final String? statusAwal;
  final String statusAkhir;
  final DateTime diubahAt;

  Map<String, dynamic> toJson() => {
        'riwayat_id': riwayatId,
        'reservasi_id': reservasiId,
        'diubah_oleh': diubahOleh,
        'status_awal': statusAwal,
        'status_akhir': statusAkhir,
        'diubah_at': diubahAt.toIso8601String(),
      };

  factory RiwayatStatus.fromJson(Map<String, dynamic> j) => RiwayatStatus(
        riwayatId: j['riwayat_id'] as String,
        reservasiId: j['reservasi_id'] as String,
        diubahOleh: (j['diubah_oleh'] as String?) ?? '',
        statusAwal: j['status_awal'] as String?,
        statusAkhir: (j['status_akhir'] as String?) ?? '',
        diubahAt: DateTime.tryParse((j['diubah_at'] as String?) ?? '') ??
            DateTime.now(),
      );
}

class AppNotifikasi {
  const AppNotifikasi({
    required this.notifId,
    required this.targetRole,
    this.targetUserId,
    required this.judul,
    required this.pesan,
    required this.tipe,
    this.refId,
    this.isRead = false,
    required this.createdAt,
  });

  final String notifId;
  final String targetRole; // 'admin' | 'pasien'
  final String? targetUserId;
  final String judul;
  final String pesan;
  final String tipe; // 'reservasi' | 'antrean' | 'qris' | 'tunai' | 'pembayaran' | 'obat' | 'tutup' | 'profil'
  final String? refId;
  final bool isRead;
  final DateTime createdAt;

  AppNotifikasi copyWith({bool? isRead}) => AppNotifikasi(
        notifId: notifId,
        targetRole: targetRole,
        targetUserId: targetUserId,
        judul: judul,
        pesan: pesan,
        tipe: tipe,
        refId: refId,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'notif_id': notifId,
        'target_role': targetRole,
        'target_user_id': targetUserId,
        'judul': judul,
        'pesan': pesan,
        'tipe': tipe,
        'ref_id': refId,
        'is_read': isRead,
        'created_at': createdAt.toIso8601String(),
      };

  factory AppNotifikasi.fromJson(Map<String, dynamic> j) => AppNotifikasi(
        notifId: j['notif_id'] as String,
        targetRole: (j['target_role'] as String?) ?? 'admin',
        targetUserId: j['target_user_id'] as String?,
        judul: (j['judul'] as String?) ?? '',
        pesan: (j['pesan'] as String?) ?? '',
        tipe: (j['tipe'] as String?) ?? 'reservasi',
        refId: j['ref_id'] as String?,
        isRead: (j['is_read'] as bool?) ?? false,
        createdAt: DateTime.tryParse((j['created_at'] as String?) ?? '') ??
            DateTime.now(),
      );
}

class ObatResep {
  const ObatResep({
    required this.obatId,
    required this.reservasiId,
    required this.namaObat,
    required this.jumlah,
    this.dosis = '',
    this.aturanPakai = '',
    required this.hargaSatuan,
    required this.createdAt,
  });

  final String obatId;
  final String reservasiId;
  final String namaObat;
  final int jumlah;
  final String dosis;
  final String aturanPakai;
  final int hargaSatuan;
  final DateTime createdAt;

  int get subtotal => jumlah * hargaSatuan;

  ObatResep copyWith({
    String? namaObat,
    int? jumlah,
    String? dosis,
    String? aturanPakai,
    int? hargaSatuan,
  }) =>
      ObatResep(
        obatId: obatId,
        reservasiId: reservasiId,
        namaObat: namaObat ?? this.namaObat,
        jumlah: jumlah ?? this.jumlah,
        dosis: dosis ?? this.dosis,
        aturanPakai: aturanPakai ?? this.aturanPakai,
        hargaSatuan: hargaSatuan ?? this.hargaSatuan,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'obat_id': obatId,
        'reservasi_id': reservasiId,
        'nama_obat': namaObat,
        'jumlah': jumlah,
        'dosis': dosis,
        'aturan_pakai': aturanPakai,
        'harga_satuan': hargaSatuan,
        'subtotal': subtotal,
        'created_at': createdAt.toIso8601String(),
      };

  factory ObatResep.fromJson(Map<String, dynamic> j) => ObatResep(
        obatId: j['obat_id'] as String,
        reservasiId: j['reservasi_id'] as String,
        namaObat: (j['nama_obat'] as String?) ?? '',
        jumlah: (j['jumlah'] as num?)?.toInt() ?? 1,
        dosis: (j['dosis'] as String?) ?? '',
        aturanPakai: (j['aturan_pakai'] as String?) ?? '',
        hargaSatuan: (j['harga_satuan'] as num?)?.toInt() ?? 0,
        createdAt: DateTime.tryParse((j['created_at'] as String?) ?? '') ??
            DateTime.now(),
      );
}

class Ulasan {
  const Ulasan({
    required this.ulasanId,
    required this.reservasiId,
    required this.pasienId,
    required this.dokterId,
    required this.rating,
    this.komentar = '',
    required this.createdAt,
  });

  final String ulasanId;
  final String reservasiId;
  final String pasienId;
  final String dokterId;
  final int rating; // 1..5
  final String komentar;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'ulasan_id': ulasanId,
        'reservasi_id': reservasiId,
        'pasien_id': pasienId,
        'dokter_id': dokterId,
        'rating': rating,
        'komentar': komentar,
        'created_at': createdAt.toIso8601String(),
      };

  factory Ulasan.fromJson(Map<String, dynamic> j) => Ulasan(
        ulasanId: j['ulasan_id'] as String,
        reservasiId: j['reservasi_id'] as String,
        pasienId: j['pasien_id'] as String,
        dokterId: j['dokter_id'] as String,
        rating: ((j['rating'] as num?)?.toInt() ?? 5).clamp(1, 5),
        komentar: (j['komentar'] as String?) ?? '',
        createdAt: DateTime.tryParse((j['created_at'] as String?) ?? '') ??
            DateTime.now(),
      );
}

class ClinicDatabaseState {
  const ClinicDatabaseState({
    required this.users,
    required this.pasien,
    required this.poli,
    required this.dokter,
    required this.jadwal,
    required this.reservasi,
    required this.tagihan,
    required this.percobaan,
    required this.pengingat,
    required this.riwayat,
    this.notifikasi = const [],
    this.obatResep = const [],
    this.ulasan = const [],
  });

  final List<AppUser> users;
  final List<PasienProfile> pasien;
  final List<Poli> poli;
  final List<Dokter> dokter;
  final List<JadwalPraktik> jadwal;
  final List<Reservasi> reservasi;
  final List<Tagihan> tagihan;
  final List<PercobaanPembayaran> percobaan;
  final List<PengingatLokal> pengingat;
  final List<RiwayatStatus> riwayat;
  final List<AppNotifikasi> notifikasi;
  final List<ObatResep> obatResep;
  final List<Ulasan> ulasan;

  Map<String, dynamic> toJson() => {
        'users': users.map((e) => e.toJson()).toList(),
        'pasien': pasien.map((e) => e.toJson()).toList(),
        'poli': poli.map((e) => e.toJson()).toList(),
        'dokter': dokter.map((e) => e.toJson()).toList(),
        'jadwal': jadwal.map((e) => e.toJson()).toList(),
        'reservasi': reservasi.map((e) => e.toJson()).toList(),
        'tagihan': tagihan.map((e) => e.toJson()).toList(),
        'percobaan': percobaan.map((e) => e.toJson()).toList(),
        'pengingat': pengingat.map((e) => e.toJson()).toList(),
        'riwayat': riwayat.map((e) => e.toJson()).toList(),
        'notifikasi': notifikasi.map((e) => e.toJson()).toList(),
        'obat_resep': obatResep.map((e) => e.toJson()).toList(),
        'ulasan': ulasan.map((e) => e.toJson()).toList(),
      };

  factory ClinicDatabaseState.fromJson(Map<String, dynamic> j) =>
      ClinicDatabaseState(
        users: ((j['users'] as List?) ?? const [])
            .map((e) => AppUser.fromJson(e as Map<String, dynamic>))
            .toList(),
        pasien: ((j['pasien'] as List?) ?? const [])
            .map((e) => PasienProfile.fromJson(e as Map<String, dynamic>))
            .toList(),
        poli: ((j['poli'] as List?) ?? const [])
            .map((e) => Poli.fromJson(e as Map<String, dynamic>))
            .toList(),
        dokter: ((j['dokter'] as List?) ?? const [])
            .map((e) => Dokter.fromJson(e as Map<String, dynamic>))
            .toList(),
        jadwal: ((j['jadwal'] as List?) ?? const [])
            .map((e) => JadwalPraktik.fromJson(e as Map<String, dynamic>))
            .toList(),
        reservasi: ((j['reservasi'] as List?) ?? const [])
            .map((e) => Reservasi.fromJson(e as Map<String, dynamic>))
            .toList(),
        tagihan: ((j['tagihan'] as List?) ?? const [])
            .map((e) => Tagihan.fromJson(e as Map<String, dynamic>))
            .toList(),
        percobaan: ((j['percobaan'] as List?) ?? const [])
            .map((e) => PercobaanPembayaran.fromJson(e as Map<String, dynamic>))
            .toList(),
        pengingat: ((j['pengingat'] as List?) ?? const [])
            .map((e) => PengingatLokal.fromJson(e as Map<String, dynamic>))
            .toList(),
        riwayat: ((j['riwayat'] as List?) ?? const [])
            .map((e) => RiwayatStatus.fromJson(e as Map<String, dynamic>))
            .toList(),
        notifikasi: ((j['notifikasi'] as List?) ?? const [])
            .map((e) => AppNotifikasi.fromJson(e as Map<String, dynamic>))
            .toList(),
        obatResep: ((j['obat_resep'] as List?) ?? const [])
            .map((e) => ObatResep.fromJson(e as Map<String, dynamic>))
            .toList(),
        ulasan: ((j['ulasan'] as List?) ?? const [])
            .map((e) => Ulasan.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
