import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../config/app_theme.dart';
import '../../models/klinik_models.dart';
import '../../services/formatters.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';

/// P29–P32 & P38–P41 · Detail tagihan & Pembayaran QRIS (timer realtime,
/// perbesar QR untuk scan, salin nominal, unggah bukti dari galeri/kamera) & Tunai.
class DetailTagihanScreen extends StatelessWidget {
  const DetailTagihanScreen({
    super.key,
    required this.controller,
    required this.reservasiId,
  });

  final KlinikController controller;
  final String reservasiId;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final foundRes = controller.reservasiList
            .where((r) => r.reservasiId == reservasiId)
            .toList();
        final tagihan = controller.tagihanForReservasi(reservasiId);
        if (foundRes.isEmpty || tagihan == null) {
          return Scaffold(
            backgroundColor: SehatiColors.ivory,
            body: Column(
              children: [
                SehatiAppHeader(onBack: () => Navigator.pop(context)),
                const Expanded(
                  child: EmptyStateView(
                    icon: Icons.receipt_long_outlined,
                    title: 'Tagihan belum terbit',
                    message:
                        'Tagihan pasien Umum diterbitkan otomatis setelah pemeriksaan selesai.',
                  ),
                ),
              ],
            ),
          );
        }

        final res = foundRes.first;
        final pasien = controller.pasienById(res.pasienId);
        final poli = controller.poliForReservasi(res);
        final dokter = controller.dokterForReservasi(res);
        final attempts = controller.percobaanForTagihan(tagihan.tagihanId);
        final obatList = controller.obatResepForReservasi(res.reservasiId);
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
                        Text('PEMBAYARAN UMUM', style: SehatiTheme.eyebrow),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text('Detail tagihan',
                                  style: SehatiTheme.pageTitle),
                            ),
                            StatusBadge.pembayaran(tagihan.statusBayar),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Rincian pemeriksaan',
                                    style: SehatiTheme.sectionTitle),
                                const SizedBox(height: 6),
                                KeyValueRow(
                                    label: 'Tagihan',
                                    value: tagihan.nomorTagihan),
                                KeyValueRow(
                                    label: 'Pasien',
                                    value: pasien?.nama ?? '-'),
                                KeyValueRow(
                                    label: 'No. RM',
                                    value: pasien?.nomorRm ?? '-'),
                                KeyValueRow(
                                    label: 'Poli', value: poli?.nama ?? '-'),
                                KeyValueRow(
                                    label: 'Dokter',
                                    value: dokter?.nama ?? '-'),
                                const Divider(height: 20),
                                KeyValueRow(
                                  label: 'Biaya pemeriksaan',
                                  value:
                                      SehatiFormat.rupiah(tagihan.biayaPeriksa),
                                ),
                                KeyValueRow(
                                  label: 'Subtotal obat (${obatList.length})',
                                  value: SehatiFormat.rupiah(tagihan.biayaObat),
                                ),
                                const Divider(height: 20),
                                KeyValueRow(
                                  label: 'Total tagihan',
                                  value: SehatiFormat.rupiah(tagihan.total),
                                  valueColor: SehatiColors.leafGreen,
                                  strong: true,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SehatiObatListSection(
                          items: obatList,
                          title: 'Rincian obat',
                          initiallyExpanded: false,
                          emptyText:
                              'Tidak ada obat resep yang ditagihkan pada kunjungan ini.',
                        ),
                        const SizedBox(height: 14),
                        if (tagihan.statusBayar == StatusBayar.lunas) ...[
                          const InfoBanner(
                            icon: Icons.check_circle_outline_rounded,
                            text:
                                'Pembayaran telah dikonfirmasi lunas oleh petugas klinik. Simpan nomor tagihan sebagai referensi.',
                            foreground: SehatiColors.successFg,
                            background: SehatiColors.successBg,
                          ),
                        ] else if (tagihan.statusBayar == StatusBayar.bpjs) ...[
                          const InfoBanner(
                            icon: Icons.health_and_safety_outlined,
                            text:
                                'Kepesertaan BPJS aktif. Tidak ada tagihan loket untuk kunjungan ini.',
                            foreground: SehatiColors.successFg,
                            background: SehatiColors.successBg,
                          ),
                        ] else if (tagihan.statusBayar ==
                            StatusBayar.menungguVerifikasi) ...[
                          const InfoBanner(
                            icon: Icons.hourglass_top_rounded,
                            text:
                                'Bukti pembayaran telah diterima. Admin sedang memverifikasi transaksi Anda secara realtime.',
                          ),
                        ] else if (tagihan.statusBayar ==
                            StatusBayar.menungguPembayaran) ...[
                          const InfoBanner(
                            icon: Icons.storefront_outlined,
                            text:
                                'Sebutkan nomor tagihan dan serahkan uang di loket. Status berubah otomatis menjadi Lunas setelah diterima.',
                            foreground: SehatiColors.warningFg,
                            background: SehatiColors.warningBg,
                          ),
                        ] else if (tagihan.statusBayar ==
                            StatusBayar.ditolak) ...[
                          InfoBanner(
                            icon: Icons.cancel_outlined,
                            text:
                                'Bukti QRIS ditolak: "${latest?.alasanPenolakan ?? 'Periksa kembali bukti Anda.'}" — Silakan unggah ulang bukti pembayaran.',
                            foreground: SehatiColors.errorFg,
                            background: SehatiColors.errorBg,
                          ),
                        ] else ...[
                          const InfoBanner(
                            icon: Icons.info_outline_rounded,
                            text:
                                'Pilih scan QRIS atau bayar tunai di loket klinik untuk menyelesaikan tagihan.',
                          ),
                        ],
                        const SizedBox(height: 16),
                        if (tagihan.statusBayar == StatusBayar.belumDibayar ||
                            tagihan.statusBayar == StatusBayar.ditolak) ...[
                          FilledButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => QrisPaymentScreen(
                                  controller: controller,
                                  tagihan: tagihan,
                                ),
                              ),
                            ),
                            icon: const Icon(Icons.qr_code_2_rounded),
                            label: Text(
                              tagihan.statusBayar == StatusBayar.ditolak
                                  ? 'Unggah ulang bukti QRIS'
                                  : 'Bayar dengan QRIS',
                            ),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: () async {
                              final res = await controller.chooseTunai(tagihan);
                              if (!context.mounted) return;
                              showSehatiSnackBar(context, res.message);
                            },
                            icon: const Icon(Icons.payments_outlined),
                            label: const Text('Bayar tunai di loket'),
                          ),
                        ],
                        if (attempts.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          Text('Riwayat pembayaran (${attempts.length})',
                              style: SehatiTheme.sectionTitle),
                          const SizedBox(height: 8),
                          ...attempts.map(
                            (a) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Card(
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
                                            child: Text(
                                              '${a.metode.label} · ${a.buktiLabel ?? '-'}',
                                              style: SehatiTheme.bodyStrong
                                                  .copyWith(fontSize: 13.5),
                                            ),
                                          ),
                                          StatusBadge.pembayaran(a.status),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        SehatiFormat.dateTimeShort(a.createdAt),
                                        style: SehatiTheme.caption,
                                      ),
                                      if (a.alasanPenolakan != null &&
                                          a.alasanPenolakan!.isNotEmpty) ...[
                                        const SizedBox(height: 6),
                                        Text(
                                          'Alasan: ${a.alasanPenolakan}',
                                          style: SehatiTheme.caption.copyWith(
                                            color: SehatiColors.errorFg,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                      if (a.metode == MetodeBayar.qris) ...[
                                        const SizedBox(height: 10),
                                        SehatiProofPreview(
                                          buktiPath: a.buktiPath,
                                          buktiLabel: a.buktiLabel,
                                          nomorTagihan: tagihan.nomorTagihan,
                                          total: tagihan.total,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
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

/// Layar Pembayaran QRIS lengkap seperti aplikasi pembayaran nyata:
/// timer mundur 15 menit, perbesar QR, salin nominal, unggah bukti dari galeri/kamera.
class QrisPaymentScreen extends StatefulWidget {
  const QrisPaymentScreen({
    super.key,
    required this.controller,
    required this.tagihan,
  });

  final KlinikController controller;
  final Tagihan tagihan;

  @override
  State<QrisPaymentScreen> createState() => _QrisPaymentScreenState();
}

class _QrisPaymentScreenState extends State<QrisPaymentScreen> {
  String? _selectedPath;
  String? _selectedName;
  int _selectedSizeKb = 0;
  bool _sending = false;
  late Timer _countdownTimer;
  int _secondsLeft = 15 * 60;

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer.cancel();
    super.dispose();
  }

  String get _timerLabel {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _showFullQr() {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('QRIS Klinik Sehati',
                        style: SehatiTheme.sectionTitle),
                  ),
                  SehatiCloseButton(onPressed: () => Navigator.pop(ctx)),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                SehatiFormat.rupiah(widget.tagihan.total),
                style: SehatiTheme.pageTitle
                    .copyWith(color: SehatiColors.leafGreen),
              ),
              const SizedBox(height: 16),
              Image.asset(
                'assets/images/qris_simulasi.png',
                width: 260,
                height: 260,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 10),
              Text(
                widget.tagihan.nomorTagihan,
                style: SehatiTheme.caption,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Tutup'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _copyNominal() async {
    await Clipboard.setData(ClipboardData(text: '${widget.tagihan.total}'));
    if (!mounted) return;
    showSehatiSnackBar(
      context,
      'Nominal ${SehatiFormat.rupiah(widget.tagihan.total)} disalin.',
    );
  }

  Future<void> _pickProof(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 80,
      );
      if (picked != null && mounted) {
        final bytes = await picked.readAsBytes();
        final ext = picked.name.toLowerCase().endsWith('.png') ? 'png' : 'jpeg';
        final dataUrl = 'data:image/$ext;base64,${base64Encode(bytes)}';
        setState(() {
          _selectedPath = dataUrl;
          _selectedName = picked.name;
          _selectedSizeKb = (bytes.length / 1024).ceil();
        });
        return;
      }
    } catch (_) {
      if (!mounted) return;
      showSehatiSnackBar(
        context,
        source == ImageSource.camera
            ? 'Kamera tidak tersedia pada perangkat ini. Silakan pilih dari galeri.'
            : 'Tidak dapat membuka galeri saat ini.',
        isError: true,
      );
    }
  }

  Future<void> _sendProof() async {
    if (_selectedPath == null) return;
    setState(() => _sending = true);
    final res = await widget.controller.submitQrisProof(
      tagihan: widget.tagihan,
      buktiPath: _selectedPath!,
      buktiLabel: _selectedName ?? 'bukti-qris.jpg',
    );
    if (!mounted) return;
    setState(() => _sending = false);
    showSehatiSnackBar(context, res.message);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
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
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('QRIS · BAYAR INSTAN',
                                  style: SehatiTheme.eyebrow),
                              Text('Pembayaran QRIS',
                                  style: SehatiTheme.pageTitle),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: SehatiColors.warningBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.timer_outlined,
                                  size: 15, color: SehatiColors.warningFg),
                              const SizedBox(width: 4),
                              Text(
                                _timerLabel,
                                style: SehatiTheme.label.copyWith(
                                  fontSize: 12.5,
                                  color: SehatiColors.warningFg,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Kartu QRIS interaktif (ketuk untuk perbesar)
                    GestureDetector(
                      onTap: _showFullQr,
                      child: SimulatedQrisCard(
                        nomorTagihan: widget.tagihan.nomorTagihan,
                        total: widget.tagihan.total,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(44)),
                            onPressed: _copyNominal,
                            icon: const Icon(Icons.copy_rounded,
                                size: 17, color: SehatiColors.leafGreen),
                            label: const Text('Salin nominal'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(44)),
                            onPressed: _showFullQr,
                            icon: const Icon(Icons.zoom_in_rounded,
                                size: 19, color: SehatiColors.leafGreen),
                            label: const Text('Perbesar QR'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Langkah pembayaran singkat & jelas
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Cara membayar',
                                style: SehatiTheme.bodyStrong),
                            const SizedBox(height: 6),
                            Text(
                              '1. Scan QRIS di atas dengan e-wallet atau m-banking.\n2. Pastikan nominal sesuai ${SehatiFormat.rupiah(widget.tagihan.total)}.\n3. Unggah screenshot bukti bayar dari galeri di bawah.',
                              style: SehatiTheme.body.copyWith(
                                fontSize: 13.5,
                                height: 1.5,
                                color: SehatiColors.slateGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (_selectedName != null) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Pratinjau bukti bayar',
                              style: SehatiTheme.sectionTitle),
                          if (_selectedSizeKb > 0)
                            Text('$_selectedSizeKb KB',
                                style: SehatiTheme.caption),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SehatiProofPreview(
                        buktiPath: _selectedPath,
                        buktiLabel: _selectedName,
                        nomorTagihan: widget.tagihan.nomorTagihan,
                        total: widget.tagihan.total,
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: _sending ? null : _sendProof,
                        icon: const Icon(Icons.send_rounded),
                        label: Text(
                          _sending
                              ? 'Mengirim bukti...'
                              : 'Konfirmasi & Kirim Bukti',
                        ),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () => _pickProof(ImageSource.gallery),
                        icon: const Icon(Icons.swap_horiz_rounded),
                        label: const Text('Ganti foto dari galeri'),
                      ),
                    ] else ...[
                      FilledButton.icon(
                        onPressed: () => _pickProof(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Pilih foto bukti dari galeri'),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () => _pickProof(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text('Ambil foto bukti kamera'),
                      ),
                    ],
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
