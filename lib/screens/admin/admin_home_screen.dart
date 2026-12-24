import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../models/klinik_models.dart';
import '../../services/formatters.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_motion.dart';
import '../../widgets/sehati_widgets.dart';
import 'admin_master_screens.dart';
import 'admin_pasien_screens.dart';
import 'admin_pembayaran_obat.dart';
import 'admin_profil_screen.dart';
import 'admin_reservasi_antrean.dart';

/// A02 · Dashboard Admin lengkap: jumlah pasien, dokter, jadwal, reservasi
/// per status, dan transaksi per status.
class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({
    super.key,
    required this.controller,
    required this.onSwitchTab,
  });

  final KlinikController controller;
  final void Function(int tab) onSwitchTab;

  @override
  Widget build(BuildContext context) {
    final user = controller.currentUser;
    final totalPasien = controller.totalPasien;
    final totalDokter = controller.totalDokter;
    final dokterAktif = controller.totalDokterAktif;
    final totalReservasi = controller.totalReservasi;
    final terdaftar = controller.countByStatus(AntreanStatus.terdaftar);
    final dipanggil = controller.countByStatus(AntreanStatus.dipanggil);
    final selesai = controller.countByStatus(AntreanStatus.selesai);

    final belumBayar = controller.countTagihanByStatus(StatusBayar.belumDibayar);
    final menungguBayar =
        controller.countTagihanByStatus(StatusBayar.menungguPembayaran);
    final menungguVerif =
        controller.countTagihanByStatus(StatusBayar.menungguVerifikasi);
    final ditolak = controller.countTagihanByStatus(StatusBayar.ditolak);
    final lunas = controller.countTagihanByStatus(StatusBayar.lunas);
    final bpjs = controller.countTagihanByStatus(StatusBayar.bpjs);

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
                        Text('ADMIN KLINIK', style: SehatiTheme.eyebrow),
                        const SizedBox(height: 2),
                        Text(
                          '${SehatiFormat.greetingByHour()}, ${SehatiFormat.firstName(user?.nama ?? 'Admin')}',
                          style: SehatiTheme.pageTitle.copyWith(fontSize: 22),
                        ),
                        Text(
                          SehatiFormat.dayDateLong(DateTime.now()),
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

              // Baris 1: Jumlah Master Utama (Pasien, Dokter, Reservasi, Pendapatan)
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                mainAxisExtent: 128,
                children: [
                  MetricCard(
                    label: 'Jumlah pasien',
                    value: '$totalPasien',
                    subtitle: 'Terdaftar di klinik',
                    icon: Icons.groups_outlined,
                    foreground: SehatiColors.forestInk,
                    background: SehatiColors.warmWhite,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminPasienScreen(controller: controller),
                      ),
                    ),
                  ),
                  MetricCard(
                    label: 'Jumlah dokter',
                    value: '$totalDokter',
                    subtitle: '$dokterAktif aktif praktik',
                    icon: Icons.medical_services_outlined,
                    foreground: SehatiColors.leafGreen,
                    background: SehatiColors.softMint,
                    onTap: () => onSwitchTab(1),
                  ),
                  MetricCard(
                    label: 'Total reservasi',
                    value: '$totalReservasi',
                    subtitle: '${controller.totalJadwal} jadwal praktik',
                    icon: Icons.assignment_rounded,
                    foreground: SehatiColors.infoFg,
                    background: SehatiColors.infoBg,
                    onTap: () => onSwitchTab(3),
                  ),
                  MetricCard(
                    label: 'Pendapatan lunas',
                    value: SehatiFormat.rupiah(controller.totalPendapatanLunas),
                    subtitle: '$lunas transaksi lunas',
                    icon: Icons.account_balance_wallet_outlined,
                    foreground: SehatiColors.successFg,
                    background: SehatiColors.successBg,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminTransaksiScreen(controller: controller),
                      ),
                    ),
                  ),
                ],
              ),

              if (menungguVerif > 0 || menungguBayar > 0) ...[
                const SizedBox(height: 14),
                Card(
                  color: SehatiColors.warningBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
                    side: BorderSide(
                      color: SehatiColors.warningFg.withValues(alpha: 0.25),
                    ),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.priority_high_rounded,
                        color: SehatiColors.warningFg),
                    title: Text(
                      'Perlu tindakan pembayaran',
                      style: SehatiTheme.bodyStrong
                          .copyWith(color: SehatiColors.warningFg),
                    ),
                    subtitle: Text(
                      '$menungguVerif verifikasi QRIS · $menungguBayar tunai menunggu konfirmasi',
                      style: SehatiTheme.caption
                          .copyWith(color: SehatiColors.warningFg),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded,
                        color: SehatiColors.warningFg),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminTransaksiScreen(controller: controller),
                      ),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 18),
              // Ringkasan Reservasi per Status
              SehatiFadeSlide(
                delayMs: 110,
                child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        title: 'Reservasi per status',
                        actionLabel: 'Antrean →',
                        onAction: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                AdminAntreanScreen(controller: controller),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      _StatusBarRow(
                        label: 'Terdaftar',
                        count: terdaftar,
                        total: totalReservasi,
                        color: SehatiColors.infoFg,
                        bg: SehatiColors.infoBg,
                      ),
                      const SizedBox(height: 10),
                      _StatusBarRow(
                        label: 'Dipanggil',
                        count: dipanggil,
                        total: totalReservasi,
                        color: SehatiColors.warningFg,
                        bg: SehatiColors.warningBg,
                      ),
                      const SizedBox(height: 10),
                      _StatusBarRow(
                        label: 'Selesai',
                        count: selesai,
                        total: totalReservasi,
                        color: SehatiColors.successFg,
                        bg: SehatiColors.successBg,
                      ),
                    ],
                  ),
                ),
              ),
              ),

              const SizedBox(height: 14),
              // Ringkasan Transaksi per Status (#4!)
              SehatiFadeSlide(
                delayMs: 180,
                child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        title: 'Transaksi per status',
                        actionLabel: 'Lihat →',
                        onAction: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                AdminTransaksiScreen(controller: controller),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          StatusBadge.warning('Belum dibayar: $belumBayar'),
                          StatusBadge.warning('Tunai: $menungguBayar'),
                          StatusBadge.info('Verifikasi: $menungguVerif'),
                          StatusBadge.error('Ditolak: $ditolak'),
                          StatusBadge.success('Lunas: $lunas'),
                          StatusBadge.success('BPJS: $bpjs'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              ),

              const SizedBox(height: 18),
              SectionHeader(
                title: 'Akses cepat',
                actionLabel: 'Laporan →',
                onAction: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AdminLaporanScreen(controller: controller),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                mainAxisExtent: 76,
                children: [
                  _QuickActionTile(
                    icon: Icons.queue_rounded,
                    label: 'Antrean',
                    caption: 'Panggil & selesaikan',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminAntreanScreen(controller: controller),
                      ),
                    ),
                  ),
                  _QuickActionTile(
                    icon: Icons.receipt_long_rounded,
                    label: 'Pembayaran',
                    caption: '${controller.totalTagihan} transaksi',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminTransaksiScreen(controller: controller),
                      ),
                    ),
                  ),
                  _QuickActionTile(
                    icon: Icons.groups_outlined,
                    label: 'Data pasien',
                    caption: '$totalPasien pasien',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminPasienScreen(controller: controller),
                      ),
                    ),
                  ),
                  _QuickActionTile(
                    icon: Icons.local_hospital_outlined,
                    label: 'Data poli',
                    caption: '${controller.poliList.length} poli referensi',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminPoliScreen(controller: controller),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.caption,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String caption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: SehatiColors.softMint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: SehatiColors.leafGreen),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: SehatiTheme.bodyStrong.copyWith(fontSize: 13.5),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      caption,
                      style: SehatiTheme.caption.copyWith(fontSize: 11.5),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBarRow extends StatelessWidget {
  const _StatusBarRow({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
    required this.bg,
  });

  final String label;
  final int count;
  final int total;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : count / total;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: SehatiTheme.label),
            Text(
              '$count (${(ratio * 100).round()}%)',
              style: SehatiTheme.bodyStrong
                  .copyWith(color: color, fontSize: 13.5),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: ratio),
            duration: const Duration(milliseconds: 620),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 9,
              backgroundColor: bg,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

/// A15 · Menu lengkap Admin (tab Lainnya).
class AdminMenuScreen extends StatelessWidget {
  const AdminMenuScreen({
    super.key,
    required this.controller,
    required this.onSwitchTab,
  });

  final KlinikController controller;
  final void Function(int tab) onSwitchTab;

  @override
  Widget build(BuildContext context) {
    final user = controller.currentUser;
    return SingleChildScrollView(
      child: ResponsiveBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(user?.nama ?? 'Admin', style: SehatiTheme.sectionTitle),
            Text('Admin Klinik Sehati · ${controller.storageModeLabel}',
                style: SehatiTheme.caption),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  SehatiMenuTile(
                    icon: Icons.dashboard_outlined,
                    title: 'Dasbor ringkasan',
                    onTap: () => onSwitchTab(0),
                  ),
                  const Divider(),
                  SehatiMenuTile(
                    icon: Icons.groups_outlined,
                    title: 'Data pasien',
                    subtitle: '${controller.totalPasien} pasien terdaftar',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminPasienScreen(controller: controller),
                      ),
                    ),
                  ),
                  const Divider(),
                  SehatiMenuTile(
                    icon: Icons.medical_services_outlined,
                    title: 'Data dokter (CRUD)',
                    subtitle: '${controller.totalDokter} dokter',
                    onTap: () => onSwitchTab(1),
                  ),
                  const Divider(),
                  SehatiMenuTile(
                    icon: Icons.calendar_month_outlined,
                    title: 'Jadwal praktik (CRUD)',
                    subtitle: '${controller.totalJadwal} jadwal',
                    onTap: () => onSwitchTab(2),
                  ),
                  const Divider(),
                  SehatiMenuTile(
                    icon: Icons.local_hospital_outlined,
                    title: 'Data poli (Referensi)',
                    subtitle: '${controller.poliList.length} poli',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminPoliScreen(controller: controller),
                      ),
                    ),
                  ),
                  const Divider(),
                  SehatiMenuTile(
                    icon: Icons.queue_rounded,
                    title: 'Antrean admin',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminAntreanScreen(controller: controller),
                      ),
                    ),
                  ),
                  const Divider(),
                  SehatiMenuTile(
                    icon: Icons.receipt_long_rounded,
                    title: 'Daftar transaksi & obat',
                    trailingBadge: controller.pendingVerificationCount > 0
                        ? StatusBadge.warning(
                            '${controller.pendingVerificationCount}')
                        : null,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminTransaksiScreen(controller: controller),
                      ),
                    ),
                  ),
                  const Divider(),
                  SehatiMenuTile(
                    icon: Icons.bar_chart_rounded,
                    title: 'Laporan per poli',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminLaporanScreen(controller: controller),
                      ),
                    ),
                  ),
                  const Divider(),
                  SehatiMenuTile(
                    icon: Icons.person_outline_rounded,
                    title: 'Profil admin & SQLite',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminProfilScreen(controller: controller),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: SehatiColors.errorFg,
                side: const BorderSide(color: SehatiColors.errorFg),
              ),
              onPressed: () async {
                final ok = await showSehatiConfirmDialog(
                  context: context,
                  title: 'Keluar dari akun Admin?',
                  message:
                      'Anda perlu login kembali untuk mengelola Klinik Sehati.',
                  confirmLabel: 'Keluar',
                  destructive: true,
                );
                if (ok) await controller.logout();
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Keluar'),
            ),
          ],
        ),
      ),
    );
  }
}

/// A19 · Notifikasi admin (semua item interaktif & menavigasi ke tujuan!).
class AdminNotifikasiScreen extends StatelessWidget {
  const AdminNotifikasiScreen({super.key, required this.controller});

  final KlinikController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final pendingQris = controller.tagihanList
            .where((t) => t.statusBayar == StatusBayar.menungguVerifikasi)
            .toList();
        final pendingCash = controller.tagihanList
            .where((t) => t.statusBayar == StatusBayar.menungguPembayaran)
            .toList();
        final recentRes = controller.reservasiList.take(6).toList();

        return Scaffold(
          appBar: AppBar(title: const Text('Notifikasi')),
          body: SingleChildScrollView(
            child: ResponsiveBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('AKTIVITAS KLINIK', style: SehatiTheme.eyebrow),
                  const SizedBox(height: 10),
                  if (pendingQris.isEmpty &&
                      pendingCash.isEmpty &&
                      recentRes.isEmpty)
                    const EmptyStateView(
                      icon: Icons.notifications_none_rounded,
                      title: 'Belum ada notifikasi',
                      message: 'Aktivitas reservasi dan pembayaran akan tampil di sini.',
                    ),
                  ...pendingQris.map(
                    (t) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        color: SehatiColors.infoBg,
                        child: ListTile(
                          leading: const Icon(Icons.qr_code_2_rounded,
                              color: SehatiColors.infoFg),
                          title: Text('Verifikasi bukti QRIS',
                              style: SehatiTheme.bodyStrong),
                          subtitle: Text(
                            '${t.nomorTagihan} · ${SehatiFormat.rupiah(t.total)}',
                            style: SehatiTheme.caption,
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AdminTransaksiScreen(
                                controller: controller,
                                focusTagihanId: t.tagihanId,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  ...pendingCash.map(
                    (t) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        color: SehatiColors.warningBg,
                        child: ListTile(
                          leading: const Icon(Icons.payments_outlined,
                              color: SehatiColors.warningFg),
                          title: Text('Menunggu pembayaran tunai',
                              style: SehatiTheme.bodyStrong),
                          subtitle: Text(
                            '${t.nomorTagihan} · ${SehatiFormat.rupiah(t.total)}',
                            style: SehatiTheme.caption,
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AdminTransaksiScreen(
                                controller: controller,
                                focusTagihanId: t.tagihanId,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  ...recentRes.map((r) {
                    final pasien = controller.pasienById(r.pasienId);
                    final poli = controller.poliForReservasi(r);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: SehatiColors.softMint,
                            foregroundColor: SehatiColors.leafGreen,
                            child: Text(r.nomorAntrean.split('-').first),
                          ),
                          title: Text(
                            '${r.nomorAntrean} · ${pasien?.nama ?? '-'}',
                            style: SehatiTheme.bodyStrong.copyWith(fontSize: 14),
                          ),
                          subtitle: Text(
                            '${poli?.nama ?? '-'} · ${SehatiFormat.dateCompact(r.tanggal)} · ${r.jam}',
                            style: SehatiTheme.caption,
                          ),
                          trailing: StatusBadge.antrean(r.status),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AdminDetailReservasiScreen(
                                controller: controller,
                                reservasiId: r.reservasiId,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A13 · Laporan rekap kunjungan per poli & transaksi.
class AdminLaporanScreen extends StatelessWidget {
  const AdminLaporanScreen({super.key, required this.controller});

  final KlinikController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final total = controller.totalReservasi;
        return Scaffold(
          appBar: AppBar(title: const Text('Laporan')),
          body: SingleChildScrollView(
            child: ResponsiveBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Rekap layanan Klinik Sehati',
                      style: SehatiTheme.pageTitle),
                  Text('Ringkasan real-time dari database SQLite.',
                      style: SehatiTheme.caption),
                  const SizedBox(height: 16),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    mainAxisExtent: 112,
                    children: [
                      MetricCard(
                        label: 'Total kunjungan',
                        value: '$total',
                        icon: Icons.people_outline_rounded,
                        foreground: SehatiColors.leafGreen,
                        background: SehatiColors.softMint,
                      ),
                      MetricCard(
                        label: 'Pembayaran lunas',
                        value:
                            SehatiFormat.rupiah(controller.totalPendapatanLunas),
                        icon: Icons.account_balance_wallet_outlined,
                        foreground: SehatiColors.infoFg,
                        background: SehatiColors.infoBg,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text('Rincian per poli', style: SehatiTheme.sectionTitle),
                  const SizedBox(height: 8),
                  ...controller.poliList.map((poli) {
                    final kunjungan =
                        controller.countReservasiForPoli(poli.poliId);
                    final umum = controller.countReservasiForPoliPenjamin(
                        poli.poliId, PenjaminType.umum);
                    final bpjs = controller.countReservasiForPoliPenjamin(
                        poli.poliId, PenjaminType.bpjs);
                    final selesai =
                        controller.countReservasiForPoliSelesai(poli.poliId);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(poli.nama,
                                      style: SehatiTheme.sectionTitle),
                                  StatusBadge.info('Kode ${poli.kodeAntrian}'),
                                ],
                              ),
                              const Divider(height: 18),
                              KeyValueRow(
                                  label: 'Kunjungan', value: '$kunjungan'),
                              KeyValueRow(label: 'Umum', value: '$umum'),
                              KeyValueRow(label: 'BPJS', value: '$bpjs'),
                              KeyValueRow(
                                label: 'Selesai',
                                value: '$selesai',
                                strong: true,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
