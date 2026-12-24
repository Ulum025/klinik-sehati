import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/klinik_models.dart';
import 'klinik_repository.dart';

/// Repository Supabase (PostgreSQL + Auth) untuk Kelompok 5 (jalur ganjil).
/// Aktif otomatis bila `SUPABASE_URL` & `SUPABASE_PUBLISHABLE_KEY` diisi.
/// Menggunakan API `supabase_flutter` v2.18.x (`publishableKey`).
class SupabaseKlinikRepository implements KlinikRepository {
  SupabaseKlinikRepository() : _fallback = LocalKlinikRepository();

  final LocalKlinikRepository _fallback;

  SupabaseClient get _client => Supabase.instance.client;

  @override
  String get modeLabel => 'Supabase Online (PostgreSQL)';

  @override
  Future<ClinicDatabaseState> loadAll() async {
    try {
      final poliRows = await _client.from('poli').select();
      final dokterRows = await _client.from('dokter').select();
      final jadwalRows = await _client.from('jadwal_praktik').select();
      final pasienRows = await _client.from('pasien').select();
      final usersRows = await _client.from('users').select();
      final reservasiRows = await _client
          .from('reservasi')
          .select()
          .order('created_at', ascending: false);
      final tagihanRows = await _client.from('tagihan').select();
      final percobaanRows = await _client
          .from('percobaan_pembayaran')
          .select()
          .order('created_at', ascending: false);
      final pengingatRows = await _client.from('pengingat_lokal').select();
      final riwayatRows = await _client
          .from('riwayat_status')
          .select()
          .order('diubah_at', ascending: false);

      return ClinicDatabaseState(
        users: usersRows.map((e) => AppUser.fromJson(e)).toList(),
        pasien: pasienRows.map((e) => PasienProfile.fromJson(e)).toList(),
        poli: poliRows.map((e) => Poli.fromJson(e)).toList(),
        dokter: dokterRows.map((e) => Dokter.fromJson(e)).toList(),
        jadwal: jadwalRows.map((e) => JadwalPraktik.fromJson(e)).toList(),
        reservasi: reservasiRows.map((e) => Reservasi.fromJson(e)).toList(),
        tagihan: tagihanRows.map((e) => Tagihan.fromJson(e)).toList(),
        percobaan:
            percobaanRows.map((e) => PercobaanPembayaran.fromJson(e)).toList(),
        pengingat:
            pengingatRows.map((e) => PengingatLokal.fromJson(e)).toList(),
        riwayat: riwayatRows.map((e) => RiwayatStatus.fromJson(e)).toList(),
      );
    } catch (e) {
      debugPrint('Supabase loadAll fallback ke cache lokal: $e');
      return _fallback.loadAll();
    }
  }

  @override
  Future<void> saveAll(ClinicDatabaseState state) async {
    // Simpan cache lokal selalu agar responsif & tahan offline sementara.
    await _fallback.saveAll(state);
  }

  @override
  Future<String?> loadSessionUserId() async {
    final user = _client.auth.currentUser;
    if (user != null) return user.id;
    return _fallback.loadSessionUserId();
  }

  @override
  Future<void> saveSessionUserId(String? userId) async {
    await _fallback.saveSessionUserId(userId);
  }

  @override
  Future<bool> loadHasSeenOnboarding() => _fallback.loadHasSeenOnboarding();

  @override
  Future<void> saveHasSeenOnboarding(bool value) =>
      _fallback.saveHasSeenOnboarding(value);
}
