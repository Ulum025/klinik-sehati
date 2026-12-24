import 'dart:convert';

import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../models/klinik_models.dart';
import '../services/formatters.dart';
import 'sehati_motion.dart';

/// Simbol hati + plester khas Klinik Sehati (node 2111:6454).
class SehatiLogoMark extends StatelessWidget {
  const SehatiLogoMark({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: SehatiColors.leafGreen,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: CustomPaint(painter: _HeartPlasterPainter()),
    );
  }
}

class _HeartPlasterPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final heart = Path()
      ..moveTo(w * 0.5, h * 0.78)
      ..cubicTo(w * 0.2, h * 0.58, w * 0.16, h * 0.3, w * 0.35, h * 0.25)
      ..cubicTo(w * 0.44, h * 0.22, w * 0.49, h * 0.3, w * 0.5, h * 0.34)
      ..cubicTo(w * 0.51, h * 0.3, w * 0.56, h * 0.22, w * 0.65, h * 0.25)
      ..cubicTo(w * 0.84, h * 0.3, w * 0.8, h * 0.58, w * 0.5, h * 0.78)
      ..close();

    canvas.drawPath(heart, Paint()..color = SehatiColors.warmWhite);

    final plusPaint = Paint()
      ..color = SehatiColors.sage
      ..style = PaintingStyle.fill;
    final barW = w * 0.1;
    final barL = w * 0.26;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.48), width: barL, height: barW),
        Radius.circular(barW * 0.35),
      ),
      plusPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.48), width: barW, height: barL),
        Radius.circular(barW * 0.35),
      ),
      plusPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SehatiWordmark extends StatelessWidget {
  const SehatiWordmark({super.key, this.iconSize = 32, this.fontSize = 18});

  final double iconSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SehatiLogoMark(size: iconSize),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            'Klinik Sehati',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SehatiTheme.sectionTitle.copyWith(
              fontSize: fontSize,
              color: SehatiColors.leafGreen,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// Wrapper responsif konsisten di seluruh halaman Pasien & Admin.
class ResponsiveBody extends StatelessWidget {
  const ResponsiveBody({
    super.key,
    required this.child,
    this.maxWidth = SehatiTheme.maxContentWidth,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Komponen field formulir seragam (label, bintang wajib, hint, helper, error).
class SehatiFormField extends StatelessWidget {
  const SehatiFormField({
    super.key,
    required this.label,
    required this.child,
    this.helperText,
    this.requiredField = false,
  });

  final String label;
  final Widget child;
  final String? helperText;
  final bool requiredField;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: SehatiTheme.label,
            children: requiredField
                ? [
                    TextSpan(
                      text: ' *',
                      style: SehatiTheme.label
                          .copyWith(color: SehatiColors.errorFg),
                    ),
                  ]
                : const [],
          ),
        ),
        const SizedBox(height: 6),
        child,
        if (helperText != null && helperText!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            helperText!,
            style: SehatiTheme.caption.copyWith(fontSize: 12),
          ),
        ],
      ],
    );
  }
}

/// Indikator sinkronisasi realtime SQLite.
class LiveSyncChip extends StatelessWidget {
  const LiveSyncChip({super.key, required this.lastUpdated, this.busy = false});

  final DateTime lastUpdated;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final hh = lastUpdated.hour.toString().padLeft(2, '0');
    final mm = lastUpdated.minute.toString().padLeft(2, '0');
    final ss = lastUpdated.second.toString().padLeft(2, '0');
    return Semantics(
      label: busy ? 'Menyinkronkan data' : 'Database SQLite aktif pukul $hh.$mm',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: SehatiColors.softMint,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: SehatiColors.sage),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (busy)
              const SizedBox(
                width: 10,
                height: 10,
                child: CircularProgressIndicator(
                  strokeWidth: 1.8,
                  color: SehatiColors.leafGreen,
                ),
              )
            else
              const SehatiPulseDot(
                color: SehatiColors.leafGreen,
                size: 6,
              ),
            const SizedBox(width: 5),
            Text(
              busy ? 'Menyimpan...' : 'Live · $hh.$mm.$ss',
              style: SehatiTheme.label.copyWith(
                fontSize: 11.5,
                color: SehatiColors.leafGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Stepper 3 tahap seragam untuk status antrean (Terdaftar -> Dipanggil -> Selesai).
class SehatiQueueStepper extends StatelessWidget {
  const SehatiQueueStepper({super.key, required this.status});

  final AntreanStatus status;

  @override
  Widget build(BuildContext context) {
    final idx = status.index;
    const labels = ['Terdaftar', 'Dipanggil', 'Selesai'];
    return Row(
      children: List.generate(3, (i) {
        final done = i <= idx;
        final isCurrent = i == idx;
        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeOutCubic,
                      width: isCurrent ? 32 : 28,
                      height: isCurrent ? 32 : 28,
                      decoration: BoxDecoration(
                        color: done
                            ? SehatiColors.leafGreen
                            : SehatiColors.softDivider,
                        shape: BoxShape.circle,
                        border: isCurrent
                            ? Border.all(color: SehatiColors.sage, width: 3.5)
                            : null,
                        boxShadow: isCurrent
                            ? [
                                BoxShadow(
                                  color: SehatiColors.leafGreen
                                      .withValues(alpha: 0.25),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ]
                            : null,
                      ),
                      child: isCurrent && status != AntreanStatus.selesai
                          ? const Center(
                              child: SehatiPulseDot(
                                color: SehatiColors.warmWhite,
                                size: 6,
                              ),
                            )
                          : Icon(
                              done ? Icons.check_rounded : Icons.circle,
                              size: done ? 16 : 8,
                              color: done
                                  ? SehatiColors.warmWhite
                                  : SehatiColors.slateGreen,
                            ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      labels[i],
                      textAlign: TextAlign.center,
                      style: SehatiTheme.caption.copyWith(
                        fontSize: 12,
                        fontWeight: done ? FontWeight.w600 : FontWeight.w400,
                        color: done
                            ? SehatiColors.leafGreen
                            : SehatiColors.slateGreen,
                      ),
                    ),
                  ],
                ),
              ),
              if (i < 2)
                Container(
                  width: 20,
                  height: 2.5,
                  margin: const EdgeInsets.only(bottom: 20),
                  color: i < idx
                      ? SehatiColors.leafGreen
                      : SehatiColors.softDivider,
                ),
            ],
          ),
        );
      }),
    );
  }
}

/// Badge status aksesibel (ikon + teks, tidak pernah warna saja).
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.icon,
    required this.foreground,
    required this.background,
  });

  final String label;
  final IconData icon;
  final Color foreground;
  final Color background;

  factory StatusBadge.info(String label) => StatusBadge(
        label: label,
        icon: Icons.info_outline_rounded,
        foreground: SehatiColors.infoFg,
        background: SehatiColors.infoBg,
      );

  factory StatusBadge.success(String label) => StatusBadge(
        label: label,
        icon: Icons.check_circle_outline_rounded,
        foreground: SehatiColors.successFg,
        background: SehatiColors.successBg,
      );

  factory StatusBadge.warning(String label) => StatusBadge(
        label: label,
        icon: Icons.error_outline_rounded,
        foreground: SehatiColors.warningFg,
        background: SehatiColors.warningBg,
      );

  factory StatusBadge.error(String label) => StatusBadge(
        label: label,
        icon: Icons.cancel_outlined,
        foreground: SehatiColors.errorFg,
        background: SehatiColors.errorBg,
      );

  factory StatusBadge.antrean(AntreanStatus status) => switch (status) {
        AntreanStatus.terdaftar => StatusBadge.info('Terdaftar'),
        AntreanStatus.dipanggil => StatusBadge.warning('Dipanggil'),
        AntreanStatus.selesai => StatusBadge.success('Selesai'),
      };

  factory StatusBadge.pembayaran(StatusBayar status) => switch (status) {
        StatusBayar.belumDibayar => StatusBadge.warning('Belum dibayar'),
        StatusBayar.menungguPembayaran =>
          StatusBadge.warning('Menunggu pembayaran'),
        StatusBayar.menungguVerifikasi =>
          StatusBadge.info('Menunggu verifikasi'),
        StatusBayar.ditolak => StatusBadge.error('Bukti ditolak'),
        StatusBayar.lunas => StatusBadge.success('Lunas'),
        StatusBayar.bpjs => StatusBadge.success('Ditanggung BPJS'),
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SehatiTheme.label.copyWith(
                fontSize: 12,
                color: foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: SehatiColors.softMint,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, size: 34, color: SehatiColors.leafGreen),
            ),
            const SizedBox(height: 16),
            Text(title,
                textAlign: TextAlign.center, style: SehatiTheme.sectionTitle),
            const SizedBox(height: 6),
            Text(message,
                textAlign: TextAlign.center, style: SehatiTheme.caption),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: 230,
                child: OutlinedButton(
                  onPressed: onAction,
                  child: Text(actionLabel!),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.icon,
    required this.text,
    this.foreground = SehatiColors.infoFg,
    this.background = SehatiColors.infoBg,
  });

  final IconData icon;
  final String text;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(SehatiTheme.radiusControl),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: foreground),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: SehatiTheme.caption.copyWith(
                color: foreground,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class KeyValueRow extends StatelessWidget {
  const KeyValueRow({
    super.key,
    required this.label,
    required this.value,
    this.strong = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool strong;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(label, style: SehatiTheme.caption),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: strong
                  ? SehatiTheme.bodyStrong.copyWith(
                      color: valueColor ?? SehatiColors.leafGreen,
                    )
                  : SehatiTheme.bodyStrong.copyWith(
                      fontSize: 13.5,
                      color: valueColor ?? SehatiColors.forestInk,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: SehatiTheme.sectionTitle)),
        if (actionLabel != null && onAction != null)
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 40),
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            onPressed: onAction,
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.foreground,
    required this.background,
    this.subtitle,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color foreground;
  final Color background;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SehatiPressScale(
      enabled: onTap != null,
      child: Card(
        color: background,
        elevation: 1.5,
        shadowColor: foreground.withValues(alpha: 0.14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
          side: BorderSide(color: foreground.withValues(alpha: 0.14)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: foreground.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(icon, size: 17, color: foreground),
                    ),
                    if (onTap != null)
                      Icon(Icons.arrow_forward_ios_rounded,
                          size: 12, color: foreground.withValues(alpha: 0.6)),
                  ],
                ),
                const SizedBox(height: 4),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: SehatiAnimatedCount(
                        text: value,
                        style: SehatiTheme.pageTitle.copyWith(
                          color: foreground,
                          fontSize: 22,
                          height: 1.12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SehatiTheme.label.copyWith(
                        color: foreground,
                        fontSize: 12,
                        height: 1.2,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SehatiTheme.caption.copyWith(
                          fontSize: 11,
                          height: 1.2,
                          color: foreground.withValues(alpha: 0.8),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Visual QRIS simulasi deterministik (bukan QR aktif / bukan payment gateway).
class SimulatedQrisCard extends StatelessWidget {
  const SimulatedQrisCard({super.key, required this.nomorTagihan});

  final String nomorTagihan;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SehatiColors.warmWhite,
        borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
        border: Border.all(color: SehatiColors.sageBorder),
      ),
      child: Column(
        children: [
          Container(
            width: 196,
            height: 196,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: SehatiColors.softDivider),
            ),
            child: CustomPaint(
              painter: _SimulatedQrPainter(seed: nomorTagihan.hashCode),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Klinik Sehati · $nomorTagihan',
            style: SehatiTheme.caption.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          StatusBadge.warning('SIMULASI · QR TIDAK AKTIF'),
        ],
      ),
    );
  }
}

class _SimulatedQrPainter extends CustomPainter {
  _SimulatedQrPainter({required this.seed});
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    const n = 19;
    final cell = size.width / n;
    final paint = Paint()..color = SehatiColors.forestInk;

    bool isFinder(int r, int c) {
      final tl = r < 5 && c < 5;
      final tr = r < 5 && c >= n - 5;
      final bl = r >= n - 5 && c < 5;
      return tl || tr || bl;
    }

    for (var r = 0; r < n; r++) {
      for (var c = 0; c < n; c++) {
        bool fill;
        if (isFinder(r, c)) {
          final lr = r >= n - 5 ? r - (n - 5) : r;
          final lc = c >= n - 5 ? c - (n - 5) : c;
          fill = lr == 0 || lr == 4 || lc == 0 || lc == 4 || (lr == 2 && lc == 2);
        } else {
          final v = ((r * 37 + c * 17 + seed.abs()) % 11);
          fill = v % 2 == 0;
        }
        if (fill) {
          canvas.drawRect(
            Rect.fromLTWH(c * cell, r * cell, cell + 0.3, cell + 0.3),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SimulatedQrPainter oldDelegate) =>
      oldDelegate.seed != seed;
}

/// Pratinjau bukti pembayaran QRIS (mendukung gambar base64 asli dari galeri
/// maupun struk simulasi yang rapi di semua platform: Android, Web, Windows).
class SehatiProofPreview extends StatelessWidget {
  const SehatiProofPreview({
    super.key,
    required this.buktiPath,
    required this.buktiLabel,
    this.nomorTagihan,
    this.total,
  });

  final String? buktiPath;
  final String? buktiLabel;
  final String? nomorTagihan;
  final int? total;

  @override
  Widget build(BuildContext context) {
    final path = buktiPath ?? '';
    if (path.startsWith('data:image/') && path.contains(';base64,')) {
      try {
        final b64 = path.split(';base64,').last;
        final bytes = base64Decode(b64);
        return ClipRRect(
          borderRadius: BorderRadius.circular(SehatiTheme.radiusControl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240),
            child: Image.memory(
              bytes,
              width: double.infinity,
              fit: BoxFit.contain,
            ),
          ),
        );
      } catch (_) {
        // Fallback ke struk simulasi jika gagal decode.
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SehatiColors.warmWhite,
        borderRadius: BorderRadius.circular(SehatiTheme.radiusControl),
        border: Border.all(color: SehatiColors.sage),
      ),
      child: Column(
        children: [
          const Icon(Icons.receipt_long_rounded,
              size: 40, color: SehatiColors.leafGreen),
          const SizedBox(height: 8),
          Text(
            buktiLabel ?? 'bukti-qris-simulasi.jpg',
            style: SehatiTheme.bodyStrong,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          if (nomorTagihan != null)
            Text(
              'Referensi: $nomorTagihan',
              style: SehatiTheme.caption,
            ),
          if (total != null)
            Text(
              'Nominal: ${SehatiFormat.rupiah(total!)}',
              style: SehatiTheme.bodyStrong
                  .copyWith(color: SehatiColors.leafGreen),
            ),
          const SizedBox(height: 8),
          StatusBadge.info('Lampiran bukti simulasi'),
        ],
      ),
    );
  }
}

class SehatiMenuTile extends StatelessWidget {
  const SehatiMenuTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailingBadge,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailingBadge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: 58,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: SehatiColors.softMint,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, size: 20, color: SehatiColors.leafGreen),
      ),
      title: Text(title, style: SehatiTheme.bodyStrong.copyWith(fontSize: 14)),
      subtitle:
          subtitle != null ? Text(subtitle!, style: SehatiTheme.caption) : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingBadge != null) ...[
            trailingBadge!,
            const SizedBox(width: 6),
          ],
          const Icon(Icons.chevron_right_rounded,
              color: SehatiColors.slateGreen),
        ],
      ),
      onTap: onTap,
    );
  }
}

Future<bool> showSehatiConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Batalkan',
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Row(
        children: [
          const SehatiLogoMark(size: 28),
          const SizedBox(width: 10),
          Expanded(child: Text(title, style: SehatiTheme.sectionTitle)),
        ],
      ),
      content: Text(message, style: SehatiTheme.body.copyWith(fontSize: 14)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(cancelLabel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 46),
            backgroundColor:
                destructive ? SehatiColors.errorFg : SehatiColors.leafGreen,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result == true;
}

void showSehatiSnackBar(BuildContext context, String message,
    {SnackBarAction? action, bool isError = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: isError ? SehatiColors.errorFg : SehatiColors.forestInk,
        content: Text(message),
        action: action,
      ),
    );
}
