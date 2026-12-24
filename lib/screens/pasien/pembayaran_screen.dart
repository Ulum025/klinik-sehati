import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../config/app_theme.dart';
import '../../models/klinik_models.dart';
import '../../services/formatters.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';

/// P29–P32 & P38–P41 · Detail tagihan, Pembayaran QRIS (upload gambar base64 asli
/// tersimpan di SQLite + pratinjau + unggah ulang membuat baris baru) & Tunai di loket.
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
            appBar: AppBar(title: const Text('Detail tagihan')),
            body: const EmptyStateView(
              icon: Icons.receipt_long_outlined,
              title: 'Tagihan belum terbit',
              message:
                  'Tagihan pasien Umum diterbitkan otomatis setelah pemeriksaan selesai.',
            ),
          );
        }

        final res = foundRes.first;
        final pasien = controller.pasienById(res.pasienId);
        final poli = controller.poliForReservasi(res);
        final dokter = controller.dokterForReservasi(res);
        final attempts = controller.percobaanForTagihan(tagihan.tagihanId);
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
                        children: [
                          KeyValueRow(
                              label: 'Tagihan', value: tagihan.nomorTagihan),
                          KeyValueRow(
                              label: 'Pasien', value: pasien?.nama ?? '-'),
                          KeyValueRow(label: 'Poli', value: poli?.nama ?? '-'),
                          KeyValueRow(
                              label: 'Dokter', value: dokter?.nama ?? '-'),
                          const Divider(height: 20),
                          KeyValueRow(
                            label: 'Pemeriksaan',
                            value: SehatiFormat.rupiah(tagihan.biayaPeriksa),
                          ),
                          KeyValueRow(
                            label: 'Obat',
                            value: SehatiFormat.rupiah(tagihan.biayaObat),
                          ),
                          const Divider(height: 20),
                          KeyValueRow(
                            label: 'Total tagihan',
                            value: SehatiFormat.rupiah(tagihan.total),
                            strong: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (tagihan.statusBayar == StatusBayar.lunas) ...[
                    const InfoBanner(
                      icon: Icons.check_circle_outline_rounded,
                      text:
                          'Pembayaran telah dikonfirmasi oleh petugas klinik. Simpan nomor tagihan ini sebagai referensi.',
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
                          'Bukti sudah dikirim. Admin akan memeriksa bukti Anda. Jangan bayar ulang.',
                    ),
                  ] else if (tagihan.statusBayar ==
                      StatusBayar.menungguPembayaran) ...[
                    const InfoBanner(
                      icon: Icons.storefront_outlined,
                      text:
                          'Sebutkan nomor tagihan dan serahkan uang di loket. Status berubah menjadi Lunas setelah petugas mencatat penerimaan.',
                      foreground: SehatiColors.warningFg,
                      background: SehatiColors.warningBg,
                    ),
                  ] else if (tagihan.statusBayar == StatusBayar.ditolak) ...[
                    InfoBanner(
                      icon: Icons.cancel_outlined,
                      text:
                          'Bukti QRIS ditolak. Alasan dari admin: "${latest?.alasanPenolakan ?? 'Periksa kembali bukti Anda.'}" — Unggah ulang bukti tanpa membayar ulang.',
                      foreground: SehatiColors.errorFg,
                      background: SehatiColors.errorBg,
                    ),
                  ] else ...[
                    const InfoBanner(
                      icon: Icons.info_outline_rounded,
                      text:
                          'Pembayaran ini simulasi tanpa payment gateway. Status antrean tidak berubah karena pembayaran.',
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
                    Text('Riwayat percobaan pembayaran (${attempts.length})',
                        style: SehatiTheme.sectionTitle),
                    const SizedBox(height: 8),
                    ...attempts.map(
                      (a) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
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
                                Text(SehatiFormat.dateTimeShort(a.createdAt),
                                    style: SehatiTheme.caption),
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

/// P30, P41, P38 · Pembayaran QRIS simulasi + unggah & pratinjau bukti asli.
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
  bool _sending = false;

  Future<void> _pickProof(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 75,
      );
      if (picked != null && mounted) {
        final bytes = await picked.readAsBytes();
        final ext = picked.name.toLowerCase().endsWith('.png') ? 'png' : 'jpeg';
        final dataUrl = 'data:image/$ext;base64,${base64Encode(bytes)}';
        setState(() {
          _selectedPath = dataUrl;
          _selectedName = picked.name;
        });
        return;
      }
    } catch (_) {
      // Fallback simulasi jika kamera/galeri tidak tersedia di platform ini.
    }
    if (!mounted) return;
    final stamp = DateTime.now();
    setState(() {
      _selectedPath =
          'simulasi://bukti-qris-${stamp.millisecondsSinceEpoch}.jpg';
      _selectedName =
          'bukti-qris-${stamp.day.toString().padLeft(2, '0')}${stamp.month.toString().padLeft(2, '0')}${stamp.year.toString().substring(2)}.jpg';
    });
    showSehatiSnackBar(
      context,
      'Menggunakan lampiran bukti simulasi: $_selectedName',
    );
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
                    Text('QRIS · BAYAR & UNGGAH BUKTI',
                        style: SehatiTheme.eyebrow),
                    const SizedBox(height: 4),
                    Text(
                      'Pembayaran QRIS',
                      style: SehatiTheme.pageTitle,
                    ),
                    Text(
                      'Bayar melalui aplikasi pembayaran di luar Klinik Sehati, lalu unggah screenshot buktinya.',
                      style: SehatiTheme.caption,
                    ),
                    const SizedBox(height: 16),
                    SimulatedQrisCard(
                      nomorTagihan: widget.tagihan.nomorTagihan,
                      total: widget.tagihan.total,
                    ),
                    const SizedBox(height: 16),
              if (_selectedName != null) ...[
                Text('Pratinjau bukti QRIS', style: SehatiTheme.sectionTitle),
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
                  label: Text(_sending ? 'Mengirim...' : 'Kirim Bukti'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => _pickProof(ImageSource.gallery),
                  icon: const Icon(Icons.swap_horiz_rounded),
                  label: const Text('Ganti bukti'),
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
                  label: const Text('Ambil foto bukti'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    final now = DateTime.now();
                    setState(() {
                      _selectedPath = 'simulasi://bukti-qris-demo.jpg';
                      _selectedName =
                          'bukti-qris-${now.day.toString().padLeft(2, '0')}${now.month.toString().padLeft(2, '0')}${now.year.toString().substring(2)}.jpg';
                    });
                  },
                  child: const Text('Gunakan foto bukti simulasi'),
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
