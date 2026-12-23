import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'phone_screen.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.phone, required this.verificationId, this.resendToken});
  final String phone;
  final String verificationId;
  final int? resendToken;
  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _controller = TextEditingController();
  late String _verificationId = widget.verificationId;
  int? _resendToken;
  bool _loading = false;
  int _secondsLeft = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _resendToken = widget.resendToken;
    _startTimer();
  }

  void _startTimer() {
    _secondsLeft = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
      }
      if (mounted) setState(() => _secondsLeft--);
    });
  }

  Future<void> _verify() async {
    final code = _controller.text.trim();
    if (code.length != 6) return;
    setState(() => _loading = true);
    try {
      final cred = PhoneAuthProvider.credential(verificationId: _verificationId, smsCode: code);
      await FirebaseAuth.instance.signInWithCredential(cred);
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst); // AppGate takes over
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showMessage(context, authErrorMessage(e), error: true);
    }
  }

  Future<void> _resend() async {
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: widget.phone,
      forceResendingToken: _resendToken,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (cred) async {
        try {
          await FirebaseAuth.instance.signInWithCredential(cred);
          if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
        } catch (_) {}
      },
      verificationFailed: (e) => mounted ? showMessage(context, authErrorMessage(e), error: true) : null,
      codeSent: (id, token) {
        _verificationId = id;
        _resendToken = token;
        if (mounted) showMessage(context, 'New code sent.');
      },
      codeAutoRetrievalTimeout: (_) {},
    );
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Enter the code', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text('We sent a 6-digit code to ${widget.phone}.', style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 28),
              TextField(
                controller: _controller,
                autofocus: true,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 6,
                style: const TextStyle(fontSize: 28, letterSpacing: 12, fontWeight: FontWeight.w600),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(counterText: '', hintText: '------'),
                onChanged: (v) => v.length == 6 ? _verify() : null,
              ),
              const SizedBox(height: 20),
              LoadingButton(label: 'Verify', loading: _loading, onPressed: _verify),
              const SizedBox(height: 12),
              Center(
                child: _secondsLeft > 0
                    ? Text('Resend code in ${_secondsLeft}s', style: Theme.of(context).textTheme.bodySmall)
                    : TextButton(
                        onPressed: _resend,
                        child: const Text('Resend code', style: TextStyle(color: LumoraColors.primary)),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
