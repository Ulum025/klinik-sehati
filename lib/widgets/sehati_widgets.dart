import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

import '../config/app_theme.dart';
import '../models/klinik_models.dart';
import '../services/formatters.dart';
import 'sehati_motion.dart';

/// Simbol hati + plester resmi dari Figma (`Sehati/Logo/Icon`, node 2111:6455).
class SehatiLogoMark extends StatelessWidget {
  const SehatiLogoMark({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo_sehati.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );
  }
}

/// Wordmark resmi Klinik Sehati dari Figma (`Sehati/Logo/Wordmark`).
class SehatiWordmark extends StatelessWidget {
  const SehatiWordmark({super.key, this.iconSize = 33, this.fontSize = 20});

  final double iconSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SehatiLogoMark(size: iconSize),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            'Klinik Sehati',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SehatiTheme.sectionTitle.copyWith(
              fontSize: fontSize,
              color: SehatiColors.leafGreen,
              fontWeight: FontWeight.w600,
              height: 1.15,
            ),
          ),
        ),
      ],
    );
  }
}

/// Dekorasi kartu lembut modern dengan warna identitas Klinik Sehati.
BoxDecoration sehatiCardDecoration({
  Color color = SehatiColors.warmWhite,
  Color borderColor = SehatiColors.cardBorder,
  double radius = SehatiTheme.radiusCard,
}) =>
    BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: 1),
      boxShadow: const [
        BoxShadow(
          color: SehatiColors.cardShadow,
          blurRadius: 14,
          offset: Offset(0, 4),
        ),
      ],
    );

/// Tombol kembali ikon panah seragam di seluruh halaman Admin & Pasien.
class SehatiBackButton extends StatelessWidget {
  const SehatiBackButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Sebelumnya',
      child: Material(
        color: SehatiColors.softMint,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onPressed,
          child: const SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              Icons.arrow_back_rounded,
              color: SehatiColors.forestInk,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol tutup ikon X seragam untuk seluruh dialog, popup, dan bottom sheet.
class SehatiCloseButton extends StatelessWidget {
  const SehatiCloseButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Tutup',
      child: Material(
        color: SehatiColors.softMint.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onPressed,
          child: const SizedBox(
            width: 34,
            height: 34,
            child: Icon(
              Icons.close_rounded,
              color: SehatiColors.forestInk,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol lonceng notifikasi sesuai header Figma dengan badge merah jumlah belum dibaca.
class SehatiBellButton extends StatelessWidget {
  const SehatiBellButton({
    super.key,
    required this.onPressed,
    this.unreadCount = 0,
    this.hasUnread = false,
    this.tooltip = 'Notifikasi',
  });

  final VoidCallback onPressed;
  final int unreadCount;
  final bool hasUnread;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final showBadge = unreadCount > 0 || hasUnread;
    final badgeText = unreadCount > 9 ? '9+' : '$unreadCount';
    return Tooltip(
      message: tooltip,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: SehatiColors.warmWhite,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: onPressed,
                child: Center(
                  child: SvgPicture.asset(
                    'assets/images/icon_bell.svg',
                    width: 24,
                    height: 24,
                  ),
                ),
              ),
            ),
            if (showBadge)
              Positioned(
                right: -3,
                top: -3,
                child: Container(
                  constraints:
                      const BoxConstraints(minWidth: 19, minHeight: 19),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD93025),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: SehatiColors.ivory,
                      width: 1.8,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: unreadCount > 0
                      ? Text(
                          badgeText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            height: 1.0,
                          ),
                        )
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Header tetap persis Figma (`01 · Header tetap · Status & navigasi`).
class SehatiAppHeader extends StatelessWidget {
  const SehatiAppHeader({
    super.key,
    this.onBack,
    this.trailingActionLabel,
    this.onTrailingAction,
    this.onBell,
    this.unreadCount = 0,
    this.hasUnread = false,
    this.bellTooltip = 'Notifikasi',
    this.loading = false,
  });

  final VoidCallback? onBack;
  final String? trailingActionLabel;
  final VoidCallback? onTrailingAction;
  final VoidCallback? onBell;
  final int unreadCount;
  final bool hasUnread;
  final String bellTooltip;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SehatiColors.ivory,
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 62,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    if (onBack != null) ...[
                      SehatiBackButton(onPressed: onBack!),
                      const SizedBox(width: 14),
                    ],
                    const Expanded(
                      child: SehatiWordmark(iconSize: 33, fontSize: 19),
                    ),
                    if (trailingActionLabel != null &&
                        onTrailingAction != null) ...[
                      const SizedBox(width: 8),
                      Material(
                        color: SehatiColors.softMint,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: onTrailingAction,
                          child: Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            alignment: Alignment.center,
                            child: Text(
                              trailingActionLabel!,
                              style: SehatiTheme.label.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: SehatiColors.leafGreen,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (onBell != null) ...[
                      const SizedBox(width: 10),
                      SehatiBellButton(
                        onPressed: onBell!,
                        unreadCount: unreadCount,
                        hasUnread: hasUnread,
                        tooltip: bellTooltip,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (loading)
              const LinearProgressIndicator(
                minHeight: 2.5,
                color: SehatiColors.leafGreen,
                backgroundColor: SehatiColors.softMint,
              ),
          ],
        ),
      ),
    );
  }
}

/// Item navigasi untuk `SehatiFloatingNavBar`.
class SehatiNavItem {
  const SehatiNavItem({
    required this.label,
    required this.svgAsset,
  });

  final String label;
  final String svgAsset;
}

/// Floating pill navbar persis Figma (`Navigasi pasien` & `Navigasi admin`).
/// Memiliki lingkaran indikator aktif 56×56 yang menonjol ke atas (y = -20)
/// dengan ring cutout `#FFF8E8` dan animasi geser halus saat berpindah tab.
class SehatiFloatingNavBar extends StatelessWidget {
  const SehatiFloatingNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<SehatiNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Container(
      color: SehatiColors.ivory,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: 82,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final sideMargin = 12.0;
            final barWidth = math.max(0.0, constraints.maxWidth - sideMargin * 2);
            final tabWidth = barWidth / items.length;
            const bubbleSize = 62.0;
            final bubbleLeft =
                sideMargin + tabWidth * selectedIndex + (tabWidth - bubbleSize) / 2;

            return Stack(
              clipBehavior: Clip.none,
              children: [
                // Latar hijau pil (height 68, radius 28)
                Positioned(
                  left: sideMargin,
                  right: sideMargin,
                  top: 10,
                  height: 68,
                  child: Container(
                    decoration: BoxDecoration(
                      color: SehatiColors.leafGreen,
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                ),

                // Lingkaran indikator aktif (menonjol ke atas dengan halo ivory)
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  left: bubbleLeft,
                  top: -10,
                  width: bubbleSize,
                  height: bubbleSize,
                  child: Container(
                    decoration: BoxDecoration(
                      color: SehatiColors.leafGreen,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: SehatiColors.ivory,
                        width: 5,
                      ),
                    ),
                  ),
                ),

                // Ikon & label tab
                Positioned(
                  left: sideMargin,
                  right: sideMargin,
                  top: 0,
                  height: 78,
                  child: Row(
                    children: List.generate(items.length, (i) {
                      final active = i == selectedIndex;
                      final item = items[i];
                      return Expanded(
                        child: Semantics(
                          button: true,
                          selected: active,
                          label: item.label,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(24),
                            splashColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            onTap: () => onSelected(i),
                            child: SizedBox(
                              height: 78,
                              child: Stack(
                                alignment: Alignment.center,
                                clipBehavior: Clip.none,
                                children: [
                                  AnimatedPositioned(
                                    duration: const Duration(milliseconds: 280),
                                    curve: Curves.easeOutCubic,
                                    top: active ? 9 : 23,
                                    child: SvgPicture.asset(
                                      item.svgAsset,
                                      width: 24,
                                      height: 24,
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 8,
                                    left: 0,
                                    right: 0,
                                    child: Text(
                                      item.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: SehatiTheme.label.copyWith(
                                        fontSize: 10.5,
                                        height: 1.2,
                                        fontWeight: active
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                        color: SehatiColors.warmWhite,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Ikon SVG asli tiap poli dari Figma.
class SehatiPoliIcon extends StatelessWidget {
  const SehatiPoliIcon({
    super.key,
    required this.kodeAntrian,
    this.size = 26,
  });

  final String kodeAntrian;
  final double size;

  @override
  Widget build(BuildContext context) {
    final asset = switch (kodeAntrian) {
      'A' => 'assets/images/poli_anak.svg',
      'G' => 'assets/images/poli_gigi.svg',
      'K' => 'assets/images/poli_kandungan.svg',
      _ => 'assets/images/poli_umum.svg',
    };
    return SizedBox(
      width: size,
      height: size,
      child: Center(
        child: SvgPicture.asset(
          asset,
          width: kodeAntrian == 'K' ? size * 0.62 : size,
          height: kodeAntrian == 'K' ? size * 0.92 : size,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

/// Mengembalikan path aset foto dokter asli dari Figma bila tersedia.
String? dokterPhotoAsset(String nama) {
  final n = nama.toLowerCase();
  if (n.contains('maya')) return 'assets/images/dokter_maya.jpg';
  if (n.contains('andi')) return 'assets/images/dokter_andi.jpg';
  if (n.contains('bima')) return 'assets/images/dokter_bima.jpg';
  if (n.contains('rina')) return 'assets/images/dokter_rina.jpg';
  if (n.contains('nisa')) return 'assets/images/dokter_nisa.jpg';
  return null;
}

/// Foto profil dokter berbentuk rounded-rectangle 48×56 persis Figma.
/// Mendukung foto unggahan kustom (`fotoPath` base64), foto dokter bawaan, atau inisial.
class SehatiDokterAvatar extends StatelessWidget {
  const SehatiDokterAvatar({
    super.key,
    required this.nama,
    this.fotoPath,
    this.width = 48,
    this.height = 56,
    this.radius = 12,
  });

  final String nama;
  final String? fotoPath;
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final memBytes = _decodeDataUrl(fotoPath);
    if (memBytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.memory(
          memBytes,
          width: width,
          height: height,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
        ),
      );
    }

    final asset = dokterPhotoAsset(nama);
    if (asset != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset(
          asset,
          width: width,
          height: height,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
        ),
      );
    }
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: SehatiColors.softMint,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: SehatiColors.sage),
      ),
      alignment: Alignment.center,
      child: Text(
        nama.replaceAll(RegExp(r'^drg?\.\s*'), '').isEmpty
            ? 'D'
            : nama
                .replaceAll(RegExp(r'^drg?\.\s*'), '')
                .substring(0, 1)
                .toUpperCase(),
        style: SehatiTheme.sectionTitle.copyWith(color: SehatiColors.leafGreen),
      ),
    );
  }
}

/// Decode gambar base64 data URL (mis. hasil unggahan galeri/kamera).
dynamic _decodeDataUrl(String? path) {
  if (path == null ||
      !path.startsWith('data:image/') ||
      !path.contains(';base64,')) {
    return null;
  }
  try {
    return base64Decode(path.split(';base64,').last);
  } catch (_) {
    return null;
  }
}

/// Foto profil pengguna lingkaran. Mendukung foto kustom (`fotoPath` base64),
/// foto bawaan akun (`Subiartini` / `Rani`), atau inisial nama.
/// Bila [onTapEdit] diberikan, menampilkan badge ikon kamera untuk mengganti foto.
class SehatiUserAvatar extends StatelessWidget {
  const SehatiUserAvatar({
    super.key,
    required this.nama,
    this.fotoPath,
    this.size = 56,
    this.isAdmin = false,
    this.onTapEdit,
  });

  final String nama;
  final String? fotoPath;
  final double size;
  final bool isAdmin;
  final VoidCallback? onTapEdit;

  @override
  Widget build(BuildContext context) {
    final memBytes = _decodeDataUrl(fotoPath);
    final n = nama.toLowerCase();
    String? asset;
    if (memBytes == null) {
      if (n.contains('subiartini')) {
        asset = 'assets/images/profil_subiartini.jpg';
      } else if (n.contains('rani') || isAdmin) {
        asset = 'assets/images/profil_rani.jpg';
      }
    }

    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: SehatiColors.softMint,
        border: Border.all(color: SehatiColors.sageBorder, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: memBytes != null
          ? Image.memory(
              memBytes,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            )
          : asset != null
              ? Image.asset(
                  asset,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                )
              : Center(
                  child: Text(
                    nama.isEmpty ? 'U' : nama.substring(0, 1).toUpperCase(),
                    style: SehatiTheme.sectionTitle.copyWith(
                      color: SehatiColors.leafGreen,
                      fontSize: size * 0.36,
                    ),
                  ),
                ),
    );

    if (onTapEdit == null) return avatar;

    final badgeSize = math.max(22.0, size * 0.34);
    return GestureDetector(
      onTap: onTapEdit,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            avatar,
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                width: badgeSize,
                height: badgeSize,
                decoration: BoxDecoration(
                  color: SehatiColors.leafGreen,
                  shape: BoxShape.circle,
                  border: Border.all(color: SehatiColors.warmWhite, width: 2),
                ),
                child: Icon(
                  Icons.camera_alt_rounded,
                  color: SehatiColors.warmWhite,
                  size: badgeSize * 0.52,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Modal pemilihan foto profil / dokter (Galeri, Kamera, atau Hapus foto).
/// Mengembalikan `('set', dataUrl)`, `('remove', null)`, atau `null` jika dibatalkan.
Future<({bool removed, String? dataUrl})?> showSehatiPhotoPicker(
  BuildContext context, {
  required bool hasCustomPhoto,
  String title = 'Ubah foto profil',
}) async {
  final choice = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: SehatiColors.warmWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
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
                Expanded(child: Text(title, style: SehatiTheme.sectionTitle)),
                SehatiCloseButton(onPressed: () => Navigator.pop(ctx)),
              ],
            ),
            const SizedBox(height: 10),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: SehatiColors.softMint,
                child: Icon(Icons.photo_library_outlined,
                    color: SehatiColors.leafGreen),
              ),
              title: Text('Pilih dari galeri', style: SehatiTheme.bodyStrong),
              onTap: () => Navigator.pop(ctx, 'gallery'),
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: SehatiColors.softMint,
                child: Icon(Icons.camera_alt_outlined,
                    color: SehatiColors.leafGreen),
              ),
              title: Text('Ambil foto kamera', style: SehatiTheme.bodyStrong),
              onTap: () => Navigator.pop(ctx, 'camera'),
            ),
            if (hasCustomPhoto)
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: SehatiColors.errorBg,
                  child: Icon(Icons.delete_outline_rounded,
                      color: SehatiColors.errorFg),
                ),
                title: Text(
                  'Hapus foto kustom',
                  style: SehatiTheme.bodyStrong
                      .copyWith(color: SehatiColors.errorFg),
                ),
                onTap: () => Navigator.pop(ctx, 'remove'),
              ),
          ],
        ),
      ),
    ),
  );

  if (choice == null) return null;
  if (choice == 'remove') return (removed: true, dataUrl: null);

  try {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: choice == 'camera' ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 640,
      maxHeight: 640,
      imageQuality: 78,
    );
    if (picked == null) return null;
    final bytes = await picked.readAsBytes();
    final ext = picked.name.toLowerCase().endsWith('.png') ? 'png' : 'jpeg';
    return (removed: false, dataUrl: 'data:image/$ext;base64,${base64Encode(bytes)}');
  } catch (_) {
    if (context.mounted) {
      showSehatiSnackBar(
        context,
        choice == 'camera'
            ? 'Kamera tidak tersedia pada perangkat ini.'
            : 'Tidak dapat membuka galeri saat ini.',
        isError: true,
      );
    }
    return null;
  }
}

/// Diagram donat status reservasi interaktif dengan total tepat di tengah.
/// Setiap kategori dapat diketuk untuk langsung membuka daftar sesuai status.
class SehatiStatusDonutChart extends StatelessWidget {
  const SehatiStatusDonutChart({
    super.key,
    required this.terdaftar,
    required this.dipanggil,
    required this.selesai,
    this.onSelectStatus,
  });

  final int terdaftar;
  final int dipanggil;
  final int selesai;
  final ValueChanged<AntreanStatus>? onSelectStatus;

  @override
  Widget build(BuildContext context) {
    final total = terdaftar + dipanggil + selesai;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 760),
          curve: Curves.easeOutCubic,
          builder: (context, progress, _) => SizedBox(
            width: 128,
            height: 128,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(128, 128),
                  painter: _DonutChartPainter(
                    terdaftar: terdaftar,
                    dipanggil: dipanggil,
                    selesai: selesai,
                    progress: progress,
                  ),
                ),
                Positioned.fill(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$total',
                          textAlign: TextAlign.center,
                          style: SehatiTheme.pageTitle.copyWith(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            height: 1.05,
                            color: SehatiColors.forestInk,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'reservasi',
                          textAlign: TextAlign.center,
                          style: SehatiTheme.caption.copyWith(
                            fontSize: 11,
                            height: 1.15,
                            color: SehatiColors.slateGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _DonutLegendRow(
                color: SehatiColors.infoFg,
                bgColor: SehatiColors.infoBg,
                label: 'Terdaftar',
                count: terdaftar,
                total: total,
                onTap: onSelectStatus == null
                    ? null
                    : () => onSelectStatus!(AntreanStatus.terdaftar),
              ),
              const SizedBox(height: 8),
              _DonutLegendRow(
                color: SehatiColors.warningFg,
                bgColor: SehatiColors.warningBg,
                label: 'Dipanggil',
                count: dipanggil,
                total: total,
                onTap: onSelectStatus == null
                    ? null
                    : () => onSelectStatus!(AntreanStatus.dipanggil),
              ),
              const SizedBox(height: 8),
              _DonutLegendRow(
                color: SehatiColors.leafGreen,
                bgColor: SehatiColors.softMint,
                label: 'Selesai',
                count: selesai,
                total: total,
                onTap: onSelectStatus == null
                    ? null
                    : () => onSelectStatus!(AntreanStatus.selesai),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DonutLegendRow extends StatelessWidget {
  const _DonutLegendRow({
    required this.color,
    required this.bgColor,
    required this.label,
    required this.count,
    required this.total,
    this.onTap,
  });

  final Color color;
  final Color bgColor;
  final String label;
  final int count;
  final int total;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? ((count / total) * 100).round() : 0;
    return Material(
      color: onTap != null ? bgColor.withValues(alpha: 0.55) : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SehatiTheme.bodyStrong.copyWith(
                        fontSize: 13,
                        color: SehatiColors.forestInk,
                      ),
                    ),
                    Text(
                      '$pct%',
                      style: SehatiTheme.caption.copyWith(
                        fontSize: 11,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$count',
                style: SehatiTheme.bodyStrong.copyWith(
                  fontSize: 15.5,
                  color: color,
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 2),
                Icon(Icons.chevron_right_rounded, size: 17, color: color),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  _DonutChartPainter({
    required this.terdaftar,
    required this.dipanggil,
    required this.selesai,
    required this.progress,
  });

  final int terdaftar;
  final int dipanggil;
  final int selesai;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 17.0;
    final radius = (size.width - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final total = terdaftar + dipanggil + selesai;

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = SehatiColors.softDivider;
    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);

    if (total <= 0) return;

    final segments = [
      (terdaftar, SehatiColors.infoFg),
      (dipanggil, SehatiColors.warningFg),
      (selesai, SehatiColors.leafGreen),
    ];

    var start = -math.pi / 2;
    final gap = segments.where((s) => s.$1 > 0).length > 1 ? 0.04 : 0.0;
    for (final (value, color) in segments) {
      if (value <= 0) continue;
      final fullSweep = (value / total) * math.pi * 2;
      final sweep = math.max(0.0, (fullSweep - gap) * progress);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt
        ..color = color;
      canvas.drawArc(rect, start + gap / 2, sweep, false, paint);
      start += fullSweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter old) =>
      old.terdaftar != terdaftar ||
      old.dipanggil != dipanggil ||
      old.selesai != selesai ||
      old.progress != progress;
}

/// Wrapper responsif konsisten di seluruh halaman Pasien & Admin.
class ResponsiveBody extends StatelessWidget {
  const ResponsiveBody({
    super.key,
    required this.child,
    this.maxWidth = SehatiTheme.maxContentWidth,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 36),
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
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: done
                            ? SehatiColors.leafGreen
                            : SehatiColors.softDivider,
                        shape: BoxShape.circle,
                        border: isCurrent
                            ? Border.all(color: SehatiColors.sage, width: 3)
                            : null,
                      ),
                      child: Icon(
                        done ? Icons.check_rounded : Icons.circle,
                        size: done ? 16 : 8,
                        color: done
                            ? SehatiColors.warmWhite
                            : SehatiColors.slateGreen,
                      ),
                    ),
                    const SizedBox(height: 4),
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
                  height: 2,
                  margin: const EdgeInsets.only(bottom: 18),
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
                      color: valueColor ?? SehatiColors.forestInk,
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
              foregroundColor: SehatiColors.forestInk,
              minimumSize: const Size(48, 36),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              textStyle: SehatiTheme.label.copyWith(fontSize: 12.5),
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
          side: BorderSide(color: foreground.withValues(alpha: 0.32)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: SehatiTheme.label.copyWith(
                    color: foreground,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.center,
                  child: SehatiAnimatedCount(
                    text: value,
                    textAlign: TextAlign.center,
                    style: SehatiTheme.pageTitle.copyWith(
                      color: foreground,
                      fontSize: 24,
                      height: 1.1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kartu kode QRIS simulasi asli dari Figma (`Kode QRIS contoh`, node 2356:5116).
class SimulatedQrisCard extends StatelessWidget {
  const SimulatedQrisCard({
    super.key,
    required this.nomorTagihan,
    this.total,
  });

  final String nomorTagihan;
  final int? total;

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
          if (total != null) ...[
            Text(
              SehatiFormat.rupiah(total!),
              style: SehatiTheme.sectionTitle,
            ),
            const SizedBox(height: 8),
          ],
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'assets/images/qris_simulasi.png',
              width: 184,
              height: 184,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Scan kode QRIS untuk membayar',
            style: SehatiTheme.caption.copyWith(fontSize: 13),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            nomorTagihan,
            style: SehatiTheme.caption.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// Pratinjau bukti pembayaran QRIS (mendukung gambar base64 asli dari galeri
/// maupun gambar bukti contoh resmi dari Figma `bukti_qris_simulasi.png`).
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
        // Fallback ke gambar bukti simulasi resmi Figma.
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SehatiColors.warmWhite,
        borderRadius: BorderRadius.circular(SehatiTheme.radiusControl),
        border: Border.all(color: SehatiColors.sageBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              'assets/images/bukti_qris_simulasi.png',
              width: double.infinity,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            buktiLabel ?? 'bukti-qris-231126.jpg',
            style: SehatiTheme.caption.copyWith(
              color: SehatiColors.forestInk,
              fontWeight: FontWeight.w500,
            ),
          ),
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
      minTileHeight: 62,
      leading: Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: SehatiColors.softMint,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: SehatiColors.leafGreen),
      ),
      title: Text(title, style: SehatiTheme.bodyStrong.copyWith(fontSize: 15)),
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
              color: SehatiColors.forestInk),
        ],
      ),
      onTap: onTap,
    );
  }
}

/// Kartu interaktif daftar obat resep yang terhubung langsung dengan tabel `obat_resep`.
class SehatiObatListSection extends StatefulWidget {
  const SehatiObatListSection({
    super.key,
    required this.items,
    this.title = 'Daftar obat resep',
    this.initiallyExpanded = false,
    this.emptyText = 'Belum ada obat resep yang tercatat untuk kunjungan ini.',
    this.onAdd,
    this.onDelete,
  });

  final List<ObatResep> items;
  final String title;
  final bool initiallyExpanded;
  final String emptyText;
  final VoidCallback? onAdd;
  final ValueChanged<ObatResep>? onDelete;

  @override
  State<SehatiObatListSection> createState() => _SehatiObatListSectionState();
}

class _SehatiObatListSectionState extends State<SehatiObatListSection> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final total = widget.items.fold<int>(0, (sum, o) => sum + o.subtotal);
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(SehatiTheme.radiusCard),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: SehatiColors.softMint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.medication_outlined,
                      color: SehatiColors.leafGreen,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.title, style: SehatiTheme.bodyStrong),
                        Text(
                          widget.items.isEmpty
                              ? 'Belum ada resep tercatat'
                              : '${widget.items.length} jenis obat · ${SehatiFormat.rupiah(total)}',
                          style: SehatiTheme.caption.copyWith(fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    duration: const Duration(milliseconds: 220),
                    turns: _expanded ? 0.5 : 0,
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: SehatiColors.leafGreen,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 240),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(15, 0, 15, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Divider(height: 12),
                  if (widget.items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(widget.emptyText, style: SehatiTheme.caption),
                    )
                  else
                    ...widget.items.map(
                      (o) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: SehatiColors.ivory.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: SehatiColors.cardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    o.namaObat,
                                    style: SehatiTheme.bodyStrong
                                        .copyWith(fontSize: 14),
                                  ),
                                ),
                                if (widget.onDelete != null)
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    tooltip: 'Hapus obat',
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 18,
                                      color: SehatiColors.errorFg,
                                    ),
                                    onPressed: () => widget.onDelete!(o),
                                  ),
                              ],
                            ),
                            if (o.dosis.isNotEmpty)
                              Text('Dosis: ${o.dosis}',
                                  style: SehatiTheme.caption
                                      .copyWith(fontSize: 12)),
                            if (o.aturanPakai.isNotEmpty)
                              Text('Aturan pakai: ${o.aturanPakai}',
                                  style: SehatiTheme.caption.copyWith(
                                      fontSize: 12,
                                      color: SehatiColors.forestInk)),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${o.jumlah} x ${SehatiFormat.rupiah(o.hargaSatuan)}',
                                  style: SehatiTheme.caption
                                      .copyWith(fontSize: 12),
                                ),
                                Text(
                                  SehatiFormat.rupiah(o.subtotal),
                                  style: SehatiTheme.bodyStrong.copyWith(
                                    fontSize: 13.5,
                                    color: SehatiColors.leafGreen,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (widget.onAdd != null) ...[
                    const SizedBox(height: 4),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(42),
                      ),
                      onPressed: widget.onAdd,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Tambah obat'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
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
          const SehatiLogoMark(size: 26),
          const SizedBox(width: 10),
          Expanded(child: Text(title, style: SehatiTheme.sectionTitle)),
          SehatiCloseButton(onPressed: () => Navigator.pop(ctx, false)),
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
