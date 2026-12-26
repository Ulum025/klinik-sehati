import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../models/klinik_models.dart';
import '../../services/formatters.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';
import 'pembayaran_screen.dart';
import 'riwayat_screen.dart';

/// P20 (Terdaftar) · P26 (Dipanggil) · P27 (Selesai) persis Figma (`Pasien / 20 / Antrean pasien`).
class AntreanScreen extends StatelessWidget {
  const AntreanScreen({
    super.key,
    required this.controller,
    required this.onOpenRiwayat,
    required this.onStartReservasi,
  });

  final KlinikController controller;
  final VoidCallback onOpenRiwayat;
  final VoidCallback onStartReservasi;

  @override
  Widget build(BuildContext context) {
    final active = controller.myActiveReservasi;
    final list = active.isNotEmpty
        ? active
        : (controller.myLatestReservasi != null
            ? [controller.myLatestReservasi!]
            : <Reservasi>[]);

    if (list.isEmpty) {
      return EmptyStateView(
        icon: Icons.confirmation_number_outlined,
        title: 'Belum ada antrean aktif',
        message: 'Buat reservasi untuk mendapatkan nomor antrean Anda.',
        actionLabel: 'Buat reservasi',
        onAction: onStartReservasi,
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
              Text('Antrean Anda', style: SehatiTheme.pageTitle),
              const SizedBox(height: 4),
              Text(
                SehatiFormat.dateLong(list.first.tanggal),
                style: SehatiTheme.body.copyWith(fontSize: 14),
              ),
              const SizedBox(height: 16),
              ...list.map((res) => _AntreanCard(
                    controller: controller,
                    res: res,
                    onOpenRiwayat: onOpenRiwayat,
                  )),
              const SizedBox(height: 8),
              const InfoBanner(
                icon: Icons.info_outline_rounded,
                text:
                    'Harap berada di sekitar ruang tunggu ketika nomor antrean Anda hampir dipanggil.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AntreanCard extends StatelessWidget {
  const _AntreanCard({
    required this.controller,
    required this.res,
    required this.onOpenRiwayat,
  });

  final KlinikController controller;
  final Reservasi res;
  final VoidCallback onOpenRiwayat;

  @override
  Widget build(BuildContext context) {
    final poli = controller.poliForReservasi(res);
    final dokter = controller.dokterForReservasi(res);
    final user = controller.currentUser;
    final tagihan = controller.tagihanForReservasi(res.reservasiId);
    final pengingat = controller.pengingatForReservasi(res.reservasiId);
    final ahead = controller.patientsAheadOf(res);

    final (pillBg, pillFg, headline, detail, bannerIcon) = switch (res.status) {
      AntreanStatus.terdaftar => (
          SehatiColors.infoBg,
          SehatiColors.infoFg,
          'Menunggu panggilan',
          ahead == 0
              ? 'Nomor sebelumnya belum dipanggil.'
              : '$ahead pasien di depan Anda.',
          Icons.access_time_rounded,
        ),
      AntreanStatus.dipanggil => (
          SehatiColors.warningBg,
          SehatiColors.warningFg,
          'Silakan menuju ruang periksa',
          'Tunjukkan tiket ${res.nomorAntrean} kepada petugas ${poli?.nama ?? 'poli'}.',
          Icons.campaign_rounded,
        ),
      AntreanStatus.selesai => (
          SehatiColors.successBg,
          SehatiColors.successFg,
          'Kunjungan telah selesai',
          'Semoga lekas sehat, ${SehatiFormat.firstName(user?.nama ?? '')}.',
          Icons.check_circle_outline_rounded,
        ),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: pillBg,
              borderRadius: BorderRadius.circular(SehatiTheme.radiusControl),
              border: Border.all(color: pillFg.withValues(alpha: 0.22)),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              child: Row(
                key: ValueKey('st-pill-${res.status.code}'),
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(bannerIcon, color: pillFg, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    res.status.label.toUpperCase(),
                    style: SehatiTheme.button.copyWith(
                      color: pillFg,
                      letterSpacing: 0.6,
                      fontSize: 13.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          AnimatedContainer(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: res.status == AntreanStatus.dipanggil
                    ? const [Color(0xFF17645B), Color(0xFF0E4942)]
                    : const [Color(0xFF17645B), Color(0xFF1F7B70)],
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x2817645B),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'NOMOR ANTREAN ANDA',
                  textAlign: TextAlign.center,
                  style: SehatiTheme.eyebrow.copyWith(
                    color: SehatiColors.softMint,
                    fontSize: 12.5,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 10),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, anim) => ScaleTransition(
                    scale: Tween<double>(begin: 0.92, end: 1.0).animate(anim),
                    child: FadeTransition(opacity: anim, child: child),
                  ),
                  child: Text(
                    res.nomorAntrean,
                    key: ValueKey('num-${res.nomorAntrean}-${res.status.code}'),
                    textAlign: TextAlign.center,
                    style: SehatiTheme.pageTitle.copyWith(
                      fontSize: 66,
                      fontWeight: FontWeight.w700,
                      color: SehatiColors.warmWhite,
                      height: 1.0,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: SehatiColors.warmWhite.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    poli?.nama ?? '-',
                    textAlign: TextAlign.center,
                    style: SehatiTheme.bodyStrong.copyWith(
                      color: SehatiColors.warmWhite,
                      fontSize: 14.5,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  dokter?.nama ?? '-',
                  textAlign: TextAlign.center,
                  style: SehatiTheme.body.copyWith(
                    color: SehatiColors.softMint,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  res.status == AntreanStatus.dipanggil
                      ? 'Silakan masuk ruang periksa sekarang'
                      : res.status == AntreanStatus.selesai
                          ? 'Kunjungan telah selesai'
                          : (ahead == 0
                              ? 'Anda berada di urutan terdepan'
                              : '$ahead pasien di depan Anda'),
                  textAlign: TextAlign.center,
                  style: SehatiTheme.caption.copyWith(
                    color: SehatiColors.warmWhite.withValues(alpha: 0.92),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SehatiQueueStepper(status: res.status),
                  const Divider(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: pillBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(bannerIcon, color: pillFg, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(headline, style: SehatiTheme.bodyStrong),
                            const SizedBox(height: 2),
                            Text(
                              detail,
                              style: SehatiTheme.caption.copyWith(
                                fontSize: 13,
                                color: SehatiColors.forestInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Jadwal ${SehatiFormat.dateCompact(res.tanggal)} · ${res.jam} · ${res.penjamin.label}',
                    textAlign: TextAlign.center,
                    style: SehatiTheme.caption.copyWith(
                      color: SehatiColors.leafGreen,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(46)),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailKunjunganScreen(
                        controller: controller,
                        reservasiId: res.reservasiId,
                        onBuatReservasiLagi: onOpenRiwayat,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.assignment_outlined, size: 18),
                  label: const Text('Info kunjungan'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(46)),
                  onPressed: () async {
                    await controller.refreshFromDb();
                    if (!context.mounted) return;
                    showSehatiSnackBar(
                      context,
                      'Status antrean berhasil disegarkan.',
                    );
                  },
                  icon: const Icon(Icons.refresh_rounded,
                      size: 18, color: SehatiColors.leafGreen),
                  label: const Text('Segarkan'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(46)),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PengingatKunjunganScreen(
                        controller: controller,
                        initialTab: 1,
                      ),
                    ),
                  ),
                  icon: Icon(
                    pengingat?.aktif == true
                        ? Icons.notifications_active_rounded
                        : Icons.notifications_off_outlined,
                    size: 18,
                    color: SehatiColors.leafGreen,
                  ),
                  label: Text(
                    pengingat?.aktif == true
                        ? 'Pengingat aktif'
                        : 'Atur pengingat',
                    style: SehatiTheme.label
                        .copyWith(color: SehatiColors.leafGreen),
                  ),
                ),
              ),
              if (res.status == AntreanStatus.selesai && tagihan != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(46)),
                    onPressed: () {
                      final canPayQris =
                          tagihan.statusBayar == StatusBayar.belumDibayar ||
                              tagihan.statusBayar == StatusBayar.ditolak;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => canPayQris
                              ? QrisPaymentScreen(
                                  controller: controller,
                                  tagihan: tagihan,
                                )
                              : DetailTagihanScreen(
                                  controller: controller,
                                  reservasiId: res.reservasiId,
                                ),
                        ),
                      );
                    },
                    icon: Icon(
                      (tagihan.statusBayar == StatusBayar.belumDibayar ||
                              tagihan.statusBayar == StatusBayar.ditolak)
                          ? Icons.qr_code_2_rounded
                          : Icons.receipt_long_rounded,
                      size: 18,
                    ),
                    label: Text(
                      tagihan.statusBayar == StatusBayar.lunas
                          ? 'Bukti lunas'
                          : (tagihan.statusBayar == StatusBayar.belumDibayar ||
                                  tagihan.statusBayar == StatusBayar.ditolak)
                              ? 'Bayar QRIS'
                              : 'Tagihan',
                    ),
                  ),
                ),
              ] else if (res.status == AntreanStatus.selesai) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46)),
                    onPressed: onOpenRiwayat,
                    child: const Text('Riwayat'),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Layar Notifikasi & Pengingat Pasien (rapi, seragam Figma):
/// Tab 0: Pembaruan realtime (dengan titik merah belum dibaca & tandai dibaca)
/// Tab 1: Pengingat jadwal kunjungan di perangkat
class PengingatKunjunganScreen extends StatefulWidget {
  const PengingatKunjunganScreen({
    super.key,
    required this.controller,
    this.initialTab = 0,
  });

  final KlinikController controller;
  final int initialTab;

  @override
  State<PengingatKunjunganScreen> createState() =>
      _PengingatKunjunganScreenState();
}

class _PengingatKunjunganScreenState extends State<PengingatKunjunganScreen> {
  late int _tab = widget.initialTab;
  int _minutesBefore = 15;

  String _relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} mnt lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    return SehatiFormat.dateShort(dt);
  }

  (IconData, Color, Color) _styleForType(String tipe) => switch (tipe) {
        'pembayaran' => (
            Icons.verified_rounded,
            SehatiColors.successFg,
            SehatiColors.successBg,
          ),
        'qris' => (
            Icons.qr_code_2_rounded,
            SehatiColors.warningFg,
            SehatiColors.warningBg,
          ),
        'obat' => (
            Icons.local_pharmacy_outlined,
            SehatiColors.infoFg,
            SehatiColors.infoBg,
          ),
        'tutup' => (
            Icons.check_circle_outline_rounded,
            SehatiColors.successFg,
            SehatiColors.successBg,
          ),
        _ => (
            Icons.confirmation_number_outlined,
            SehatiColors.leafGreen,
            SehatiColors.softMint,
          ),
      };

  Future<void> _openNotif(AppNotifikasi n) async {
    await widget.controller.markNotifikasiRead(n.notifId);
    if (!mounted) return;
    if (n.refId != null &&
        (n.tipe == 'pembayaran' || n.tipe == 'qris' || n.tipe == 'tunai')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DetailTagihanScreen(
            controller: widget.controller,
            reservasiId: n.refId!,
          ),
        ),
      );
    } else if (n.refId != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DetailKunjunganScreen(
            controller: widget.controller,
            reservasiId: n.refId!,
            onBuatReservasiLagi: () => Navigator.pop(context),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final notifs = widget.controller.myNotifikasi;
        final unread = widget.controller.unreadNotifikasiCount;
        final myList = widget.controller.myReservasi;

        return Scaffold(
          backgroundColor: SehatiColors.ivory,
          body: Column(
            children: [
              SehatiAppHeader(
                onBack: () => Navigator.pop(context),
                trailingActionLabel: unread > 0 ? 'Tandai dibaca' : null,
                onTrailingAction: unread > 0
                    ? () async {
                        await widget.controller.markAllNotifikasiRead();
                        if (!context.mounted) return;
                        showSehatiSnackBar(
                          context,
                          'Semua notifikasi ditandai sudah dibaca.',
                        );
                      }
                    : null,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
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
                              '$unread belum dibaca',
                              style: SehatiTheme.caption.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFFD93025),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _NotifTabPill(
                            label: unread > 0
                                ? 'Pembaruan ($unread)'
                                : 'Pembaruan',
                            selected: _tab == 0,
                            onTap: () => setState(() => _tab = 0),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _NotifTabPill(
                            label: 'Pengingat jadwal',
                            selected: _tab == 1,
                            onTap: () => setState(() => _tab = 1),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: ResponsiveBody(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                    child: _tab == 0
                        ? _buildUpdatesTab(notifs)
                        : _buildRemindersTab(myList),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUpdatesTab(List<AppNotifikasi> notifs) {
    if (notifs.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 32),
        child: EmptyStateView(
          icon: Icons.notifications_none_rounded,
          title: 'Belum ada pembaruan',
          message:
              'Informasi antrean, pembayaran, dan obat Anda akan tampil di sini.',
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: notifs.map((n) {
        final (icon, fg, bg) = _styleForType(n.tipe);
        final isUnread = !n.isRead;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: isUnread ? const Color(0xFFFFF4F2) : SehatiColors.warmWhite,
            borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
            child: InkWell(
              borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
              onTap: () => _openNotif(n),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
                  border: Border.all(
                    color: isUnread
                        ? const Color(0xFFE9968B)
                        : SehatiColors.sageBorder,
                    width: 1,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: fg, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  n.judul,
                                  style: SehatiTheme.bodyStrong.copyWith(
                                    fontSize: 14.5,
                                    color: SehatiColors.forestInk,
                                  ),
                                ),
                              ),
                              if (isUnread) ...[
                                const SizedBox(width: 6),
                                Container(
                                  width: 9,
                                  height: 9,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFD93025),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            n.pesan,
                            style: SehatiTheme.body.copyWith(
                              fontSize: 13.5,
                              height: 1.4,
                              color: SehatiColors.slateGreen,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _relativeTime(n.createdAt),
                            style: SehatiTheme.caption.copyWith(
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
      }).toList(),
    );
  }

  Widget _buildRemindersTab(List<Reservasi> myList) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Waktu pengingat sebelum jadwal',
                    style: SehatiTheme.label),
                const SizedBox(height: 10),
                Row(
                  children: [15, 30, 60].map((m) {
                    final selected = _minutesBefore == m;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: m == 60 ? 0 : 8),
                        child: _NotifTabPill(
                          label: '$m mnt',
                          selected: selected,
                          onTap: () => setState(() => _minutesBefore = m),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (myList.isEmpty)
          const EmptyStateView(
            icon: Icons.notifications_off_outlined,
            title: 'Belum ada jadwal',
            message: 'Buat reservasi terlebih dahulu untuk mengaktifkan pengingat.',
          )
        else
          ...myList.map((r) {
            final poli = widget.controller.poliForReservasi(r);
            final rem =
                widget.controller.pengingatForReservasi(r.reservasiId);
            final aktif = rem?.aktif ?? false;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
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
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${r.nomorAntrean} · ${poli?.nama ?? '-'}',
                                  style: SehatiTheme.bodyStrong,
                                ),
                                Text(
                                  '${SehatiFormat.dateShort(r.tanggal)} · ${r.jam}',
                                  style: SehatiTheme.caption,
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: aktif,
                            activeTrackColor: SehatiColors.leafGreen,
                            onChanged: (val) async {
                              final msg = await widget.controller.setPengingat(
                                reservasi: r,
                                minutesBefore: _minutesBefore,
                                aktif: val,
                              );
                              if (!mounted) return;
                              showSehatiSnackBar(context, msg);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        rem != null && rem.aktif
                            ? 'Aktif · ${SehatiFormat.dateTimeShort(rem.waktuPengingat)}'
                            : 'Pengingat nonaktif.',
                        style: SehatiTheme.caption.copyWith(fontSize: 12.5),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                        ),
                        onPressed: () async {
                          final msg =
                              await widget.controller.testPengingatNow(r);
                          if (!mounted) return;
                          showSehatiSnackBar(context, msg);
                        },
                        icon: const Icon(Icons.notifications_active_outlined,
                            size: 18, color: SehatiColors.leafGreen),
                        label: const Text('Kirim tes pengingat'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _NotifTabPill extends StatelessWidget {
  const _NotifTabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? SehatiColors.leafGreen : SehatiColors.warmWhite,
      borderRadius: BorderRadius.circular(SehatiTheme.radiusControl),
      child: InkWell(
        borderRadius: BorderRadius.circular(SehatiTheme.radiusControl),
        onTap: onTap,
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(SehatiTheme.radiusControl),
            border: selected
                ? null
                : Border.all(color: SehatiColors.sageBorder, width: 1),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SehatiTheme.label.copyWith(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: selected ? SehatiColors.warmWhite : SehatiColors.leafGreen,
            ),
          ),
        ),
      ),
    );
  }
}
