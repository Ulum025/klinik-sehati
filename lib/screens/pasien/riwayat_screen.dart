import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../models/klinik_models.dart';
import '../../services/formatters.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';
import 'pembayaran_screen.dart';

/// P21 · Riwayat kunjungan persis Figma (`Pasien / 21 / Riwayat kunjungan`, node 2111:7546).
class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({
    super.key,
    required this.controller,
    required this.onBuatReservasi,
  });

  final KlinikController controller;
  final VoidCallback onBuatReservasi;

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  String _filter = 'semua'; // 'semua' | 'selesai' | 'batal'
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final all = widget.controller.myReservasi;
    final kata = _query.trim().toLowerCase();

    final filtered = all.where((r) {
      final passFilter = switch (_filter) {
        'selesai' => r.status == AntreanStatus.selesai,
        'batal' => false,
        _ => true,
      };
      if (!passFilter) return false;
      if (kata.isEmpty) return true;
      final poli =
          widget.controller.poliForReservasi(r)?.nama.toLowerCase() ?? '';
      final doc =
          widget.controller.dokterForReservasi(r)?.nama.toLowerCase() ?? '';
      return r.nomorAntrean.toLowerCase().contains(kata) ||
          poli.contains(kata) ||
          doc.contains(kata);
    }).toList();

    return RefreshIndicator(
      color: SehatiColors.leafGreen,
      onRefresh: widget.controller.refreshFromDb,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Riwayat kunjungan', style: SehatiTheme.pageTitle),
              const SizedBox(height: 4),
              Text(
                'Catatan perawatan Anda dalam satu tempat.',
                style: SehatiTheme.body.copyWith(fontSize: 14),
              ),
              const SizedBox(height: 14),
              // 3 tombol filter sejajar persis Figma: Semua | Selesai | Dibatalkan
              Row(
                children: [
                  Expanded(
                    child: _FilterButton(
                      label: 'Semua',
                      selected: _filter == 'semua',
                      onTap: () => setState(() => _filter = 'semua'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _FilterButton(
                      label: 'Selesai',
                      selected: _filter == 'selesai',
                      onTap: () => setState(() => _filter = 'selesai'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _FilterButton(
                      label: 'Dibatalkan',
                      selected: _filter == 'batal',
                      onTap: () => setState(() => _filter = 'batal'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: 'Cari poli, dokter, atau nomor antrean',
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          tooltip: 'Hapus pencarian',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => setState(() => _query = ''),
                        )
                      : null,
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: 16),
              if (filtered.isEmpty)
                EmptyStateView(
                  icon: Icons.history_rounded,
                  title: _filter == 'batal'
                      ? 'Belum ada kunjungan yang dibatalkan'
                      : kata.isNotEmpty
                          ? 'Hasil pencarian kosong'
                          : 'Belum ada riwayat kunjungan',
                  message: _filter == 'batal'
                      ? 'Semua jadwal Anda tetap tercatat dengan rapi.'
                      : kata.isNotEmpty
                          ? 'Tidak ditemukan kunjungan dengan kata "$_query".'
                          : 'Riwayat reservasi milik Anda akan tampil di sini.',
                  actionLabel: kata.isNotEmpty
                      ? 'Reset pencarian'
                      : (_filter == 'batal' ? null : 'Buat reservasi'),
                  onAction: kata.isNotEmpty
                      ? () => setState(() => _query = '')
                      : (_filter == 'batal' ? null : widget.onBuatReservasi),
                )
              else
                ...filtered.map((r) {
                  final poli = widget.controller.poliForReservasi(r);
                  final dokter = widget.controller.dokterForReservasi(r);
                  final tagihan =
                      widget.controller.tagihanForReservasi(r.reservasiId);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: InkWell(
                        borderRadius:
                            BorderRadius.circular(SehatiTheme.radiusCard),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailKunjunganScreen(
                              controller: widget.controller,
                              reservasiId: r.reservasiId,
                              onBuatReservasiLagi: widget.onBuatReservasi,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: SehatiColors.softMint,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.center,
                                child: SehatiPoliIcon(
                                  kodeAntrian: poli?.kodeAntrian ?? 'U',
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      poli?.nama ?? '-',
                                      style: SehatiTheme.bodyStrong
                                          .copyWith(fontSize: 16),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${SehatiFormat.dateLong(r.tanggal)} : ${dokter?.nama ?? '-'}',
                                      style: SehatiTheme.body.copyWith(
                                        fontSize: 13.5,
                                        color: SehatiColors.forestInk,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${r.status.label} : ${r.nomorAntrean}${tagihan != null ? ' · ${tagihan.statusBayar.label}' : ''}',
                                      style: SehatiTheme.label.copyWith(
                                        fontSize: 13,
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
                  );
                }),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: SehatiColors.softMint,
                  borderRadius:
                      BorderRadius.circular(SehatiTheme.radiusControl),
                ),
                child: Text(
                  'Seluruh data kunjungan Anda tersimpan aman.',
                  textAlign: TextAlign.center,
                  style: SehatiTheme.label.copyWith(
                    color: SehatiColors.leafGreen,
                    fontSize: 13.5,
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

class _FilterButton extends StatelessWidget {
  const _FilterButton({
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
          height: 46,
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

/// P22 · Detail kunjungan & pemeriksaan lengkap.
class DetailKunjunganScreen extends StatelessWidget {
  const DetailKunjunganScreen({
    super.key,
    required this.controller,
    required this.reservasiId,
    required this.onBuatReservasiLagi,
  });

  final KlinikController controller;
  final String reservasiId;
  final VoidCallback onBuatReservasiLagi;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final found = controller.reservasiList
            .where((r) => r.reservasiId == reservasiId)
            .toList();
        if (found.isEmpty) {
          return Scaffold(
            backgroundColor: SehatiColors.ivory,
            body: Column(
              children: [
                SehatiAppHeader(onBack: () => Navigator.pop(context)),
                const Expanded(
                  child: EmptyStateView(
                    icon: Icons.error_outline_rounded,
                    title: 'Data tidak ditemukan',
                    message: 'Kunjungan ini tidak lagi tersedia.',
                  ),
                ),
              ],
            ),
          );
        }
        final r = found.first;
        final pasien = controller.pasienById(r.pasienId);
        final poli = controller.poliForReservasi(r);
        final dokter = controller.dokterForReservasi(r);
        final tagihan = controller.tagihanForReservasi(r.reservasiId);
        final attempts = tagihan != null
            ? controller.percobaanForTagihan(tagihan.tagihanId)
            : const <PercobaanPembayaran>[];
        final obatList = controller.obatResepForReservasi(r.reservasiId);
        final history = controller.riwayatForReservasi(r.reservasiId);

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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text('Detail kunjungan',
                                  style: SehatiTheme.pageTitle),
                            ),
                            StatusBadge.antrean(r.status),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r.nomorAntrean,
                                    style: SehatiTheme.pageTitle.copyWith(
                                        color: SehatiColors.leafGreen)),
                                const SizedBox(height: 12),
                                SehatiQueueStepper(status: r.status),
                                const Divider(height: 24),
                                Text('Detail pemeriksaan',
                                    style: SehatiTheme.sectionTitle),
                                const SizedBox(height: 6),
                                KeyValueRow(
                                    label: 'Nama pasien',
                                    value: pasien?.nama ?? '-'),
                                KeyValueRow(
                                    label: 'No. RM',
                                    value: pasien?.nomorRm ?? '-'),
                                KeyValueRow(
                                    label: 'Poli', value: poli?.nama ?? '-'),
                                KeyValueRow(
                                    label: 'Dokter',
                                    value: dokter?.nama ?? '-'),
                                if (dokter != null &&
                                    dokter.nomorSip.isNotEmpty)
                                  KeyValueRow(
                                      label: 'No. SIP', value: dokter.nomorSip),
                                KeyValueRow(
                                  label: 'Tanggal',
                                  value: SehatiFormat.dateLong(r.tanggal),
                                ),
                                KeyValueRow(label: 'Jam', value: r.jam),
                                KeyValueRow(
                                    label: 'Penjamin', value: r.penjamin.label),
                                KeyValueRow(
                                  label: 'Keluhan',
                                  value: r.keluhan.isEmpty
                                      ? 'Tidak ada catatan keluhan'
                                      : r.keluhan,
                                ),
                                KeyValueRow(
                                    label: 'Status obat',
                                    value: r.statusObat.label),
                                KeyValueRow(
                                  label: 'Penutupan',
                                  value: r.sudahDitutup
                                      ? 'Ditutup (${SehatiFormat.dateTimeShort(r.ditutupAt!)})'
                                      : 'Belum ditutup',
                                ),
                                if (r.adaHasilPemeriksaan) ...[
                                  const Divider(height: 22),
                                  Text('Hasil pemeriksaan',
                                      style: SehatiTheme.sectionTitle),
                                  const SizedBox(height: 6),
                                  if (r.diagnosis.isNotEmpty)
                                    KeyValueRow(
                                      label: 'Diagnosis',
                                      value: r.diagnosis,
                                      valueColor: SehatiColors.leafGreen,
                                    ),
                                  if (r.hasilPemeriksaan.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      r.hasilPemeriksaan,
                                      style: SehatiTheme.body
                                          .copyWith(fontSize: 13.5),
                                    ),
                                  ],
                                  if (r.catatanDokter.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    InfoBanner(
                                      icon: Icons.medical_information_outlined,
                                      text: r.catatanDokter,
                                      foreground: SehatiColors.leafGreen,
                                      background: SehatiColors.softMint,
                                    ),
                                  ],
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        SehatiObatListSection(
                          items: obatList,
                          title: 'Obat yang diberikan',
                          initiallyExpanded: obatList.isNotEmpty,
                          emptyText:
                              'Belum ada obat resep yang tercatat untuk kunjungan ini.',
                        ),
                        if (tagihan != null) ...[
                          const SizedBox(height: 14),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('Rincian tagihan',
                                          style: SehatiTheme.sectionTitle),
                                      StatusBadge.pembayaran(
                                          tagihan.statusBayar),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  KeyValueRow(
                                      label: 'Nomor tagihan',
                                      value: tagihan.nomorTagihan),
                                  KeyValueRow(
                                    label: 'Biaya pemeriksaan',
                                    value: r.penjamin == PenjaminType.bpjs
                                        ? 'Rp0 (BPJS)'
                                        : SehatiFormat.rupiah(
                                            tagihan.biayaPeriksa),
                                  ),
                                  KeyValueRow(
                                    label: 'Biaya obat',
                                    value: r.penjamin == PenjaminType.bpjs
                                        ? 'Rp0 (BPJS)'
                                        : SehatiFormat.rupiah(
                                            tagihan.biayaObat),
                                  ),
                                  const Divider(height: 18),
                                  KeyValueRow(
                                    label: 'Total',
                                    value: r.penjamin == PenjaminType.bpjs
                                        ? 'Rp0 (Ditanggung BPJS)'
                                        : SehatiFormat.rupiah(tagihan.total),
                                    strong: true,
                                  ),
                                  if (attempts.isNotEmpty)
                                    KeyValueRow(
                                      label: 'Metode terakhir',
                                      value: attempts.first.metode.label,
                                    ),
                                ],
                              ),
                            ),
                          ),
                          if (r.penjamin == PenjaminType.umum) ...[
                            const SizedBox(height: 12),
                            FilledButton.icon(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailTagihanScreen(
                                    controller: controller,
                                    reservasiId: r.reservasiId,
                                  ),
                                ),
                              ),
                              icon: const Icon(Icons.receipt_long_rounded),
                              label: Text(
                                tagihan.statusBayar == StatusBayar.lunas
                                    ? 'Lihat bukti pelunasan'
                                    : 'Buka tagihan & bayar',
                              ),
                            ),
                          ],
                        ],
                        if (r.status == AntreanStatus.selesai) ...[
                          const SizedBox(height: 14),
                          Builder(builder: (context) {
                            final existingUlasan =
                                controller.ulasanForReservasi(r.reservasiId);
                            if (existingUlasan != null) {
                              return SehatiUlasanCard(
                                ulasan: existingUlasan,
                                namaPasien: pasien?.nama ?? 'Anda',
                                namaDokter: dokter?.nama,
                                fotoPath: pasien != null
                                    ? controller.fotoPathForPasien(pasien)
                                    : null,
                              );
                            }
                            return Container(
                              decoration: sehatiCardDecoration(
                                color: const Color(0xFFFFFBF0),
                                borderColor: const Color(0xFFEBD7A5),
                              ),
                              padding: const EdgeInsets.all(15),
                              child: Row(
                                children: [
                                  const Icon(Icons.star_rounded,
                                      size: 28, color: Color(0xFFE59B1B)),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text('Nilai kunjungan ini',
                                            style: SehatiTheme.bodyStrong),
                                        Text(
                                          'Bagikan ulasan untuk ${dokter?.nama ?? 'dokter'}.',
                                          style: SehatiTheme.caption
                                              .copyWith(fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                  FilledButton(
                                    style: FilledButton.styleFrom(
                                      minimumSize: const Size(0, 40),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12),
                                    ),
                                    onPressed: () async {
                                      final draft =
                                          await showSehatiUlasanDialog(
                                        context,
                                        namaDokter: dokter?.nama ?? 'Dokter',
                                        namaPoli:
                                            poli?.nama ?? 'Klinik Sehati',
                                      );
                                      if (draft == null || !context.mounted) {
                                        return;
                                      }
                                      final save =
                                          await controller.submitUlasan(
                                        reservasi: r,
                                        rating: draft.rating,
                                        komentar: draft.komentar,
                                      );
                                      if (!context.mounted) return;
                                      showSehatiSnackBar(
                                        context,
                                        save.message,
                                        isError: !save.isOk,
                                      );
                                    },
                                    child: const Text('Ulas'),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                        if (history.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text('Riwayat perubahan status',
                              style: SehatiTheme.sectionTitle),
                          const SizedBox(height: 8),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                children: history
                                    .map((h) => ListTile(
                                          dense: true,
                                          contentPadding: EdgeInsets.zero,
                                          leading: const Icon(
                                            Icons.timeline_rounded,
                                            size: 20,
                                            color: SehatiColors.leafGreen,
                                          ),
                                          title: Text(
                                            h.statusAwal == null
                                                ? 'Dibuat → ${h.statusAkhir.toUpperCase()}'
                                                : '${h.statusAwal!.toUpperCase()} → ${h.statusAkhir.toUpperCase()}',
                                            style: SehatiTheme.bodyStrong
                                                .copyWith(fontSize: 13),
                                          ),
                                          subtitle: Text(
                                            SehatiFormat.dateTimeShort(
                                                h.diubahAt),
                                            style: SehatiTheme.caption,
                                          ),
                                        ))
                                    .toList(),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        OutlinedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            onBuatReservasiLagi();
                          },
                          child: const Text('Buat reservasi lagi'),
                        ),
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
