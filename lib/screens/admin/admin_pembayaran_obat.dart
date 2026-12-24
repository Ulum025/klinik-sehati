import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../models/klinik_models.dart';
import '../../services/formatters.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';

/// A11 · Daftar transaksi (pencarian + filter status),
/// A33–A35 · Verifikasi/Tolak QRIS dengan pratinjau bukti asli,
/// A16 · Catat Tunai, A36–A38 · Persiapan obat & Penutupan kunjungan.
class AdminTransaksiScreen extends StatefulWidget {
  const AdminTransaksiScreen({
    super.key,
    required this.controller,
    this.focusTagihanId,
  });

  final KlinikController controller;
  final String? focusTagihanId;

  @override
  State<AdminTransaksiScreen> createState() => _AdminTransaksiScreenState();
}

class _AdminTransaksiScreenState extends State<AdminTransaksiScreen> {
  String _query = '';
  StatusBayar? _filter;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final kata = _query.trim().toLowerCase();
        final all = widget.controller.tagihanList;
        final list = all.where((t) {
          if (_filter != null && t.statusBayar != _filter) return false;
          if (kata.isEmpty) return true;
          final resList = widget.controller.reservasiList
              .where((r) => r.reservasiId == t.reservasiId)
              .toList();
          final pasien = resList.isNotEmpty
              ? widget.controller
                      .pasienById(resList.first.pasienId)
                      ?.nama
                      .toLowerCase() ??
                  ''
              : '';
          return t.nomorTagihan.toLowerCase().contains(kata) ||
              pasien.contains(kata);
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
                        Text('ADMIN · TRANSAKSI', style: SehatiTheme.eyebrow),
                        Text('Daftar transaksi', style: SehatiTheme.pageTitle),
                        const SizedBox(height: 4),
                        Text(
                          'Pilih tagihan untuk melihat status dan tindakan yang tersedia.',
                          style: SehatiTheme.caption,
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search_rounded),
                            hintText: 'Cari nomor tagihan atau nama pasien',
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
                                backgroundColor: SehatiColors.warmWhite,
                                labelStyle: SehatiTheme.label.copyWith(
                                  fontSize: 12.5,
                                  color: _filter == null
                                      ? SehatiColors.warmWhite
                                      : SehatiColors.leafGreen,
                                ),
                                side: const BorderSide(
                                    color: SehatiColors.sageBorder),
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
                                    backgroundColor: SehatiColors.warmWhite,
                                    labelStyle: SehatiTheme.label.copyWith(
                                      fontSize: 12.5,
                                      color: _filter == st
                                          ? SehatiColors.warmWhite
                                          : SehatiColors.leafGreen,
                                    ),
                                    side: const BorderSide(
                                        color: SehatiColors.sageBorder),
                                    label: Text(
                                        '${st.label} (${widget.controller.countTagihanByStatus(st)})'),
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
                            ? 'Tagihan pasien Umum terbit otomatis setelah status antrean menjadi Selesai.'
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
                        padding: const EdgeInsets.all(16),
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final t = list[i];
                          final foundRes = widget.controller.reservasiList
                              .where((r) => r.reservasiId == t.reservasiId)
                              .toList();
                          if (foundRes.isEmpty) return const SizedBox.shrink();
                          final r = foundRes.first;
                          final pasien =
                              widget.controller.pasienById(r.pasienId);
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
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(t.nomorTagihan,
                                                  style: SehatiTheme.bodyStrong),
                                            ),
                                            StatusBadge.pembayaran(
                                                t.statusBayar),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${r.nomorAntrean} · ${pasien?.nama ?? '-'} · ${r.penjamin.label}',
                                          style: SehatiTheme.caption,
                                        ),
                                        Text(
                                          r.penjamin == PenjaminType.bpjs
                                              ? 'Tidak ada tagihan loket'
                                              : 'Periksa ${SehatiFormat.rupiah(t.biayaPeriksa)} + Obat ${SehatiFormat.rupiah(t.biayaObat)} = ${SehatiFormat.rupiah(t.total)}',
                                          style: SehatiTheme.caption.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: SehatiColors.leafGreen,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Obat: ${r.statusObat.label}${r.sudahDitutup ? ' · Kunjungan ditutup' : ''}',
                                          style: SehatiTheme.caption
                                              .copyWith(fontSize: 12),
                                        ),
                                        const SizedBox(height: 10),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: [
                                            if (t.statusBayar ==
                                                StatusBayar.menungguVerifikasi)
                                              FilledButton.icon(
                                                style: FilledButton.styleFrom(
                                                  minimumSize:
                                                      const Size(0, 42),
                                                ),
                                                onPressed: () => Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        VerifikasiQrisScreen(
                                                      controller:
                                                          widget.controller,
                                                      tagihan: t,
                                                      reservasi: r,
                                                    ),
                                                  ),
                                                ),
                                                icon: const Icon(
                                                    Icons.fact_check_outlined,
                                                    size: 18),
                                                label: const Text(
                                                    'Verifikasi QRIS'),
                                              ),
                                            if (t.statusBayar ==
                                                    StatusBayar.belumDibayar ||
                                                t.statusBayar ==
                                                    StatusBayar
                                                        .menungguPembayaran)
                                              OutlinedButton.icon(
                                                style: OutlinedButton.styleFrom(
                                                  minimumSize:
                                                      const Size(0, 42),
                                                ),
                                                onPressed: () => Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        CatatTunaiScreen(
                                                      controller:
                                                          widget.controller,
                                                      tagihan: t,
                                                      reservasi: r,
                                                    ),
                                                  ),
                                                ),
                                                icon: const Icon(
                                                    Icons.payments_outlined,
                                                    size: 18),
                                                label:
                                                    const Text('Catat Tunai'),
                                              ),
                                            if ((t.statusBayar ==
                                                        StatusBayar.lunas ||
                                                    t.statusBayar ==
                                                        StatusBayar.bpjs) &&
                                                !r.sudahDitutup)
                                              FilledButton.icon(
                                                style: FilledButton.styleFrom(
                                                  minimumSize:
                                                      const Size(0, 42),
                                                ),
                                                onPressed: () => Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        ObatPenutupanScreen(
                                                      controller:
                                                          widget.controller,
                                                      reservasiId:
                                                          r.reservasiId,
                                                      nomorTagihan:
                                                          t.nomorTagihan,
                                                    ),
                                                  ),
                                                ),
                                                icon: const Icon(
                                                    Icons
                                                        .local_pharmacy_outlined,
                                                    size: 18),
                                                label: const Text(
                                                    'Obat & tutup kunjungan'),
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
        title: const Text('Tolak bukti QRIS'),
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
      appBar: AppBar(title: const Text('Verifikasi bukti QRIS')),
      body: SingleChildScrollView(
        child: ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('ADMIN · QRIS', style: SehatiTheme.eyebrow),
              const SizedBox(height: 4),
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
                      KeyValueRow(label: 'Pasien', value: pasien?.nama ?? '-'),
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
              Text('Lampiran bukti terbaru', style: SehatiTheme.sectionTitle),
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
                  showSehatiSnackBar(context, res.message, isError: !res.isOk);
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
      appBar: AppBar(title: const Text('Catat pembayaran tunai')),
      body: SingleChildScrollView(
        child: ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('ADMIN · TUNAI', style: SehatiTheme.eyebrow),
              const SizedBox(height: 4),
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
                      KeyValueRow(label: 'Pasien', value: pasien?.nama ?? '-'),
                      KeyValueRow(
                        label: 'Biaya pemeriksaan',
                        value:
                            SehatiFormat.rupiah(widget.tagihan.biayaPeriksa),
                      ),
                      KeyValueRow(
                        label: 'Biaya obat',
                        value: SehatiFormat.rupiah(widget.tagihan.biayaObat),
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
        final found = controller.reservasiList
            .where((r) => r.reservasiId == reservasiId)
            .toList();
        if (found.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Obat & kunjungan')),
            body: const EmptyStateView(
              icon: Icons.error_outline_rounded,
              title: 'Data tidak ditemukan',
              message: 'Kunjungan ini tidak tersedia.',
            ),
          );
        }
        final r = found.first;
        final pasien = controller.pasienById(r.pasienId);

        return Scaffold(
          appBar: AppBar(title: const Text('Persiapan obat & penutupan')),
          body: SingleChildScrollView(
            child: ResponsiveBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('ADMIN · FARMASI & KUNJUNGAN',
                      style: SehatiTheme.eyebrow),
                  const SizedBox(height: 4),
                  Text('${pasien?.nama ?? '-'} · $nomorTagihan',
                      style: SehatiTheme.sectionTitle),
                  const SizedBox(height: 14),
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
                                      : 'Pembayaran lunas'),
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
                        final res =
                            await controller.closeKunjungan(r.reservasiId);
                        if (!context.mounted) return;
                        showSehatiSnackBar(context, res.message,
                            isError: !res.isOk);
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.task_alt_rounded),
                      label: const Text(
                          'Konfirmasi obat diserahkan & tutup kunjungan'),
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
