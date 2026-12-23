import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../services/api.dart';
import '../../services/app_lock.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key, required this.firstName});
  final String firstName;
  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final _pad = GlobalKey<PinPadState>();
  bool _checking = false;
  bool _bioReady = false;

  @override
  void initState() {
    super.initState();
    _initBiometric();
  }

  Future<void> _initBiometric() async {
    final ready = await AppLock.instance.biometricEnabled && await AppLock.instance.biometricAvailable;
    if (!mounted) return;
    setState(() => _bioReady = ready);
    if (ready) _tryBiometric();
  }

  Future<void> _tryBiometric() async {
    if (await AppLock.instance.authenticateBiometric()) AppLock.instance.unlock();
  }

  Future<void> _onPin(String pin) async {
    setState(() => _checking = true);
    try {
      await Api.instance.verifyPin(pin);
      AppLock.instance.unlock();
    } on ApiException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message, error: true);
      _pad.currentState?.clear();
      setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 40),
              Image.asset('assets/images/logo_mark.png', height: 56),
              const SizedBox(height: 20),
              Text('Welcome back, ${widget.firstName}', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text('Enter your PIN to continue', style: Theme.of(context).textTheme.bodySmall),
              const Spacer(),
              if (_checking)
                const Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator())
              else
                PinPad(key: _pad, onComplete: _onPin, onBiometric: _bioReady ? _tryBiometric : null),
              const Spacer(),
              TextButton(
                onPressed: () async {
                  await AppLock.instance.reset();
                  await FirebaseAuth.instance.signOut();
                },
                child: const Text('Not you? Sign out', style: TextStyle(color: LumoraColors.muted)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
