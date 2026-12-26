import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../models/klinik_models.dart';
import '../../services/formatters.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';
import 'admin_pasien_screens.dart';
import 'admin_reservasi_antrean.dart';

/// A11 · Daftar transaksi modern dengan filter status awal dari Dasbor.
/// Setiap kartu transaksi dapat dibuka ke halaman detail pemeriksaan & obat.
class AdminTransaksiScreen extends StatefulWidget {
  const AdminTransaksiScreen({
    super.key,
    required this.controller,
    this.focusTagihanId,
    this.initialFilter,
  });

  final KlinikController controller;
  final String? focusTagihanId;
  final StatusBayar? initialFilter;

  @override
  State<AdminTransaksiScreen> createState() => _AdminTransaksiScreenState();
}

class _AdminTransaksiScreenState extends State<AdminTransaksiScreen> {
  String _query = '';
  late StatusBayar? _filter = widget.initialFilter;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final kata = _query.trim().toLowerCase();
        final all = c.tagihanList;
        final list = all.where((t) {
          if (_filter != null && t.statusBayar != _filter) return false;
          if (kata.isEmpty) return true;
          final r = c.reservasiById(t.reservasiId);
          final pasien = r != null ? c.pasienById(r.pasienId) : null;
          return t.nomorTagihan.toLowerCase().contains(kata) ||
              (pasien?.nama.toLowerCase().contains(kata) ?? false) ||
              (pasien?.nomorRm.toLowerCase().contains(kata) ?? false);
        }).toList();

        return Scaffold(
          backgroundColor: SehatiColors.ivory,
          body: Column(
            children: [
              SehatiAppHeader(onBack: () => Navigator.pop(context)),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                        maxWidth: SehatiTheme.maxContentWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Transaksi & obat', style: SehatiTheme.pageTitle),
                        Text(
                          'Ketuk transaksi untuk melihat rincian pemeriksaan, daftar obat, dan verifikasi.',
                          style: SehatiTheme.caption,
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search_rounded),
                            hintText: 'Cari nomor transaksi, pasien, atau RM',
                            suffixIcon: _query.isNotEmpty
                                ? IconButton(
                                    tooltip: 'Hapus pencarian',
                                    icon: const Icon(Icons.close_rounded),
                                    onPressed: () =>
                                        setState(() => _query = ''),
                                  )
                                : null,
                          ),
                          onChanged: (v) => setState(() => _query = v),
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              ChoiceChip(
                                selected: _filter == null,
                                selectedColor: SehatiColors.leafGreen,
                                labelStyle: SehatiTheme.label.copyWith(
                                  fontSize: 12.5,
                                  color: _filter == null
                                      ? SehatiColors.warmWhite
                                      : SehatiColors.forestInk,
                                ),
                                label: Text('Semua (${all.length})'),
                                onSelected: (_) =>
                                    setState(() => _filter = null),
                              ),
                              const SizedBox(width: 8),
                              ...StatusBayar.values.map(
                                (st) => Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    selected: _filter == st,
                                    selectedColor: SehatiColors.leafGreen,
                                    labelStyle: SehatiTheme.label.copyWith(
                                      fontSize: 12.5,
                                      color: _filter == st
                                          ? SehatiColors.warmWhite
                                          : SehatiColors.forestInk,
                                    ),
                                    label: Text(
                                        '${st.label} (${c.countTagihanByStatus(st)})'),
                                    onSelected: (_) =>
                                        setState(() => _filter = st),
                                  ),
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
              Expanded(
                child: list.isEmpty
                    ? EmptyStateView(
                        icon: Icons.receipt_long_outlined,
                        title: all.isEmpty
                            ? 'Belum ada tagihan'
                            : 'Tidak ada transaksi cocok',
                        message: all.isEmpty
                            ? 'Tagihan terbit otomatis setelah status antrean menjadi Selesai.'
                            : 'Ubah pencarian atau reset filter status.',
                        actionLabel: all.isEmpty ? null : 'Reset filter',
                        onAction: all.isEmpty
                            ? null
                            : () => setState(() {
                                  _query = '';
                                  _filter = null;
                                }),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final t = list[i];
                          final r = c.reservasiById(t.reservasiId);
                          if (r == null) return const SizedBox.shrink();
                          final pasien = c.pasienById(r.pasienId);
                          final highlighted =
                              t.tagihanId == widget.focusTagihanId;

                          return Align(
                            alignment: Alignment.topCenter,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                  maxWidth: SehatiTheme.maxContentWidth),
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Card(
                                  color: highlighted
                                      ? SehatiColors.softMint
                                      : SehatiColors.warmWhite,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(
                                        SehatiTheme.radiusCard),
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            AdminDetailTransaksiScreen(
                                          controller: c,
                                          tagihanId: t.tagihanId,
                                        ),
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(15),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  t.nomorTagihan,
                                                  style: SehatiTheme.bodyStrong,
                                                ),
                                              ),
                                              StatusBadge.pembayaran(
                                                  t.statusBayar),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            '${pasien?.nama ?? '-'} · ${pasien?.nomorRm ?? '-'}',
                                            style: SehatiTheme.body.copyWith(
                                              fontSize: 13.5,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${SehatiFormat.dateShort(t.terbitAt)} · Antrean ${r.nomorAntrean}',
                                            style: SehatiTheme.caption
                                                .copyWith(fontSize: 12),
                                          ),
                                          const Divider(height: 16),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Total tagihan',
                                                style: SehatiTheme.caption,
                                              ),
                                              Row(
                                                children: [
                                                  Text(
                                                    r.penjamin ==
                                                            PenjaminType.bpjs
                                                        ? 'Rp0 (BPJS)'
                                                        : SehatiFormat.rupiah(
                                                            t.total),
                                                    style: SehatiTheme
                                                        .bodyStrong
                                                        .copyWith(
                                                      color: SehatiColors
                                                          .leafGreen,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  const Icon(
                                                    Icons
                                                        .chevron_right_rounded,
                                                    size: 18,
                                                    color:
                                                        SehatiColors.leafGreen,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ],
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
            ],
          ),
        );
      },
    );
  }
}

/// Detail transaksi admin: memisahkan rincian pemeriksaan & daftar obat riil
/// dari SQLite v4 (`obat_resep`) lengkap dengan aksi pembayaran & penutupan.
class AdminDetailTransaksiScreen extends StatelessWidget {
  const AdminDetailTransaksiScreen({
    super.key,
    required this.controller,
    required this.tagihanId,
  });

  final KlinikController controller;
  final String tagihanId;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final t = c.tagihanById(tagihanId);
        if (t == null) {
          return Scaffold(
            backgroundColor: SehatiColors.ivory,
            body: Column(
              children: [
                SehatiAppHeader(onBack: () => Navigator.pop(context)),
                const Expanded(
                  child: EmptyStateView(
                    icon: Icons.error_outline_rounded,
                    title: 'Transaksi tidak ditemukan',
                    message: 'Data transaksi tidak tersedia.',
                  ),
                ),
              ],
            ),
          );
        }

        final r = c.reservasiById(t.reservasiId);
        if (r == null) return const SizedBox.shrink();
        final pasien = c.pasienById(r.pasienId);
        final poli = c.poliForReservasi(r);
        final doc = c.dokterForReservasi(r);
        final obatList = c.obatResepForReservasi(r.reservasiId);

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
                              child: Text('Detail transaksi',
                                  style: SehatiTheme.pageTitle),
                            ),
                            Flexible(
                              fit: FlexFit.loose,
                              child: StatusBadge.pembayaran(t.statusBayar),
                            ),
                          ],
                        ),
                        Text(t.nomorTagihan, style: SehatiTheme.eyebrow),
                        const SizedBox(height: 14),

                        // Info pasien (klik -> Detail Pasien)
                        if (pasien != null)
                          Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(14),
                              leading: SehatiUserAvatar(
                                nama: pasien.nama,
                                fotoPath: c.fotoPathForPasien(pasien),
                                size: 46,
                              ),
                              title: Text(pasien.nama,
                                  style: SehatiTheme.bodyStrong),
                              subtitle: Text(
                                '${pasien.nomorRm} · ${SehatiFormat.dateShort(t.terbitAt)}',
                                style: SehatiTheme.caption,
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded,
                                  color: SehatiColors.leafGreen),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AdminDetailPasienScreen(
                                    controller: c,
                                    pasienId: pasien.pasienId,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 12),

                        // Rincian biaya pemeriksaan terpisah
                        Container(
                          decoration: sehatiCardDecoration(),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Rincian pemeriksaan',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: SehatiTheme.sectionTitle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  TextButton(
                                    style: TextButton.styleFrom(
                                      minimumSize: const Size(0, 36),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8),
                                    ),
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            AdminDetailReservasiScreen(
                                          controller: c,
                                          reservasiId: r.reservasiId,
                                        ),
                                      ),
                                    ),
                                    child: const Text('Kunjungan →'),
                                  ),
                                ],
                              ),
                              KeyValueRow(
                                  label: 'Nomor antrean',
                                  value: r.nomorAntrean),
                              KeyValueRow(
                                  label: 'Poli', value: poli?.nama ?? '-'),
                              KeyValueRow(
                                  label: 'Dokter', value: doc?.nama ?? '-'),
                              KeyValueRow(
                                  label: 'Penjamin', value: r.penjamin.label),
                              KeyValueRow(
                                label: 'Biaya pemeriksaan',
                                value: r.penjamin == PenjaminType.bpjs
                                    ? 'Rp0 (BPJS)'
                                    : SehatiFormat.rupiah(t.biayaPeriksa),
                                strong: true,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Rincian obat interaktif (klik untuk buka/kelola!)
                        SehatiObatListSection(
                          items: obatList,
                          title: 'Rincian obat',
                          initiallyExpanded: false,
                          onAdd: t.statusBayar == StatusBayar.lunas
                              ? null
                              : () => showAddObatResepDialog(
                                    context,
                                    controller: c,
                                    reservasiId: r.reservasiId,
                                  ),
                          onDelete: t.statusBayar == StatusBayar.lunas
                              ? null
                              : (o) async {
                                  final ok = await showSehatiConfirmDialog(
                                    context: context,
                                    title: 'Hapus obat?',
                                    message:
                                        '${o.namaObat} dihapus dan tagihan disesuaikan.',
                                    confirmLabel: 'Hapus',
                                    destructive: true,
                                  );
                                  if (!ok || !context.mounted) return;
                                  final res =
                                      await c.deleteObatResep(o.obatId);
                                  if (!context.mounted) return;
                                  showSehatiSnackBar(context, res.message,
                                      isError: !res.isOk);
                                },
                        ),
                        const SizedBox(height: 12),

                        // Total keseluruhan
                        Container(
                          decoration: sehatiCardDecoration(
                            color: SehatiColors.softMint,
                            borderColor: SehatiColors.leafGreen
                                .withValues(alpha: 0.28),
                          ),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              KeyValueRow(
                                label: 'Biaya pemeriksaan',
                                value: r.penjamin == PenjaminType.bpjs
                                    ? 'Rp0'
                                    : SehatiFormat.rupiah(t.biayaPeriksa),
                              ),
                              KeyValueRow(
                                label: 'Subtotal obat (${obatList.length})',
                                value: r.penjamin == PenjaminType.bpjs
                                    ? 'Rp0'
                                    : SehatiFormat.rupiah(t.biayaObat),
                              ),
                              const Divider(height: 18),
                              KeyValueRow(
                                label: 'Total tagihan',
                                value: r.penjamin == PenjaminType.bpjs
                                    ? 'Rp0 (BPJS)'
                                    : SehatiFormat.rupiah(t.total),
                                valueColor: SehatiColors.leafGreen,
                                strong: true,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Tombol aksi sesuai status pembayaran
                        if (t.statusBayar == StatusBayar.menungguVerifikasi)
                          FilledButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => VerifikasiQrisScreen(
                                  controller: c,
                                  tagihan: t,
                                  reservasi: r,
                                ),
                              ),
                            ),
                            icon: const Icon(Icons.fact_check_outlined),
                            label: const Text('Verifikasi bukti QRIS'),
                          ),
                        if (t.statusBayar == StatusBayar.belumDibayar ||
                            t.statusBayar == StatusBayar.menungguPembayaran)
                          FilledButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CatatTunaiScreen(
                                  controller: c,
                                  tagihan: t,
                                  reservasi: r,
                                ),
                              ),
                            ),
                            icon: const Icon(Icons.payments_outlined),
                            label: const Text('Catat pembayaran tunai'),
                          ),
                        if ((t.statusBayar == StatusBayar.lunas ||
                                t.statusBayar == StatusBayar.bpjs) &&
                            !r.sudahDitutup)
                          FilledButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ObatPenutupanScreen(
                                  controller: c,
                                  reservasiId: r.reservasiId,
                                  nomorTagihan: t.nomorTagihan,
                                ),
                              ),
                            ),
                            icon: const Icon(Icons.local_pharmacy_outlined),
                            label: const Text('Kelola obat & tutup kunjungan'),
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

/// A33–A34 · Verifikasi / Tolak bukti QRIS lengkap dengan pratinjau gambar & audit log.
class VerifikasiQrisScreen extends StatefulWidget {
  const VerifikasiQrisScreen({
    super.key,
    required this.controller,
    required this.tagihan,
    required this.reservasi,
  });

  final KlinikController controller;
  final Tagihan tagihan;
  final Reservasi reservasi;

  @override
  State<VerifikasiQrisScreen> createState() => _VerifikasiQrisScreenState();
}

class _VerifikasiQrisScreenState extends State<VerifikasiQrisScreen> {
  final _alasanCtrl = TextEditingController(
    text: 'Nominal atau referensi tidak terbaca. Unggah bukti yang jelas.',
  );

  @override
  void dispose() {
    _alasanCtrl.dispose();
    super.dispose();
  }

  Future<void> _tolak() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Expanded(
              child: Text('Tolak bukti QRIS', style: SehatiTheme.sectionTitle),
            ),
            SehatiCloseButton(onPressed: () => Navigator.pop(ctx, false)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Berikan alasan agar pasien tahu apa yang perlu diperbaiki.',
              style: SehatiTheme.caption,
            ),
            const SizedBox(height: 12),
            SehatiFormField(
              label: 'Alasan penolakan',
              requiredField: true,
              child: TextField(
                controller: _alasanCtrl,
                maxLines: 3,
                decoration:
                    const InputDecoration(hintText: 'Tulis alasan penolakan'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batalkan'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: SehatiColors.errorFg,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Kirim alasan'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    if (_alasanCtrl.text.trim().isEmpty) {
      showSehatiSnackBar(context, 'Alasan penolakan wajib diisi.',
          isError: true);
      return;
    }
    final res = await widget.controller.rejectQris(
      tagihanId: widget.tagihan.tagihanId,
      alasan: _alasanCtrl.text,
    );
    if (!mounted) return;
    showSehatiSnackBar(context, res.message, isError: !res.isOk);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final pasien = widget.controller.pasienById(widget.reservasi.pasienId);
    final attempts =
        widget.controller.percobaanForTagihan(widget.tagihan.tagihanId);
    final latest = attempts.isEmpty ? null : attempts.first;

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
                    Text('Verifikasi bukti QRIS', style: SehatiTheme.pageTitle),
                    Text(
                      'Cocokkan nominal, waktu, dan referensi pembayaran.',
                      style: SehatiTheme.caption,
                    ),
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: [
                            KeyValueRow(
                                label: 'Tagihan',
                                value: widget.tagihan.nomorTagihan),
                            KeyValueRow(
                                label: 'Pasien', value: pasien?.nama ?? '-'),
                            KeyValueRow(
                              label: 'Total tagihan',
                              value: SehatiFormat.rupiah(widget.tagihan.total),
                              strong: true,
                            ),
                            KeyValueRow(
                              label: 'Percobaan ke-',
                              value: '${attempts.length}',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text('Lampiran bukti terbaru',
                        style: SehatiTheme.sectionTitle),
                    const SizedBox(height: 8),
                    SehatiProofPreview(
                      buktiPath: latest?.buktiPath,
                      buktiLabel: latest?.buktiLabel,
                      nomorTagihan: widget.tagihan.nomorTagihan,
                      total: widget.tagihan.total,
                    ),
                    const SizedBox(height: 14),
                    const InfoBanner(
                      icon: Icons.info_outline_rounded,
                      text: 'Pelunasan tidak mengubah status antrean pasien.',
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () async {
                        final res = await widget.controller
                            .verifyQrisLunas(widget.tagihan.tagihanId);
                        if (!context.mounted) return;
                        showSehatiSnackBar(context, res.message,
                            isError: !res.isOk);
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      label: const Text('Verifikasi & tandai Lunas'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: SehatiColors.errorFg,
                        side: const BorderSide(color: SehatiColors.errorFg),
                      ),
                      onPressed: _tolak,
                      icon: const Icon(Icons.cancel_outlined),
                      label: const Text('Tolak bukti'),
                    ),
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

/// A16 · Catat pembayaran tunai di loket.
class CatatTunaiScreen extends StatefulWidget {
  const CatatTunaiScreen({
    super.key,
    required this.controller,
    required this.tagihan,
    required this.reservasi,
  });

  final KlinikController controller;
  final Tagihan tagihan;
  final Reservasi reservasi;

  @override
  State<CatatTunaiScreen> createState() => _CatatTunaiScreenState();
}

class _CatatTunaiScreenState extends State<CatatTunaiScreen> {
  bool _confirmed = false;

  @override
  Widget build(BuildContext context) {
    final pasien = widget.controller.pasienById(widget.reservasi.pasienId);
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
                    Text('Catat pembayaran tunai',
                        style: SehatiTheme.pageTitle),
                    Text(
                      'Catat pelunasan hanya setelah petugas menerima uang di loket.',
                      style: SehatiTheme.caption,
                    ),
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: [
                            KeyValueRow(
                                label: 'Tagihan',
                                value: widget.tagihan.nomorTagihan),
                            KeyValueRow(
                                label: 'Pasien', value: pasien?.nama ?? '-'),
                            KeyValueRow(
                              label: 'Biaya pemeriksaan',
                              value: SehatiFormat.rupiah(
                                  widget.tagihan.biayaPeriksa),
                            ),
                            KeyValueRow(
                              label: 'Biaya obat',
                              value:
                                  SehatiFormat.rupiah(widget.tagihan.biayaObat),
                            ),
                            const Divider(height: 18),
                            KeyValueRow(
                              label: 'Total tagihan',
                              value: SehatiFormat.rupiah(widget.tagihan.total),
                              strong: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    CheckboxListTile(
                      value: _confirmed,
                      onChanged: (v) => setState(() => _confirmed = v ?? false),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(
                        'Saya telah menerima ${SehatiFormat.rupiah(widget.tagihan.total)} dari ${pasien?.nama ?? 'pasien'} di loket.',
                        style: SehatiTheme.body.copyWith(fontSize: 14),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: !_confirmed
                          ? null
                          : () async {
                              final res = await widget.controller
                                  .confirmTunaiLunas(widget.tagihan.tagihanId);
                              if (!context.mounted) return;
                              showSehatiSnackBar(context, res.message,
                                  isError: !res.isOk);
                              Navigator.pop(context);
                            },
                      child: const Text('Konfirmasi uang diterima'),
                    ),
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

/// A36–A38 · Persiapan obat & Penutupan kunjungan.
class ObatPenutupanScreen extends StatelessWidget {
  const ObatPenutupanScreen({
    super.key,
    required this.controller,
    required this.reservasiId,
    required this.nomorTagihan,
  });

  final KlinikController controller;
  final String reservasiId;
  final String nomorTagihan;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final r = controller.reservasiById(reservasiId);
        if (r == null) {
          return Scaffold(
            backgroundColor: SehatiColors.ivory,
            body: Column(
              children: [
                SehatiAppHeader(onBack: () => Navigator.pop(context)),
                const Expanded(
                  child: EmptyStateView(
                    icon: Icons.error_outline_rounded,
                    title: 'Data tidak ditemukan',
                    message: 'Kunjungan ini tidak tersedia.',
                  ),
                ),
              ],
            ),
          );
        }
        final pasien = controller.pasienById(r.pasienId);
        final obatList = controller.obatResepForReservasi(r.reservasiId);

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
                        Text('Obat & penutupan', style: SehatiTheme.pageTitle),
                        Text(
                          '${pasien?.nama ?? '-'} · $nomorTagihan',
                          style: SehatiTheme.caption,
                        ),
                        const SizedBox(height: 14),
                        SehatiObatListSection(
                          items: obatList,
                          initiallyExpanded: true,
                        ),
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    StatusBadge.success('Pemeriksaan selesai'),
                                    StatusBadge.success(
                                      r.penjamin == PenjaminType.bpjs
                                          ? 'Ditanggung BPJS'
                                          : 'Pembayaran lunas',
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Text('Status persiapan obat',
                                    style: SehatiTheme.label),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    StatusObat.belumDisiapkan,
                                    StatusObat.sedangDisiapkan,
                                    StatusObat.siapDiambil,
                                  ].map((st) {
                                    final selected = r.statusObat == st;
                                    return ChoiceChip(
                                      selected: selected,
                                      selectedColor: SehatiColors.softMint,
                                      label: Text(st.label),
                                      onSelected: r.sudahDitutup
                                          ? null
                                          : (_) async {
                                              final res = await controller
                                                  .updateStatusObat(
                                                      r.reservasiId, st);
                                              if (!context.mounted) return;
                                              showSehatiSnackBar(
                                                  context, res.message,
                                                  isError: !res.isOk);
                                            },
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (r.sudahDitutup)
                          const InfoBanner(
                            icon: Icons.check_circle_outline_rounded,
                            text:
                                'Obat sudah diserahkan dan kunjungan sudah ditutup.',
                            foreground: SehatiColors.successFg,
                            background: SehatiColors.successBg,
                          )
                        else
                          FilledButton.icon(
                            onPressed: () async {
                              final res = await controller
                                  .closeKunjungan(r.reservasiId);
                              if (!context.mounted) return;
                              showSehatiSnackBar(context, res.message,
                                  isError: !res.isOk);
                              Navigator.pop(context);
                            },
                            icon: const Icon(Icons.task_alt_rounded),
                            label: const Text(
                              'Konfirmasi obat diserahkan & tutup kunjungan',
                            ),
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
