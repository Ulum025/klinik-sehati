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

/// P10 · Dashboard Pasien lengkap: informasi penting, jadwal konsultasi,
/// reservasi, riwayat pemeriksaan, tagihan & status transaksi, layanan poli.
class PasienHomeScreen extends StatelessWidget {
  const PasienHomeScreen({
    super.key,
    required this.controller,
    required this.onStartReservasi,
    required this.onOpenAntrean,
    required this.onOpenRiwayat,
  });

  final KlinikController controller;
  final void Function({String? poliId, String? dokterId}) onStartReservasi;
  final VoidCallback onOpenAntrean;
  final VoidCallback onOpenRiwayat;

  IconData _iconForPoli(String kode) => switch (kode) {
        'A' => Icons.child_care_rounded,
        'G' => Icons.sentiment_satisfied_alt_rounded,
        'K' => Icons.pregnant_woman_rounded,
        _ => Icons.medical_services_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final user = controller.currentUser;
    final profile = controller.currentPasienProfile;
    final active = controller.myActiveReservasi;
    final allHistory = controller.myReservasi;
    final recentHistory = allHistory.take(2).toList();
    final actionableBills = controller.myActionableTagihan;
    final allBills = controller.myTagihan;
    final latestBill = allBills.isEmpty ? null : allBills.first;
    final poliList = controller.poliList;

    return RefreshIndicator(
      color: SehatiColors.leafGreen,
      onRefresh: controller.refreshFromDb,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${SehatiFormat.greetingByHour()}, ${SehatiFormat.firstName(user?.nama ?? 'Pasien')}',
                          style: SehatiTheme.pageTitle.copyWith(fontSize: 22),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          profile != null
                              ? 'No. RM: ${profile.nomorRm}'
                              : 'Kesehatan keluarga, dalam satu genggaman.',
                          style: SehatiTheme.caption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  LiveSyncChip(
                    lastUpdated: controller.lastUpdated,
                    busy: controller.isBusy,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Hero CTA card (gradient modern + orb dekoratif halus)
              SehatiFadeSlide(
                delayMs: 60,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        SehatiColors.leafGreenBright,
                        SehatiColors.leafGreen,
                        SehatiColors.leafGreenDark,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: SehatiColors.leafGreen.withValues(alpha: 0.28),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -28,
                          top: -32,
                          child: Container(
                            width: 132,
                            height: 132,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: SehatiColors.sage.withValues(alpha: 0.16),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 26,
                          bottom: -44,
                          child: Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.08),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppConfig.clinicHours,
                                style: SehatiTheme.eyebrow
                                    .copyWith(color: SehatiColors.sage),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Lebih mudah untuk berobat.',
                                style: SehatiTheme.sectionTitle.copyWith(
                                  color: SehatiColors.warmWhite,
                                  fontSize: 20,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Poli umum, anak, gigi, dan kandungan. Pilih waktu terbaik Anda tanpa datang lebih awal.',
                                style: SehatiTheme.caption
                                    .copyWith(color: SehatiColors.softMint),
                              ),
                              const SizedBox(height: 16),
                              FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: SehatiColors.warmWhite,
                                  foregroundColor: SehatiColors.leafGreen,
                                  minimumSize: const Size(0, 46),
                                  elevation: 0,
                                ),
                                onPressed: () => onStartReservasi(),
                                icon: const Icon(
                                    Icons.add_circle_outline_rounded),
                                label: const Text('Buat reservasi'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Quick stats strip (Pasien)
              Row(
                children: [
                  Expanded(
                    child: MetricCard(
                      label: 'Antrean aktif',
                      value: '${active.length}',
                      icon: Icons.confirmation_number_outlined,
                      foreground: SehatiColors.infoFg,
                      background: SehatiColors.infoBg,
                      onTap: onOpenAntrean,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MetricCard(
                      label: 'Riwayat',
                      value: '${allHistory.length}',
                      icon: Icons.history_rounded,
                      foreground: SehatiColors.successFg,
                      background: SehatiColors.successBg,
                      onTap: onOpenRiwayat,
                    ),
                  ),
                ],
              ),

              // Jadwal konsultasi / Antrean aktif
              if (active.isNotEmpty) ...[
                const SizedBox(height: 18),
                SectionHeader(
                  title: 'Jadwal konsultasi aktif',
                  actionLabel: 'Pantau →',
                  onAction: onOpenAntrean,
                ),
                const SizedBox(height: 6),
                Builder(builder: (context) {
                  final next = active.first;
                  final ahead = controller.patientsAheadOf(next);
                  return Card(
                    color: SehatiColors.warmWhite,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(SehatiTheme.radiusCard),
                      side: const BorderSide(
                          color: SehatiColors.leafGreen, width: 1.3),
                    ),
                    child: InkWell(
                      borderRadius:
                          BorderRadius.circular(SehatiTheme.radiusCard),
                      onTap: onOpenAntrean,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: SehatiColors.leafGreen,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    next.nomorAntrean,
                                    style: SehatiTheme.sectionTitle.copyWith(
                                      color: SehatiColors.warmWhite,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        controller
                                                .poliForReservasi(next)
                                                ?.nama ??
                                            '-',
                                        style: SehatiTheme.bodyStrong,
                                      ),
                                      Text(
                                        '${controller.dokterForReservasi(next)?.nama ?? '-'} · ${SehatiFormat.dateCompact(next.tanggal)}, ${next.jam}',
                                        style: SehatiTheme.caption,
                                      ),
                                    ],
                                  ),
                                ),
                                StatusBadge.antrean(next.status),
                              ],
                            ),
                            const SizedBox(height: 14),
                            SehatiQueueStepper(status: next.status),
                            const SizedBox(height: 8),
                            Text(
                              next.status == AntreanStatus.dipanggil
                                  ? 'Giliran Anda dipanggil! Silakan menuju ruang periksa.'
                                  : '$ahead pasien di depan Anda · Penjamin ${next.penjamin.label}',
                              style: SehatiTheme.caption
                                  .copyWith(fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],

              // Tagihan & Status Transaksi
              if (latestBill != null) ...[
                const SizedBox(height: 18),
                SectionHeader(
                  title: actionableBills.isNotEmpty
                      ? 'Tagihan perlu perhatian'
                      : 'Status transaksi terakhir',
                  actionLabel: 'Detail →',
                  onAction: () {
                    final target = actionableBills.isNotEmpty
                        ? actionableBills.first
                        : latestBill;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailTagihanScreen(
                          controller: controller,
                          reservasiId: target.reservasiId,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 6),
                Builder(builder: (context) {
                  final b = actionableBills.isNotEmpty
                      ? actionableBills.first
                      : latestBill;
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(14),
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: b.statusBayar == StatusBayar.lunas ||
                                  b.statusBayar == StatusBayar.bpjs
                              ? SehatiColors.successBg
                              : b.statusBayar == StatusBayar.ditolak
                                  ? SehatiColors.errorBg
                                  : SehatiColors.warningBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.receipt_long_rounded,
                          color: b.statusBayar == StatusBayar.lunas ||
                                  b.statusBayar == StatusBayar.bpjs
                              ? SehatiColors.successFg
                              : b.statusBayar == StatusBayar.ditolak
                                  ? SehatiColors.errorFg
                                  : SehatiColors.warningFg,
                        ),
                      ),
                      title: Text(
                        b.nomorTagihan,
                        style: SehatiTheme.bodyStrong,
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            b.statusBayar == StatusBayar.bpjs
                                ? 'Ditanggung BPJS (Rp0)'
                                : 'Total: ${SehatiFormat.rupiah(b.total)}',
                            style: SehatiTheme.caption,
                          ),
                          const SizedBox(height: 5),
                          StatusBadge.pembayaran(b.statusBayar),
                        ],
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailTagihanScreen(
                            controller: controller,
                            reservasiId: b.reservasiId,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],

              const SizedBox(height: 18),
              SectionHeader(
                title: 'Layanan poli',
                actionLabel: 'Lihat semua',
                onAction: () => Navigator.push(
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
              ),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: poliList.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  mainAxisExtent: 120,
                ),
                itemBuilder: (context, i) {
                  final poli = poliList[i];
                  return SehatiFadeSlide(
                    delayMs: 120 + i * 50,
                    child: SehatiPressScale(
                      child: Card(
                        child: InkWell(
                          borderRadius:
                              BorderRadius.circular(SehatiTheme.radiusCard),
                          onTap: () => onStartReservasi(poliId: poli.poliId),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: SehatiColors.softMint,
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: Icon(
                                    _iconForPoli(poli.kodeAntrian),
                                    color: SehatiColors.leafGreen,
                                    size: 20,
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      poli.nama,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: SehatiTheme.bodyStrong,
                                    ),
                                    Text(
                                      'Kode ${poli.kodeAntrian}-001',
                                      style: SehatiTheme.caption
                                          .copyWith(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),

              // Riwayat pemeriksaan terbaru
              if (recentHistory.isNotEmpty) ...[
                const SizedBox(height: 18),
                SectionHeader(
                  title: 'Riwayat pemeriksaan',
                  actionLabel: 'Semua →',
                  onAction: onOpenRiwayat,
                ),
                const SizedBox(height: 6),
                ...recentHistory.map((r) {
                  final poli = controller.poliForReservasi(r);
                  final doc = controller.dokterForReservasi(r);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        leading: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: SehatiColors.softMint,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            r.nomorAntrean,
                            style: SehatiTheme.bodyStrong.copyWith(
                              color: SehatiColors.leafGreen,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        title: Text(poli?.nama ?? '-',
                            style: SehatiTheme.bodyStrong),
                        subtitle: Text(
                          '${doc?.nama ?? '-'} · ${SehatiFormat.dateShort(r.tanggal)}',
                          style: SehatiTheme.caption,
                        ),
                        trailing: StatusBadge.antrean(r.status),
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

              const SizedBox(height: 14),
              const InfoBanner(
                icon: Icons.emergency_outlined,
                text:
                    'Info penting: Klinik buka ${AppConfig.clinicHours} di ${AppConfig.clinicAddress}. Gawat darurat hubungi ${AppConfig.emergencyNumber}.',
              ),
              const SizedBox(height: 12),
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
                    child: Row(
                      children: [
                        const SehatiLogoMark(size: 42),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Tentang Klinik Sehati',
                                  style: SehatiTheme.bodyStrong),
                              Text(
                                'Profil dokter, layanan poli, fasilitas, dan kontak →',
                                style: SehatiTheme.caption,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// P36 · Tentang Klinik Sehati.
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
      appBar: AppBar(title: const Text('Tentang Klinik')),
      body: SingleChildScrollView(
        child: ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SehatiWordmark(iconSize: 40, fontSize: 20),
              const SizedBox(height: 6),
              Text('Klinik keluarga di Solo, Jawa Tengah.',
                  style: SehatiTheme.caption),
              const SizedBox(height: 16),
              Text('Layanan untuk keluarga', style: SehatiTheme.sectionTitle),
              const SizedBox(height: 8),
              ...controller.poliList.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: SehatiColors.softMint,
                        foregroundColor: SehatiColors.leafGreen,
                        child: Text(
                          p.kodeAntrian,
                          style: SehatiTheme.bodyStrong
                              .copyWith(color: SehatiColors.leafGreen),
                        ),
                      ),
                      title: Text(p.nama, style: SehatiTheme.bodyStrong),
                      subtitle: Text(p.deskripsi, style: SehatiTheme.caption),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded,
                          size: 14),
                      onTap: () => onPilihPoli(p.poliId),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Dokter pilihan Anda', style: SehatiTheme.sectionTitle),
              const SizedBox(height: 8),
              ...controller.activeDokterList.map(
                (d) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: SehatiColors.sage,
                        foregroundColor: SehatiColors.forestInk,
                        child: Icon(Icons.person_rounded),
                      ),
                      title: Text(d.nama, style: SehatiTheme.bodyStrong),
                      subtitle: Text(
                        '${controller.poliById(d.poliId)?.nama ?? ''} · ${d.pengalamanTahun} thn pengalaman',
                        style: SehatiTheme.caption,
                      ),
                      trailing: TextButton(
                        onPressed: () =>
                            onPilihPoli(d.poliId, dokterId: d.dokterId),
                        child: const Text('Pilih →'),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Nyaman untuk semua', style: SehatiTheme.sectionTitle),
              const SizedBox(height: 8),
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _FacilityChip('Ruang tunggu nyaman', Icons.chair_outlined),
                  _FacilityChip('Akses kursi roda', Icons.accessible_rounded),
                  _FacilityChip(
                      'Apotek & parkir luas', Icons.local_pharmacy_outlined),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Kunjungi kami',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w600)),
                      SizedBox(height: 10),
                      KeyValueRow(
                          label: 'Alamat', value: AppConfig.clinicAddress),
                      KeyValueRow(
                          label: 'Jam buka', value: AppConfig.clinicHours),
                      KeyValueRow(
                          label: 'Telepon', value: AppConfig.clinicPhone),
                      SizedBox(height: 10),
                      InfoBanner(
                        icon: Icons.info_outline_rounded,
                        text:
                            'Jadwal praktik pagi 08.00–12.00 dan siang 13.00–17.00. Kondisi darurat hubungi 119.',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FacilityChip extends StatelessWidget {
  const _FacilityChip(this.label, this.icon);

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: SehatiColors.softMint,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: SehatiColors.leafGreen),
          const SizedBox(width: 6),
          Text(
            label,
            style: SehatiTheme.label
                .copyWith(fontSize: 12.5, color: SehatiColors.forestInk),
          ),
        ],
      ),
    );
  }
}
