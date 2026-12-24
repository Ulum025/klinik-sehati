import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../models/klinik_models.dart';
import '../../services/formatters.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';
import 'pembayaran_screen.dart';

/// P20 (Terdaftar) · P26 (Dipanggil) · P27 (Selesai) · Antrean pasien realtime.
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      active.isNotEmpty
                          ? '${active.length} antrean aktif'
                          : 'Kunjungan terakhir',
                      style: SehatiTheme.label,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      await controller.refreshFromDb();
                      if (!context.mounted) return;
                      showSehatiSnackBar(
                        context,
                        'Status antrean diperbarui dari SQLite.',
                      );
                    },
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Perbarui'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...list.map((res) => _AntreanCard(
                    controller: controller,
                    res: res,
                    onOpenRiwayat: onOpenRiwayat,
                  )),
              const SizedBox(height: 10),
              const InfoBanner(
                icon: Icons.lock_outline_rounded,
                text:
                    'Status antrean hanya dimajukan satu tahap oleh Admin Klinik (Terdaftar → Dipanggil → Selesai).',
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

    final (headline, detail, bannerColor, bannerBg, bannerIcon) =
        switch (res.status) {
      AntreanStatus.terdaftar => (
          'Menunggu panggilan',
          '$ahead pasien di depan Anda. Perkiraan dilayani pukul ${res.jam}.',
          SehatiColors.infoFg,
          SehatiColors.infoBg,
          Icons.schedule_rounded,
        ),
      AntreanStatus.dipanggil => (
          'Silakan menuju ruang periksa',
          'Tunjukkan tiket ${res.nomorAntrean} kepada petugas ${poli?.nama ?? 'poli'}.',
          SehatiColors.warningFg,
          SehatiColors.warningBg,
          Icons.campaign_rounded,
        ),
      AntreanStatus.selesai => (
          'Kunjungan telah selesai',
          'Semoga lekas sehat, ${SehatiFormat.firstName(user?.nama ?? '')}.',
          SehatiColors.successFg,
          SehatiColors.successBg,
          Icons.check_circle_outline_rounded,
        ),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          SehatiFormat.dateLong(res.tanggal),
                          style: SehatiTheme.caption,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge.antrean(res.status),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('NOMOR ANDA', style: SehatiTheme.eyebrow),
                  const SizedBox(height: 4),
                  Text(
                    res.nomorAntrean,
                    style: SehatiTheme.pageTitle.copyWith(
                      fontSize: 44,
                      color: SehatiColors.leafGreen,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${poli?.nama ?? '-'} · ${dokter?.nama ?? '-'}',
                    textAlign: TextAlign.center,
                    style: SehatiTheme.bodyStrong,
                  ),
                  Text(
                    'Penjamin: ${res.penjamin.label} · Jam ${res.jam}',
                    style: SehatiTheme.caption,
                  ),
                  const SizedBox(height: 16),
                  SehatiQueueStepper(status: res.status),
                  const SizedBox(height: 14),
                  InfoBanner(
                    icon: bannerIcon,
                    text: '$headline — $detail',
                    foreground: bannerColor,
                    background: bannerBg,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(44)),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PengingatKunjunganScreen(
                                  controller: controller),
                            ),
                          ),
                          icon: Icon(
                            pengingat?.aktif == true
                                ? Icons.notifications_active_rounded
                                : Icons.notifications_off_outlined,
                            size: 18,
                          ),
                          label: Text(
                            pengingat?.aktif == true
                                ? 'Pengingat aktif'
                                : 'Atur pengingat',
                          ),
                        ),
                      ),
                      if (res.status == AntreanStatus.selesai &&
                          tagihan != null) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(44)),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailTagihanScreen(
                                  controller: controller,
                                  reservasiId: res.reservasiId,
                                ),
                              ),
                            ),
                            icon: const Icon(Icons.receipt_long_rounded,
                                size: 18),
                            label: Text(
                              tagihan.statusBayar == StatusBayar.lunas
                                  ? 'Bukti lunas'
                                  : 'Tagihan',
                            ),
                          ),
                        ),
                      ] else if (res.status == AntreanStatus.selesai) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(44)),
                            onPressed: onOpenRiwayat,
                            child: const Text('Riwayat'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// P33 · Pengingat kunjungan (F6 — notifikasi lokal terjadwal di perangkat).
class PengingatKunjunganScreen extends StatefulWidget {
  const PengingatKunjunganScreen({super.key, required this.controller});

  final KlinikController controller;

  @override
  State<PengingatKunjunganScreen> createState() =>
      _PengingatKunjunganScreenState();
}

class _PengingatKunjunganScreenState extends State<PengingatKunjunganScreen> {
  int _minutesBefore = 15;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final myList = widget.controller.myReservasi;
        return Scaffold(
          appBar: AppBar(title: const Text('Pengingat kunjungan')),
          body: SingleChildScrollView(
            child: ResponsiveBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Pemberitahuan', style: SehatiTheme.pageTitle),
                  Text('Atur pengingat jadwal lokal di perangkat Anda.',
                      style: SehatiTheme.caption),
                  const SizedBox(height: 14),
                  const InfoBanner(
                    icon: Icons.notifications_none_rounded,
                    text:
                        'Pengingat lokal dikirim langsung dari perangkat sebelum jadwal kunjungan, tanpa push server (F6).',
                  ),
                  const SizedBox(height: 16),
                  Text('Waktu pengingat sebelum jadwal',
                      style: SehatiTheme.label),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [15, 30, 60].map((m) {
                      final selected = _minutesBefore == m;
                      return ChoiceChip(
                        selected: selected,
                        selectedColor: SehatiColors.softMint,
                        label: Text('$m menit sebelumnya'),
                        onSelected: (_) => setState(() => _minutesBefore = m),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  if (myList.isEmpty)
                    const EmptyStateView(
                      icon: Icons.notifications_off_outlined,
                      title: 'Belum ada reservasi',
                      message:
                          'Buat reservasi terlebih dahulu untuk menjadwalkan pengingat lokal.',
                    )
                  else
                    ...myList.map((r) {
                      final poli = widget.controller.poliForReservasi(r);
                      final rem = widget.controller
                          .pengingatForReservasi(r.reservasiId);
                      final aktif = rem?.aktif ?? false;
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
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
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
                                        final msg = await widget.controller
                                            .setPengingat(
                                          reservasi: r,
                                          minutesBefore: _minutesBefore,
                                          aktif: val,
                                        );
                                        if (!context.mounted) return;
                                        showSehatiSnackBar(context, msg);
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  rem != null && rem.aktif
                                      ? 'Dijadwalkan: ${SehatiFormat.dateTimeShort(rem.waktuPengingat)}'
                                      : 'Pengingat nonaktif.',
                                  style: SehatiTheme.caption
                                      .copyWith(fontSize: 12.5),
                                ),
                                const SizedBox(height: 10),
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size.fromHeight(42),
                                  ),
                                  onPressed: () async {
                                    final msg = await widget.controller
                                        .testPengingatNow(r);
                                    if (!context.mounted) return;
                                    showSehatiSnackBar(context, msg);
                                  },
                                  icon: const Icon(
                                      Icons.notifications_active_outlined,
                                      size: 18),
                                  label: const Text('Uji notifikasi sekarang'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: 12),
                  const Card(
                    child: ListTile(
                      leading: Icon(Icons.badge_outlined,
                          color: SehatiColors.leafGreen),
                      title: Text('Jangan lupa kartu identitas',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                          'Bawa KTP dan kartu BPJS jika diperlukan saat hadir.'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
