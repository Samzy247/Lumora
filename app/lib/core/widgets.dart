import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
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
    ));
}

/// Primary button with a built-in loading state.
class LoadingButton extends StatelessWidget {
  const LoadingButton({super.key, required this.label, required this.onPressed, this.loading = false});
  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) => ElevatedButton(
        onPressed: loading ? null : onPressed,
        child: loading
            ? const SizedBox(
                height: 22, width: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
            : Text(label),
      );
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
                  fontWeight: FontWeight.w600,
                  color: context.c.brand)),
        ],
      );
}

/// 4-digit PIN entry: dots + numeric keypad. Calls [onComplete] on the 4th digit.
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
    HapticFeedback.selectionClick();
    setState(() => _pin += d);
    if (_pin.length == 4) widget.onComplete(_pin);
  }

  void _back() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.c;
    Widget key(String d) => Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(40),
            onTap: () => _tap(d),
            child: Container(
              height: 64,
              alignment: Alignment.center,
              child: Text(d, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w500, color: p.text)),
            ),
          ),
        );
    Widget icon(IconData i, VoidCallback? f) => Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(40),
            onTap: f,
            child: Container(
              height: 64,
              alignment: Alignment.center,
              child: f == null ? null : Icon(i, color: p.brand, size: 28),
            ),
          ),
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            4,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              margin: const EdgeInsets.symmetric(horizontal: 10),
              height: 16, width: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < _pin.length ? LumoraColors.primary : p.mintStrong,
              ),
            ),
          ),
        ),
        const SizedBox(height: 32),
        for (final row in const [['1', '2', '3'], ['4', '5', '6'], ['7', '8', '9']])
          Row(children: [for (final d in row) key(d)]),
        Row(children: [
          icon(Icons.fingerprint, widget.onBiometric),
          key('0'),
          icon(Icons.backspace_outlined, _back),
        ]),
      ],
    );
  }
}
