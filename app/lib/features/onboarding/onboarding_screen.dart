import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/soft.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';

class _Slide {
  const _Slide(this.icon, this.title, this.body, this.chips);
  final IconData icon;
  final String title;
  final String body;
  final List<IconData> chips;
}

const _slides = [
  _Slide(
    Icons.account_balance_wallet_outlined,
    'Your money, in a new light',
    'Fund your wallet by bank transfer and watch it land in seconds.',
    [Icons.arrow_downward, Icons.bolt, Icons.account_balance_outlined],
  ),
  _Slide(
    Icons.phone_android,
    'Airtime, data and bills',
    'Top up airtime and data, and pay everyday bills in a few taps.',
    [Icons.wifi, Icons.tv, Icons.lightbulb_outline],
  ),
  _Slide(
    Icons.shield_outlined,
    'Safe by design',
    'A 4-digit PIN and your fingerprint protect every payment you make.',
    [Icons.fingerprint, Icons.lock_outline, Icons.verified_user_outlined],
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with SingleTickerProviderStateMixin {
  final _controller = PageController();
  late final AnimationController _float =
      AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  int _page = 0;

  bool get _last => _page == _slides.length - 1;

  void _next() {
    if (_last) {
      widget.onDone();
    } else {
      _controller.nextPage(duration: const Duration(milliseconds: 420), curve: Curves.easeOutCubic);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.c;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 12, 0),
              child: Row(
                children: [
                  const LumoraLogo(height: 34),
                  const Spacer(),
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: _last ? 0 : 1,
                    child: TextButton(
                      onPressed: _last ? null : widget.onDone,
                      child: Text('Skip', style: TextStyle(color: p.muted)),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) => _SlideView(
                  index: i,
                  slide: _slides[i],
                  page: _controller,
                  float: _float,
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _slides.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: i == _page ? 26 : 8,
                    decoration: i == _page
                        ? BoxDecoration(
                            gradient: const LinearGradient(colors: [LumoraColors.primaryLight, LumoraColors.primaryDeep]),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [BoxShadow(color: LumoraColors.primary.withOpacity(0.5), blurRadius: 8)],
                          )
                        : insetDecoration(p, radius: 8),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
              child: LoadingButton(label: _last ? 'Get started' : 'Next', onPressed: _next),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.index, required this.slide, required this.page, required this.float});
  final int index;
  final _Slide slide;
  final PageController page;
  final Animation<double> float;

  @override
  Widget build(BuildContext context) {
    final p = context.c;
    return AnimatedBuilder(
      animation: Listenable.merge([page, float]),
      builder: (context, _) {
        double current = index.toDouble();
        if (page.hasClients && page.position.haveDimensions) current = page.page ?? current;
        final delta = (index - current).clamp(-1.0, 1.0);
        final fade = 1 - delta.abs() * 0.7;
        final f = float.value * 2 * math.pi;

        Widget chip(IconData icon, Offset at, double phase) => Positioned(
              left: 130 + at.dx - 25,
              top: 130 + at.dy - 25 + math.sin(f + phase) * 7,
              child: SizedBox(
                height: 50,
                width: 50,
                child: SoftBox(
                  circle: true,
                  depth: 5,
                  padding: EdgeInsets.zero,
                  child: Center(child: Icon(icon, color: p.brand, size: 22)),
                ),
              ),
            );

        return Opacity(
          opacity: fade.clamp(0.0, 1.0),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Transform.translate(
                  offset: Offset(delta * -70, 0),
                  child: SizedBox(
                    height: 260,
                    width: 260,
                    child: Stack(
                      children: [
                        Center(
                          child: SoftBox(
                            circle: true,
                            depth: 14,
                            padding: const EdgeInsets.all(22),
                            child: SoftBox(
                              circle: true,
                              inset: true,
                              padding: const EdgeInsets.all(30),
                              child: Transform.translate(
                                offset: Offset(0, math.sin(f) * 4),
                                child: ShaderMask(
                                  shaderCallback: (r) => const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [LumoraColors.primaryLight, LumoraColors.primaryDeep],
                                  ).createShader(r),
                                  child: Icon(slide.icon, size: 78, color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                        ),
                        chip(slide.chips[0], const Offset(-92, -64), 0),
                        chip(slide.chips[1], const Offset(96, -44), 2.1),
                        chip(slide.chips[2], const Offset(-52, 98), 4.2),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 36),
                Transform.translate(
                  offset: Offset(delta * -30, 0),
                  child: Column(
                    children: [
                      Text(slide.title,
                          textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 12),
                      Text(slide.body,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 15.5, height: 1.45, color: p.muted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
