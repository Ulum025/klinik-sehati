import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../state/klinik_controller.dart';
import '../../widgets/sehati_widgets.dart';

/// P01–P03 · Pembuka (animated pulse logo matching Figma scale states).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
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
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScaleTransition(
                scale: Tween<double>(begin: 0.94, end: 1.06).animate(
                  CurvedAnimation(parent: _anim, curve: Curves.easeInOut),
                ),
                child: const SehatiLogoMark(size: 88),
              ),
              const SizedBox(height: 22),
              Text(
                'Klinik Sehati',
                style: SehatiTheme.pageTitle.copyWith(
                  color: SehatiColors.leafGreen,
                  fontSize: 28,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Lebih dekat dengan sehat.',
                style: SehatiTheme.bodyStrong.copyWith(
                  color: SehatiColors.forestInk,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Reservasi dan antrean klinik',
                style: SehatiTheme.caption,
              ),
              const SizedBox(height: 28),
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.6,
                  color: SehatiColors.leafGreen,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// P04–P06 · Onboarding 3 slide (Perkenalan, Reservasi mudah, Pantau antrean).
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
      eyebrow: 'SEHAT DIMULAI DARI SINI',
      title: 'Kesehatan Anda, prioritas kami.',
      subtitle:
          'Temukan layanan kesehatan yang hangat untuk Anda dan keluarga di Klinik Sehati.',
      icon: Icons.favorite_rounded,
    ),
    (
      eyebrow: 'JANJI TEMU TANPA RIBET',
      title: 'Pilih jadwal. Kami siap merawat.',
      subtitle:
          'Tentukan poli, dokter, dan waktu kunjungan tanpa perlu datang lebih awal.',
      icon: Icons.calendar_month_rounded,
    ),
    (
      eyebrow: 'WAKTU ANDA BERHARGA',
      title: 'Antre lebih tenang, dari mana saja.',
      subtitle:
          'Pantau nomor antrean, atur pengingat lokal, dan datang mendekati giliran Anda.',
      icon: Icons.notifications_active_rounded,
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
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    } else {
      widget.controller.completeOnboarding();
    }
  }

  void _back() {
    if (_index > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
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
            constraints: const BoxConstraints(maxWidth: SehatiTheme.maxAuthWidth),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SehatiWordmark(iconSize: 28, fontSize: 16),
                      TextButton(
                        onPressed: widget.controller.completeOnboarding,
                        child: const Text('Lewati'),
                      ),
                    ],
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _slides.length,
                      onPageChanged: (i) => setState(() => _index = i),
                      itemBuilder: (context, i) {
                        final s = _slides[i];
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 170,
                              height: 170,
                              decoration: BoxDecoration(
                                color: SehatiColors.softMint,
                                borderRadius: BorderRadius.circular(40),
                                border: Border.all(
                                  color: SehatiColors.sage,
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                s.icon,
                                size: 78,
                                color: SehatiColors.leafGreen,
                              ),
                            ),
                            const SizedBox(height: 36),
                            Text(s.eyebrow, style: SehatiTheme.eyebrow),
                            const SizedBox(height: 10),
                            Text(
                              s.title,
                              textAlign: TextAlign.center,
                              style: SehatiTheme.pageTitle,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              s.subtitle,
                              textAlign: TextAlign.center,
                              style: SehatiTheme.body.copyWith(
                                color: SehatiColors.slateGreen,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (i) {
                      final active = i == _index;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active
                              ? SehatiColors.leafGreen
                              : SehatiColors.sage,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      if (_index > 0) ...[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _back,
                            child: const Text('Kembali'),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: FilledButton(
                          onPressed: _next,
                          child: Text(
                            _index == _slides.length - 1
                                ? 'Mulai'
                                : 'Berikutnya',
                          ),
                        ),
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
  }
}
