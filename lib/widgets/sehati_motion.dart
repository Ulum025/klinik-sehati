import 'package:flutter/material.dart';

/// Koleksi animasi halus & modern untuk Klinik Sehati.
/// Bebas timer bocor (memakai Interval), ringan (60 fps), dan konsisten.

/// Animasi masuk lembut (fade + geser ke atas) dengan stagger berbasis Interval.
class SehatiFadeSlide extends StatefulWidget {
  const SehatiFadeSlide({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.durationMs = 420,
    this.offsetY = 16,
  });

  final Widget child;
  final int delayMs;
  final int durationMs;
  final double offsetY;

  @override
  State<SehatiFadeSlide> createState() => _SehatiFadeSlideState();
}

class _SehatiFadeSlideState extends State<SehatiFadeSlide>
    with SingleTickerProviderStateMixin {
  late final int _totalMs = widget.delayMs + widget.durationMs;
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _totalMs < 1 ? 1 : _totalMs),
  )..forward();

  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _ctrl,
    curve: Interval(
      widget.delayMs / (_totalMs < 1 ? 1 : _totalMs),
      1.0,
      curve: Curves.easeOutCubic,
    ),
  );

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0, widget.offsetY / 100),
          end: Offset.zero,
        ).animate(_curve),
        child: widget.child,
      ),
    );
  }
}

/// Efek tekan elastis modern (scale micro-interaction) untuk kartu interaktif.
class SehatiPressScale extends StatefulWidget {
  const SehatiPressScale({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;
  final bool enabled;

  @override
  State<SehatiPressScale> createState() => _SehatiPressScaleState();
}

class _SehatiPressScaleState extends State<SehatiPressScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: widget.enabled ? (_) => setState(() => _pressed = true) : null,
      onPointerUp: widget.enabled ? (_) => setState(() => _pressed = false) : null,
      onPointerCancel: (_) {
        if (_pressed) setState(() => _pressed = false);
      },
      child: AnimatedScale(
        scale: _pressed ? 0.975 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Titik indikator bernapas (breathing pulse) untuk status Live SQLite & antrean.
class SehatiPulseDot extends StatefulWidget {
  const SehatiPulseDot({
    super.key,
    required this.color,
    this.size = 8,
  });

  final Color color;
  final double size;

  @override
  State<SehatiPulseDot> createState() => _SehatiPulseDotState();
}

class _SehatiPulseDotState extends State<SehatiPulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_ctrl.value);
        return SizedBox(
          width: widget.size * 2.1,
          height: widget.size * 2.1,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: widget.size * (1.1 + t * 0.95),
                height: widget.size * (1.1 + t * 0.95),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color.withValues(alpha: 0.34 * (1 - t * 0.45)),
                ),
              ),
              Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Animasi mengambang halus untuk logo / ilustrasi utama.
class SehatiFloat extends StatefulWidget {
  const SehatiFloat({
    super.key,
    required this.child,
    this.distance = 8,
    this.duration = const Duration(milliseconds: 2400),
  });

  final Widget child;
  final double distance;
  final Duration duration;

  @override
  State<SehatiFloat> createState() => _SehatiFloatState();
}

class _SehatiFloatState extends State<SehatiFloat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final dy = (Curves.easeInOut.transform(_ctrl.value) - 0.5) *
            widget.distance *
            2;
        return Transform.translate(offset: Offset(0, dy), child: child);
      },
      child: widget.child,
    );
  }
}

/// Angka metrik yang menghitung naik secara halus saat dibuka / masuk layar.
/// Mendukung angka bulat maupun format Rupiah (`Rp85.000`).
class SehatiAnimatedCount extends StatelessWidget {
  const SehatiAnimatedCount({
    super.key,
    required this.text,
    required this.style,
    this.textAlign = TextAlign.start,
    this.replayKey = 0,
  });

  final String text;
  final TextStyle style;
  final TextAlign textAlign;
  final int replayKey;

  @override
  Widget build(BuildContext context) {
    final trimmed = text.trim();
    final isRupiah = trimmed.startsWith('Rp');
    final digitsOnly = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    final parsed = int.tryParse(digitsOnly);
    if (parsed == null || (isRupiah && trimmed.contains(' '))) {
      return Text(text, style: style, textAlign: textAlign);
    }
    return TweenAnimationBuilder<double>(
      key: ValueKey('cnt-$replayKey-$text'),
      tween: Tween<double>(begin: 0, end: parsed.toDouble()),
      duration: const Duration(milliseconds: 680),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        final rounded = value.round();
        if (!isRupiah) {
          return Text('$rounded', style: style, textAlign: textAlign);
        }
        final raw = rounded.toString();
        final buf = StringBuffer();
        for (var i = 0; i < raw.length; i++) {
          final rev = raw.length - i;
          buf.write(raw[i]);
          if (rev > 1 && rev % 3 == 1) buf.write('.');
        }
        return Text('Rp$buf', style: style, textAlign: textAlign);
      },
    );
  }
}

/// Memicu animasi fade + slide halus **sekali** saat elemen masuk area layar
/// (viewport) ketika pengguna menggulir halaman, tanpa mengulang berlebihan.
class SehatiScrollReveal extends StatefulWidget {
  const SehatiScrollReveal({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.offsetY = 18,
    this.onRevealed,
  });

  final Widget child;
  final int delayMs;
  final double offsetY;
  final VoidCallback? onRevealed;

  @override
  State<SehatiScrollReveal> createState() => _SehatiScrollRevealState();
}

class _SehatiScrollRevealState extends State<SehatiScrollReveal>
    with SingleTickerProviderStateMixin {
  bool _revealed = false;
  ScrollPosition? _position;
  late final int _totalMs = widget.delayMs + 420;
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _totalMs),
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _ctrl,
    curve: Interval(
      widget.delayMs / _totalMs,
      1.0,
      curve: Curves.easeOutCubic,
    ),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextPos = Scrollable.maybeOf(context)?.position;
    if (nextPos != _position) {
      _position?.removeListener(_checkVisibility);
      _position = nextPos;
      _position?.addListener(_checkVisibility);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisibility());
  }

  void _checkVisibility() {
    if (!mounted || _revealed) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) return;
    final pos = box.localToGlobal(Offset.zero);
    final screenH = MediaQuery.maybeOf(context)?.size.height ?? 900;
    if (pos.dy < screenH * 0.96 && pos.dy + box.size.height > -20) {
      _revealed = true;
      _ctrl.forward();
      widget.onRevealed?.call();
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_checkVisibility);
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0, widget.offsetY / 100),
          end: Offset.zero,
        ).animate(_curve),
        child: widget.child,
      ),
    );
  }
}

/// Transisi halaman halus (fade + slide ringan) yang seragam.
Route<T> sehatiPageRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.03, 0.02),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
