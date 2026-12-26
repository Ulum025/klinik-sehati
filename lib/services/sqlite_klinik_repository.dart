import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/klinik_models.dart';
import 'klinik_repository.dart';
import 'session_storage.dart';
import 'sqlite_factory.dart';

/// Repository SQLite asli (12 tabel relasional Klinik Sehati).
/// Bekerja di Android/iOS (sqflite), Web (sqflite_common_ffi_web),
/// dan Windows/Linux/macOS/unit test (sqflite_common_ffi).
class SqliteKlinikRepository implements KlinikRepository {
  SqliteKlinikRepository({
    this.factoryOverride,
    this.customDbPath,
  });

  static const String _dbName = 'klinik_sehati.db';
  static const int _dbVersion = 5;
  static const String _sessionKey = 'klinik_sehati_session_user_id_v1';
  static const String _onboardingKey = 'klinik_sehati_onboarding_done_v1';

  final DatabaseFactory? factoryOverride;
  final String? customDbPath;

  Database? _db;
  final StreamController<ClinicDatabaseState> _streamCtrl =
      StreamController<ClinicDatabaseState>.broadcast();

  @override
  String get modeLabel => 'Penyimpanan Lokal';

  Stream<ClinicDatabaseState> watchAll() => _streamCtrl.stream;

  Future<Database> _openDb() async {
    if (_db != null) return _db!;
    final factory = factoryOverride ?? resolveSqliteFactory();
    final dbPath = customDbPath ??
        (kIsWeb
            ? _dbName
            : p.join(await factory.getDatabasesPath(), _dbName));

    _db = await factory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: _dbVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          await _createSchema(db);
          await _insertStateRows(db, LocalKlinikRepository.buildSeedData());
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            try {
              await db.execute('ALTER TABLE users ADD COLUMN foto_path TEXT');
            } catch (_) {}
            try {
              await db.execute('ALTER TABLE dokter ADD COLUMN foto_path TEXT');
            } catch (_) {}
          }
          if (oldVersion < 3) {
            await db.execute('''
              CREATE TABLE IF NOT EXISTS notifikasi (
                notif_id TEXT PRIMARY KEY,
                target_role TEXT NOT NULL,
                target_user_id TEXT,
                judul TEXT NOT NULL,
                pesan TEXT NOT NULL,
                tipe TEXT NOT NULL DEFAULT 'reservasi',
                ref_id TEXT,
                is_read INTEGER NOT NULL DEFAULT 0,
                created_at TEXT NOT NULL
              )
            ''');
          }
          if (oldVersion < 4) {
            try {
              await db.execute(
                "ALTER TABLE reservasi ADD COLUMN diagnosis TEXT NOT NULL DEFAULT ''",
              );
            } catch (_) {}
            try {
              await db.execute(
                "ALTER TABLE reservasi ADD COLUMN hasil_pemeriksaan TEXT NOT NULL DEFAULT ''",
              );
            } catch (_) {}
            try {
              await db.execute(
                "ALTER TABLE reservasi ADD COLUMN catatan_dokter TEXT NOT NULL DEFAULT ''",
              );
            } catch (_) {}
            await db.execute('''
              CREATE TABLE IF NOT EXISTS obat_resep (
                obat_id TEXT PRIMARY KEY,
                reservasi_id TEXT NOT NULL,
                nama_obat TEXT NOT NULL,
                jumlah INTEGER NOT NULL DEFAULT 1,
                dosis TEXT NOT NULL DEFAULT '',
                aturan_pakai TEXT NOT NULL DEFAULT '',
                harga_satuan INTEGER NOT NULL DEFAULT 0,
                subtotal INTEGER NOT NULL DEFAULT 0,
                created_at TEXT NOT NULL,
                FOREIGN KEY (reservasi_id) REFERENCES reservasi (reservasi_id) ON DELETE CASCADE
              )
            ''');
          }
          if (oldVersion < 5) {
            await db.execute('''
              CREATE TABLE IF NOT EXISTS ulasan (
                ulasan_id TEXT PRIMARY KEY,
                reservasi_id TEXT NOT NULL UNIQUE,
                pasien_id TEXT NOT NULL,
                dokter_id TEXT NOT NULL,
                rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
                komentar TEXT NOT NULL DEFAULT '',
                created_at TEXT NOT NULL,
                FOREIGN KEY (reservasi_id) REFERENCES reservasi (reservasi_id) ON DELETE CASCADE,
                FOREIGN KEY (pasien_id) REFERENCES pasien (pasien_id) ON DELETE CASCADE,
                FOREIGN KEY (dokter_id) REFERENCES dokter (dokter_id) ON DELETE CASCADE
              )
            ''');
          }
        },
      ),
    );
    return _db!;
  }

  Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        user_id TEXT PRIMARY KEY,
        email TEXT NOT NULL UNIQUE,
        nama TEXT NOT NULL,
        telepon TEXT NOT NULL DEFAULT '',
        role TEXT NOT NULL CHECK (role IN ('admin', 'pasien')),
        password_hash TEXT NOT NULL,
        foto_path TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS pasien (
        pasien_id TEXT PRIMARY KEY,
        user_id TEXT UNIQUE,
        nomor_rm TEXT NOT NULL UNIQUE,
        nama TEXT NOT NULL,
        nik TEXT NOT NULL DEFAULT '',
        telepon TEXT NOT NULL DEFAULT '',
        email TEXT NOT NULL DEFAULT '',
        tanggal_lahir TEXT,
        jenis_kelamin TEXT NOT NULL DEFAULT 'Perempuan',
        alamat TEXT NOT NULL DEFAULT '',
        FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS poli (
        poli_id TEXT PRIMARY KEY,
        nama TEXT NOT NULL UNIQUE,
        deskripsi TEXT NOT NULL DEFAULT '',
        kode_antrian TEXT NOT NULL UNIQUE,
        aktif INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS dokter (
        dokter_id TEXT PRIMARY KEY,
        poli_id TEXT NOT NULL,
        nama TEXT NOT NULL,
        spesialisasi TEXT NOT NULL DEFAULT '',
        nomor_sip TEXT NOT NULL,
        pengalaman_tahun INTEGER NOT NULL DEFAULT 1,
        telepon TEXT NOT NULL DEFAULT '',
        email TEXT NOT NULL DEFAULT '',
        biaya INTEGER NOT NULL DEFAULT 50000,
        foto_path TEXT,
        aktif INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (poli_id) REFERENCES poli (poli_id) ON DELETE RESTRICT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS jadwal_praktik (
        jadwal_id TEXT PRIMARY KEY,
        dokter_id TEXT NOT NULL,
        hari TEXT NOT NULL DEFAULT 'Senin–Sabtu',
        tanggal TEXT NOT NULL,
        jam_mulai TEXT NOT NULL,
        jam_selesai TEXT NOT NULL,
        kuota INTEGER NOT NULL CHECK (kuota >= 0),
        aktif INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (dokter_id) REFERENCES dokter (dokter_id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS reservasi (
        reservasi_id TEXT PRIMARY KEY,
        pasien_id TEXT NOT NULL,
        jadwal_id TEXT NOT NULL,
        tanggal TEXT NOT NULL,
        jam TEXT NOT NULL,
        nomor_antrean TEXT NOT NULL,
        keluhan TEXT NOT NULL DEFAULT '',
        diagnosis TEXT NOT NULL DEFAULT '',
        hasil_pemeriksaan TEXT NOT NULL DEFAULT '',
        catatan_dokter TEXT NOT NULL DEFAULT '',
        penjamin TEXT NOT NULL CHECK (penjamin IN ('umum', 'bpjs')),
        status TEXT NOT NULL CHECK (status IN ('terdaftar', 'dipanggil', 'selesai')),
        status_obat TEXT NOT NULL DEFAULT 'belum_disiapkan',
        ditutup_at TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (pasien_id) REFERENCES pasien (pasien_id) ON DELETE RESTRICT,
        FOREIGN KEY (jadwal_id) REFERENCES jadwal_praktik (jadwal_id) ON DELETE RESTRICT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS tagihan (
        tagihan_id TEXT PRIMARY KEY,
        nomor_tagihan TEXT NOT NULL UNIQUE,
        reservasi_id TEXT NOT NULL UNIQUE,
        biaya_periksa INTEGER NOT NULL DEFAULT 50000,
        biaya_obat INTEGER NOT NULL DEFAULT 0,
        total INTEGER NOT NULL DEFAULT 50000,
        status_bayar TEXT NOT NULL,
        terbit_at TEXT NOT NULL,
        FOREIGN KEY (reservasi_id) REFERENCES reservasi (reservasi_id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS percobaan_pembayaran (
        percobaan_id TEXT PRIMARY KEY,
        tagihan_id TEXT NOT NULL,
        metode TEXT NOT NULL CHECK (metode IN ('qris', 'tunai')),
        bukti_path TEXT,
        bukti_label TEXT,
        status TEXT NOT NULL,
        alasan_penolakan TEXT,
        diverifikasi_oleh TEXT,
        created_at TEXT NOT NULL,
        diverifikasi_at TEXT,
        FOREIGN KEY (tagihan_id) REFERENCES tagihan (tagihan_id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS pengingat_lokal (
        pengingat_id TEXT PRIMARY KEY,
        reservasi_id TEXT NOT NULL UNIQUE,
        waktu_pengingat TEXT NOT NULL,
        notification_id INTEGER NOT NULL,
        aktif INTEGER NOT NULL DEFAULT 1,
        terkirim_at TEXT,
        catatan TEXT NOT NULL DEFAULT '',
        FOREIGN KEY (reservasi_id) REFERENCES reservasi (reservasi_id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS riwayat_status (
        riwayat_id TEXT PRIMARY KEY,
        reservasi_id TEXT NOT NULL,
        diubah_oleh TEXT NOT NULL DEFAULT '',
        status_awal TEXT,
        status_akhir TEXT NOT NULL,
        diubah_at TEXT NOT NULL,
        FOREIGN KEY (reservasi_id) REFERENCES reservasi (reservasi_id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS notifikasi (
        notif_id TEXT PRIMARY KEY,
        target_role TEXT NOT NULL,
        target_user_id TEXT,
        judul TEXT NOT NULL,
        pesan TEXT NOT NULL,
        tipe TEXT NOT NULL DEFAULT 'reservasi',
        ref_id TEXT,
        is_read INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS obat_resep (
        obat_id TEXT PRIMARY KEY,
        reservasi_id TEXT NOT NULL,
        nama_obat TEXT NOT NULL,
        jumlah INTEGER NOT NULL DEFAULT 1,
        dosis TEXT NOT NULL DEFAULT '',
        aturan_pakai TEXT NOT NULL DEFAULT '',
        harga_satuan INTEGER NOT NULL DEFAULT 0,
        subtotal INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (reservasi_id) REFERENCES reservasi (reservasi_id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ulasan (
        ulasan_id TEXT PRIMARY KEY,
        reservasi_id TEXT NOT NULL UNIQUE,
        pasien_id TEXT NOT NULL,
        dokter_id TEXT NOT NULL,
        rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
        komentar TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL,
        FOREIGN KEY (reservasi_id) REFERENCES reservasi (reservasi_id) ON DELETE CASCADE,
        FOREIGN KEY (pasien_id) REFERENCES pasien (pasien_id) ON DELETE CASCADE,
        FOREIGN KEY (dokter_id) REFERENCES dokter (dokter_id) ON DELETE CASCADE
      )
    ''');
  }

  Map<String, Object?> _boolToInt(Map<String, dynamic> map, List<String> keys) {
    final out = Map<String, Object?>.from(map);
    for (final k in keys) {
      if (out.containsKey(k) && out[k] is bool) {
        out[k] = (out[k] as bool) ? 1 : 0;
      }
    }
    return out;
  }

  Map<String, dynamic> _intToBool(Map<String, Object?> row, List<String> keys) {
    final out = Map<String, dynamic>.from(row);
    for (final k in keys) {
      if (out.containsKey(k) && out[k] is int) {
        out[k] = (out[k] as int) != 0;
      }
    }
    return out;
  }

  Future<void> _insertStateRows(DatabaseExecutor db, ClinicDatabaseState s) async {
    for (final u in s.users) {
      await db.insert('users', u.toJson(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    for (final pa in s.pasien) {
      await db.insert('pasien', pa.toJson(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    for (final po in s.poli) {
      await db.insert('poli', _boolToInt(po.toJson(), ['aktif']),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    for (final d in s.dokter) {
      await db.insert('dokter', _boolToInt(d.toJson(), ['aktif']),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    for (final j in s.jadwal) {
      await db.insert('jadwal_praktik', _boolToInt(j.toJson(), ['aktif']),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    for (final r in s.reservasi) {
      await db.insert('reservasi', r.toJson(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    for (final t in s.tagihan) {
      await db.insert('tagihan', t.toJson(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    for (final pe in s.percobaan) {
      await db.insert('percobaan_pembayaran', pe.toJson(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    for (final pg in s.pengingat) {
      await db.insert('pengingat_lokal', _boolToInt(pg.toJson(), ['aktif']),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    for (final h in s.riwayat) {
      await db.insert('riwayat_status', h.toJson(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    for (final n in s.notifikasi) {
      await db.insert('notifikasi', _boolToInt(n.toJson(), ['is_read']),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    for (final o in s.obatResep) {
      await db.insert('obat_resep', o.toJson(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    for (final u in s.ulasan) {
      await db.insert('ulasan', u.toJson(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  @override
  Future<ClinicDatabaseState> loadAll() async {
    final db = await _openDb();
    final usersRows = await db.query('users', orderBy: 'created_at ASC');
    final pasienRows = await db.query('pasien', orderBy: 'nomor_rm ASC');
    final poliRows = await db.query('poli', orderBy: 'nama ASC');
    final dokterRows = await db.query('dokter', orderBy: 'nama ASC');
    final jadwalRows =
        await db.query('jadwal_praktik', orderBy: 'tanggal ASC, jam_mulai ASC');
    final reservasiRows =
        await db.query('reservasi', orderBy: 'created_at DESC');
    final tagihanRows = await db.query('tagihan', orderBy: 'terbit_at DESC');
    final percobaanRows =
        await db.query('percobaan_pembayaran', orderBy: 'created_at DESC');
    final pengingatRows = await db.query('pengingat_lokal');
    final riwayatRows =
        await db.query('riwayat_status', orderBy: 'diubah_at DESC');
    final notifRows =
        await db.query('notifikasi', orderBy: 'created_at DESC');
    final obatRows =
        await db.query('obat_resep', orderBy: 'created_at ASC');
    final ulasanRows =
        await db.query('ulasan', orderBy: 'created_at DESC');

    final state = ClinicDatabaseState(
      users: usersRows
          .map((e) => AppUser.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      pasien: pasienRows
          .map((e) => PasienProfile.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      poli: poliRows
          .map((e) => Poli.fromJson(_intToBool(e, ['aktif'])))
          .toList(),
      dokter: dokterRows
          .map((e) => Dokter.fromJson(_intToBool(e, ['aktif'])))
          .toList(),
      jadwal: jadwalRows
          .map((e) => JadwalPraktik.fromJson(_intToBool(e, ['aktif'])))
          .toList(),
      reservasi: reservasiRows
          .map((e) => Reservasi.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      tagihan: tagihanRows
          .map((e) => Tagihan.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      percobaan: percobaanRows
          .map((e) => PercobaanPembayaran.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      pengingat: pengingatRows
          .map((e) => PengingatLokal.fromJson(_intToBool(e, ['aktif'])))
          .toList(),
      riwayat: riwayatRows
          .map((e) => RiwayatStatus.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      notifikasi: notifRows
          .map((e) => AppNotifikasi.fromJson(_intToBool(e, ['is_read'])))
          .toList(),
      obatResep: obatRows
          .map((e) => ObatResep.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      ulasan: ulasanRows
          .map((e) => Ulasan.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
    return state;
  }

  /// Sinkronisasi penuh seluruh 13 tabel di dalam satu transaksi SQLite atomik,
  /// lalu memancarkan update realtime ke stream.
  @override
  Future<void> saveAll(ClinicDatabaseState state) async {
    final db = await _openDb();
    await db.transaction((txn) async {
      // Hapus anak -> induk sementara foreign_keys tetap terjaga.
      await txn.delete('ulasan');
      await txn.delete('obat_resep');
      await txn.delete('notifikasi');
      await txn.delete('riwayat_status');
      await txn.delete('pengingat_lokal');
      await txn.delete('percobaan_pembayaran');
      await txn.delete('tagihan');
      await txn.delete('reservasi');
      await txn.delete('jadwal_praktik');
      await txn.delete('dokter');
      await txn.delete('poli');
      await txn.delete('pasien');
      await txn.delete('users');
      await _insertStateRows(txn, state);
    });
    if (!_streamCtrl.isClosed) {
      _streamCtrl.add(state);
    }
  }

  /// Mengembalikan jumlah baris tiap tabel di SQLite untuk inspeksi & demo.
  Future<Map<String, int>> tableRowCounts() async {
    final db = await _openDb();
    const tables = [
      'users',
      'pasien',
      'poli',
      'dokter',
      'jadwal_praktik',
      'reservasi',
      'tagihan',
      'percobaan_pembayaran',
      'pengingat_lokal',
      'riwayat_status',
      'notifikasi',
      'obat_resep',
      'ulasan',
    ];
    final result = <String, int>{};
    for (final t in tables) {
      final rows = await db.rawQuery('SELECT COUNT(*) AS cnt FROM $t');
      result[t] = (rows.first['cnt'] as num?)?.toInt() ?? 0;
    }
    return result;
  }

  Future<ClinicDatabaseState> resetToSeedData() async {
    final seed = LocalKlinikRepository.buildSeedData();
    await saveAll(seed);
    return seed;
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

  Future<void> close() async {
    await _db?.close();
    _db = null;
    await _streamCtrl.close();
  }
}
