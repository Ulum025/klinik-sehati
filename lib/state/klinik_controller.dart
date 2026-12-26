import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/klinik_models.dart';
import '../services/formatters.dart';
import '../services/klinik_repository.dart';
import '../services/notification_service.dart';
import '../services/sqlite_klinik_repository.dart';

class ActionResult<T> {
  const ActionResult.ok(this.data, [this.message = '']) : isOk = true;
  const ActionResult.fail(this.message)
      : data = null,
        isOk = false;

  final T? data;
  final String message;
  final bool isOk;
}

class SimpleResult {
  const SimpleResult.ok([this.message = '']) : isOk = true;
  const SimpleResult.fail(this.message) : isOk = false;

  final bool isOk;
  final String message;

  static const SimpleResult success = SimpleResult.ok();
}

/// Pusat state realtime aplikasi Klinik Sehati (SQLite + ChangeNotifier + Stream).
/// Seluruh perubahan langsung disimpan ke SQLite (`klinik_sehati.db`) lalu
/// memancarkan event ke seluruh layar Pasien maupun Admin secara real-time.
class KlinikController extends ChangeNotifier {
  KlinikController(this._repo, {this.enableAutoSync = false});

  final KlinikRepository _repo;
  final bool enableAutoSync;
  StreamSubscription<ClinicDatabaseState>? _dbSub;
  Timer? _syncTimer;

  bool _loading = true;
  bool _busy = false;
  bool _hasSeenOnboarding = false;
  AppUser? _currentUser;
  DateTime _lastUpdated = DateTime.now();
  String? _lastError;
  Map<String, int> _tableCounts = const {};

  List<AppUser> _users = [];
  List<PasienProfile> _pasien = [];
  List<Poli> _poli = [];
  List<Dokter> _dokter = [];
  List<JadwalPraktik> _jadwal = [];
  List<Reservasi> _reservasi = [];
  List<Tagihan> _tagihan = [];
  List<PercobaanPembayaran> _percobaan = [];
  List<PengingatLokal> _pengingat = [];
  List<RiwayatStatus> _riwayat = [];
  List<AppNotifikasi> _notifikasi = [];
  List<ObatResep> _obatResep = [];
  List<Ulasan> _ulasan = [];
  String _lastSignature = '';

  final StreamController<DateTime> _changesCtrl =
      StreamController<DateTime>.broadcast();

  bool get isLoading => _loading;
  bool get isBusy => _busy;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.role == UserRole.admin;
  AppUser? get currentUser => _currentUser;
  DateTime get lastUpdated => _lastUpdated;
  String? get lastError => _lastError;
  String get storageModeLabel => _repo.modeLabel;
  bool get isSqlite => _repo is SqliteKlinikRepository;
  Map<String, int> get tableCounts => Map.unmodifiable(_tableCounts);
  Stream<DateTime> get liveUpdates => _changesCtrl.stream;

  List<AppUser> get users => List.unmodifiable(_users);
  List<PasienProfile> get pasienList => List.unmodifiable(_pasien);
  List<Poli> get poliList => List.unmodifiable(_poli);
  List<Dokter> get dokterList => List.unmodifiable(_dokter);
  List<Dokter> get activeDokterList =>
      List.unmodifiable(_dokter.where((d) => d.aktif));
  List<JadwalPraktik> get jadwalList => List.unmodifiable(_jadwal);
  List<JadwalPraktik> get activeJadwalList =>
      List.unmodifiable(_jadwal.where((j) => j.aktif));
  List<Reservasi> get reservasiList => List.unmodifiable(_reservasi);
  List<Tagihan> get tagihanList => List.unmodifiable(_tagihan);
  List<PercobaanPembayaran> get percobaanList => List.unmodifiable(_percobaan);
  List<PengingatLokal> get pengingatList => List.unmodifiable(_pengingat);
  List<RiwayatStatus> get riwayatList => List.unmodifiable(_riwayat);
  List<AppNotifikasi> get allNotifikasi => List.unmodifiable(_notifikasi);
  List<ObatResep> get obatResepList => List.unmodifiable(_obatResep);
  List<Ulasan> get ulasanList => List.unmodifiable(_ulasan);

  List<AppNotifikasi> get myNotifikasi {
    final user = _currentUser;
    if (user == null) return const [];
    final list = _notifikasi.where((n) {
      if (user.role == UserRole.admin) {
        return n.targetRole == 'admin';
      }
      return n.targetRole == 'pasien' &&
          (n.targetUserId == null || n.targetUserId == user.userId);
    }).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  int get unreadNotifikasiCount =>
      myNotifikasi.where((n) => !n.isRead).length;

  Future<void> init() async {
    _loading = true;
    _lastError = null;
    notifyListeners();
    try {
      await _applySnapshot(await _repo.loadAll());
      if (_repo is SqliteKlinikRepository) {
        final sqlRepo = _repo;
        _tableCounts = await sqlRepo.tableRowCounts();
        _dbSub?.cancel();
        _dbSub = sqlRepo.watchAll().listen((snapshot) {
          _applySnapshotSync(snapshot);
          notifyListeners();
          if (!_changesCtrl.isClosed) _changesCtrl.add(_lastUpdated);
        });
      }
      _hasSeenOnboarding = await _repo.loadHasSeenOnboarding();
      final sessionId = await _repo.loadSessionUserId();
      if (sessionId != null) {
        final found = _users.where((u) => u.userId == sessionId).toList();
        _currentUser = found.isNotEmpty ? found.first : null;
      }
      if (enableAutoSync) {
        _syncTimer?.cancel();
        _syncTimer = Timer.periodic(const Duration(seconds: 2), (_) {
          if (!_busy && !_loading) {
            silentSyncFromDb();
          }
        });
      }
    } catch (e) {
      _lastError = 'Gagal memuat data klinik. Silakan coba lagi.';
      debugPrint('load error: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> refreshFromDb() async {
    _busy = true;
    _lastError = null;
    notifyListeners();
    try {
      await _applySnapshot(await _repo.loadAll());
      if (_repo is SqliteKlinikRepository) {
        _tableCounts = await _repo.tableRowCounts();
      }
    } catch (e) {
      _lastError = 'Gagal menyegarkan data: $e';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  String _computeSignature(ClinicDatabaseState db) {
    final buf = StringBuffer();
    buf
      ..write(db.users.map((u) => '${u.userId}:${u.nama}:${u.email}:${u.telepon}:${u.fotoPath?.length ?? 0}').join('|'))
      ..write('#')
      ..write(db.pasien.map((p) => '${p.pasienId}:${p.nama}:${p.nik}:${p.alamat}').join('|'))
      ..write('#')
      ..write(db.dokter.map((d) => '${d.dokterId}:${d.nama}:${d.poliId}:${d.biaya}:${d.aktif}:${d.fotoPath?.length ?? 0}').join('|'))
      ..write('#')
      ..write(db.jadwal.map((j) => '${j.jadwalId}:${j.dokterId}:${j.tanggal.toIso8601String()}:${j.jamMulai}:${j.jamSelesai}:${j.kuota}:${j.aktif}').join('|'))
      ..write('#')
      ..write(db.reservasi.map((r) => '${r.reservasiId}:${r.status.code}:${r.statusObat.code}:${r.ditutupAt?.toIso8601String()}:${r.diagnosis.hashCode}:${r.hasilPemeriksaan.hashCode}:${r.catatanDokter.hashCode}').join('|'))
      ..write('#')
      ..write(db.tagihan.map((t) => '${t.tagihanId}:${t.biayaObat}:${t.total}:${t.statusBayar.code}').join('|'))
      ..write('#')
      ..write(db.percobaan.map((p) => '${p.percobaanId}:${p.status.code}:${p.alasanPenolakan}').join('|'))
      ..write('#')
      ..write(db.notifikasi.map((n) => '${n.notifId}:${n.isRead}').join('|'))
      ..write('#')
      ..write(db.obatResep.map((o) => '${o.obatId}:${o.namaObat}:${o.jumlah}:${o.hargaSatuan}:${o.dosis}:${o.aturanPakai}').join('|'))
      ..write('#')
      ..write(db.ulasan.map((u) => '${u.ulasanId}:${u.rating}:${u.komentar.hashCode}').join('|'));
    return buf.toString();
  }

  /// Sinkronisasi senyap lintas-tab/perangkat (Pasien ↔ Admin) yang mendeteksi
  /// seluruh perubahan data (status antrean, jadwal, dokter, foto, pemeriksaan,
  /// obat resep, transaksi, maupun notifikasi) secara real-time.
  Future<void> silentSyncFromDb() async {
    try {
      final fresh = await _repo.loadAll();
      final sig = _computeSignature(fresh);
      if (sig != _lastSignature) {
        _applySnapshotSync(fresh);
        if (_repo is SqliteKlinikRepository) {
          _tableCounts = await _repo.tableRowCounts();
        }
        notifyListeners();
        if (!_changesCtrl.isClosed) _changesCtrl.add(_lastUpdated);
      }
    } catch (_) {
      // Abaikan error transient saat sinkronisasi latar belakang.
    }
  }

  Future<void> _applySnapshot(ClinicDatabaseState db) async {
    _applySnapshotSync(db);
  }

  void _applySnapshotSync(ClinicDatabaseState db) {
    _users = [...db.users];
    _pasien = [...db.pasien];
    _poli = [...db.poli];
    _dokter = [...db.dokter];
    _jadwal = [...db.jadwal];
    _reservasi = [...db.reservasi];
    _tagihan = [...db.tagihan];
    _percobaan = [...db.percobaan];
    _pengingat = [...db.pengingat];
    _riwayat = [...db.riwayat];
    _notifikasi = [...db.notifikasi];
    _obatResep = [...db.obatResep];
    _ulasan = [...db.ulasan];
    _lastSignature = _computeSignature(db);
    _lastUpdated = DateTime.now();
    if (_currentUser != null) {
      final refreshed =
          _users.where((u) => u.userId == _currentUser!.userId).toList();
      if (refreshed.isNotEmpty) _currentUser = refreshed.first;
    }
  }

  Future<void> _persist() async {
    _busy = true;
    _lastError = null;
    notifyListeners();
    try {
      final snapshot = ClinicDatabaseState(
        users: _users,
        pasien: _pasien,
        poli: _poli,
        dokter: _dokter,
        jadwal: _jadwal,
        reservasi: _reservasi,
        tagihan: _tagihan,
        percobaan: _percobaan,
        pengingat: _pengingat,
        riwayat: _riwayat,
        notifikasi: _notifikasi,
        obatResep: _obatResep,
        ulasan: _ulasan,
      );
      await _repo.saveAll(snapshot);
      _lastSignature = _computeSignature(snapshot);
      if (_repo is SqliteKlinikRepository) {
        _tableCounts = await _repo.tableRowCounts();
      }
      _lastUpdated = DateTime.now();
      if (!_changesCtrl.isClosed) _changesCtrl.add(_lastUpdated);
    } catch (e) {
      _lastError = 'Gagal menyimpan perubahan. Silakan coba lagi.';
      debugPrint('persist error: $e');
      rethrow;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<SimpleResult> resetDemoData() async {
    if (_repo is SqliteKlinikRepository) {
      _busy = true;
      notifyListeners();
      try {
        final seed = await _repo.resetToSeedData();
        _applySnapshotSync(seed);
        _tableCounts = await _repo.tableRowCounts();
        if (_currentUser != null) {
          final stillExists =
              _users.where((u) => u.userId == _currentUser!.userId).toList();
          if (stillExists.isEmpty) {
            _currentUser = null;
            await _repo.saveSessionUserId(null);
          }
        }
        return const SimpleResult.ok('Data berhasil dipulihkan.');
      } catch (e) {
        return SimpleResult.fail('Gagal mereset data: $e');
      } finally {
        _busy = false;
        notifyListeners();
      }
    }
    final seed = LocalKlinikRepository.buildSeedData();
    _applySnapshotSync(seed);
    await _persist();
    return const SimpleResult.ok('Data berhasil dipulihkan.');
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    _dbSub?.cancel();
    _changesCtrl.close();
    super.dispose();
  }

  void _pushNotif({
    required String targetRole,
    String? targetUserId,
    required String judul,
    required String pesan,
    required String tipe,
    String? refId,
  }) {
    final entry = AppNotifikasi(
      notifId: SehatiFormat.generateId('notif'),
      targetRole: targetRole,
      targetUserId: targetUserId,
      judul: judul,
      pesan: pesan,
      tipe: tipe,
      refId: refId,
      isRead: false,
      createdAt: DateTime.now(),
    );
    _notifikasi = [entry, ..._notifikasi];
  }

  Future<void> markNotifikasiRead(String notifId) async {
    var changed = false;
    _notifikasi = _notifikasi.map((n) {
      if (n.notifId == notifId && !n.isRead) {
        changed = true;
        return n.copyWith(isRead: true);
      }
      return n;
    }).toList();
    if (changed) await _persist();
  }

  Future<void> markAllNotifikasiRead() async {
    final user = _currentUser;
    if (user == null) return;
    var changed = false;
    _notifikasi = _notifikasi.map((n) {
      final mine = user.role == UserRole.admin
          ? n.targetRole == 'admin'
          : (n.targetRole == 'pasien' &&
              (n.targetUserId == null || n.targetUserId == user.userId));
      if (mine && !n.isRead) {
        changed = true;
        return n.copyWith(isRead: true);
      }
      return n;
    }).toList();
    if (changed) await _persist();
  }

  String? _userIdForPasienId(String pasienId) {
    final p = pasienById(pasienId);
    return p?.userId;
  }

  // ---------------------------------------------------------------------------
  // LOOKUP HELPERS
  // ---------------------------------------------------------------------------
  PasienProfile? get currentPasienProfile {
    final user = _currentUser;
    if (user == null) return null;
    for (final p in _pasien) {
      if (p.userId == user.userId) return p;
    }
    return null;
  }

  Poli? poliById(String id) {
    for (final p in _poli) {
      if (p.poliId == id) return p;
    }
    return null;
  }

  Dokter? dokterById(String id) {
    for (final d in _dokter) {
      if (d.dokterId == id) return d;
    }
    return null;
  }

  JadwalPraktik? jadwalById(String id) {
    for (final j in _jadwal) {
      if (j.jadwalId == id) return j;
    }
    return null;
  }

  PasienProfile? pasienById(String id) {
    for (final p in _pasien) {
      if (p.pasienId == id) return p;
    }
    return null;
  }

  AppUser? userById(String id) {
    for (final u in _users) {
      if (u.userId == id) return u;
    }
    return null;
  }

  AppUser? userForPasien(PasienProfile p) {
    if (p.userId == null) return null;
    return userById(p.userId!);
  }

  String? fotoPathForPasien(PasienProfile p) => userForPasien(p)?.fotoPath;

  Reservasi? reservasiById(String reservasiId) {
    for (final r in _reservasi) {
      if (r.reservasiId == reservasiId) return r;
    }
    return null;
  }

  Tagihan? tagihanById(String tagihanId) {
    for (final t in _tagihan) {
      if (t.tagihanId == tagihanId) return t;
    }
    return null;
  }

  List<JadwalPraktik> jadwalForDokter(String dokterId, {bool onlyActive = false}) {
    final list = _jadwal
        .where((j) => j.dokterId == dokterId && (!onlyActive || j.aktif))
        .toList();
    list.sort((a, b) {
      final d = a.tanggal.compareTo(b.tanggal);
      return d != 0 ? d : a.jamMulai.compareTo(b.jamMulai);
    });
    return list;
  }

  /// Menghitung slot jam 30 menit riil di dalam rentang `jamMulai`–`jamSelesai`.
  List<String> slotsForJadwal(JadwalPraktik j) {
    int toMin(String raw) {
      final parts = raw.trim().split(RegExp(r'[:.]'));
      final h = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 8 : 8;
      final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
      return h * 60 + m;
    }

    final start = toMin(j.jamMulai);
    final end = toMin(j.jamSelesai);
    if (end <= start) return [j.jamMulai];
    final out = <String>[];
    for (var cur = start; cur < end && out.length < 16; cur += 30) {
      final h = (cur ~/ 60).toString().padLeft(2, '0');
      final m = (cur % 60).toString().padLeft(2, '0');
      out.add('$h.$m');
    }
    return out.isEmpty ? [j.jamMulai] : out;
  }

  /// Menghitung sisa kuota per slot waktu agar jam yang penuh disembunyikan.
  List<String> availableSlotsForJadwal(JadwalPraktik j) {
    if (!j.aktif || remainingKuotaForJadwal(j) <= 0) return const [];
    final all = slotsForJadwal(j);
    final bookedCounts = <String, int>{};
    for (final r in _reservasi) {
      if (r.jadwalId == j.jadwalId &&
          SehatiFormat.isSameDay(r.tanggal, j.tanggal)) {
        bookedCounts[r.jam] = (bookedCounts[r.jam] ?? 0) + 1;
      }
    }
    // Kapasitas per slot = minimal 2 pasien atau pembagian merata kuota.
    final perSlotCap = (j.kuota / (all.isEmpty ? 1 : all.length)).ceil();
    final cap = perSlotCap < 2 ? 2 : perSlotCap;
    return all.where((s) => (bookedCounts[s] ?? 0) < cap).toList();
  }

  List<ObatResep> obatResepForReservasi(String reservasiId) {
    final list =
        _obatResep.where((o) => o.reservasiId == reservasiId).toList();
    list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return list;
  }

  int totalBiayaObatForReservasi(String reservasiId) =>
      obatResepForReservasi(reservasiId)
          .fold<int>(0, (sum, o) => sum + o.subtotal);

  List<Reservasi> reservasiForPasien(String pasienId) {
    final list = _reservasi.where((r) => r.pasienId == pasienId).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  List<Tagihan> tagihanForPasien(String pasienId) {
    final resIds = reservasiForPasien(pasienId).map((r) => r.reservasiId).toSet();
    final list = _tagihan.where((t) => resIds.contains(t.reservasiId)).toList();
    list.sort((a, b) => b.terbitAt.compareTo(a.terbitAt));
    return list;
  }

  List<ObatResep> obatResepForPasien(String pasienId) {
    final resIds = reservasiForPasien(pasienId).map((r) => r.reservasiId).toSet();
    final list = _obatResep.where((o) => resIds.contains(o.reservasiId)).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Ulasan? ulasanForReservasi(String reservasiId) {
    for (final u in _ulasan) {
      if (u.reservasiId == reservasiId) return u;
    }
    return null;
  }

  List<Ulasan> ulasanForDokter(String dokterId) {
    final list = _ulasan.where((u) => u.dokterId == dokterId).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  double avgRatingForDokter(String dokterId) {
    final list = ulasanForDokter(dokterId);
    if (list.isEmpty) return 0;
    return list.fold<int>(0, (s, u) => s + u.rating) / list.length;
  }

  double get avgRatingKlinik {
    if (_ulasan.isEmpty) return 0;
    return _ulasan.fold<int>(0, (s, u) => s + u.rating) / _ulasan.length;
  }

  Future<SimpleResult> submitUlasan({
    required Reservasi reservasi,
    required int rating,
    required String komentar,
  }) async {
    final doc = dokterForReservasi(reservasi);
    if (doc == null) {
      return const SimpleResult.fail('Data dokter tidak ditemukan.');
    }
    if (ulasanForReservasi(reservasi.reservasiId) != null) {
      return const SimpleResult.fail(
        'Anda sudah mengirimkan ulasan untuk kunjungan ini.',
      );
    }
    final pasien = pasienById(reservasi.pasienId);
    final entry = Ulasan(
      ulasanId: SehatiFormat.generateId('ul'),
      reservasiId: reservasi.reservasiId,
      pasienId: reservasi.pasienId,
      dokterId: doc.dokterId,
      rating: rating.clamp(1, 5),
      komentar: komentar.trim(),
      createdAt: DateTime.now(),
    );
    _ulasan = [entry, ..._ulasan];
    _pushNotif(
      targetRole: 'admin',
      judul: 'Ulasan baru ⭐ ${entry.rating}/5',
      pesan:
          '${pasien?.nama ?? 'Pasien'} menilai ${doc.nama}${entry.komentar.isNotEmpty ? ': "${entry.komentar}"' : '.'}',
      tipe: 'ulasan',
      refId: reservasi.reservasiId,
    );
    await _persist();
    return const SimpleResult.ok('Terima kasih! Ulasan Anda telah tersimpan.');
  }

  List<Reservasi> filteredReservasiForPoli(
    String poliId, {
    DateTime? start,
    DateTime? end,
  }) {
    return _reservasi.where((r) {
      if (poliForReservasi(r)?.poliId != poliId) return false;
      final d = DateTime(r.tanggal.year, r.tanggal.month, r.tanggal.day);
      if (start != null) {
        final s = DateTime(start.year, start.month, start.day);
        if (d.isBefore(s)) return false;
      }
      if (end != null) {
        final e = DateTime(end.year, end.month, end.day);
        if (d.isAfter(e)) return false;
      }
      return true;
    }).toList();
  }

  int distinctPasienCountForPoli(
    String poliId, {
    DateTime? start,
    DateTime? end,
  }) {
    return filteredReservasiForPoli(poliId, start: start, end: end)
        .map((r) => r.pasienId)
        .toSet()
        .length;
  }

  int revenueForPoli(
    String poliId, {
    DateTime? start,
    DateTime? end,
  }) {
    final resIds = filteredReservasiForPoli(poliId, start: start, end: end)
        .map((r) => r.reservasiId)
        .toSet();
    return _tagihan
        .where((t) =>
            resIds.contains(t.reservasiId) &&
            t.statusBayar == StatusBayar.lunas)
        .fold<int>(0, (sum, t) => sum + t.total);
  }

  Poli? poliForJadwal(JadwalPraktik j) {
    final doc = dokterById(j.dokterId);
    if (doc == null) return null;
    return poliById(doc.poliId);
  }

  Poli? poliForReservasi(Reservasi r) {
    final j = jadwalById(r.jadwalId);
    if (j == null) return null;
    return poliForJadwal(j);
  }

  Dokter? dokterForReservasi(Reservasi r) {
    final j = jadwalById(r.jadwalId);
    if (j == null) return null;
    return dokterById(j.dokterId);
  }

  Tagihan? tagihanForReservasi(String reservasiId) {
    for (final t in _tagihan) {
      if (t.reservasiId == reservasiId) return t;
    }
    return null;
  }

  List<Tagihan> get myTagihan {
    final myResIds = myReservasi.map((r) => r.reservasiId).toSet();
    final list = _tagihan.where((t) => myResIds.contains(t.reservasiId)).toList();
    list.sort((a, b) => b.terbitAt.compareTo(a.terbitAt));
    return list;
  }

  List<Tagihan> get myActionableTagihan => myTagihan
      .where((t) =>
          t.statusBayar == StatusBayar.belumDibayar ||
          t.statusBayar == StatusBayar.menungguPembayaran ||
          t.statusBayar == StatusBayar.menungguVerifikasi ||
          t.statusBayar == StatusBayar.ditolak)
      .toList();

  List<PercobaanPembayaran> percobaanForTagihan(String tagihanId) {
    final list = _percobaan.where((p) => p.tagihanId == tagihanId).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  PercobaanPembayaran? latestPercobaanForTagihan(String tagihanId) {
    final list = percobaanForTagihan(tagihanId);
    return list.isEmpty ? null : list.first;
  }

  PengingatLokal? pengingatForReservasi(String reservasiId) {
    for (final p in _pengingat) {
      if (p.reservasiId == reservasiId) return p;
    }
    return null;
  }

  List<RiwayatStatus> riwayatForReservasi(String reservasiId) {
    final list = _riwayat.where((h) => h.reservasiId == reservasiId).toList();
    list.sort((a, b) => b.diubahAt.compareTo(a.diubahAt));
    return list;
  }

  int usedKuotaForJadwal(String jadwalId) =>
      _reservasi.where((r) => r.jadwalId == jadwalId).length;

  int remainingKuotaForJadwal(JadwalPraktik j) {
    final sisa = j.kuota - usedKuotaForJadwal(j.jadwalId);
    return sisa < 0 ? 0 : sisa;
  }

  int patientsAheadOf(Reservasi res) {
    if (res.status == AntreanStatus.selesai) return 0;
    final poliId = poliForReservasi(res)?.poliId;
    return _reservasi
        .where((other) =>
            other.reservasiId != res.reservasiId &&
            poliForReservasi(other)?.poliId == poliId &&
            SehatiFormat.isSameDay(other.tanggal, res.tanggal) &&
            other.status != AntreanStatus.selesai &&
            other.createdAt.isBefore(res.createdAt))
        .length;
  }

  List<Reservasi> get myReservasi {
    final p = currentPasienProfile;
    if (p == null) return const [];
    final list = _reservasi.where((r) => r.pasienId == p.pasienId).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  List<Reservasi> get visibleReservasi {
    if (isAdmin) {
      final list = [..._reservasi];
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    }
    return myReservasi;
  }

  List<Reservasi> get myActiveReservasi =>
      myReservasi.where((r) => r.status != AntreanStatus.selesai).toList();

  Reservasi? get myLatestReservasi =>
      myReservasi.isEmpty ? null : myReservasi.first;

  // Ringkasan F5 (Dashboard Admin)
  int get totalPasien => _pasien.length;
  int get totalDokter => _dokter.length;
  int get totalDokterAktif => _dokter.where((d) => d.aktif).length;
  int get totalJadwal => _jadwal.length;
  int get totalReservasi => _reservasi.length;
  int get totalTagihan => _tagihan.length;

  int countByStatus(AntreanStatus status) =>
      _reservasi.where((r) => r.status == status).length;

  int countTagihanByStatus(StatusBayar status) =>
      _tagihan.where((t) => t.statusBayar == status).length;

  int get totalPendapatanLunas => _tagihan
      .where((t) => t.statusBayar == StatusBayar.lunas)
      .fold<int>(0, (sum, t) => sum + t.total);

  int countReservasiForPoli(String poliId) =>
      _reservasi.where((r) => poliForReservasi(r)?.poliId == poliId).length;

  int countReservasiForPoliPenjamin(String poliId, PenjaminType penjamin) =>
      _reservasi
          .where((r) =>
              poliForReservasi(r)?.poliId == poliId && r.penjamin == penjamin)
          .length;

  int countReservasiForPoliSelesai(String poliId) => _reservasi
      .where((r) =>
          poliForReservasi(r)?.poliId == poliId &&
          r.status == AntreanStatus.selesai)
      .length;

  int countJadwalForPoli(String poliId) =>
      _jadwal.where((j) => poliForJadwal(j)?.poliId == poliId && j.aktif).length;

  int get pendingVerificationCount => _tagihan
      .where((t) => t.statusBayar == StatusBayar.menungguVerifikasi)
      .length;

  int get pendingCashCount => _tagihan
      .where((t) => t.statusBayar == StatusBayar.menungguPembayaran)
      .length;

  int get activeAdminAlertCount =>
      pendingVerificationCount +
      pendingCashCount +
      countByStatus(AntreanStatus.terdaftar);

  // ---------------------------------------------------------------------------
  // ONBOARDING & AUTH (F1, T4)
  // ---------------------------------------------------------------------------
  Future<void> completeOnboarding() async {
    _hasSeenOnboarding = true;
    await _repo.saveHasSeenOnboarding(true);
    notifyListeners();
  }

  Future<SimpleResult> login({
    required String email,
    required String password,
    required UserRole expectedRole,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty || password.isEmpty) {
      return const SimpleResult.fail(
        'Alamat surel dan kata sandi wajib diisi.',
      );
    }
    final found =
        _users.where((u) => u.email.toLowerCase() == normalized).toList();
    if (found.isEmpty) {
      return const SimpleResult.fail('Akun dengan surel ini belum terdaftar.');
    }
    final user = found.first;
    if (user.passwordHash != hashPassword(password)) {
      return const SimpleResult.fail('Kata sandi yang Anda masukkan salah.');
    }
    if (user.role != expectedRole) {
      return SimpleResult.fail(
        expectedRole == UserRole.admin
            ? 'Akun ini bukan akun Admin Klinik. Gunakan tab Pasien.'
            : 'Akun ini adalah akun Admin Klinik. Gunakan tab Admin.',
      );
    }
    _currentUser = user;
    await _repo.saveSessionUserId(user.userId);
    notifyListeners();
    return SimpleResult.success;
  }

  Future<SimpleResult> registerPasien({
    required String nama,
    required String telepon,
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (_users.any((u) => u.email.toLowerCase() == cleanEmail)) {
      return const SimpleResult.fail('Alamat surel sudah terdaftar.');
    }

    final userId = SehatiFormat.generateId('u-pasien');
    final newUser = AppUser(
      userId: userId,
      email: cleanEmail,
      nama: nama.trim(),
      telepon: telepon.trim(),
      role: UserRole.pasien,
      passwordHash: hashPassword(password),
      createdAt: DateTime.now(),
    );

    final nextNum = 124 + _pasien.length;
    final nomorRm = 'RM-2026-${nextNum.toString().padLeft(5, '0')}';
    final newPasien = PasienProfile(
      pasienId: SehatiFormat.generateId('p'),
      userId: userId,
      nomorRm: nomorRm,
      nama: nama.trim(),
      telepon: telepon.trim(),
      email: cleanEmail,
    );

    _users = [..._users, newUser];
    _pasien = [..._pasien, newPasien];
    _pushNotif(
      targetRole: 'admin',
      judul: 'Pasien baru terdaftar',
      pesan: '${nama.trim()} ($nomorRm) baru saja membuat akun pasien.',
      tipe: 'profil',
      refId: newPasien.pasienId,
    );
    _currentUser = newUser;
    await _repo.saveSessionUserId(userId);
    await _persist();
    return SimpleResult.ok('Akun pasien berhasil dibuat ($nomorRm).');
  }

  Future<SimpleResult> requestPasswordReset(String email) async {
    final clean = email.trim().toLowerCase();
    if (!_users.any((u) => u.email.toLowerCase() == clean)) {
      return const SimpleResult.fail('Alamat surel tidak ditemukan.');
    }
    return const SimpleResult.ok(
      'Tautan pemulihan kata sandi telah dikirim ke surel terdaftar Anda.',
    );
  }

  Future<void> logout() async {
    _currentUser = null;
    await _repo.saveSessionUserId(null);
    notifyListeners();
  }

  Future<SimpleResult> updateCurrentPhoto(String? fotoPath) async {
    final user = _currentUser;
    if (user == null) return const SimpleResult.fail('Sesi belum aktif.');
    final updatedUser = fotoPath == null
        ? user.copyWith(clearFoto: true)
        : user.copyWith(fotoPath: fotoPath);
    _users =
        _users.map((u) => u.userId == user.userId ? updatedUser : u).toList();
    _currentUser = updatedUser;
    await _persist();
    return SimpleResult.ok(
      fotoPath == null
          ? 'Foto profil dikembalikan ke bawaan.'
          : 'Foto profil berhasil diperbarui.',
    );
  }

  Future<SimpleResult> updateCurrentProfile({
    required String nama,
    required String email,
    required String telepon,
    String? alamat,
    String? fotoPath,
    bool clearFoto = false,
  }) async {
    final user = _currentUser;
    if (user == null) return const SimpleResult.fail('Sesi belum aktif.');
    final updatedUser = user.copyWith(
      nama: nama.trim(),
      email: email.trim().toLowerCase(),
      telepon: telepon.trim(),
      fotoPath: fotoPath,
      clearFoto: clearFoto,
    );
    _users =
        _users.map((u) => u.userId == user.userId ? updatedUser : u).toList();
    _currentUser = updatedUser;

    if (user.role == UserRole.pasien) {
      _pasien = _pasien
          .map((p) => p.userId == user.userId
              ? p.copyWith(
                  nama: nama.trim(),
                  email: email.trim().toLowerCase(),
                  telepon: telepon.trim(),
                  alamat: alamat?.trim() ?? p.alamat,
                )
              : p)
          .toList();
      _pushNotif(
        targetRole: 'admin',
        judul: 'Data pasien diperbarui',
        pesan: '${nama.trim()} memperbarui profil pribadinya.',
        tipe: 'profil',
        refId: currentPasienProfile?.pasienId,
      );
    }
    await _persist();
    return const SimpleResult.ok('Perubahan profil berhasil disimpan.');
  }

  Future<PasienProfile?> findPasienByNomorRm(String nomorRm) async {
    final key = nomorRm.trim().toUpperCase();
    for (final p in _pasien) {
      if (p.nomorRm.toUpperCase() == key) return p;
    }
    return null;
  }

  Future<SimpleResult> updatePasienDataBaru({
    required String nama,
    required String nik,
    required DateTime? tanggalLahir,
    required String jenisKelamin,
    required String alamat,
  }) async {
    final user = _currentUser;
    if (user == null) return const SimpleResult.fail('Sesi belum aktif.');
    final existing = currentPasienProfile;
    if (existing != null) {
      _pasien = _pasien
          .map((p) => p.pasienId == existing.pasienId
              ? p.copyWith(
                  nama: nama.trim(),
                  nik: nik.trim(),
                  tanggalLahir: tanggalLahir,
                  jenisKelamin: jenisKelamin,
                  alamat: alamat.trim(),
                )
              : p)
          .toList();
    } else {
      final nextNum = 124 + _pasien.length;
      final newPasien = PasienProfile(
        pasienId: SehatiFormat.generateId('p'),
        userId: user.userId,
        nomorRm: 'RM-2026-${nextNum.toString().padLeft(5, '0')}',
        nama: nama.trim(),
        nik: nik.trim(),
        telepon: user.telepon,
        email: user.email,
        tanggalLahir: tanggalLahir,
        jenisKelamin: jenisKelamin,
        alamat: alamat.trim(),
      );
      _pasien = [..._pasien, newPasien];
    }
    final updatedUser = user.copyWith(nama: nama.trim());
    _users =
        _users.map((u) => u.userId == user.userId ? updatedUser : u).toList();
    _currentUser = updatedUser;
    _pushNotif(
      targetRole: 'admin',
      judul: 'Data pasien baru dilengkapi',
      pesan: '${nama.trim()} melengkapi data rekam medis untuk reservasi.',
      tipe: 'profil',
      refId: currentPasienProfile?.pasienId,
    );
    await _persist();
    return const SimpleResult.ok('Data pasien disimpan.');
  }

  // ---------------------------------------------------------------------------
  // CRUD MASTER 1: DOKTER (F2 — aman terhadap foreign key SQLite!)
  // ---------------------------------------------------------------------------
  bool isDokterReferenced(String dokterId) {
    final scheduleIds =
        _jadwal.where((j) => j.dokterId == dokterId).map((j) => j.jadwalId).toSet();
    return _reservasi.any((r) => scheduleIds.contains(r.jadwalId));
  }

  Future<SimpleResult> saveDokter(Dokter dokter) async {
    if (!isAdmin) return const SimpleResult.fail('Hanya Admin yang diizinkan.');
    final i = _dokter.indexWhere((d) => d.dokterId == dokter.dokterId);
    if (i == -1) {
      _dokter = [..._dokter, dokter];
    } else {
      final next = [..._dokter];
      next[i] = dokter;
      _dokter = next;
    }
    await _persist();
    return SimpleResult.ok(
      i == -1 ? 'Dokter berhasil ditambahkan.' : 'Data dokter diperbarui.',
    );
  }

  Future<SimpleResult> deleteDokter(String dokterId) async {
    if (!isAdmin) return const SimpleResult.fail('Hanya Admin yang diizinkan.');
    if (isDokterReferenced(dokterId)) {
      // Soft-deactivate agar foreign key SQLite & riwayat kunjungan tetap utuh!
      _dokter = _dokter
          .map((d) => d.dokterId == dokterId ? d.copyWith(aktif: false) : d)
          .toList();
      await _persist();
      return const SimpleResult.ok(
        'Dokter memiliki riwayat kunjungan sehingga dinonaktifkan agar data tetap utuh.',
      );
    }
    _jadwal = _jadwal.where((j) => j.dokterId != dokterId).toList();
    _dokter = _dokter.where((d) => d.dokterId != dokterId).toList();
    await _persist();
    return const SimpleResult.ok('Dokter berhasil dihapus.');
  }

  Future<void> restoreDokter(Dokter dokter, int index) async {
    if (!isAdmin) return;
    final i = _dokter.indexWhere((d) => d.dokterId == dokter.dokterId);
    if (i != -1) {
      final next = [..._dokter];
      next[i] = dokter;
      _dokter = next;
    } else {
      final next = [..._dokter];
      next.insert(index.clamp(0, next.length), dokter);
      _dokter = next;
    }
    await _persist();
  }

  // ---------------------------------------------------------------------------
  // CRUD MASTER 2: JADWAL PRAKTIK (F2 — aman terhadap foreign key SQLite!)
  // ---------------------------------------------------------------------------
  bool isJadwalReferenced(String jadwalId) =>
      _reservasi.any((r) => r.jadwalId == jadwalId);

  Future<SimpleResult> saveJadwal(JadwalPraktik jadwal) async {
    if (!isAdmin) return const SimpleResult.fail('Hanya Admin yang diizinkan.');
    final i = _jadwal.indexWhere((j) => j.jadwalId == jadwal.jadwalId);
    if (i == -1) {
      _jadwal = [..._jadwal, jadwal];
    } else {
      final next = [..._jadwal];
      next[i] = jadwal;
      _jadwal = next;
    }
    await _persist();
    return SimpleResult.ok(
      i == -1
          ? 'Jadwal praktik berhasil ditambahkan.'
          : 'Jadwal praktik diperbarui.',
    );
  }

  Future<SimpleResult> deleteJadwal(String jadwalId) async {
    if (!isAdmin) return const SimpleResult.fail('Hanya Admin yang diizinkan.');
    if (isJadwalReferenced(jadwalId)) {
      _jadwal = _jadwal
          .map((j) => j.jadwalId == jadwalId ? j.copyWith(aktif: false) : j)
          .toList();
      await _persist();
      return const SimpleResult.ok(
        'Jadwal memiliki reservasi sehingga dinonaktifkan agar riwayat tetap utuh.',
      );
    }
    _jadwal = _jadwal.where((j) => j.jadwalId != jadwalId).toList();
    await _persist();
    return const SimpleResult.ok('Jadwal praktik berhasil dihapus.');
  }

  Future<void> restoreJadwal(JadwalPraktik jadwal, int index) async {
    if (!isAdmin) return;
    final i = _jadwal.indexWhere((j) => j.jadwalId == jadwal.jadwalId);
    if (i != -1) {
      final next = [..._jadwal];
      next[i] = jadwal;
      _jadwal = next;
    } else {
      final next = [..._jadwal];
      next.insert(index.clamp(0, next.length), jadwal);
      _jadwal = next;
    }
    await _persist();
  }

  // ---------------------------------------------------------------------------
  // TRANSAKSI UTAMA: RESERVASI & ANTREAN (F3)
  // ---------------------------------------------------------------------------
  Future<ActionResult<Reservasi>> createReservasi({
    required JadwalPraktik jadwal,
    required DateTime tanggal,
    required String jam,
    required PenjaminType penjamin,
    String keluhan = '',
    PasienProfile? pasienOverride,
  }) async {
    final pasien = pasienOverride ?? currentPasienProfile;
    if (pasien == null) {
      return const ActionResult.fail('Profil pasien belum lengkap.');
    }
    if (!jadwal.aktif) {
      return const ActionResult.fail(
        'Jadwal ini sedang tidak aktif. Pilih jadwal lain.',
      );
    }
    if (remainingKuotaForJadwal(jadwal) <= 0) {
      return const ActionResult.fail(
        'Kuota jadwal ini sudah penuh. Pilih jadwal lain.',
      );
    }

    final poli = poliForJadwal(jadwal);
    final kode = poli?.kodeAntrian ?? 'U';
    final samePoliDateCount = _reservasi.where((r) {
      final rp = poliForReservasi(r);
      return rp?.poliId == poli?.poliId &&
          SehatiFormat.isSameDay(r.tanggal, tanggal);
    }).length;
    final nomorAntrean =
        '$kode-${(samePoliDateCount + 1).toString().padLeft(3, '0')}';

    final res = Reservasi(
      reservasiId: SehatiFormat.generateId('r'),
      pasienId: pasien.pasienId,
      jadwalId: jadwal.jadwalId,
      tanggal: DateTime(tanggal.year, tanggal.month, tanggal.day),
      jam: jam,
      nomorAntrean: nomorAntrean,
      keluhan: keluhan.trim(),
      penjamin: penjamin,
      status: AntreanStatus.terdaftar,
      createdAt: DateTime.now(),
    );

    _reservasi = [res, ..._reservasi];
    _riwayat = [
      RiwayatStatus(
        riwayatId: SehatiFormat.generateId('hist'),
        reservasiId: res.reservasiId,
        diubahOleh: _currentUser?.userId ?? pasien.pasienId,
        statusAwal: null,
        statusAkhir: AntreanStatus.terdaftar.code,
        diubahAt: DateTime.now(),
      ),
      ..._riwayat,
    ];
    final docName = dokterForReservasi(res)?.nama ?? 'Dokter';
    final poliName = poli?.nama ?? 'Klinik Sehati';
    _pushNotif(
      targetRole: 'admin',
      judul: 'Reservasi baru $nomorAntrean',
      pesan:
          '${pasien.nama} memesan $poliName ($docName) jam $jam · ${penjamin.shortLabel}.',
      tipe: 'reservasi',
      refId: res.reservasiId,
    );
    _pushNotif(
      targetRole: 'pasien',
      targetUserId: pasien.userId,
      judul: 'Reservasi $nomorAntrean berhasil',
      pesan: 'Jadwal Anda di $poliName ($docName) pukul $jam telah tercatat.',
      tipe: 'antrean',
      refId: res.reservasiId,
    );
    await _persist();

    await setPengingat(
      reservasi: res,
      minutesBefore: 15,
      aktif: true,
    );

    return ActionResult.ok(res, 'Reservasi berhasil dibuat ($nomorAntrean).');
  }

  Future<SimpleResult> advanceAntreanStatus(String reservasiId) async {
    if (!isAdmin) {
      return const SimpleResult.fail(
        'Hanya Admin yang dapat mengubah status antrean.',
      );
    }
    final i = _reservasi.indexWhere((r) => r.reservasiId == reservasiId);
    if (i == -1) return const SimpleResult.fail('Reservasi tidak ditemukan.');

    final lama = _reservasi[i];
    final nextStatus = lama.status.next;
    if (nextStatus == null) {
      return const SimpleResult.fail('Kunjungan sudah berstatus Selesai.');
    }

    final baru = lama.copyWith(status: nextStatus);
    final updatedList = [..._reservasi];
    updatedList[i] = baru;
    _reservasi = updatedList;

    _riwayat = [
      RiwayatStatus(
        riwayatId: SehatiFormat.generateId('hist'),
        reservasiId: reservasiId,
        diubahOleh: _currentUser?.userId ?? 'u-admin-1',
        statusAwal: lama.status.code,
        statusAkhir: nextStatus.code,
        diubahAt: DateTime.now(),
      ),
      ..._riwayat,
    ];

    if (nextStatus == AntreanStatus.selesai &&
        tagihanForReservasi(reservasiId) == null) {
      final dokter = dokterForReservasi(baru);
      final biayaPeriksa = dokter?.biaya ?? 50000;
      final biayaObat = totalBiayaObatForReservasi(reservasiId);
      final now = DateTime.now();
      final seq = (_tagihan.length + 1).toString().padLeft(3, '0');
      final noTrx =
          'TRX-${now.year.toString().substring(2)}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-$seq';

      final isBpjs = baru.penjamin == PenjaminType.bpjs;
      final newTagihan = Tagihan(
        tagihanId: SehatiFormat.generateId('t'),
        nomorTagihan: noTrx,
        reservasiId: reservasiId,
        biayaPeriksa: biayaPeriksa,
        biayaObat: biayaObat,
        total: isBpjs ? 0 : (biayaPeriksa + biayaObat),
        statusBayar: isBpjs ? StatusBayar.bpjs : StatusBayar.belumDibayar,
        terbitAt: now,
      );
      _tagihan = [newTagihan, ..._tagihan];
    }

    final targetPasienUid = _userIdForPasienId(baru.pasienId);
    final poliName = poliForReservasi(baru)?.nama ?? 'Poli';
    _pushNotif(
      targetRole: 'pasien',
      targetUserId: targetPasienUid,
      judul: nextStatus == AntreanStatus.dipanggil
          ? 'Giliran ${baru.nomorAntrean} dipanggil'
          : 'Pemeriksaan ${baru.nomorAntrean} selesai',
      pesan: nextStatus == AntreanStatus.dipanggil
          ? 'Silakan menuju ruang periksa $poliName sekarang.'
          : baru.penjamin == PenjaminType.bpjs
              ? 'Kunjungan BPJS selesai. Silakan menuju farmasi bila ada resep.'
              : 'Tagihan Anda telah terbit. Silakan selesaikan pembayaran via QRIS atau tunai.',
      tipe: 'antrean',
      refId: baru.reservasiId,
    );

    await _persist();
    return SimpleResult.ok(
      'Status ${baru.nomorAntrean} diperbarui menjadi ${nextStatus.label}.',
    );
  }

  // ---------------------------------------------------------------------------
  // FITUR PERANGKAT F6: PENGINGAT LOKAL
  // ---------------------------------------------------------------------------
  Future<String> setPengingat({
    required Reservasi reservasi,
    required int minutesBefore,
    required bool aktif,
  }) async {
    final parts = reservasi.jam.split(RegExp(r'[:.]'));
    final hour = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 8 : 8;
    final minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    final visitTime = DateTime(
      reservasi.tanggal.year,
      reservasi.tanggal.month,
      reservasi.tanggal.day,
      hour,
      minute,
    );
    final remindAt = visitTime.subtract(Duration(minutes: minutesBefore));

    final existingIdx =
        _pengingat.indexWhere((p) => p.reservasiId == reservasi.reservasiId);
    final notifId = existingIdx == -1
        ? 1000 + _pengingat.length + 1
        : _pengingat[existingIdx].notificationId;

    final poli = poliForReservasi(reservasi)?.nama ?? 'Klinik Sehati';
    final dokter = dokterForReservasi(reservasi)?.nama ?? 'Dokter';
    final note =
        'Giliran ${reservasi.nomorAntrean} ($poli · $dokter) pukul ${reservasi.jam}.';

    final entry = PengingatLokal(
      pengingatId: existingIdx == -1
          ? SehatiFormat.generateId('rem')
          : _pengingat[existingIdx].pengingatId,
      reservasiId: reservasi.reservasiId,
      waktuPengingat: remindAt,
      notificationId: notifId,
      aktif: aktif,
      catatan: note,
    );

    if (existingIdx == -1) {
      _pengingat = [entry, ..._pengingat];
    } else {
      final next = [..._pengingat];
      next[existingIdx] = entry;
      _pengingat = next;
    }
    await _persist();

    if (aktif) {
      return NotificationService.instance.scheduleReminder(
        notificationId: notifId,
        title: 'Pengingat Kunjungan Klinik Sehati',
        body: note,
        scheduledAt: remindAt,
      );
    } else {
      await NotificationService.instance.cancel(notifId);
      return 'Pengingat lokal dinonaktifkan.';
    }
  }

  Future<String> testPengingatNow(Reservasi reservasi) async {
    final poli = poliForReservasi(reservasi)?.nama ?? 'Klinik Sehati';
    final existing = pengingatForReservasi(reservasi.reservasiId);
    return NotificationService.instance.showInstantTest(
      notificationId: existing?.notificationId ?? 9999,
      title: 'Antrean ${reservasi.nomorAntrean} segera tiba',
      body: 'Jadwal $poli pukul ${reservasi.jam}. Silakan bersiap di klinik.',
    );
  }

  // ---------------------------------------------------------------------------
  // PEMBAYARAN SIMULASI (QRIS & TUNAI) — Tidak mengubah status antrean!
  // ---------------------------------------------------------------------------
  Future<SimpleResult> submitQrisProof({
    required Tagihan tagihan,
    required String buktiPath,
    required String buktiLabel,
  }) async {
    final attempt = PercobaanPembayaran(
      percobaanId: SehatiFormat.generateId('pay'),
      tagihanId: tagihan.tagihanId,
      metode: MetodeBayar.qris,
      buktiPath: buktiPath,
      buktiLabel: buktiLabel,
      status: StatusBayar.menungguVerifikasi,
      createdAt: DateTime.now(),
    );
    _percobaan = [attempt, ..._percobaan];
    _tagihan = _tagihan
        .map((t) => t.tagihanId == tagihan.tagihanId
            ? t.copyWith(statusBayar: StatusBayar.menungguVerifikasi)
            : t)
        .toList();
    final resMatch =
        _reservasi.where((r) => r.reservasiId == tagihan.reservasiId).toList();
    final namaPasien = resMatch.isNotEmpty
        ? (pasienById(resMatch.first.pasienId)?.nama ?? 'Pasien')
        : 'Pasien';
    _pushNotif(
      targetRole: 'admin',
      judul: 'Bukti QRIS baru masuk',
      pesan:
          '$namaPasien mengirim bukti ${tagihan.nomorTagihan} (${SehatiFormat.rupiah(tagihan.total)}).',
      tipe: 'qris',
      refId: tagihan.tagihanId,
    );
    await _persist();
    return const SimpleResult.ok(
      'Bukti QRIS berhasil dikirim dan menunggu verifikasi admin.',
    );
  }

  /// Menyelesaikan pembayaran QRIS simulasi secara instan setelah validasi
  /// kode PIN simulasi di antarmuka (tidak pernah menerima atau menyimpan PIN asli).
  Future<SimpleResult> completeQrisSimulation({
    required Tagihan tagihan,
  }) async {
    final now = DateTime.now();
    final attempt = PercobaanPembayaran(
      percobaanId: SehatiFormat.generateId('pay'),
      tagihanId: tagihan.tagihanId,
      metode: MetodeBayar.qris,
      buktiLabel: 'QRIS Instan (Terbayar otomatis)',
      status: StatusBayar.lunas,
      diverifikasiOleh: 'qris-instan',
      createdAt: now,
      diverifikasiAt: now,
    );
    _percobaan = [attempt, ..._percobaan];
    _tagihan = _tagihan
        .map((t) => t.tagihanId == tagihan.tagihanId
            ? t.copyWith(statusBayar: StatusBayar.lunas)
            : t)
        .toList();

    final resMatch =
        _reservasi.where((r) => r.reservasiId == tagihan.reservasiId).toList();
    final namaPasien = resMatch.isNotEmpty
        ? (pasienById(resMatch.first.pasienId)?.nama ?? 'Pasien')
        : 'Pasien';
    final targetUserId =
        resMatch.isNotEmpty ? _userIdForPasienId(resMatch.first.pasienId) : null;

    _pushNotif(
      targetRole: 'admin',
      judul: 'Pembayaran QRIS lunas',
      pesan:
          '$namaPasien melunasi ${tagihan.nomorTagihan} (${SehatiFormat.rupiah(tagihan.total)}) via QRIS.',
      tipe: 'qris',
      refId: tagihan.tagihanId,
    );
    _pushNotif(
      targetRole: 'pasien',
      targetUserId: targetUserId,
      judul: 'Pembayaran berhasil',
      pesan:
          'Tagihan ${tagihan.nomorTagihan} (${SehatiFormat.rupiah(tagihan.total)}) telah lunas via QRIS.',
      tipe: 'pembayaran',
      refId: tagihan.reservasiId,
    );
    await _persist();
    return const SimpleResult.ok('Pembayaran QRIS berhasil diverifikasi lunas.');
  }

  Future<SimpleResult> chooseTunai(Tagihan tagihan) async {
    final attempt = PercobaanPembayaran(
      percobaanId: SehatiFormat.generateId('pay'),
      tagihanId: tagihan.tagihanId,
      metode: MetodeBayar.tunai,
      buktiLabel: 'Pembayaran tunai di loket',
      status: StatusBayar.menungguPembayaran,
      createdAt: DateTime.now(),
    );
    _percobaan = [attempt, ..._percobaan];
    _tagihan = _tagihan
        .map((t) => t.tagihanId == tagihan.tagihanId
            ? t.copyWith(statusBayar: StatusBayar.menungguPembayaran)
            : t)
        .toList();
    final resMatch =
        _reservasi.where((r) => r.reservasiId == tagihan.reservasiId).toList();
    final namaPasien = resMatch.isNotEmpty
        ? (pasienById(resMatch.first.pasienId)?.nama ?? 'Pasien')
        : 'Pasien';
    _pushNotif(
      targetRole: 'admin',
      judul: 'Pembayaran tunai dipilih',
      pesan:
          '$namaPasien memilih bayar tunai untuk ${tagihan.nomorTagihan} (${SehatiFormat.rupiah(tagihan.total)}).',
      tipe: 'tunai',
      refId: tagihan.tagihanId,
    );
    await _persist();
    return const SimpleResult.ok(
      'Silakan sebutkan nomor tagihan di loket pembayaran.',
    );
  }

  Future<SimpleResult> verifyQrisLunas(String tagihanId) async {
    if (!isAdmin) return const SimpleResult.fail('Hanya Admin yang diizinkan.');
    final latest = latestPercobaanForTagihan(tagihanId);
    final now = DateTime.now();
    if (latest != null) {
      _percobaan = _percobaan
          .map((p) => p.percobaanId == latest.percobaanId
              ? p.copyWith(
                  status: StatusBayar.lunas,
                  diverifikasiOleh: _currentUser?.userId,
                  diverifikasiAt: now,
                )
              : p)
          .toList();
    }
    _tagihan = _tagihan
        .map((t) => t.tagihanId == tagihanId
            ? t.copyWith(statusBayar: StatusBayar.lunas)
            : t)
        .toList();
    final tFound = _tagihan.where((t) => t.tagihanId == tagihanId).toList();
    if (tFound.isNotEmpty) {
      final rFound = _reservasi
          .where((r) => r.reservasiId == tFound.first.reservasiId)
          .toList();
      if (rFound.isNotEmpty) {
        _pushNotif(
          targetRole: 'pasien',
          targetUserId: _userIdForPasienId(rFound.first.pasienId),
          judul: 'Pembayaran QRIS lunas',
          pesan:
              'Tagihan ${tFound.first.nomorTagihan} (${SehatiFormat.rupiah(tFound.first.total)}) telah terverifikasi lunas.',
          tipe: 'pembayaran',
          refId: rFound.first.reservasiId,
        );
      }
    }
    await _persist();
    return const SimpleResult.ok('Pembayaran QRIS terverifikasi lunas.');
  }

  Future<SimpleResult> rejectQris({
    required String tagihanId,
    required String alasan,
  }) async {
    if (!isAdmin) return const SimpleResult.fail('Hanya Admin yang diizinkan.');
    final latest = latestPercobaanForTagihan(tagihanId);
    final now = DateTime.now();
    if (latest != null) {
      _percobaan = _percobaan
          .map((p) => p.percobaanId == latest.percobaanId
              ? p.copyWith(
                  status: StatusBayar.ditolak,
                  alasanPenolakan: alasan.trim(),
                  diverifikasiOleh: _currentUser?.userId,
                  diverifikasiAt: now,
                )
              : p)
          .toList();
    }
    _tagihan = _tagihan
        .map((t) => t.tagihanId == tagihanId
            ? t.copyWith(statusBayar: StatusBayar.ditolak)
            : t)
        .toList();
    final tFound = _tagihan.where((t) => t.tagihanId == tagihanId).toList();
    if (tFound.isNotEmpty) {
      final rFound = _reservasi
          .where((r) => r.reservasiId == tFound.first.reservasiId)
          .toList();
      if (rFound.isNotEmpty) {
        _pushNotif(
          targetRole: 'pasien',
          targetUserId: _userIdForPasienId(rFound.first.pasienId),
          judul: 'Bukti QRIS perlu diperbaiki',
          pesan:
              '${tFound.first.nomorTagihan} ditolak: ${alasan.trim()}. Silakan unggah ulang bukti.',
          tipe: 'qris',
          refId: rFound.first.reservasiId,
        );
      }
    }
    await _persist();
    return const SimpleResult.ok(
      'Bukti ditolak dan alasan penolakan dikirim ke pasien.',
    );
  }

  Future<SimpleResult> confirmTunaiLunas(String tagihanId) async {
    if (!isAdmin) return const SimpleResult.fail('Hanya Admin yang diizinkan.');
    final now = DateTime.now();
    final attempt = PercobaanPembayaran(
      percobaanId: SehatiFormat.generateId('pay'),
      tagihanId: tagihanId,
      metode: MetodeBayar.tunai,
      buktiLabel:
          'Diterima tunai di loket oleh ${_currentUser?.nama ?? 'Admin'}',
      status: StatusBayar.lunas,
      diverifikasiOleh: _currentUser?.userId,
      createdAt: now,
      diverifikasiAt: now,
    );
    _percobaan = [attempt, ..._percobaan];
    _tagihan = _tagihan
        .map((t) => t.tagihanId == tagihanId
            ? t.copyWith(statusBayar: StatusBayar.lunas)
            : t)
        .toList();
    final tFound = _tagihan.where((t) => t.tagihanId == tagihanId).toList();
    if (tFound.isNotEmpty) {
      final rFound = _reservasi
          .where((r) => r.reservasiId == tFound.first.reservasiId)
          .toList();
      if (rFound.isNotEmpty) {
        _pushNotif(
          targetRole: 'pasien',
          targetUserId: _userIdForPasienId(rFound.first.pasienId),
          judul: 'Pembayaran tunai diterima',
          pesan:
              'Tagihan ${tFound.first.nomorTagihan} telah dicatat lunas di loket klinik.',
          tipe: 'pembayaran',
          refId: rFound.first.reservasiId,
        );
      }
    }
    await _persist();
    return const SimpleResult.ok('Penerimaan tunai berhasil dicatat lunas.');
  }

  // ---------------------------------------------------------------------------
  // PEMERIKSAAN MEDIS & OBAT RESEP (SQLite v4 — terhubung ke tagihan & RM!)
  // ---------------------------------------------------------------------------
  void _syncTagihanObatTotal(String reservasiId) {
    final res = reservasiById(reservasiId);
    if (res == null) return;
    final biayaObat = totalBiayaObatForReservasi(reservasiId);
    _tagihan = _tagihan.map((t) {
      if (t.reservasiId != reservasiId) return t;
      // Jangan ubah total bila sudah lunas agar audit pembayaran tetap konsisten.
      if (t.statusBayar == StatusBayar.lunas) return t;
      final isBpjs = res.penjamin == PenjaminType.bpjs;
      return t.copyWith(
        biayaObat: biayaObat,
        total: isBpjs ? 0 : (t.biayaPeriksa + biayaObat),
      );
    }).toList();
  }

  Future<SimpleResult> updatePemeriksaan({
    required String reservasiId,
    required String diagnosis,
    required String hasilPemeriksaan,
    required String catatanDokter,
  }) async {
    if (!isAdmin) return const SimpleResult.fail('Hanya Admin yang diizinkan.');
    final target = reservasiById(reservasiId);
    if (target == null) return const SimpleResult.fail('Reservasi tidak ditemukan.');

    _reservasi = _reservasi
        .map((r) => r.reservasiId == reservasiId
            ? r.copyWith(
                diagnosis: diagnosis.trim(),
                hasilPemeriksaan: hasilPemeriksaan.trim(),
                catatanDokter: catatanDokter.trim(),
              )
            : r)
        .toList();
    _pushNotif(
      targetRole: 'pasien',
      targetUserId: _userIdForPasienId(target.pasienId),
      judul: 'Hasil pemeriksaan tersedia',
      pesan:
          'Catatan medis untuk ${target.nomorAntrean} telah diperbarui oleh dokter.',
      tipe: 'antrean',
      refId: reservasiId,
    );
    await _persist();
    return const SimpleResult.ok('Hasil pemeriksaan berhasil disimpan.');
  }

  Future<SimpleResult> saveObatResep(ObatResep obat) async {
    if (!isAdmin) return const SimpleResult.fail('Hanya Admin yang diizinkan.');
    final res = reservasiById(obat.reservasiId);
    if (res == null) return const SimpleResult.fail('Reservasi tidak ditemukan.');
    final idx = _obatResep.indexWhere((o) => o.obatId == obat.obatId);
    if (idx == -1) {
      _obatResep = [..._obatResep, obat];
    } else {
      final next = [..._obatResep];
      next[idx] = obat;
      _obatResep = next;
    }
    _syncTagihanObatTotal(obat.reservasiId);
    _pushNotif(
      targetRole: 'pasien',
      targetUserId: _userIdForPasienId(res.pasienId),
      judul: 'Resep obat diperbarui',
      pesan: '${obat.namaObat} (${obat.jumlah}x) ditambahkan untuk ${res.nomorAntrean}.',
      tipe: 'obat',
      refId: obat.reservasiId,
    );
    await _persist();
    return SimpleResult.ok(
      idx == -1 ? 'Obat berhasil ditambahkan ke resep.' : 'Data obat diperbarui.',
    );
  }

  Future<SimpleResult> deleteObatResep(String obatId) async {
    if (!isAdmin) return const SimpleResult.fail('Hanya Admin yang diizinkan.');
    final found = _obatResep.where((o) => o.obatId == obatId).toList();
    if (found.isEmpty) return const SimpleResult.fail('Data obat tidak ditemukan.');
    final resId = found.first.reservasiId;
    _obatResep = _obatResep.where((o) => o.obatId != obatId).toList();
    _syncTagihanObatTotal(resId);
    await _persist();
    return const SimpleResult.ok('Obat dihapus dari resep dan tagihan disesuaikan.');
  }

  // ---------------------------------------------------------------------------
  // OBAT & PENUTUPAN KUNJUNGAN (Admin 36–38)
  // ---------------------------------------------------------------------------
  Future<SimpleResult> updateStatusObat(
    String reservasiId,
    StatusObat statusObat,
  ) async {
    if (!isAdmin) return const SimpleResult.fail('Hanya Admin yang diizinkan.');
    _reservasi = _reservasi
        .map((r) =>
            r.reservasiId == reservasiId ? r.copyWith(statusObat: statusObat) : r)
        .toList();
    final rFound =
        _reservasi.where((r) => r.reservasiId == reservasiId).toList();
    if (rFound.isNotEmpty) {
      _pushNotif(
        targetRole: 'pasien',
        targetUserId: _userIdForPasienId(rFound.first.pasienId),
        judul: 'Status obat diperbarui',
        pesan:
            'Resep untuk ${rFound.first.nomorAntrean}: ${statusObat.label}.',
        tipe: 'obat',
        refId: reservasiId,
      );
    }
    await _persist();
    return SimpleResult.ok('Status obat: ${statusObat.label}.');
  }

  Future<SimpleResult> closeKunjungan(String reservasiId) async {
    if (!isAdmin) return const SimpleResult.fail('Hanya Admin yang diizinkan.');
    _reservasi = _reservasi
        .map((r) => r.reservasiId == reservasiId
            ? r.copyWith(
                statusObat: StatusObat.diserahkan,
                ditutupAt: DateTime.now(),
              )
            : r)
        .toList();
    final rFound =
        _reservasi.where((r) => r.reservasiId == reservasiId).toList();
    if (rFound.isNotEmpty) {
      _pushNotif(
        targetRole: 'pasien',
        targetUserId: _userIdForPasienId(rFound.first.pasienId),
        judul: 'Kunjungan selesai',
        pesan:
            'Obat untuk ${rFound.first.nomorAntrean} telah diserahkan. Semoga lekas sehat.',
        tipe: 'tutup',
        refId: reservasiId,
      );
    }
    await _persist();
    return const SimpleResult.ok(
      'Kunjungan berhasil ditutup. Obat sudah diserahkan.',
    );
  }
}
