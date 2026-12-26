import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:klinik_sehati/config/app_theme.dart';
import 'package:klinik_sehati/models/klinik_models.dart';
import 'package:klinik_sehati/screens/admin/admin_shell.dart';
import 'package:klinik_sehati/screens/auth/auth_screens.dart';
import 'package:klinik_sehati/screens/pasien/pasien_shell.dart';
import 'package:klinik_sehati/services/sqlite_klinik_repository.dart';
import 'package:klinik_sehati/state/klinik_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  SqliteKlinikRepository makeMemRepo() => SqliteKlinikRepository(
        factoryOverride: databaseFactoryFfi,
        customDbPath: inMemoryDatabasePath,
      );

  test('SQLite asli: 10 tabel terbentuk, seed lengkap, stream realtime aktif',
      () async {
    final repo = makeMemRepo();
    final ctrl = KlinikController(repo);
    await ctrl.init();

    expect(ctrl.isSqlite, isTrue);
    expect(ctrl.tableCounts.length, 10);
    expect(ctrl.poliList.length, 4);
    expect(ctrl.dokterList.length, 5);
    expect(ctrl.pasienList.length, 4);

    // Pastikan stream realtime terpancar saat data berubah
    final events = <DateTime>[];
    final sub = ctrl.liveUpdates.listen(events.add);

    final reg = await ctrl.registerPasien(
      nama: 'Siti Aminah',
      telepon: '081200001111',
      email: 'siti@gmail.com',
      password: 'password123',
    );
    expect(reg.isOk, isTrue);
    expect(events, isNotEmpty);

    // Pastikan foto profil kustom tersimpan & terbaca kembali dari SQLite v2
    const samplePhoto = 'data:image/png;base64,iVBORw0KGgo=';
    final photoRes = await ctrl.updateCurrentPhoto(samplePhoto);
    expect(photoRes.isOk, isTrue);
    expect(ctrl.currentUser?.fotoPath, samplePhoto);
    final reloaded = await repo.loadAll();
    expect(
      reloaded.users.firstWhere((u) => u.email == 'siti@gmail.com').fotoPath,
      samplePhoto,
    );

    // Pastikan notifikasi realtime & mark-read tersimpan permanen di SQLite v3
    final beforeUnread = ctrl.allNotifikasi
        .where((n) => n.targetRole == 'admin' && !n.isRead)
        .length;
    expect(beforeUnread, greaterThan(0));
    await ctrl.login(
      email: 'admin@klinikku.id',
      password: 'admin1234',
      expectedRole: UserRole.admin,
    );
    expect(ctrl.unreadNotifikasiCount, beforeUnread);
    await ctrl.markAllNotifikasiRead();
    expect(ctrl.unreadNotifikasiCount, 0);
    final afterReload = await repo.loadAll();
    expect(
      afterReload.notifikasi
          .where((n) => n.targetRole == 'admin' && !n.isRead)
          .length,
      0,
    );

    await sub.cancel();
    await repo.close();
  });

  test('F1, F2 & FK SQLite: role guard, CRUD dokter & soft-deactivate aman',
      () async {
    final repo = makeMemRepo();
    final ctrl = KlinikController(repo);
    await ctrl.init();

    // Admin ditolak lewat tab Pasien
    final wrongRole = await ctrl.login(
      email: 'admin@klinikku.id',
      password: 'admin1234',
      expectedRole: UserRole.pasien,
    );
    expect(wrongRole.isOk, isFalse);

    // Login Admin
    expect(
      (await ctrl.login(
        email: 'admin@klinikku.id',
        password: 'admin1234',
        expectedRole: UserRole.admin,
      ))
          .isOk,
      isTrue,
    );

    // Hapus dokter yang direferensikan reservasi -> dinonaktifkan (bukan crash FK!)
    expect(ctrl.isDokterReferenced('dr-maya'), isTrue);
    final softDel = await ctrl.deleteDokter('dr-maya');
    expect(softDel.isOk, isTrue);
    expect(ctrl.dokterById('dr-maya')?.aktif, isFalse);

    // Tambah lalu hapus permanen dokter baru tanpa reservasi
    final initialCount = ctrl.dokterList.length;
    await ctrl.saveDokter(
      const Dokter(
        dokterId: 'dr-temp',
        poliId: 'poli-umum',
        nama: 'dr. Sementara',
        spesialisasi: 'Umum',
        nomorSip: 'SIP-TEMP-001',
      ),
    );
    expect(ctrl.dokterList.length, initialCount + 1);
    await ctrl.deleteDokter('dr-temp');
    expect(ctrl.dokterList.length, initialCount);

    await repo.close();
  });

  test('F3 & Pembayaran: status ketat, QRIS ditolak lalu unggah ulang buat baris baru',
      () async {
    final repo = makeMemRepo();
    final ctrl = KlinikController(repo);
    await ctrl.init();

    await ctrl.login(
      email: 'subartini@gmail.com',
      password: 'pasien1234',
      expectedRole: UserRole.pasien,
    );
    final jadwal = ctrl.activeJadwalList.firstWhere((j) => j.dokterId == 'dr-andi');
    final created = await ctrl.createReservasi(
      jadwal: jadwal,
      tanggal: jadwal.tanggal,
      jam: '13.00',
      penjamin: PenjaminType.umum,
      keluhan: 'Cek kesehatan',
    );
    expect(created.isOk, isTrue);
    final resId = created.data!.reservasiId;
    expect(created.data!.status, AntreanStatus.terdaftar);

    // Pasien dilarang mengubah status
    expect((await ctrl.advanceAntreanStatus(resId)).isOk, isFalse);

    // Admin memajukan: terdaftar -> dipanggil -> selesai
    await ctrl.login(
      email: 'admin@klinikku.id',
      password: 'admin1234',
      expectedRole: UserRole.admin,
    );
    expect((await ctrl.advanceAntreanStatus(resId)).isOk, isTrue);
    expect((await ctrl.advanceAntreanStatus(resId)).isOk, isTrue);

    final tagihan = ctrl.tagihanForReservasi(resId);
    expect(tagihan, isNotNull);

    await ctrl.submitQrisProof(
      tagihan: tagihan!,
      buktiPath: 'simulasi://1.jpg',
      buktiLabel: 'bukti-1.jpg',
    );
    await ctrl.rejectQris(
      tagihanId: tagihan.tagihanId,
      alasan: 'Nominal kurang jelas',
    );
    await ctrl.submitQrisProof(
      tagihan: tagihan,
      buktiPath: 'simulasi://2.jpg',
      buktiLabel: 'bukti-2.jpg',
    );
    expect(ctrl.percobaanForTagihan(tagihan.tagihanId).length, 2);

    await ctrl.verifyQrisLunas(tagihan.tagihanId);
    expect(ctrl.tagihanForReservasi(resId)!.statusBayar, StatusBayar.lunas);
    expect(
      ctrl.reservasiList.firstWhere((r) => r.reservasiId == resId).status,
      AntreanStatus.selesai,
    );

    await repo.close();
  });

  testWidgets('UI smoke test 360x800: semua tab Login, Pasien & Admin bebas overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = makeMemRepo();
    final ctrl = KlinikController(repo);
    await tester.runAsync(() async {
      await ctrl.init();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: SehatiTheme.build(),
        home: LoginScreen(controller: ctrl),
      ),
    );
    await tester.pump();
    expect(find.text('Masuk'), findsWidgets);

    await tester.runAsync(() async {
      await ctrl.login(
        email: 'subartini@gmail.com',
        password: 'pasien1234',
        expectedRole: UserRole.pasien,
      );
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: SehatiTheme.build(),
        home: PasienShell(controller: ctrl),
      ),
    );
    await tester.pump();
    expect(find.text('Layanan poli'), findsOneWidget);
    for (final tab in ['Reservasi', 'Antrean', 'Riwayat', 'Profil', 'Beranda']) {
      await tester.tap(find.text(tab).last);
      await tester.pump();
    }

    await tester.runAsync(() async {
      await ctrl.login(
        email: 'admin@klinikku.id',
        password: 'admin1234',
        expectedRole: UserRole.admin,
      );
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: SehatiTheme.build(),
        home: AdminShell(controller: ctrl),
      ),
    );
    await tester.pump();
    expect(find.text('Status reservasi'), findsOneWidget);
    expect(find.text('Kelola klinik'), findsOneWidget);
    for (final tab in ['Dokter', 'Jadwal', 'Reservasi', 'Lainnya', 'Beranda']) {
      await tester.tap(find.text(tab).last);
      await tester.pump();
    }

    await tester.runAsync(() async {
      await repo.close();
    });
  });
}
