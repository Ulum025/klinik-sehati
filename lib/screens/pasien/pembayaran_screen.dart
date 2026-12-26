import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../config/app_theme.dart';
import '../../models/klinik_models.dart';
import '../../services/formatters.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_motion.dart';
import '../../widgets/sehati_widgets.dart';

/// P29–P32 & P38–P41 · Detail tagihan & Pembayaran QRIS interaktif 5 tahap:
/// 1. Memilih QRIS -> tampil kode QRIS & nominal
/// 2. Menunggu Pembayaran -> animasi banner status + timer 15:00
/// 3. Simulasi scan QRIS mobile banking -> nominal otomatis terisi -> Bayar -> PIN
/// 4. Validasi berhasil -> animasi centang "Pembayaran Berhasil" + status Lunas realtime
/// 5. Validasi gagal -> animasi silang "Pembayaran Belum Berhasil" + opsi Coba Lagi
/// Catatan: Validasi PIN hanya simulasi di memori UI (tidak pernah meminta/menyimpan PIN asli).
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
                                'Pembayaran telah dikonfirmasi lunas. Simpan nomor tagihan sebagai bukti pembayaran Anda.',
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
                                'Bukti QRIS ditolak: "${latest?.alasanPenolakan ?? 'Periksa kembali bukti Anda.'}" — Silakan bayar ulang via QRIS.',
                            foreground: SehatiColors.errorFg,
                            background: SehatiColors.errorBg,
                          ),
                        ] else ...[
                          const InfoBanner(
                            icon: Icons.info_outline_rounded,
                            text:
                                'Pilih QRIS untuk pembayaran instan interaktif atau bayar tunai di loket klinik.',
                          ),
                        ],
                        if (tagihan.statusBayar == StatusBayar.lunas ||
                            tagihan.statusBayar == StatusBayar.bpjs) ...[
                          const SizedBox(height: 12),
                          Builder(builder: (context) {
                            final existingUlasan =
                                controller.ulasanForReservasi(res.reservasiId);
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
                                      size: 30, color: Color(0xFFE59B1B)),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text('Bagaimana layanan kami?',
                                            style: SehatiTheme.bodyStrong),
                                        Text(
                                          'Beri bintang & ulasan untuk ${dokter?.nama ?? 'dokter'}.',
                                          style: SehatiTheme.caption
                                              .copyWith(fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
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
                                        reservasi: res,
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
                            label: const Text('Bayar dengan QRIS'),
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
                                          const SizedBox(width: 6),
                                          Flexible(
                                            fit: FlexFit.loose,
                                            child: StatusBadge.pembayaran(
                                                a.status),
                                          ),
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
                                      if (a.metode == MetodeBayar.qris &&
                                          a.buktiPath != null &&
                                          a.buktiPath!.isNotEmpty) ...[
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

/// Layar Pembayaran QRIS interaktif 5 tahap:
/// Banner animasi "Menunggu Pembayaran" + timer 15:00 + scan simulasi garis laser
/// + sheet Mobile Banking (nominal otomatis terisi + tombol Bayar + keypad PIN simulasi)
/// + dialog animasi Berhasil (centang) / Gagal (silang + Coba Lagi)
/// + opsi unggah bukti manual (Galeri/Kamera) tetap tersedia.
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

class _QrisPaymentScreenState extends State<QrisPaymentScreen>
    with SingleTickerProviderStateMixin {
  String? _selectedPath;
  String? _selectedName;
  int _selectedSizeKb = 0;
  bool _sending = false;
  bool _scanning = false;
  bool _showManualUpload = false;
  late Timer _countdownTimer;
  int _secondsLeft = 15 * 60;

  late final AnimationController _scanAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
      } else {
        _countdownTimer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer.cancel();
    _scanAnim.dispose();
    super.dispose();
  }

  String get _timerLabel {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _resetTimer() {
    setState(() => _secondsLeft = 15 * 60);
    _countdownTimer.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
      } else {
        _countdownTimer.cancel();
      }
    });
  }

  Future<void> _copyNominal() async {
    await Clipboard.setData(ClipboardData(text: '${widget.tagihan.total}'));
    if (!mounted) return;
    showSehatiSnackBar(
      context,
      'Nominal ${SehatiFormat.rupiah(widget.tagihan.total)} disalin.',
    );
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
                width: 240,
                height: 240,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 10),
              Text(widget.tagihan.nomorTagihan, style: SehatiTheme.caption),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _startSimulatedScan();
                },
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: const Text('Pindai dengan Mobile Banking'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _startSimulatedScan() async {
    if (_scanning) return;
    if (_secondsLeft <= 0) {
      await _showFailureDialog(
        reason: 'Waktu pembayaran telah habis. Silakan buat ulang sesi QRIS.',
        resetOnRetry: true,
      );
      return;
    }

    setState(() => _scanning = true);
    _scanAnim.repeat(reverse: true);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    _scanAnim.stop();
    setState(() => _scanning = false);

    final result = await showModalBottomSheet<_SimPayOutcome>(
      context: context,
      isScrollControlled: true,
      backgroundColor: SehatiColors.warmWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _MobileBankingQrisSheet(tagihan: widget.tagihan),
    );

    if (!mounted || result == null) return;

    if (result == _SimPayOutcome.success) {
      setState(() => _sending = true);
      final saveRes = await widget.controller.completeQrisSimulation(
        tagihan: widget.tagihan,
      );
      if (!mounted) return;
      setState(() => _sending = false);
      if (!saveRes.isOk) {
        await _showFailureDialog(reason: saveRes.message);
        return;
      }
      _countdownTimer.cancel();
      await _showSuccessDialog();
    } else if (result == _SimPayOutcome.wrongPin) {
      await _showFailureDialog(
        reason:
            'PIN simulasi belum sesuai. Gunakan kode 123456 pada simulasi ini. Saldo Anda tidak terpotong.',
      );
    } else if (result == _SimPayOutcome.failed) {
      await _showFailureDialog(
        reason:
            'Transaksi dibatalkan atau gagal diproses oleh layanan pembayaran. Silakan coba lagi.',
      );
    }
  }

  Future<void> _showSuccessDialog() async {
    final res = widget.controller.reservasiById(widget.tagihan.reservasiId);
    final doc = res != null ? widget.controller.dokterForReservasi(res) : null;
    final poli = res != null ? widget.controller.poliForReservasi(res) : null;
    final canReview = res != null &&
        widget.controller.ulasanForReservasi(res.reservasiId) == null;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _QrisResultDialog(
        isSuccess: true,
        title: 'Pembayaran Berhasil',
        message:
            'Tagihan ${widget.tagihan.nomorTagihan} sebesar ${SehatiFormat.rupiah(widget.tagihan.total)} telah lunas via QRIS.',
        primaryLabel: canReview ? 'Beri Ulasan Sekarang' : 'Selesai',
        secondaryLabel: canReview ? 'Selesai' : null,
        onPrimary: () async {
          Navigator.pop(ctx);
          if (canReview) {
            final draft = await showSehatiUlasanDialog(
              context,
              namaDokter: doc?.nama ?? 'Dokter',
              namaPoli: poli?.nama ?? 'Klinik Sehati',
            );
            if (draft != null && mounted) {
              final save = await widget.controller.submitUlasan(
                reservasi: res,
                rating: draft.rating,
                komentar: draft.komentar,
              );
              if (mounted) {
                showSehatiSnackBar(context, save.message, isError: !save.isOk);
              }
            }
          }
          if (mounted) Navigator.pop(context);
        },
        onSecondary: canReview
            ? () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              }
            : null,
      ),
    );
  }

  Future<void> _showFailureDialog({
    required String reason,
    bool resetOnRetry = false,
  }) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _QrisResultDialog(
        isSuccess: false,
        title: 'Pembayaran Belum Berhasil',
        message: reason,
        primaryLabel: 'Coba Lagi',
        secondaryLabel: 'Tutup',
        onPrimary: () {
          Navigator.pop(ctx);
          if (resetOnRetry) _resetTimer();
          _startSimulatedScan();
        },
        onSecondary: () => Navigator.pop(ctx),
      ),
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
    final expired = _secondsLeft <= 0;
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
                    // Tahap 2: Banner animasi "Menunggu Pembayaran" tepat di bagian atas
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: expired
                            ? SehatiColors.errorBg
                            : SehatiColors.warningBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: (expired
                                  ? SehatiColors.errorFg
                                  : SehatiColors.warningFg)
                              .withValues(alpha: 0.28),
                        ),
                      ),
                      child: Row(
                        children: [
                          if (expired)
                            const Icon(Icons.timer_off_outlined,
                                color: SehatiColors.errorFg, size: 22)
                          else
                            const SehatiPulseDot(
                              color: SehatiColors.warningFg,
                              size: 9,
                            ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  expired
                                      ? 'Waktu Pembayaran Habis'
                                      : _scanning
                                          ? 'Memindai Kode QRIS...'
                                          : 'Menunggu Pembayaran',
                                  style: SehatiTheme.bodyStrong.copyWith(
                                    fontSize: 13.5,
                                    color: expired
                                        ? SehatiColors.errorFg
                                        : SehatiColors.warningFg,
                                  ),
                                ),
                                Text(
                                  expired
                                      ? 'Ketuk Coba Lagi untuk memperbarui sesi QRIS.'
                                      : 'Pindai QRIS di bawah untuk melunasi tagihan.',
                                  style: SehatiTheme.caption.copyWith(
                                    fontSize: 11.5,
                                    color: expired
                                        ? SehatiColors.errorFg
                                        : SehatiColors.warningFg,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: SehatiColors.warmWhite,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              _timerLabel,
                              style: SehatiTheme.label.copyWith(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: expired
                                    ? SehatiColors.errorFg
                                    : SehatiColors.warningFg,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    Text('Pembayaran QRIS', style: SehatiTheme.pageTitle),
                    Text(
                      '${widget.tagihan.nomorTagihan} · Klinik Sehati',
                      style: SehatiTheme.caption,
                    ),
                    const SizedBox(height: 12),

                    // Tahap 1: Kartu QRIS + nominal otomatis + efek laser scan saat memindai
                    GestureDetector(
                      onTap: _startSimulatedScan,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SimulatedQrisCard(
                            nomorTagihan: widget.tagihan.nomorTagihan,
                            total: widget.tagihan.total,
                          ),
                          if (_scanning)
                            Positioned.fill(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                    SehatiTheme.radiusCard),
                                child: AnimatedBuilder(
                                  animation: _scanAnim,
                                  builder: (context, _) {
                                    return Container(
                                      color: SehatiColors.leafGreen
                                          .withValues(alpha: 0.08),
                                      alignment: Alignment(
                                        0,
                                        -0.7 + (_scanAnim.value * 1.4),
                                      ),
                                      child: Container(
                                        height: 3.5,
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 38),
                                        decoration: BoxDecoration(
                                          color: SehatiColors.leafGreen,
                                          borderRadius:
                                              BorderRadius.circular(99),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: SehatiColors.leafGreen,
                                              blurRadius: 10,
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // CTA Utama Tahap 3: Simulasi Pindai Mobile Banking
                    FilledButton.icon(
                      onPressed: (_sending || _scanning)
                          ? null
                          : _startSimulatedScan,
                      icon: _scanning
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: SehatiColors.warmWhite,
                              ),
                            )
                          : const Icon(Icons.qr_code_scanner_rounded),
                      label: Text(
                        _sending
                            ? 'Memvalidasi pembayaran...'
                            : _scanning
                                ? 'Memindai QRIS...'
                                : 'Pindai QRIS (Mobile Banking)',
                      ),
                    ),
                    const SizedBox(height: 8),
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
                    const SizedBox(height: 14),

                    // Langkah singkat alur QRIS
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Tahapan pembayaran QRIS',
                                style: SehatiTheme.bodyStrong),
                            const SizedBox(height: 6),
                            Text(
                              '1. Ketuk "Pindai QRIS" untuk membuka mobile banking simulasi.\n'
                              '2. Nominal ${SehatiFormat.rupiah(widget.tagihan.total)} terisi otomatis.\n'
                              '3. Tekan Bayar lalu masukkan PIN simulasi (123456).\n'
                              '4. Status tagihan langsung berubah Lunas secara otomatis.',
                              style: SehatiTheme.body.copyWith(
                                fontSize: 13,
                                height: 1.55,
                                color: SehatiColors.slateGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Opsi sekunder yang tetap dipertahankan: Unggah bukti galeri/kamera
                    Card(
                      child: Column(
                        children: [
                          InkWell(
                            borderRadius:
                                BorderRadius.circular(SehatiTheme.radiusCard),
                            onTap: () => setState(
                                () => _showManualUpload = !_showManualUpload),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  const Icon(Icons.upload_file_outlined,
                                      color: SehatiColors.leafGreen, size: 20),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Unggah bukti transfer manual',
                                      style: SehatiTheme.label.copyWith(
                                        color: SehatiColors.forestInk,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    _showManualUpload
                                        ? Icons.keyboard_arrow_up_rounded
                                        : Icons.keyboard_arrow_down_rounded,
                                    color: SehatiColors.leafGreen,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (_showManualUpload)
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(14, 0, 14, 14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Divider(height: 10),
                                  if (_selectedName != null) ...[
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text('Pratinjau bukti',
                                            style: SehatiTheme.bodyStrong),
                                        if (_selectedSizeKb > 0)
                                          Text('$_selectedSizeKb KB',
                                              style: SehatiTheme.caption),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    SehatiProofPreview(
                                      buktiPath: _selectedPath,
                                      buktiLabel: _selectedName,
                                      nomorTagihan:
                                          widget.tagihan.nomorTagihan,
                                      total: widget.tagihan.total,
                                    ),
                                    const SizedBox(height: 10),
                                    FilledButton.icon(
                                      onPressed: _sending ? null : _sendProof,
                                      icon: const Icon(Icons.send_rounded),
                                      label: Text(_sending
                                          ? 'Mengirim bukti...'
                                          : 'Kirim bukti ke admin'),
                                    ),
                                    const SizedBox(height: 6),
                                  ],
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          style: OutlinedButton.styleFrom(
                                              minimumSize:
                                                  const Size.fromHeight(42)),
                                          onPressed: () =>
                                              _pickProof(ImageSource.gallery),
                                          icon: const Icon(
                                              Icons.photo_library_outlined,
                                              size: 17),
                                          label: const Text('Galeri'),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          style: OutlinedButton.styleFrom(
                                              minimumSize:
                                                  const Size.fromHeight(42)),
                                          onPressed: () =>
                                              _pickProof(ImageSource.camera),
                                          icon: const Icon(
                                              Icons.camera_alt_outlined,
                                              size: 17),
                                          label: const Text('Kamera'),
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

enum _SimPayOutcome { success, wrongPin, failed }

/// Bottom sheet simulasi Mobile Banking (konfirmasi nominal otomatis -> PIN 6 digit).
/// Tidak pernah meminta atau menyimpan PIN asli pengguna.
class _MobileBankingQrisSheet extends StatefulWidget {
  const _MobileBankingQrisSheet({required this.tagihan});

  final Tagihan tagihan;

  @override
  State<_MobileBankingQrisSheet> createState() =>
      _MobileBankingQrisSheetState();
}

class _MobileBankingQrisSheetState extends State<_MobileBankingQrisSheet> {
  static const String _simPinCode = '123456';
  int _phase = 0; // 0: Konfirmasi nominal otomatis, 1: Input PIN simulasi
  String _pin = '';
  bool _verifying = false;

  void _tapDigit(String digit) {
    if (_verifying || _pin.length >= 6) return;
    setState(() => _pin += digit);
    if (_pin.length == 6) {
      _verifyPin();
    }
  }

  void _backspace() {
    if (_verifying || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _verifyPin() async {
    setState(() => _verifying = true);
    await Future<void>.delayed(const Duration(milliseconds: 520));
    if (!mounted) return;
    final entered = _pin;
    _pin = ''; // Bersihkan langsung dari memori.
    if (entered == _simPinCode) {
      Navigator.pop(context, _SimPayOutcome.success);
    } else {
      Navigator.pop(context, _SimPayOutcome.wrongPin);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: _phase == 0 ? _buildConfirmPhase() : _buildPinPhase(),
        ),
      ),
    );
  }

  Widget _buildConfirmPhase() {
    return Column(
      key: const ValueKey('qris-phase-confirm'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: SehatiColors.softDivider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(Icons.account_balance_rounded,
                color: SehatiColors.leafGreen),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Mobile Banking · QRIS',
                style: SehatiTheme.sectionTitle,
              ),
            ),
            SehatiCloseButton(onPressed: () => Navigator.pop(context)),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: sehatiCardDecoration(
            color: SehatiColors.softMint.withValues(alpha: 0.65),
          ),
          child: Column(
            children: [
              Text('Penerima Pembayaran', style: SehatiTheme.caption),
              const SizedBox(height: 2),
              Text('Klinik Sehati', style: SehatiTheme.sectionTitle),
              Text(widget.tagihan.nomorTagihan, style: SehatiTheme.caption),
              const Divider(height: 22),
              Text('Nominal terisi otomatis',
                  style: SehatiTheme.caption.copyWith(fontSize: 12)),
              const SizedBox(height: 2),
              Text(
                SehatiFormat.rupiah(widget.tagihan.total),
                style: SehatiTheme.pageTitle.copyWith(
                  fontSize: 30,
                  color: SehatiColors.leafGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const InfoBanner(
          icon: Icons.security_rounded,
          text:
              'Ini adalah simulasi mobile banking. Jangan gunakan PIN perbankan asli Anda.',
          foreground: SehatiColors.infoFg,
          background: SehatiColors.infoBg,
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => setState(() => _phase = 1),
          icon: const Icon(Icons.lock_open_rounded),
          label: Text('Bayar ${SehatiFormat.rupiah(widget.tagihan.total)}'),
        ),
        const SizedBox(height: 6),
        TextButton(
          onPressed: () => Navigator.pop(context, _SimPayOutcome.failed),
          style: TextButton.styleFrom(foregroundColor: SehatiColors.errorFg),
          child: const Text('Simulasi pembayaran gagal'),
        ),
      ],
    );
  }

  Widget _buildPinPhase() {
    return Column(
      key: const ValueKey('qris-phase-pin'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SehatiBackButton(onPressed: () {
              if (!_verifying) {
                setState(() {
                  _pin = '';
                  _phase = 0;
                });
              }
            }),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Masukkan PIN Simulasi',
                style: SehatiTheme.sectionTitle,
              ),
            ),
            SehatiCloseButton(onPressed: () => Navigator.pop(context)),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Gunakan kode 123456 untuk simulasi berhasil (PIN salah memicu gagal).',
          textAlign: TextAlign.center,
          style: SehatiTheme.caption.copyWith(fontSize: 12.5),
        ),
        const SizedBox(height: 18),
        if (_verifying)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Center(
              child: CircularProgressIndicator(color: SehatiColors.leafGreen),
            ),
          )
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(6, (i) {
              final filled = i < _pin.length;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                margin: const EdgeInsets.symmetric(horizontal: 7),
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: filled
                      ? SehatiColors.leafGreen
                      : SehatiColors.warmWhite,
                  border: Border.all(
                    color: filled
                        ? SehatiColors.leafGreen
                        : SehatiColors.sageBorder,
                    width: 1.8,
                  ),
                ),
              );
            }),
          ),
        const SizedBox(height: 20),
        // Numeric keypad 3x4 rapi & aksesibel
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
          ['', '0', 'del'],
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: row.map((key) {
                if (key.isEmpty) {
                  return const Expanded(child: SizedBox(height: 52));
                }
                final isDel = key == 'del';
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Material(
                      color: isDel
                          ? SehatiColors.softMint.withValues(alpha: 0.6)
                          : SehatiColors.ivory,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => isDel ? _backspace() : _tapDigit(key),
                        child: SizedBox(
                          height: 52,
                          child: Center(
                            child: isDel
                                ? const Icon(
                                    Icons.backspace_outlined,
                                    color: SehatiColors.forestInk,
                                    size: 21,
                                  )
                                : Text(
                                    key,
                                    style: SehatiTheme.pageTitle.copyWith(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}

/// Dialog hasil pembayaran QRIS beranimasi (Centang Hijau / Silang Merah).
class _QrisResultDialog extends StatelessWidget {
  const _QrisResultDialog({
    required this.isSuccess,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  final bool isSuccess;
  final String title;
  final String message;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final fg = isSuccess ? SehatiColors.leafGreen : SehatiColors.errorFg;
    final bg = isSuccess ? SehatiColors.softMint : SehatiColors.errorBg;
    return Dialog(
      backgroundColor: SehatiColors.warmWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.2, end: 1.0),
                duration: const Duration(milliseconds: 520),
                curve: Curves.elasticOut,
                builder: (context, scale, child) => Transform.scale(
                  scale: scale,
                  child: child,
                ),
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: bg,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: fg.withValues(alpha: 0.3),
                      width: 2.5,
                    ),
                  ),
                  child: Icon(
                    isSuccess ? Icons.check_rounded : Icons.close_rounded,
                    color: fg,
                    size: 46,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: SehatiTheme.pageTitle.copyWith(
                fontSize: 21,
                color: fg,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: SehatiTheme.body.copyWith(
                fontSize: 13.5,
                color: SehatiColors.slateGreen,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 22),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: fg),
              onPressed: onPrimary,
              child: Text(primaryLabel),
            ),
            if (secondaryLabel != null && onSecondary != null) ...[
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: onSecondary,
                child: Text(secondaryLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
