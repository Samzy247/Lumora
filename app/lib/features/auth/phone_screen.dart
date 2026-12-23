import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'otp_screen.dart';

/// Converts 0803..., 803... or +234803... to +234803...; returns null if invalid.
String? normalizeNgPhone(String input) {
  var d = input.replaceAll(RegExp(r'[^\d]'), '');
  if (d.startsWith('234')) d = d.substring(3);
  if (d.startsWith('0')) d = d.substring(1);
  return RegExp(r'^[789]\d{9}$').hasMatch(d) ? '+234$d' : null;
}

String authErrorMessage(FirebaseAuthException e) {
  switch (e.code) {
    case 'invalid-phone-number':
      return 'That phone number is not valid.';
    case 'too-many-requests':
      return 'Too many attempts. Please wait a few minutes and try again.';
    case 'invalid-verification-code':
      return 'Wrong code. Check the SMS and try again.';
    case 'session-expired':
      return 'Code expired. Request a new one.';
    case 'network-request-failed':
      return 'No internet connection.';
    default:
      return e.message ?? 'Could not verify your number. Try again.';
  }
}

class PhoneScreen extends StatefulWidget {
  const PhoneScreen({super.key});
  @override
  State<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> {
  final _controller = TextEditingController();
  bool _loading = false;

  Future<void> _send() async {
    final phone = normalizeNgPhone(_controller.text);
    if (phone == null) {
      showMessage(context, 'Enter a valid Nigerian phone number.', error: true);
      return;
    }
    setState(() => _loading = true);
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: phone,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (cred) async {
        // Android can auto-read the SMS.
        try {
          await FirebaseAuth.instance.signInWithCredential(cred);
        } catch (_) {}
      },
      verificationFailed: (e) {
        if (!mounted) return;
        setState(() => _loading = false);
        showMessage(context, authErrorMessage(e), error: true);
      },
      codeSent: (verificationId, resendToken) {
        if (!mounted) return;
        setState(() => _loading = false);
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => OtpScreen(phone: phone, verificationId: verificationId, resendToken: resendToken),
        ));
      },
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LumoraLogo(height: 52),
              const SizedBox(height: 8),
              const Text('Money in a new light', style: TextStyle(color: LumoraColors.muted)),
              const SizedBox(height: 56),
              Text('Welcome', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text('Enter your phone number to sign in or create an account.',
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 24),
              TextField(
                controller: _controller,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d+ ]')), LengthLimitingTextInputFormatter(16)],
                decoration: const InputDecoration(
                  hintText: '0803 123 4567',
                  prefixText: '🇳🇬  +234  ',
                ),
                onSubmitted: (_) => _send(),
              ),
              const SizedBox(height: 20),
              LoadingButton(label: 'Continue', loading: _loading, onPressed: _send),
              const SizedBox(height: 16),
              Text("We'll send a 6-digit code by SMS to verify your number.",
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
