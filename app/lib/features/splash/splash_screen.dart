import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';

class _Ripple {
  _Ripple(this.pos) : born = DateTime.now().millisecondsSinceEpoch;
  final Offset pos;
  final int born;
}

/// Animated, touch-reactive splash: the logo "lights up", rings expand from it,
/// the name appears letter by letter. Touch anywhere: a glow follows your finger,
/// taps send ripples and make the logo pulse. Holding delays the exit.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onFinished});
  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  static const _name = 'LUMORA';

  late final AnimationController _intro =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..forward();
  late final AnimationController _loop =
      AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 550));

  final List<_Ripple> _ripples = [];
  Offset? _touch;
  Timer? _timer;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _arm(const Duration(milliseconds: 3400));
  }

  void _arm(Duration d) {
    _timer?.cancel();
    _timer = Timer(d, _finish);
  }

  void _finish() {
    if (_done || !mounted) return;
    _done = true;
    widget.onFinished();
  }

  void _down(PointerEvent e) {
    _timer?.cancel();
    setState(() {
      _touch = e.localPosition;
      _ripples
        ..removeWhere((r) => DateTime.now().millisecondsSinceEpoch - r.born > 1000)
        ..add(_Ripple(e.localPosition));
    });
    _pulse.forward(from: 0);
  }

  void _move(PointerEvent e) => setState(() => _touch = e.localPosition);

  void _up(PointerEvent e) {
    setState(() => _touch = null);
    final remaining = _intro.isCompleted ? 0 : (2400 * (1 - _intro.value)).round();
    _arm(Duration(milliseconds: remaining + 900));
  }

  double _seg(double a, double b, Curve curve) =>
      curve.transform(((_intro.value - a) / (b - a)).clamp(0.0, 1.0));

  @override
  void dispose() {
    _timer?.cancel();
    _intro.dispose();
    _loop.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.c;
    return Scaffold(
      backgroundColor: p.background,
      body: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _down,
        onPointerMove: _move,
        onPointerUp: _up,
        onPointerCancel: _up,
        child: AnimatedBuilder(
          animation: Listenable.merge([_intro, _loop, _pulse]),
          builder: (context, _) {
            final logoIn = _seg(0.0, 0.5, Curves.elasticOut);
            final logoFade = _seg(0.0, 0.2, Curves.easeOut);
            final tagIn = _seg(0.75, 1.0, Curves.easeOut);
            final hintIn = _seg(0.85, 1.0, Curves.easeOut);
            final bump = 1 + 0.10 * math.sin(math.pi * _pulse.value);
            final float = math.sin(_loop.value * 2 * math.pi) * 4;

            return Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: _GlowPainter(
                    color: LumoraColors.primary,
                    intro: _intro.value,
                    loop: _loop.value,
                    touch: _touch,
                    ripples: _ripples,
                    now: DateTime.now().millisecondsSinceEpoch,
                  ),
                ),
                Align(
                  alignment: const Alignment(0, -0.16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Transform.translate(
                        offset: Offset(0, float),
                        child: Opacity(
                          opacity: logoFade,
                          child: Transform.rotate(
                            angle: (1 - logoIn.clamp(0.0, 1.0)) * -0.6,
                            child: Transform.scale(
                              scale: (0.2 + 0.8 * logoIn) * bump,
                              child: const LogoPlate(size: 150),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < _name.length; i++) _letter(i, p),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Opacity(
                        opacity: tagIn,
                        child: Transform.translate(
                          offset: Offset(0, (1 - tagIn) * 10),
                          child: Text('Money in a new light',
                              style: TextStyle(color: p.muted, letterSpacing: 1.6, fontSize: 14)),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 56,
                  child: Opacity(
                    opacity: hintIn * (0.45 + 0.35 * math.sin(_loop.value * 2 * math.pi)),
                    child: Text('Touch the screen to shine',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: p.muted, fontSize: 13, letterSpacing: 0.6)),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _letter(int i, LumoraPalette p) {
    final start = 0.42 + i * 0.06;
    final t = _seg(start, start + 0.22, Curves.easeOutCubic);
    return Opacity(
      opacity: t,
      child: Transform.translate(
        offset: Offset(0, (1 - t) * 16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Text(_name[i],
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w600, color: p.brand)),
        ),
      ),
    );
  }
}

class _GlowPainter extends CustomPainter {
  _GlowPainter({
    required this.color,
    required this.intro,
    required this.loop,
    required this.touch,
    required this.ripples,
    required this.now,
  });

  final Color color;
  final double intro;
  final double loop;
  final Offset? touch;
  final List<_Ripple> ripples;
  final int now;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.42);

    // Breathing glow behind the logo
    final glowR = size.shortestSide * (0.55 + 0.04 * math.sin(loop * 2 * math.pi));
    final glow = Paint()
      ..shader = RadialGradient(colors: [
        color.withOpacity(0.22 * intro.clamp(0.0, 1.0)),
        color.withOpacity(0),
      ]).createShader(Rect.fromCircle(center: center, radius: glowR));
    canvas.drawCircle(center, glowR, glow);

    // Rings expanding from the logo during the intro
    for (var k = 0; k < 3; k++) {
      final p = (intro * 1.25 - k * 0.2).clamp(0.0, 1.0);
      if (p <= 0 || p >= 1) continue;
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color.withOpacity((1 - p) * 0.35);
      canvas.drawCircle(center, 56 + p * size.shortestSide * 0.7, ring);
    }

    // Glow that follows the finger
    final t = touch;
    if (t != null) {
      final g = Paint()
        ..shader = RadialGradient(colors: [color.withOpacity(0.32), color.withOpacity(0)])
            .createShader(Rect.fromCircle(center: t, radius: 140));
      canvas.drawCircle(t, 140, g);
    }

    // Tap ripples
    for (final r in ripples) {
      final age = (now - r.born) / 900;
      if (age < 0 || age >= 1) continue;
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = color.withOpacity((1 - age) * 0.5);
      canvas.drawCircle(r.pos, 12 + age * 200, ring);
    }
  }

  @override
  bool shouldRepaint(covariant _GlowPainter old) => true;
}
