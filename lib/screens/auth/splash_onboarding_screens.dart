import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_motion.dart';
import '../../widgets/sehati_widgets.dart';

/// P01–P03 · Pembuka persis Figma (`Pasien / 01–03 / Pembuka`):
/// Latar ivory `#FFF8E8`, simbol hati + plester resmi yang membesar–mengecil halus.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SehatiColors.ivory,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _anim,
                      builder: (context, child) {
                        final t = Curves.easeInOut.transform(_anim.value);
                        return Transform.scale(
                          scale: 0.94 + t * 0.14,
                          child: child,
                        );
                      },
                      child: const SehatiLogoMark(size: 132),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Klinik Sehati',
                      style: SehatiTheme.pageTitle.copyWith(
                        color: SehatiColors.leafGreen,
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Lebih dekat dengan sehat.',
                      textAlign: TextAlign.center,
                      style: SehatiTheme.bodyStrong.copyWith(
                        color: SehatiColors.leafGreen,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Reservasi dan antrean klinik',
                      textAlign: TextAlign.center,
                      style: SehatiTheme.body.copyWith(
                        fontSize: 14,
                        color: SehatiColors.forestInk,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// P04–P06 · Onboarding 3 slide persis Figma dengan ilustrasi resmi:
/// - `onb_perkenalan.png` (`Pasien / 04 / Perkenalan`)
/// - `onb_reservasi.png` (`Pasien / 05 / Reservasi mudah`)
/// - `onb_antrean.png` (`Pasien / 06 / Pantau antrean`)
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.controller});

  final KlinikController controller;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _index = 0;

  static const _slides = [
    (
      asset: 'assets/images/onb_perkenalan.png',
      eyebrow: 'SEHAT DIMULAI DARI SINI',
      title: 'Kesehatan Anda,\nprioritas kami.',
      subtitle:
          'Temukan layanan kesehatan yang hangat untuk Anda dan keluarga.',
    ),
    (
      asset: 'assets/images/onb_reservasi.png',
      eyebrow: 'JANJI TEMU TANPA RIBET',
      title: 'Pilih jadwal.\nKami siap merawat.',
      subtitle:
          'Tentukan poli, dokter, dan waktu kunjungan tanpa perlu datang lebih awal.',
    ),
    (
      asset: 'assets/images/onb_antrean.png',
      eyebrow: 'WAKTU ANDA BERHARGA',
      title: 'Antre lebih tenang,\ndari mana saja.',
      subtitle:
          'Pantau nomor antrean dan datang mendekati giliran Anda.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_index < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.controller.completeOnboarding();
    }
  }

  void _back() {
    if (_index > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SehatiColors.ivory,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: SehatiTheme.maxAuthWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Flexible(
                        child: SehatiWordmark(iconSize: 33, fontSize: 19),
                      ),
                      TextButton(
                        onPressed: widget.controller.completeOnboarding,
                        child: Text(
                          'Lewati',
                          style: SehatiTheme.label.copyWith(
                            color: SehatiColors.leafGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _slides.length,
                    onPageChanged: (i) => setState(() => _index = i),
                    itemBuilder: (context, i) {
                      final s = _slides[i];
                      return SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 16),
                            Center(
                              child: SehatiFloat(
                                distance: 5,
                                duration: const Duration(milliseconds: 2800),
                                child: Image.asset(
                                  s.asset,
                                  width: double.infinity,
                                  height: 270,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              s.eyebrow,
                              style: SehatiTheme.eyebrow.copyWith(
                                fontSize: 13.5,
                                color: SehatiColors.leafGreen,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              s.title,
                              style: SehatiTheme.pageTitle.copyWith(
                                fontSize: 25,
                                height: 1.38,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              s.subtitle,
                              style: SehatiTheme.body.copyWith(
                                fontSize: 15.5,
                                height: 1.5,
                                color: SehatiColors.forestInk,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Penanda langkah rata kiri sesuai Figma
                      Row(
                        children: List.generate(_slides.length, (i) {
                          final active = i == _index;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                            margin: const EdgeInsets.only(right: 8),
                            width: active ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: active
                                  ? SehatiColors.leafGreen
                                  : SehatiColors.sage,
                              borderRadius: BorderRadius.circular(12),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _next,
                        child: Text(
                          _index == _slides.length - 1 ? 'Mulai' : 'Berikutnya',
                        ),
                      ),
                      SizedBox(
                        height: 44,
                        child: _index > 0
                            ? Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton(
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                  ),
                                  onPressed: _back,
                                  child: Text(
                                    'Kembali',
                                    style: SehatiTheme.label.copyWith(
                                      color: SehatiColors.leafGreen,
                                    ),
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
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
  }
}
