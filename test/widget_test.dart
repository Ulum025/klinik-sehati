import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:klinik_sehati/config/app_theme.dart';
import 'package:klinik_sehati/models/klinik_models.dart';
import 'package:klinik_sehati/screens/admin/admin_home_screen.dart';
import 'package:klinik_sehati/screens/admin/admin_master_screens.dart';
import 'package:klinik_sehati/screens/admin/admin_pasien_screens.dart';
import 'package:klinik_sehati/screens/admin/admin_pembayaran_obat.dart';
import 'package:klinik_sehati/screens/admin/admin_reservasi_antrean.dart';
import 'package:klinik_sehati/screens/admin/admin_shell.dart';
import 'package:klinik_sehati/screens/auth/auth_screens.dart';
import 'package:klinik_sehati/screens/pasien/pasien_home_screen.dart';
import 'package:klinik_sehati/screens/pasien/pasien_shell.dart';
import 'package:klinik_sehati/screens/pasien/pembayaran_screen.dart';
import 'package:klinik_sehati/screens/pasien/profil_pasien_screen.dart';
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

  test(
      'SQLite v4: 12 tabel terbentuk, seed obat/pemeriksaan lengkap, stream & notif aktif',
      () async {
    final repo = makeMemRepo();
    final ctrl = KlinikController(repo);
    await ctrl.init();

    expect(ctrl.isSqlite, isTrue);
    expect(ctrl.tableCounts.length, 13);
    expect(ctrl.poliList.length, 4);
    expect(ctrl.dokterList.length, 5);
    expect(ctrl.pasienList.length, 4);
    expect(ctrl.obatResepList.length, 4);
    expect(ctrl.ulasanList.length, 1);

    // Pastikan total obat seed sama dengan tagihan t-3 & t-5
    expect(ctrl.totalBiayaObatForReservasi('r-3'), 35000);
    expect(ctrl.tagihanForReservasi('r-3')?.biayaObat, 35000);
    expect(ctrl.totalBiayaObatForReservasi('r-5'), 35000);
    expect(ctrl.reservasiById('r-3')?.adaHasilPemeriksaan, isTrue);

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

    // Foto profil kustom tersimpan & terbaca kembali dari SQLite
    const samplePhoto = 'data:image/png;base64,iVBORw0KGgo=';
    final photoRes = await ctrl.updateCurrentPhoto(samplePhoto);
    expect(photoRes.isOk, isTrue);
    expect(ctrl.currentUser?.fotoPath, samplePhoto);
    final reloaded = await repo.loadAll();
    expect(
      reloaded.users.firstWhere((u) => u.email == 'siti@gmail.com').fotoPath,
      samplePhoto,
    );

    // Notifikasi realtime & mark-read tersimpan permanen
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

  test(
      'F1, F2 & FK SQLite: role guard, CRUD dokter & soft-deactivate aman',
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

  test(
      'F3, Pemeriksaan, Obat dinamis & QRIS: tidak ada biaya obat fiktif',
      () async {
    final repo = makeMemRepo();
    final ctrl = KlinikController(repo);
    await ctrl.init();

    await ctrl.login(
      email: 'subartini@gmail.com',
      password: 'pasien1234',
      expectedRole: UserRole.pasien,
    );
    final jadwal =
        ctrl.activeJadwalList.firstWhere((j) => j.dokterId == 'dr-andi');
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

    // Tanpa obat resep, biaya obat harus 0 (tidak ada nominal fiktif 35000!)
    var tagihan = ctrl.tagihanForReservasi(resId)!;
    expect(tagihan.biayaObat, 0);
    expect(tagihan.total, tagihan.biayaPeriksa);

    // Admin mengisi hasil pemeriksaan & menambah obat resep -> tagihan naik otomatis
    expect(
      (await ctrl.updatePemeriksaan(
        reservasiId: resId,
        diagnosis: 'Demam ringan',
        hasilPemeriksaan: 'Suhu 37.8C, kondisi stabil.',
        catatanDokter: 'Istirahat cukup & minum air putih.',
      ))
          .isOk,
      isTrue,
    );
    expect(ctrl.reservasiById(resId)?.diagnosis, 'Demam ringan');

    final ob = ObatResep(
      obatId: 'ob-test-1',
      reservasiId: resId,
      namaObat: 'Paracetamol 500 mg',
      jumlah: 2,
      dosis: '1 strip',
      aturanPakai: '3x1 bila demam',
      hargaSatuan: 12000,
      createdAt: DateTime.now(),
    );
    expect((await ctrl.saveObatResep(ob)).isOk, isTrue);
    tagihan = ctrl.tagihanForReservasi(resId)!;
    expect(tagihan.biayaObat, 24000);
    expect(tagihan.total, tagihan.biayaPeriksa + 24000);

    // Hapus obat -> tagihan kembali ke biaya periksa saja
    expect((await ctrl.deleteObatResep('ob-test-1')).isOk, isTrue);
    tagihan = ctrl.tagihanForReservasi(resId)!;
    expect(tagihan.biayaObat, 0);
    expect(tagihan.total, tagihan.biayaPeriksa);

    // Audit trail QRIS ditolak lalu unggah ulang
    await ctrl.submitQrisProof(
      tagihan: tagihan,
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

    // Simulasi pembayaran QRIS instan (PIN divalidasi di UI tanpa disimpan)
    final created2 = await ctrl.createReservasi(
      jadwal: jadwal,
      tanggal: jadwal.tanggal,
      jam: '13.30',
      penjamin: PenjaminType.umum,
      keluhan: 'Kontrol lanjutan',
      pasienOverride: ctrl.pasienById('p-1'),
    );
    final resId2 = created2.data!.reservasiId;
    await ctrl.advanceAntreanStatus(resId2);
    await ctrl.advanceAntreanStatus(resId2);
    final tagihan2 = ctrl.tagihanForReservasi(resId2)!;
    final simRes = await ctrl.completeQrisSimulation(tagihan: tagihan2);
    expect(simRes.isOk, isTrue);
    expect(ctrl.tagihanForReservasi(resId2)!.statusBayar, StatusBayar.lunas);
    expect(ctrl.percobaanForTagihan(tagihan2.tagihanId).length, 1);

    // Ulasan pasien pasca pembayaran tersimpan di SQLite v5 & notif masuk ke Admin
    final res2 = ctrl.reservasiById(resId2)!;
    final ulRes = await ctrl.submitUlasan(
      reservasi: res2,
      rating: 5,
      komentar: 'Pelayanan cepat dan dokter ramah.',
    );
    expect(ulRes.isOk, isTrue);
    expect(ctrl.ulasanForReservasi(resId2)?.rating, 5);
    expect(
      ctrl.allNotifikasi.any((n) => n.targetRole == 'admin' && n.tipe == 'ulasan'),
      isTrue,
    );

    await repo.close();
  });

  testWidgets(
      'UI smoke test 360x800: Login, Pasien, Admin & layar detail bebas overflow',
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
    expect(find.text('Ringkasan klinik & transaksi'), findsOneWidget);
    for (final tab in ['Dokter', 'Jadwal', 'Reservasi', 'Lainnya', 'Beranda']) {
      await tester.tap(find.text(tab).last);
      await tester.pump();
    }

    // Uji layar detail terhubung bebas overflow
    for (final screen in [
      AdminLaporanScreen(controller: ctrl),
      AdminDetailPasienScreen(controller: ctrl, pasienId: 'p-1'),
      AdminDetailDokterScreen(controller: ctrl, dokterId: 'dr-maya'),
      AdminDetailReservasiScreen(controller: ctrl, reservasiId: 'r-3'),
      AdminDetailTransaksiScreen(controller: ctrl, tagihanId: 't-3'),
      QrisPaymentScreen(controller: ctrl, tagihan: ctrl.tagihanList.first),
      DetailTagihanScreen(
        controller: ctrl,
        reservasiId: ctrl.tagihanList.first.reservasiId,
      ),
      TentangKlinikScreen(
        controller: ctrl,
        onPilihPoli: (_, {String? dokterId}) {},
      ),
      const BantuanKlinikScreen(),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: SehatiTheme.build(),
          home: screen,
        ),
      );
      await tester.pump();
    }

    await tester.runAsync(() async {
      await repo.close();
    });
  });
}
