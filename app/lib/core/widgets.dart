import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'soft.dart';
import 'theme.dart';

final _naira = NumberFormat.currency(symbol: '₦', decimalDigits: 2);
String formatKobo(num kobo) => _naira.format(kobo / 100);

void showMessage(BuildContext context, String text, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(text, style: const TextStyle(color: Colors.white)),
      backgroundColor: error ? LumoraColors.error : LumoraColors.brandDark,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ));
}

/// Glowing gradient primary button with a built-in loading state.
class LoadingButton extends StatelessWidget {
  const LoadingButton({super.key, required this.label, required this.onPressed, this.loading = false});
  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Opacity(
      opacity: (onPressed == null && !loading) ? 0.55 : 1,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [LumoraColors.primaryLight, LumoraColors.primaryDeep],
          ),
          border: Border.all(color: Colors.white.withOpacity(0.28)),
          boxShadow: [
            BoxShadow(color: LumoraColors.primary.withOpacity(0.45), blurRadius: 20, offset: const Offset(0, 9)),
            BoxShadow(color: Colors.black.withOpacity(0.10), blurRadius: 4, offset: const Offset(0, 2)),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: enabled
                ? () {
                    HapticFeedback.lightImpact();
                    onPressed!();
                  }
                : null,
            child: Center(
              child: loading
                  ? const SizedBox(
                      height: 24, width: 24,
                      child: CircularProgressIndicator(strokeWidth: 2.6, color: Colors.white))
                  : Text(label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                        shadows: [Shadow(color: Color(0x40000000), offset: Offset(0, 1.5), blurRadius: 2)],
                      )),
            ),
          ),
        ),
      ),
    );
  }
}

class LumoraLogo extends StatelessWidget {
  const LumoraLogo({super.key, this.height = 56});
  final double height;
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset('assets/images/logo_mark_t.png', height: height),
          SizedBox(width: height * 0.22),
          Text('LUMORA',
              style: TextStyle(
                  fontSize: height * 0.5,
                  letterSpacing: height * 0.06,
                  fontWeight: FontWeight.w700,
                  color: context.c.brand,
                  shadows: embossShadows(context.c))),
        ],
      );
}

/// Logo sitting on a raised round plate.
class LogoPlate extends StatelessWidget {
  const LogoPlate({super.key, this.size = 96});
  final double size;
  @override
  Widget build(BuildContext context) => SoftBox(
        circle: true,
        depth: size * 0.1,
        padding: EdgeInsets.all(size * 0.22),
        child: Image.asset('assets/images/logo_mark_t.png', height: size * 0.56),
      );
}

/// 4-digit PIN entry: glowing dots + raised, pressable keypad.
class PinPad extends StatefulWidget {
  const PinPad({super.key, required this.onComplete, this.onBiometric, this.enabled = true});
  final ValueChanged<String> onComplete;
  final VoidCallback? onBiometric;
  final bool enabled;

  @override
  State<PinPad> createState() => PinPadState();
}

class PinPadState extends State<PinPad> {
  String _pin = '';

  void clear() => setState(() => _pin = '');

  void _tap(String d) {
    if (!widget.enabled || _pin.length >= 4) return;
    setState(() => _pin += d);
    if (_pin.length == 4) widget.onComplete(_pin);
  }

  void _back() {
    if (_pin.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.c;

    Widget key(String d) => Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Center(
              child: SizedBox(
                height: 68,
                width: 68,
                child: SoftPressable(
                  circle: true,
                  depth: 6,
                  onTap: () => _tap(d),
                  child: Center(
                    child: Text(d,
                        style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w600,
                            color: p.text,
                            shadows: embossShadows(p, strength: 0.8))),
                  ),
                ),
              ),
            ),
          ),
        );

    Widget flat(IconData i, VoidCallback? f) => Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Center(
              child: SizedBox(
                height: 68,
                width: 68,
                child: f == null
                    ? null
                    : InkWell(
                        customBorder: const CircleBorder(),
                        onTap: f,
                        child: Icon(i, color: p.brand, size: 28),
                      ),
              ),
            ),
          ),
        );

    Widget dot(bool filled) => AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          margin: const EdgeInsets.symmetric(horizontal: 11),
          height: 18,
          width: 18,
          decoration: filled
              ? BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [LumoraColors.primaryLight, LumoraColors.primaryDeep],
                  ),
                  boxShadow: [BoxShadow(color: LumoraColors.primary.withOpacity(0.6), blurRadius: 12)],
                )
              : insetDecoration(p, circle: true),
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (i) => dot(i < _pin.length)),
        ),
        const SizedBox(height: 30),
        for (final row in const [['1', '2', '3'], ['4', '5', '6'], ['7', '8', '9']])
          Row(children: [for (final d in row) key(d)]),
        Row(children: [
          flat(Icons.fingerprint, widget.onBiometric),
          key('0'),
          flat(Icons.backspace_outlined, _back),
        ]),
      ],
    );
  }
}
