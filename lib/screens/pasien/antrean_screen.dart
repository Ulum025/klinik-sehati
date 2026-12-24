import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../models/klinik_models.dart';
import '../../services/formatters.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';
import 'pembayaran_screen.dart';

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
          // Pill status penuh lebar persis Figma
          Container(
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: pillBg,
              borderRadius: BorderRadius.circular(SehatiTheme.radiusControl),
            ),
            child: Text(
              res.status.label,
              style: SehatiTheme.button.copyWith(color: pillFg),
            ),
          ),
          const SizedBox(height: 16),

          // Kartu nomor antrean hijau daun solid persis Figma
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
            decoration: BoxDecoration(
              color: SehatiColors.leafGreen,
              borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
            ),
            child: Column(
              children: [
                Text(
                  'NOMOR ANDA',
                  style: SehatiTheme.eyebrow.copyWith(
                    color: SehatiColors.warmWhite,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  res.nomorAntrean,
                  style: SehatiTheme.pageTitle.copyWith(
                    fontSize: 52,
                    fontWeight: FontWeight.w600,
                    color: SehatiColors.warmWhite,
                    height: 1.08,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  poli?.nama ?? '-',
                  style: SehatiTheme.sectionTitle.copyWith(
                    color: SehatiColors.warmWhite,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  dokter?.nama ?? '-',
                  style: SehatiTheme.body.copyWith(
                    color: SehatiColors.softMint,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Kartu keterangan menunggu panggilan persis Figma
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: pillBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(bannerIcon, color: pillFg, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(headline, style: SehatiTheme.bodyStrong),
                        const SizedBox(height: 4),
                        Text(
                          detail,
                          style: SehatiTheme.body.copyWith(
                            fontSize: 14,
                            color: SehatiColors.forestInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          Text(
            'Perkiraan dipanggil: ${res.jam} · Penjamin ${res.penjamin.label}',
            textAlign: TextAlign.center,
            style: SehatiTheme.label.copyWith(
              color: SehatiColors.leafGreen,
              fontSize: 13.5,
            ),
          ),
          const SizedBox(height: 14),

          FilledButton(
            onPressed: () async {
              await controller.refreshFromDb();
              if (!context.mounted) return;
              showSehatiSnackBar(
                context,
                'Status antrean diperbarui dari SQLite.',
              );
            },
            child: const Text('Perbarui antrean'),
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
                      builder: (_) =>
                          PengingatKunjunganScreen(controller: controller),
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
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailTagihanScreen(
                          controller: controller,
                          reservasiId: res.reservasiId,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.receipt_long_rounded, size: 18),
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
                        Text('Pengingat kunjungan',
                            style: SehatiTheme.pageTitle),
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
                              selectedColor: SehatiColors.leafGreen,
                              backgroundColor: SehatiColors.warmWhite,
                              labelStyle: SehatiTheme.label.copyWith(
                                fontSize: 13,
                                color: selected
                                    ? SehatiColors.warmWhite
                                    : SehatiColors.leafGreen,
                              ),
                              side: const BorderSide(
                                  color: SehatiColors.sageBorder),
                              label: Text('$m menit sebelumnya'),
                              onSelected: (_) =>
                                  setState(() => _minutesBefore = m),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                            activeTrackColor:
                                                SehatiColors.leafGreen,
                                            onChanged: (val) async {
                                              final msg = await widget
                                                  .controller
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
                                          minimumSize:
                                              const Size.fromHeight(44),
                                        ),
                                        onPressed: () async {
                                          final msg = await widget.controller
                                              .testPengingatNow(r);
                                          if (!context.mounted) return;
                                          showSehatiSnackBar(context, msg);
                                        },
                                        icon: const Icon(
                                            Icons.notifications_active_outlined,
                                            size: 18,
                                            color: SehatiColors.leafGreen),
                                        label: const Text(
                                            'Uji notifikasi sekarang'),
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
              ),
            ],
          ),
        );
      },
    );
  }
}
