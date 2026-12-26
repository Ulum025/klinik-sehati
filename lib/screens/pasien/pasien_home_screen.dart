import 'package:flutter/material.dart';

import '../../config/app_config.dart';
import '../../config/app_theme.dart';
import '../../models/klinik_models.dart';
import '../../services/formatters.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_motion.dart';
import '../../widgets/sehati_widgets.dart';
import 'pembayaran_screen.dart';
import 'riwayat_screen.dart';

/// P10 · Beranda Pasien persis Figma (`Pasien / 10 / Beranda pasien`, node 2111:6876).
class PasienHomeScreen extends StatelessWidget {
  const PasienHomeScreen({
    super.key,
    required this.controller,
    required this.onStartReservasi,
    required this.onOpenAntrean,
    required this.onOpenRiwayat,
    required this.onOpenProfil,
  });

  final KlinikController controller;
  final void Function({String? poliId, String? dokterId}) onStartReservasi;
  final VoidCallback onOpenAntrean;
  final VoidCallback onOpenRiwayat;
  final VoidCallback onOpenProfil;

  @override
  Widget build(BuildContext context) {
    final user = controller.currentUser;
    final profile = controller.currentPasienProfile;
    final active = controller.myActiveReservasi;
    final actionableBills = controller.myActionableTagihan;
    const poliOrder = {'U': 0, 'A': 1, 'G': 2, 'K': 3};
    final poliList = [...controller.poliList]..sort(
        (a, b) => (poliOrder[a.kodeAntrian] ?? 9)
            .compareTo(poliOrder[b.kodeAntrian] ?? 9),
      );
    final isSubiartini =
        (user?.nama ?? '').toLowerCase().contains('subiartini');
    final sapaanNama = isSubiartini
        ? 'Ibu Subiartini'
        : SehatiFormat.firstName(user?.nama ?? 'Pasien');

    return RefreshIndicator(
      color: SehatiColors.leafGreen,
      onRefresh: controller.refreshFromDb,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Baris sapaan + Foto profil lingkaran kanan (persis Figma)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${SehatiFormat.greetingByHour()}, $sapaanNama',
                          style: SehatiTheme.bodyStrong.copyWith(
                            fontSize: 12.5,
                            color: SehatiColors.forestInk,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Kesehatan keluarga,\ndalam satu genggaman.',
                          style: SehatiTheme.pageTitle.copyWith(
                            fontSize: 21,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  InkWell(
                    borderRadius: BorderRadius.circular(99),
                    onTap: onOpenProfil,
                    child: SehatiUserAvatar(
                      nama: user?.nama ?? 'Pasien',
                      fotoPath: user?.fotoPath,
                      size: 56,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Hero card gradient emerald modern dengan visual klinik
              SehatiFadeSlide(
                delayMs: 40,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF156158), Color(0xFF1E7B70)],
                    ),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x24156158),
                        blurRadius: 18,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -18,
                          top: -12,
                          child: Container(
                            width: 132,
                            height: 132,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.08),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 14,
                          top: 22,
                          child: Opacity(
                            opacity: 0.92,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.asset(
                                'assets/images/klinik_eksterior_color.jpg',
                                width: 88,
                                height: 88,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 100),
                                child: Text(
                                  'Lebih mudah\nuntuk berobat.',
                                  style: SehatiTheme.sectionTitle.copyWith(
                                    fontSize: 20,
                                    height: 1.25,
                                    color: SehatiColors.warmWhite,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Padding(
                                padding: const EdgeInsets.only(right: 98),
                                child: Text(
                                  'Poli umum, anak, gigi, & kandungan. Pilih jadwal terbaik Anda.',
                                  style: SehatiTheme.body.copyWith(
                                    fontSize: 12.5,
                                    height: 1.45,
                                    color: SehatiColors.softMint,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 46,
                                width: double.infinity,
                                child: FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: SehatiColors.warmWhite,
                                    foregroundColor: SehatiColors.leafGreen,
                                  ),
                                  onPressed: () => onStartReservasi(),
                                  child: const Text('Buat reservasi sekarang'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Layanan poli — 4 kartu sejajar 1 baris persis Figma!
              SectionHeader(
                title: 'Layanan poli',
                actionLabel: 'Lihat semua',
                onAction: () => onStartReservasi(),
              ),
              const SizedBox(height: 10),
              Row(
                children: List.generate(poliList.length, (i) {
                  final poli = poliList[i];
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: i == 0 ? 0 : 5,
                        right: i == poliList.length - 1 ? 0 : 5,
                      ),
                      child: SehatiPressScale(
                        child: Material(
                          color: SehatiColors.warmWhite,
                          borderRadius:
                              BorderRadius.circular(SehatiTheme.radiusCard),
                          child: InkWell(
                            borderRadius:
                                BorderRadius.circular(SehatiTheme.radiusCard),
                            onTap: () => onStartReservasi(poliId: poli.poliId),
                            child: Container(
                              height: 98,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 12),
                              decoration: sehatiCardDecoration(),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  SehatiPoliIcon(
                                    kodeAntrian: poli.kodeAntrian,
                                    size: 26,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    poli.nama,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: SehatiTheme.label.copyWith(
                                      fontSize: 10.5,
                                      height: 1.3,
                                      color: SehatiColors.forestInk,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),

              // Jam layanan bar mint persis Figma (node 2111:6886)
              Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: SehatiColors.softMint,
                  borderRadius:
                      BorderRadius.circular(SehatiTheme.radiusControl),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      color: SehatiColors.leafGreen,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        AppConfig.clinicHours,
                        style: SehatiTheme.label.copyWith(
                          fontSize: 12.5,
                          color: SehatiColors.forestInk,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Kartu Tentang Klinik Sehati persis Figma (node 2121:1139)
              Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TentangKlinikScreen(
                        controller: controller,
                        onPilihPoli: (poliId, {String? dokterId}) {
                          Navigator.pop(context);
                          onStartReservasi(poliId: poliId, dokterId: dokterId);
                        },
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tentang Klinik Sehati',
                            style: SehatiTheme.sectionTitle),
                        const SizedBox(height: 6),
                        Text(
                          'Layanan kesehatan untuk seluruh keluarga.\nReservasi, pilih dokter, dan pantau antrean dalam satu aplikasi.',
                          style: SehatiTheme.body.copyWith(
                            fontSize: 12.5,
                            height: 1.5,
                            color: SehatiColors.forestInk,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Lihat informasi klinik  →',
                          style: SehatiTheme.label.copyWith(
                            fontSize: 12.5,
                            color: SehatiColors.forestInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Ringkasan antrean aktif (dinamis, tampil bersih sesuai style Figma)
              if (active.isNotEmpty) ...[
                const SizedBox(height: 16),
                SectionHeader(
                  title: 'Antrean aktif Anda',
                  actionLabel: 'Pantau →',
                  onAction: onOpenAntrean,
                ),
                const SizedBox(height: 6),
                Builder(builder: (context) {
                  final next = active.first;
                  final poli = controller.poliForReservasi(next);
                  final doc = controller.dokterForReservasi(next);
                  final ahead = controller.patientsAheadOf(next);
                  return Card(
                    color: SehatiColors.leafGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(SehatiTheme.radiusCard),
                    ),
                    child: InkWell(
                      borderRadius:
                          BorderRadius.circular(SehatiTheme.radiusCard),
                      onTap: onOpenAntrean,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'NOMOR ANDA · ${next.status.label.toUpperCase()}',
                                    style: SehatiTheme.eyebrow.copyWith(
                                      color: SehatiColors.sage,
                                      fontSize: 11,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    next.nomorAntrean,
                                    style: SehatiTheme.pageTitle.copyWith(
                                      color: SehatiColors.warmWhite,
                                      fontSize: 28,
                                      height: 1.1,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${poli?.nama ?? '-'} · ${doc?.nama ?? '-'}',
                                    style: SehatiTheme.caption.copyWith(
                                      color: SehatiColors.softMint,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                  Text(
                                    next.status == AntreanStatus.dipanggil
                                        ? 'Silakan menuju ruang periksa.'
                                        : '$ahead pasien di depan · ${next.jam}',
                                    style: SehatiTheme.caption.copyWith(
                                      color: SehatiColors.warmWhite,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: SehatiColors.warmWhite,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],

              // Tagihan perlu perhatian (bila ada) — pintasan langsung ke QRIS atau Detail
              if (actionableBills.isNotEmpty) ...[
                const SizedBox(height: 14),
                Builder(builder: (context) {
                  final b = actionableBills.first;
                  final canPayQris = b.statusBayar == StatusBayar.belumDibayar ||
                      b.statusBayar == StatusBayar.ditolak;
                  return Card(
                    color: SehatiColors.warningBg,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(SehatiTheme.radiusCard),
                      side: BorderSide(
                        color: SehatiColors.warningFg.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailTagihanScreen(
                                  controller: controller,
                                  reservasiId: b.reservasiId,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.receipt_long_rounded,
                                  color: SehatiColors.warningFg,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        b.nomorTagihan,
                                        style: SehatiTheme.bodyStrong.copyWith(
                                          color: SehatiColors.warningFg,
                                        ),
                                      ),
                                      Text(
                                        '${SehatiFormat.rupiah(b.total)} · ${b.statusBayar.label}',
                                        style: SehatiTheme.caption.copyWith(
                                          color: SehatiColors.warningFg,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: SehatiColors.warningFg,
                                ),
                              ],
                            ),
                          ),
                          if (canPayQris) ...[
                            const SizedBox(height: 10),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(42),
                              ),
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => QrisPaymentScreen(
                                    controller: controller,
                                    tagihan: b,
                                  ),
                                ),
                              ),
                              icon: const Icon(Icons.qr_code_2_rounded,
                                  size: 18),
                              label: const Text('Bayar dengan QRIS'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }),
              ],

              // Riwayat pemeriksaan terbaru
              if (controller.myReservasi.isNotEmpty) ...[
                const SizedBox(height: 16),
                SectionHeader(
                  title: 'Riwayat terakhir',
                  actionLabel: 'Semua →',
                  onAction: onOpenRiwayat,
                ),
                const SizedBox(height: 6),
                ...controller.myReservasi.take(2).map((r) {
                  final poli = controller.poliForReservasi(r);
                  final doc = controller.dokterForReservasi(r);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: SehatiColors.softMint,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: SehatiPoliIcon(
                            kodeAntrian: poli?.kodeAntrian ?? 'U',
                            size: 22,
                          ),
                        ),
                        title: Text(
                          poli?.nama ?? '-',
                          style: SehatiTheme.bodyStrong,
                        ),
                        subtitle: Text(
                          '${SehatiFormat.dateShort(r.tanggal)} : ${doc?.nama ?? '-'}\n${r.status.label} : ${r.nomorAntrean}',
                          style: SehatiTheme.caption.copyWith(
                            fontSize: 12,
                            color: SehatiColors.forestInk,
                          ),
                        ),
                        isThreeLine: true,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailKunjunganScreen(
                              controller: controller,
                              reservasiId: r.reservasiId,
                              onBuatReservasiLagi: () => onStartReservasi(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],

              if (profile != null) const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }
}

/// P36 · Tentang Klinik Sehati persis Figma (`Pasien / 36 / Tentang Klinik`, node 2111:8161).
class TentangKlinikScreen extends StatelessWidget {
  const TentangKlinikScreen({
    super.key,
    required this.controller,
    required this.onPilihPoli,
  });

  final KlinikController controller;
  final void Function(String poliId, {String? dokterId}) onPilihPoli;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SehatiColors.ivory,
      body: Column(
        children: [
          SehatiAppHeader(onBack: () => Navigator.pop(context)),
          Expanded(
            child: SingleChildScrollView(
              child: ResponsiveBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Tentang Klinik', style: SehatiTheme.pageTitle),
                    const SizedBox(height: 4),
                    Text(
                      'Klinik keluarga di Solo, Jawa Tengah.',
                      style: SehatiTheme.body.copyWith(
                        fontSize: 14,
                        color: SehatiColors.forestInk,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Ilustrasi Eksterior Klinik Sehati berwarna
                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(SehatiTheme.radiusCard),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(SehatiTheme.radiusCard),
                          border: Border.all(color: SehatiColors.sageBorder),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          'assets/images/klinik_eksterior_color.jpg',
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Peta interaktif Klinik Sehati (ketuk langsung menuju Google Maps)
                    const SehatiClinicMapCard(),
                    const SizedBox(height: 16),

                    // Kartu Kunjungi kami dengan tautan langsung telepon & surel
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: sehatiCardDecoration(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Kunjungi kami', style: SehatiTheme.sectionTitle),
                          const SizedBox(height: 10),
                          Text(
                            '${AppConfig.clinicAddress}\n${AppConfig.clinicHours}\n${AppConfig.clinicPhone}\n${AppConfig.clinicEmail}',
                            style: SehatiTheme.body.copyWith(height: 1.6),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                      minimumSize: const Size.fromHeight(44)),
                                  onPressed: () => launchClinicMaps(context),
                                  icon: const Icon(Icons.map_outlined, size: 18),
                                  label: const Text('Buka Maps'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                      minimumSize: const Size.fromHeight(44)),
                                  onPressed: () => launchClinicPhone(context),
                                  icon: const Icon(Icons.call_outlined,
                                      size: 18, color: SehatiColors.leafGreen),
                                  label: const Text('Telepon'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Center(
                            child: TextButton.icon(
                              onPressed: () => launchClinicEmail(context),
                              icon: const Icon(Icons.mail_outline_rounded,
                                  size: 16),
                              label: const Text(AppConfig.clinicEmail),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Jadwal praktik
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Jadwal praktik',
                                style: SehatiTheme.sectionTitle),
                            const SizedBox(height: 8),
                            Text(
                              'Senin–Sabtu\nPagi: 08.00–12.00\nSiang: 13.00–17.00',
                              style: SehatiTheme.body.copyWith(height: 1.6),
                            ),
                            const SizedBox(height: 10),
                            InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () => onPilihPoli(
                                  controller.poliList.first.poliId),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Text(
                                  'Periksa ketersediaan →',
                                  style: SehatiTheme.label.copyWith(
                                    color: SehatiColors.leafGreen,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    Text('Layanan untuk keluarga',
                        style: SehatiTheme.pageTitle),
                    const SizedBox(height: 12),
                    ...controller.poliList.map(
                      (p) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          child: InkWell(
                            borderRadius:
                                BorderRadius.circular(SehatiTheme.radiusCard),
                            onTap: () => onPilihPoli(p.poliId),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  SehatiPoliIcon(
                                    kodeAntrian: p.kodeAntrian,
                                    size: 28,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(p.nama,
                                            style: SehatiTheme.bodyStrong),
                                        const SizedBox(height: 4),
                                        Text(p.deskripsi,
                                            style: SehatiTheme.caption),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Text('Dokter pilihan Anda', style: SehatiTheme.pageTitle),
                    const SizedBox(height: 12),
                    ...controller.activeDokterList.map(
                      (d) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          child: InkWell(
                            borderRadius:
                                BorderRadius.circular(SehatiTheme.radiusCard),
                            onTap: () =>
                                onPilihPoli(d.poliId, dokterId: d.dokterId),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  SehatiDokterAvatar(
                                    nama: d.nama,
                                    fotoPath: d.fotoPath,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(d.nama,
                                            style: SehatiTheme.bodyStrong),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${controller.poliById(d.poliId)?.nama ?? ''} : Lihat jadwal →',
                                          style: SehatiTheme.caption.copyWith(
                                            color: SehatiColors.leafGreen,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Fasilitas Klinik
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Nyaman untuk semua',
                                style: SehatiTheme.sectionTitle),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                'assets/images/fasilitas_inklusif_color.jpg',
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              '• Ruang tunggu nyaman\n• Akses kursi roda\n• Apotek dan parkir luas',
                              style: SehatiTheme.body.copyWith(height: 1.7),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Ulasan pasien terverifikasi dari SQLite v5
                    if (controller.ulasanList.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: Text('Ulasan pasien',
                                style: SehatiTheme.sectionTitle),
                          ),
                          SehatiRatingChip(
                            rating: controller.avgRatingKlinik,
                            count: controller.ulasanList.length,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...controller.ulasanList.take(5).map((u) {
                        final pasien = controller.pasienById(u.pasienId);
                        final doc = controller.dokterById(u.dokterId);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: SehatiUlasanCard(
                            ulasan: u,
                            namaPasien: pasien?.nama ?? 'Pasien',
                            namaDokter: doc?.nama,
                            fotoPath: pasien != null
                                ? controller.fotoPathForPasien(pasien)
                                : null,
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
