import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../models/klinik_models.dart';
import '../../services/formatters.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';
import 'pembayaran_screen.dart';

/// P21 · Riwayat kunjungan (pencarian + filter) + P22 · Detail pemeriksaan lengkap.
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
  String _filter = 'semua'; // 'semua' | 'aktif' | 'selesai' | 'batal'
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final all = widget.controller.myReservasi;
    final kata = _query.trim().toLowerCase();

    final filtered = all.where((r) {
      final passFilter = switch (_filter) {
        'aktif' => r.status != AntreanStatus.selesai,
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

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: SehatiTheme.maxContentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChip(
                          label: 'Semua (${all.length})',
                          selected: _filter == 'semua',
                          onTap: () => setState(() => _filter = 'semua'),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Aktif',
                          selected: _filter == 'aktif',
                          onTap: () => setState(() => _filter = 'aktif'),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Selesai',
                          selected: _filter == 'selesai',
                          onTap: () => setState(() => _filter = 'selesai'),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Dibatalkan',
                          selected: _filter == 'batal',
                          onTap: () => setState(() => _filter = 'batal'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? EmptyStateView(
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
              : RefreshIndicator(
                  color: SehatiColors.leafGreen,
                  onRefresh: widget.controller.refreshFromDb,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final r = filtered[i];
                      final poli = widget.controller.poliForReservasi(r);
                      final dokter = widget.controller.dokterForReservasi(r);
                      final tagihan =
                          widget.controller.tagihanForReservasi(r.reservasiId);
                      return Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                              maxWidth: SehatiTheme.maxContentWidth),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Card(
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(14),
                                leading: Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: SehatiColors.softMint,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    r.nomorAntrean,
                                    style: SehatiTheme.bodyStrong.copyWith(
                                      color: SehatiColors.leafGreen,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                title: Text(poli?.nama ?? '-',
                                    style: SehatiTheme.bodyStrong),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${SehatiFormat.dateShort(r.tanggal)} · ${dokter?.nama ?? '-'}',
                                      style: SehatiTheme.caption,
                                    ),
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: [
                                        StatusBadge.antrean(r.status),
                                        if (tagihan != null)
                                          StatusBadge.pembayaran(
                                              tagihan.statusBayar),
                                      ],
                                    ),
                                  ],
                                ),
                                trailing:
                                    const Icon(Icons.chevron_right_rounded),
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DetailKunjunganScreen(
                                      controller: widget.controller,
                                      reservasiId: r.reservasiId,
                                      onBuatReservasiLagi:
                                          widget.onBuatReservasi,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      selected: selected,
      selectedColor: SehatiColors.softMint,
      label: Text(label),
      onSelected: (_) => onTap(),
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
            appBar: AppBar(title: const Text('Detail kunjungan')),
            body: const EmptyStateView(
              icon: Icons.error_outline_rounded,
              title: 'Data tidak ditemukan',
              message: 'Kunjungan ini tidak lagi tersedia.',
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
        final history = controller.riwayatForReservasi(r.reservasiId);

        return Scaffold(
          appBar: AppBar(title: const Text('Detail pemeriksaan')),
          body: SingleChildScrollView(
            child: ResponsiveBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Bukti kunjungan pasien',
                          style: SehatiTheme.caption),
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
                              style: SehatiTheme.pageTitle
                                  .copyWith(color: SehatiColors.leafGreen)),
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
                              label: 'No. RM', value: pasien?.nomorRm ?? '-'),
                          KeyValueRow(label: 'Poli', value: poli?.nama ?? '-'),
                          KeyValueRow(
                              label: 'Dokter', value: dokter?.nama ?? '-'),
                          if (dokter != null && dokter.nomorSip.isNotEmpty)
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
                        ],
                      ),
                    ),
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Rincian tagihan',
                                    style: SehatiTheme.sectionTitle),
                                StatusBadge.pembayaran(tagihan.statusBayar),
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
                                  : SehatiFormat.rupiah(tagihan.biayaPeriksa),
                            ),
                            KeyValueRow(
                              label: 'Biaya obat',
                              value: r.penjamin == PenjaminType.bpjs
                                  ? 'Rp0 (BPJS)'
                                  : SehatiFormat.rupiah(tagihan.biayaObat),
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
                                      SehatiFormat.dateTimeShort(h.diubahAt),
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
        );
      },
    );
  }
}
