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

/// A02 · Dasbor Admin dengan KPI terpusat, animasi scroll-reveal,
/// diagram donat interaktif, dan ringkasan klinik & transaksi terhubung.
class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({
    super.key,
    required this.controller,
    required this.onSwitchTab,
    required this.onOpenReservasiStatus,
  });

  final KlinikController controller;
  final void Function(int tab) onSwitchTab;
  final ValueChanged<AntreanStatus?> onOpenReservasiStatus;

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _summaryReplay = 0;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final onSwitchTab = widget.onSwitchTab;
    final onOpenReservasiStatus = widget.onOpenReservasiStatus;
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

    void openTransaksi([StatusBayar? initialFilter]) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AdminTransaksiScreen(
            controller: controller,
            initialFilter: initialFilter,
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: SehatiColors.leafGreen,
      onRefresh: controller.refreshFromDb,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Kartu sapaan admin
              SehatiFadeSlide(
                child: Container(
                  decoration: sehatiCardDecoration(),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ADMIN KLINIK',
                              style:
                                  SehatiTheme.eyebrow.copyWith(fontSize: 11.5),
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
                                color: SehatiColors.slateGreen,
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
                          fotoPath: user?.fotoPath,
                          size: 56,
                          isAdmin: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 2x2 KPI tiles — angka tepat di tengah secara horizontal & vertikal
              SehatiFadeSlide(
                delayMs: 60,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _AdminKpiTile(
                            label: 'Total reservasi',
                            value: '$totalReservasi',
                            background: SehatiColors.leafGreen,
                            foreground: SehatiColors.warmWhite,
                            borderColor: SehatiColors.leafGreen,
                            onTap: () => onOpenReservasiStatus(null),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _AdminKpiTile(
                            label: 'Terdaftar',
                            value: '$terdaftar',
                            background: SehatiColors.infoBg,
                            foreground: SehatiColors.infoFg,
                            borderColor:
                                SehatiColors.infoFg.withValues(alpha: 0.22),
                            onTap: () =>
                                onOpenReservasiStatus(AntreanStatus.terdaftar),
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
                            borderColor:
                                SehatiColors.warningFg.withValues(alpha: 0.25),
                            onTap: () =>
                                onOpenReservasiStatus(AntreanStatus.dipanggil),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _AdminKpiTile(
                            label: 'Selesai',
                            value: '$selesai',
                            background: SehatiColors.softMint,
                            foreground: SehatiColors.leafGreen,
                            borderColor:
                                SehatiColors.leafGreen.withValues(alpha: 0.22),
                            onTap: () =>
                                onOpenReservasiStatus(AntreanStatus.selesai),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Ringkasan klinik & transaksi interaktif (diposisikan jelas & modern)
              SehatiScrollReveal(
                delayMs: 40,
                onRevealed: () {
                  if (mounted && _summaryReplay == 0) {
                    setState(() => _summaryReplay = 1);
                  }
                },
                child: Container(
                  decoration: sehatiCardDecoration(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(
                        title: 'Ringkasan klinik & transaksi',
                        actionLabel: 'Transaksi →',
                        onAction: () => openTransaksi(),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _MiniSummaryTile(
                              icon: Icons.groups_outlined,
                              label: 'Pasien',
                              value: '$totalPasien',
                              replayKey: _summaryReplay,
                              accent: SehatiColors.leafGreen,
                              bg: SehatiColors.softMint,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      AdminPasienScreen(controller: controller),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _MiniSummaryTile(
                              icon: Icons.medical_services_outlined,
                              label: 'Dokter',
                              value: '$totalDokter',
                              replayKey: _summaryReplay,
                              accent: SehatiColors.infoFg,
                              bg: SehatiColors.infoBg,
                              onTap: () => onSwitchTab(1),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Material(
                        color: SehatiColors.ivory,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => openTransaksi(StatusBayar.lunas),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border:
                                  Border.all(color: SehatiColors.cardBorder),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: SehatiColors.softMint,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.account_balance_wallet_outlined,
                                    color: SehatiColors.leafGreen,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Pendapatan lunas',
                                        style: SehatiTheme.caption
                                            .copyWith(fontSize: 12),
                                      ),
                                      SehatiAnimatedCount(
                                        text: SehatiFormat.rupiah(
                                            controller.totalPendapatanLunas),
                                        replayKey: _summaryReplay,
                                        style: SehatiTheme.sectionTitle
                                            .copyWith(
                                          color: SehatiColors.leafGreen,
                                          fontSize: 19,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded,
                                    color: SehatiColors.leafGreen),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Ketuk status untuk membuka transaksi terkait',
                        style: SehatiTheme.caption.copyWith(fontSize: 11.5),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _ClickableStatusChip(
                            badge: StatusBadge.warning('Belum: $belumBayar'),
                            onTap: () => openTransaksi(StatusBayar.belumDibayar),
                          ),
                          _ClickableStatusChip(
                            badge: StatusBadge.warning('Tunai: $menungguBayar'),
                            onTap: () =>
                                openTransaksi(StatusBayar.menungguPembayaran),
                          ),
                          _ClickableStatusChip(
                            badge: StatusBadge.info('Verifikasi: $menungguVerif'),
                            onTap: () =>
                                openTransaksi(StatusBayar.menungguVerifikasi),
                          ),
                          _ClickableStatusChip(
                            badge: StatusBadge.error('Ditolak: $ditolak'),
                            onTap: () => openTransaksi(StatusBayar.ditolak),
                          ),
                          _ClickableStatusChip(
                            badge: StatusBadge.success('Lunas: $lunas'),
                            onTap: () => openTransaksi(StatusBayar.lunas),
                          ),
                          _ClickableStatusChip(
                            badge: StatusBadge.success('BPJS: $bpjs'),
                            onTap: () => openTransaksi(StatusBayar.bpjs),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Diagram donat Status reservasi — total di tengah & tiap kategori bisa diklik!
              SehatiScrollReveal(
                delayMs: 60,
                child: Container(
                  decoration: sehatiCardDecoration(),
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
                                  horizontal: 6, vertical: 4),
                              child: Text(
                                'Laporan →',
                                style: SehatiTheme.label.copyWith(
                                  fontSize: 13,
                                  color: SehatiColors.leafGreen,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Ketuk kategori untuk menyaring daftar reservasi.',
                        style: SehatiTheme.caption.copyWith(fontSize: 12),
                      ),
                      const SizedBox(height: 16),
                      SehatiStatusDonutChart(
                        terdaftar: terdaftar,
                        dipanggil: dipanggil,
                        selesai: selesai,
                        onSelectStatus: (status) =>
                            onOpenReservasiStatus(status),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Grid 2 kolom "Kelola klinik"
              SehatiScrollReveal(
                delayMs: 80,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Kelola klinik', style: SehatiTheme.sectionTitle),
                    const SizedBox(height: 10),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      mainAxisExtent: 86,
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
                          onTap: () => onOpenReservasiStatus(null),
                        ),
                        _KelolaTile(
                          icon: Icons.receipt_long_outlined,
                          label: 'Transaksi & obat',
                          onTap: () => openTransaksi(),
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
                          icon: Icons.bar_chart_rounded,
                          label: 'Laporan',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  AdminLaporanScreen(controller: controller),
                            ),
                          ),
                        ),
                      ],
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
            height: 92,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
              border: Border.all(color: borderColor, width: 1),
              boxShadow: const [
                BoxShadow(
                  color: SehatiColors.cardShadow,
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: SehatiTheme.label.copyWith(
                    color: foreground.withValues(alpha: 0.92),
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 4),
                SehatiAnimatedCount(
                  text: value,
                  textAlign: TextAlign.center,
                  style: SehatiTheme.pageTitle.copyWith(
                    color: foreground,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    height: 1.05,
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

class _MiniSummaryTile extends StatelessWidget {
  const _MiniSummaryTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.replayKey,
    required this.accent,
    required this.bg,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final int replayKey;
  final Color accent;
  final Color bg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg.withValues(alpha: 0.65),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: SehatiColors.warmWhite,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 19, color: accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: SehatiTheme.caption.copyWith(
                        fontSize: 11.5,
                        color: accent,
                      ),
                    ),
                    SehatiAnimatedCount(
                      text: value,
                      replayKey: replayKey,
                      style: SehatiTheme.sectionTitle.copyWith(
                        color: SehatiColors.forestInk,
                        fontSize: 20,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 18, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClickableStatusChip extends StatelessWidget {
  const _ClickableStatusChip({required this.badge, required this.onTap});

  final Widget badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: badge,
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
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: SehatiColors.softMint,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 20, color: SehatiColors.leafGreen),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SehatiTheme.bodyStrong.copyWith(
                  fontSize: 13,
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
            Text(user?.nama ?? 'Admin', style: SehatiTheme.caption),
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
                    title: 'Data dokter',
                    subtitle: '${controller.totalDokter} dokter',
                    onTap: () => onSwitchTab(1),
                  ),
                  const Divider(),
                  SehatiMenuTile(
                    icon: Icons.calendar_month_outlined,
                    title: 'Jadwal praktik',
                    subtitle: '${controller.totalJadwal} jadwal',
                    onTap: () => onSwitchTab(2),
                  ),
                  const Divider(),
                  SehatiMenuTile(
                    icon: Icons.local_hospital_outlined,
                    title: 'Data poli',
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
                    title: 'Profil admin',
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
        final notifs = controller.myNotifikasi;
        final unread = controller.unreadNotifikasiCount;
        final pendingQris = controller.tagihanList
            .where((t) => t.statusBayar == StatusBayar.menungguVerifikasi)
            .length;
        final pendingCash = controller.tagihanList
            .where((t) => t.statusBayar == StatusBayar.menungguPembayaran)
            .length;

        String relativeTime(DateTime dt) {
          final diff = DateTime.now().difference(dt);
          if (diff.inSeconds < 60) return 'Baru saja';
          if (diff.inMinutes < 60) return '${diff.inMinutes} mnt lalu';
          if (diff.inHours < 24) return '${diff.inHours} jam lalu';
          return SehatiFormat.dateShort(dt);
        }

        (IconData, Color, Color) styleFor(String tipe) => switch (tipe) {
              'qris' => (
                  Icons.qr_code_2_rounded,
                  SehatiColors.warningFg,
                  SehatiColors.warningBg,
                ),
              'tunai' => (
                  Icons.payments_outlined,
                  SehatiColors.warningFg,
                  SehatiColors.warningBg,
                ),
              'profil' => (
                  Icons.person_outline_rounded,
                  SehatiColors.infoFg,
                  SehatiColors.infoBg,
                ),
              'ulasan' => (
                  Icons.star_rounded,
                  const Color(0xFF8C5B00),
                  const Color(0xFFFFF5DC),
                ),
              _ => (
                  Icons.assignment_outlined,
                  SehatiColors.leafGreen,
                  SehatiColors.softMint,
                ),
            };

        return Scaffold(
          backgroundColor: SehatiColors.ivory,
          body: Column(
            children: [
              SehatiAppHeader(
                onBack: () => Navigator.pop(context),
                trailingActionLabel: unread > 0 ? 'Tandai dibaca' : null,
                onTrailingAction: unread > 0
                    ? () async {
                        await controller.markAllNotifikasiRead();
                        if (!context.mounted) return;
                        showSehatiSnackBar(
                          context,
                          'Semua notifikasi ditandai sudah dibaca.',
                        );
                      }
                    : null,
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: ResponsiveBody(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text('Notifikasi',
                                  style: SehatiTheme.pageTitle),
                            ),
                            if (unread > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFDECEC),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '$unread baru',
                                  style: SehatiTheme.caption.copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFFD93025),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Pembaruan reservasi, pasien, dan pembayaran.',
                          style: SehatiTheme.caption,
                        ),
                        const SizedBox(height: 12),
                        if (pendingQris > 0 || pendingCash > 0) ...[
                          Material(
                            color: SehatiColors.warningBg,
                            borderRadius:
                                BorderRadius.circular(SehatiTheme.radiusCard),
                            child: InkWell(
                              borderRadius:
                                  BorderRadius.circular(SehatiTheme.radiusCard),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AdminTransaksiScreen(
                                      controller: controller),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    const Icon(Icons.priority_high_rounded,
                                        color: SehatiColors.warningFg),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        '$pendingQris QRIS menunggu verifikasi · $pendingCash tunai menunggu konfirmasi',
                                        style: SehatiTheme.label.copyWith(
                                          fontSize: 13,
                                          color: SehatiColors.warningFg,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const Icon(Icons.chevron_right_rounded,
                                        color: SehatiColors.warningFg),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (notifs.isEmpty)
                          const EmptyStateView(
                            icon: Icons.notifications_none_rounded,
                            title: 'Belum ada notifikasi',
                            message:
                                'Aktivitas pasien dan pembayaran akan muncul di sini secara otomatis.',
                          )
                        else
                          ...notifs.map((n) {
                            final (icon, fg, bg) = styleFor(n.tipe);
                            final isUnread = !n.isRead;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Material(
                                color: isUnread
                                    ? const Color(0xFFFFF4F2)
                                    : SehatiColors.warmWhite,
                                borderRadius: BorderRadius.circular(
                                    SehatiTheme.radiusCard),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(
                                      SehatiTheme.radiusCard),
                                  onTap: () async {
                                    await controller
                                        .markNotifikasiRead(n.notifId);
                                    if (!context.mounted) return;
                                    if (n.tipe == 'qris' || n.tipe == 'tunai') {
                                      if (n.refId != null &&
                                          controller.tagihanById(n.refId!) !=
                                              null) {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                AdminDetailTransaksiScreen(
                                              controller: controller,
                                              tagihanId: n.refId!,
                                            ),
                                          ),
                                        );
                                      } else {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                AdminTransaksiScreen(
                                              controller: controller,
                                              focusTagihanId: n.refId,
                                            ),
                                          ),
                                        );
                                      }
                                    } else if (n.tipe == 'profil') {
                                      if (n.refId != null &&
                                          controller.pasienById(n.refId!) !=
                                              null) {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                AdminDetailPasienScreen(
                                              controller: controller,
                                              pasienId: n.refId!,
                                            ),
                                          ),
                                        );
                                      } else {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => AdminPasienScreen(
                                                controller: controller),
                                          ),
                                        );
                                      }
                                    } else if (n.refId != null) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              AdminDetailReservasiScreen(
                                            controller: controller,
                                            reservasiId: n.refId!,
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                          SehatiTheme.radiusCard),
                                      border: Border.all(
                                        color: isUnread
                                            ? const Color(0xFFE9968B)
                                            : SehatiColors.sageBorder,
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            color: bg,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child:
                                              Icon(icon, color: fg, size: 22),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      n.judul,
                                                      style: SehatiTheme
                                                          .bodyStrong
                                                          .copyWith(
                                                        fontSize: 14.5,
                                                      ),
                                                    ),
                                                  ),
                                                  if (isUnread) ...[
                                                    const SizedBox(width: 6),
                                                    Container(
                                                      width: 9,
                                                      height: 9,
                                                      decoration:
                                                          const BoxDecoration(
                                                        color:
                                                            Color(0xFFD93025),
                                                        shape: BoxShape.circle,
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                n.pesan,
                                                style:
                                                    SehatiTheme.body.copyWith(
                                                  fontSize: 13.5,
                                                  height: 1.4,
                                                  color:
                                                      SehatiColors.slateGreen,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                relativeTime(n.createdAt),
                                                style: SehatiTheme.caption
                                                    .copyWith(
                                                  fontSize: 11.5,
                                                  color: isUnread
                                                      ? const Color(0xFFD93025)
                                                      : SehatiColors.slateGreen,
                                                  fontWeight: isUnread
                                                      ? FontWeight.w600
                                                      : FontWeight.w400,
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

/// A13 · Laporan per poli modern dengan filter tanggal & poli aktif,
/// grafik batang interaktif, jumlah pasien unik, kunjungan, dan pendapatan asli.
class AdminLaporanScreen extends StatefulWidget {
  const AdminLaporanScreen({super.key, required this.controller});

  final KlinikController controller;

  @override
  State<AdminLaporanScreen> createState() => _AdminLaporanScreenState();
}

class _AdminLaporanScreenState extends State<AdminLaporanScreen> {
  String _rangePreset = 'semua'; // 'semua' | 'hari_ini' | '7_hari' | '30_hari' | 'kustom'
  DateTime? _customStart;
  DateTime? _customEnd;
  String? _selectedPoliId;

  (DateTime?, DateTime?) get _activeRange {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return switch (_rangePreset) {
      'hari_ini' => (today, today),
      '7_hari' => (today.subtract(const Duration(days: 6)), today),
      '30_hari' => (today.subtract(const Duration(days: 29)), today),
      'kustom' => (_customStart, _customEnd),
      _ => (null, null),
    };
  }

  Future<void> _pickCustomRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2025),
      lastDate: DateTime(now.year + 1),
      initialDateRange: (_customStart != null && _customEnd != null)
          ? DateTimeRange(start: _customStart!, end: _customEnd!)
          : DateTimeRange(
              start: now.subtract(const Duration(days: 14)),
              end: now,
            ),
    );
    if (picked != null && mounted) {
      setState(() {
        _rangePreset = 'kustom';
        _customStart = picked.start;
        _customEnd = picked.end;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final (start, end) = _activeRange;
        final poliSource = _selectedPoliId == null
            ? controller.poliList
            : controller.poliList
                .where((p) => p.poliId == _selectedPoliId)
                .toList();

        final rows = poliSource.map((p) {
          final visits = controller.filteredReservasiForPoli(
            p.poliId,
            start: start,
            end: end,
          );
          final uniquePatients =
              visits.map((r) => r.pasienId).toSet().length;
          final umum =
              visits.where((r) => r.penjamin == PenjaminType.umum).length;
          final bpjs =
              visits.where((r) => r.penjamin == PenjaminType.bpjs).length;
          final selesai =
              visits.where((r) => r.status == AntreanStatus.selesai).length;
          final revenue = controller.revenueForPoli(
            p.poliId,
            start: start,
            end: end,
          );
          return (
            poli: p,
            visits: visits,
            uniquePatients: uniquePatients,
            umum: umum,
            bpjs: bpjs,
            selesai: selesai,
            revenue: revenue,
          );
        }).toList();

        final allVisits = rows.expand((r) => r.visits).toList();
        final totalKunjungan = allVisits.length;
        final totalPasienUnik = allVisits.map((r) => r.pasienId).toSet().length;
        final totalSelesai =
            allVisits.where((r) => r.status == AntreanStatus.selesai).length;
        final totalRevenue = rows.fold<int>(0, (s, r) => s + r.revenue);
        final maxVisits = rows.fold<int>(
          1,
          (m, r) => r.visits.length > m ? r.visits.length : m,
        );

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
                        Text('Laporan per poli', style: SehatiTheme.pageTitle),
                        Text(
                          'Statistik kunjungan, pasien unik, dan pendapatan dari data klinik.',
                          style: SehatiTheme.caption,
                        ),
                        const SizedBox(height: 14),

                        // Panel Filter Tanggal & Poli
                        Container(
                          decoration: sehatiCardDecoration(),
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text('Filter periode', style: SehatiTheme.label),
                              const SizedBox(height: 8),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    for (final opt in [
                                      ('semua', 'Semua'),
                                      ('hari_ini', 'Hari ini'),
                                      ('7_hari', '7 hari'),
                                      ('30_hari', '30 hari'),
                                    ])
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(right: 8),
                                        child: ChoiceChip(
                                          selected: _rangePreset == opt.$1,
                                          selectedColor: SehatiColors.leafGreen,
                                          labelStyle: SehatiTheme.label.copyWith(
                                            fontSize: 12.5,
                                            color: _rangePreset == opt.$1
                                                ? SehatiColors.warmWhite
                                                : SehatiColors.forestInk,
                                          ),
                                          label: Text(opt.$2),
                                          onSelected: (_) => setState(
                                              () => _rangePreset = opt.$1),
                                        ),
                                      ),
                                    ActionChip(
                                      avatar: const Icon(
                                        Icons.date_range_rounded,
                                        size: 16,
                                        color: SehatiColors.leafGreen,
                                      ),
                                      label: Text(
                                        _rangePreset == 'kustom' &&
                                                _customStart != null &&
                                                _customEnd != null
                                            ? '${SehatiFormat.dateCompact(_customStart!)}–${SehatiFormat.dateCompact(_customEnd!)}'
                                            : 'Pilih rentang',
                                        style: SehatiTheme.label.copyWith(
                                          fontSize: 12.5,
                                          color: SehatiColors.leafGreen,
                                        ),
                                      ),
                                      onPressed: _pickCustomRange,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              DropdownButtonFormField<String?>(
                                isExpanded: true,
                                initialValue: _selectedPoliId,
                                decoration: const InputDecoration(
                                  labelText: 'Poli layanan',
                                  prefixIcon:
                                      Icon(Icons.local_hospital_outlined),
                                ),
                                items: [
                                  const DropdownMenuItem(
                                    value: null,
                                    child: Text('Semua poli'),
                                  ),
                                  ...controller.poliList.map(
                                    (p) => DropdownMenuItem(
                                      value: p.poliId,
                                      child: Text(p.nama),
                                    ),
                                  ),
                                ],
                                onChanged: (v) =>
                                    setState(() => _selectedPoliId = v),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 2x2 Kartu statistik ringkasan
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          mainAxisExtent: 86,
                          children: [
                            MetricCard(
                              label: 'Total kunjungan',
                              value: '$totalKunjungan',
                              icon: Icons.event_available_outlined,
                              foreground: SehatiColors.leafGreen,
                              background: SehatiColors.softMint,
                            ),
                            MetricCard(
                              label: 'Pasien unik',
                              value: '$totalPasienUnik',
                              icon: Icons.people_outline_rounded,
                              foreground: SehatiColors.infoFg,
                              background: SehatiColors.infoBg,
                            ),
                            MetricCard(
                              label: 'Kunjungan selesai',
                              value: '$totalSelesai',
                              icon: Icons.task_alt_rounded,
                              foreground: SehatiColors.warningFg,
                              background: SehatiColors.warningBg,
                            ),
                            MetricCard(
                              label: 'Pendapatan lunas',
                              value: SehatiFormat.rupiah(totalRevenue),
                              icon: Icons.account_balance_wallet_outlined,
                              foreground: SehatiColors.warmWhite,
                              background: SehatiColors.leafGreen,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Grafik batang horizontal perbandingan poli
                        Container(
                          decoration: sehatiCardDecoration(),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Distribusi kunjungan per poli',
                                  style: SehatiTheme.sectionTitle),
                              const SizedBox(height: 12),
                              ...rows.map((r) {
                                final ratio = r.visits.length / maxVisits;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              r.poli.nama,
                                              style: SehatiTheme.bodyStrong
                                                  .copyWith(fontSize: 13.5),
                                            ),
                                          ),
                                          Text(
                                            '${r.visits.length} kunjungan · ${r.uniquePatients} pasien',
                                            style: SehatiTheme.caption
                                                .copyWith(fontSize: 12),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        child: Container(
                                          height: 10,
                                          color: SehatiColors.softMint,
                                          alignment: Alignment.centerLeft,
                                          child: AnimatedFractionallySizedBox(
                                            duration: const Duration(
                                                milliseconds: 420),
                                            curve: Curves.easeOutCubic,
                                            widthFactor:
                                                r.visits.isEmpty ? 0.0 : ratio,
                                            child: Container(
                                              color: SehatiColors.leafGreen,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        Text('Rincian data laporan',
                            style: SehatiTheme.sectionTitle),
                        const SizedBox(height: 8),
                        ...rows.map((r) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Card(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(
                                    SehatiTheme.radiusCard),
                                onTap: () => _showPoliDetailSheet(
                                  context,
                                  r.poli,
                                  r.visits,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(15),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            width: 38,
                                            height: 38,
                                            decoration: BoxDecoration(
                                              color: SehatiColors.softMint,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            alignment: Alignment.center,
                                            child: SehatiPoliIcon(
                                              kodeAntrian: r.poli.kodeAntrian,
                                              size: 20,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(r.poli.nama,
                                                style: SehatiTheme.bodyStrong),
                                          ),
                                          const Icon(
                                            Icons.chevron_right_rounded,
                                            color: SehatiColors.leafGreen,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      KeyValueRow(
                                        label: 'Pasien / kunjungan',
                                        value:
                                            '${r.uniquePatients} pasien · ${r.visits.length} kunjungan',
                                      ),
                                      KeyValueRow(
                                        label: 'Umum / BPJS / Selesai',
                                        value:
                                            '${r.umum} / ${r.bpjs} / ${r.selesai}',
                                      ),
                                      KeyValueRow(
                                        label: 'Pendapatan lunas',
                                        value: SehatiFormat.rupiah(r.revenue),
                                        valueColor: SehatiColors.leafGreen,
                                        strong: true,
                                      ),
                                    ],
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

  void _showPoliDetailSheet(
    BuildContext context,
    Poli poli,
    List<Reservasi> visits,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: SehatiColors.warmWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.72,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Kunjungan ${poli.nama}',
                        style: SehatiTheme.sectionTitle,
                      ),
                    ),
                    SehatiCloseButton(onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
                const SizedBox(height: 10),
                if (visits.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: EmptyStateView(
                      icon: Icons.assignment_outlined,
                      title: 'Tidak ada kunjungan',
                      message: 'Belum ada data kunjungan pada periode ini.',
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: visits.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (ctx, i) {
                        final r = visits[i];
                        final pasien = widget.controller.pasienById(r.pasienId);
                        final doc = widget.controller.dokterForReservasi(r);
                        return Card(
                          child: ListTile(
                            title: Text(
                              '${r.nomorAntrean} · ${pasien?.nama ?? '-'}',
                              style: SehatiTheme.bodyStrong,
                            ),
                            subtitle: Text(
                              '${doc?.nama ?? '-'} · ${SehatiFormat.dateShort(r.tanggal)}',
                              style: SehatiTheme.caption,
                            ),
                            trailing: StatusBadge.antrean(r.status),
                            onTap: () {
                              Navigator.pop(ctx);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AdminDetailReservasiScreen(
                                    controller: widget.controller,
                                    reservasiId: r.reservasiId,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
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
