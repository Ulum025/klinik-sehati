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

/// A02 · Dasbor Admin persis Figma (`Admin / 02 / Dasbor admin`, node 2111:8337).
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
              // Kartu sapaan admin dengan foto profil Rani asli dari Figma
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ADMIN KLINIK',
                              style: SehatiTheme.eyebrow.copyWith(fontSize: 11.5),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${SehatiFormat.greetingByHour()}, ${SehatiFormat.firstName(user?.nama ?? 'Rani')}',
                              style: SehatiTheme.pageTitle.copyWith(
                                fontSize: 21,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              SehatiFormat.dayDateLong(DateTime.now()),
                              style: SehatiTheme.caption.copyWith(
                                color: SehatiColors.forestInk,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      InkWell(
                        borderRadius: BorderRadius.circular(99),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                AdminProfilScreen(controller: controller),
                          ),
                        ),
                        child: SehatiUserAvatar(
                          nama: user?.nama ?? 'Rani',
                          size: 54,
                          isAdmin: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 2x2 KPI tiles persis Figma (Reservasi solid hijau, Terdaftar biru, Dipanggil kuning, Selesai mint)
              Row(
                children: [
                  Expanded(
                    child: _AdminKpiTile(
                      label: 'Reservasi',
                      value: '$totalReservasi',
                      background: SehatiColors.leafGreen,
                      foreground: SehatiColors.warmWhite,
                      borderColor: SehatiColors.leafGreen,
                      onTap: () => onSwitchTab(3),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _AdminKpiTile(
                      label: 'Terdaftar',
                      value: '$terdaftar',
                      background: SehatiColors.infoBg,
                      foreground: SehatiColors.infoFg,
                      borderColor: SehatiColors.sageBorder,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              AdminAntreanScreen(controller: controller),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _AdminKpiTile(
                      label: 'Dipanggil',
                      value: '$dipanggil',
                      background: SehatiColors.warningBg,
                      foreground: SehatiColors.warningFg,
                      borderColor: SehatiColors.sageBorder,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              AdminAntreanScreen(controller: controller),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _AdminKpiTile(
                      label: 'Selesai',
                      value: '$selesai',
                      background: SehatiColors.softMint,
                      foreground: SehatiColors.leafGreen,
                      borderColor: SehatiColors.sageBorder,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              AdminAntreanScreen(controller: controller),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Diagram donat Status reservasi persis Figma (node 2121:1146)
              SehatiFadeSlide(
                delayMs: 80,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Status reservasi',
                              style: SehatiTheme.sectionTitle,
                            ),
                            InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      AdminLaporanScreen(controller: controller),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 4, vertical: 4),
                                child: Text(
                                  'Laporan →',
                                  style: SehatiTheme.label.copyWith(
                                    fontSize: 13,
                                    color: SehatiColors.forestInk,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$totalReservasi reservasi tercatat',
                          style: SehatiTheme.caption.copyWith(
                            color: SehatiColors.forestInk,
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SehatiStatusDonutChart(
                          terdaftar: terdaftar,
                          dipanggil: dipanggil,
                          selesai: selesai,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Grid 2 kolom "Kelola klinik" tepat di bawah donat persis Figma
              Text('Kelola klinik', style: SehatiTheme.sectionTitle),
              const SizedBox(height: 10),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 14,
                mainAxisExtent: 84,
                children: [
                  _KelolaTile(
                    icon: Icons.person_outline_rounded,
                    label: 'Data pasien',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminPasienScreen(controller: controller),
                      ),
                    ),
                  ),
                  _KelolaTile(
                    icon: Icons.medical_services_outlined,
                    label: 'Data dokter',
                    onTap: () => onSwitchTab(1),
                  ),
                  _KelolaTile(
                    icon: Icons.calendar_today_outlined,
                    label: 'Jadwal praktik',
                    onTap: () => onSwitchTab(2),
                  ),
                  _KelolaTile(
                    icon: Icons.local_hospital_outlined,
                    label: 'Data poli',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminPoliScreen(controller: controller),
                      ),
                    ),
                  ),
                  _KelolaTile(
                    icon: Icons.access_time_rounded,
                    label: 'Data reservasi',
                    onTap: () => onSwitchTab(3),
                  ),
                  _KelolaTile(
                    icon: Icons.receipt_long_outlined,
                    label: 'Pembayaran',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminTransaksiScreen(controller: controller),
                      ),
                    ),
                  ),
                  _KelolaTile(
                    icon: Icons.queue_rounded,
                    label: 'Antrean',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminAntreanScreen(controller: controller),
                      ),
                    ),
                  ),
                  _KelolaTile(
                    icon: Icons.history_rounded,
                    label: 'Laporan',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminLaporanScreen(controller: controller),
                      ),
                    ),
                  ),
                  _KelolaTile(
                    icon: Icons.manage_accounts_outlined,
                    label: 'Profil',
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
              const SizedBox(height: 16),

              // Ringkasan jumlah Pasien, Dokter, Jadwal & Transaksi per status
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        title: 'Ringkasan klinik & transaksi',
                        actionLabel: 'Transaksi →',
                        onAction: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                AdminTransaksiScreen(controller: controller),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      KeyValueRow(
                        label: 'Jumlah pasien / dokter',
                        value: '$totalPasien pasien · $totalDokter dokter',
                      ),
                      KeyValueRow(
                        label: 'Pendapatan lunas',
                        value:
                            SehatiFormat.rupiah(controller.totalPendapatanLunas),
                        strong: true,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          StatusBadge.warning('Belum: $belumBayar'),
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
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminKpiTile extends StatelessWidget {
  const _AdminKpiTile({
    required this.label,
    required this.value,
    required this.background,
    required this.foreground,
    required this.borderColor,
    required this.onTap,
  });

  final String label;
  final String value;
  final Color background;
  final Color foreground;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SehatiPressScale(
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
        child: InkWell(
          borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
          onTap: onTap,
          child: Container(
            height: 78,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
              border: Border.all(color: borderColor, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SehatiTheme.label.copyWith(
                    color: foreground,
                    fontSize: 12.5,
                  ),
                ),
                SehatiAnimatedCount(
                  text: value,
                  style: SehatiTheme.pageTitle.copyWith(
                    color: foreground,
                    fontSize: 24,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _KelolaTile extends StatelessWidget {
  const _KelolaTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SehatiPressScale(
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 24, color: SehatiColors.leafGreen),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SehatiTheme.bodyStrong.copyWith(
                  fontSize: 13.5,
                  color: SehatiColors.forestInk,
                ),
              ),
            ],
          ),
        ),
      ),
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
            Text('Kelola klinik', style: SehatiTheme.pageTitle),
            Text(
              '${user?.nama ?? 'Admin'} · ${controller.storageModeLabel}',
              style: SehatiTheme.caption,
            ),
            const SizedBox(height: 14),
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

/// A19 · Notifikasi admin.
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
                        Text('Notifikasi', style: SehatiTheme.pageTitle),
                        const SizedBox(height: 4),
                        Text('AKTIVITAS KLINIK', style: SehatiTheme.eyebrow),
                        const SizedBox(height: 12),
                        if (pendingQris.isEmpty &&
                            pendingCash.isEmpty &&
                            recentRes.isEmpty)
                          const EmptyStateView(
                            icon: Icons.notifications_none_rounded,
                            title: 'Belum ada notifikasi',
                            message:
                                'Aktivitas reservasi dan pembayaran akan tampil di sini.',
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
                                trailing:
                                    const Icon(Icons.chevron_right_rounded),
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
                                trailing:
                                    const Icon(Icons.chevron_right_rounded),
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
                                  style: SehatiTheme.bodyStrong
                                      .copyWith(fontSize: 14),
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
              ),
            ],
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
                        Text('Laporan', style: SehatiTheme.pageTitle),
                        Text('Ringkasan real-time dari database SQLite.',
                            style: SehatiTheme.caption),
                        const SizedBox(height: 16),
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          mainAxisExtent: 92,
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
                              value: SehatiFormat.rupiah(
                                  controller.totalPendapatanLunas),
                              icon: Icons.account_balance_wallet_outlined,
                              foreground: SehatiColors.infoFg,
                              background: SehatiColors.infoBg,
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text('Rincian per poli',
                            style: SehatiTheme.sectionTitle),
                        const SizedBox(height: 8),
                        ...controller.poliList.map((p) {
                          final list = controller.reservasiList.where((r) {
                            final rp = controller.poliForReservasi(r);
                            return rp?.poliId == p.poliId;
                          }).toList();
                          final umum = list
                              .where((r) => r.penjamin == PenjaminType.umum)
                              .length;
                          final bpjs = list
                              .where((r) => r.penjamin == PenjaminType.bpjs)
                              .length;
                          final done = list
                              .where((r) => r.status == AntreanStatus.selesai)
                              .length;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        SehatiPoliIcon(
                                          kodeAntrian: p.kodeAntrian,
                                          size: 22,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(p.nama,
                                              style: SehatiTheme.bodyStrong),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    KeyValueRow(
                                        label: 'Total kunjungan',
                                        value: '${list.length}'),
                                    KeyValueRow(
                                        label: 'Umum / BPJS',
                                        value: '$umum / $bpjs'),
                                    KeyValueRow(
                                        label: 'Selesai', value: '$done'),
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
              ),
            ],
          ),
        );
      },
    );
  }
}
