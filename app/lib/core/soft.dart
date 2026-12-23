import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme.dart';

/// Two-sided shadow: light from the top-left, shade to the bottom-right.
List<BoxShadow> raisedShadows(LumoraPalette p, {double depth = 8}) => [
      BoxShadow(
        color: p.shadowDark.withOpacity(p.isDark ? 0.95 : 0.6),
        offset: Offset(depth, depth),
        blurRadius: depth * 2,
      ),
      BoxShadow(
        color: p.shadowLight.withOpacity(p.isDark ? 0.55 : 0.95),
        offset: Offset(-depth, -depth),
        blurRadius: depth * 2,
      ),
    ];

BoxDecoration raisedDecoration(
  LumoraPalette p, {
  double radius = 20,
  double depth = 8,
  bool circle = false,
  Gradient? gradient,
}) =>
    BoxDecoration(
      shape: circle ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: circle ? null : BorderRadius.circular(radius),
      gradient: gradient ??
          LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(p.surface, p.shadowLight, p.isDark ? 0.35 : 0.55)!,
              Color.lerp(p.surface, p.shadowDark, p.isDark ? 0.25 : 0.10)!,
            ],
          ),
      boxShadow: raisedShadows(p, depth: depth),
    );

/// A pressed-in surface (used for inputs, icon wells, empty PIN dots).
BoxDecoration insetDecoration(LumoraPalette p, {double radius = 20, bool circle = false}) => BoxDecoration(
      shape: circle ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: circle ? null : BorderRadius.circular(radius),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(p.inset, p.shadowDark, p.isDark ? 0.55 : 0.30)!,
          Color.lerp(p.inset, p.shadowLight, p.isDark ? 0.25 : 0.55)!,
        ],
      ),
      border: Border.all(color: p.shadowDark.withOpacity(p.isDark ? 0.5 : 0.18)),
    );

/// Static soft container: raised (default) or inset.
class SoftBox extends StatelessWidget {
  const SoftBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.radius = 20,
    this.depth = 8,
    this.inset = false,
    this.circle = false,
    this.gradient,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final double depth;
  final bool inset;
  final bool circle;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final p = context.c;
    return Container(
      margin: margin,
      padding: padding,
      decoration: inset
          ? insetDecoration(p, radius: radius, circle: circle)
          : raisedDecoration(p, radius: radius, depth: depth, circle: circle, gradient: gradient),
      child: child,
    );
  }
}

/// Soft container that physically "presses in" when touched.
class SoftPressable extends StatefulWidget {
  const SoftPressable({
    super.key,
    required this.child,
    this.onTap,
    this.padding = EdgeInsets.zero,
    this.radius = 20,
    this.depth = 7,
    this.circle = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double depth;
  final bool circle;

  @override
  State<SoftPressable> createState() => _SoftPressableState();
}

class _SoftPressableState extends State<SoftPressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final p = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) {
        setState(() => _down = false);
        HapticFeedback.selectionClick();
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _down = false),
      child: AnimatedScale(
        scale: _down ? 0.97 : 1,
        duration: const Duration(milliseconds: 110),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 110),
          padding: widget.padding,
          decoration: _down
              ? insetDecoration(p, radius: widget.radius, circle: widget.circle)
              : raisedDecoration(p, radius: widget.radius, depth: widget.depth, circle: widget.circle),
          child: widget.child,
        ),
      ),
    );
  }
}
