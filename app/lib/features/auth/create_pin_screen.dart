import 'package:flutter/material.dart';

import '../../core/widgets.dart';
import '../../services/api.dart';
import '../../services/app_lock.dart';

/// Step 3: create + confirm the 4-digit transaction PIN, then save everything
/// through the `completeOnboarding` Cloud Function (PIN is hashed server-side).
class CreatePinScreen extends StatefulWidget {
  const CreatePinScreen({super.key, required this.fullName, required this.email});
  final String fullName;
  final String email;
  @override
  State<CreatePinScreen> createState() => _CreatePinScreenState();
}

class _CreatePinScreenState extends State<CreatePinScreen> {
  final _pad = GlobalKey<PinPadState>();
  String? _first;
  bool _saving = false;

  Future<void> _onPin(String pin) async {
    if (_first == null) {
      setState(() => _first = pin);
      _pad.currentState?.clear();
      return;
    }
    if (pin != _first) {
      showMessage(context, 'PINs do not match. Start again.', error: true);
      setState(() => _first = null);
      _pad.currentState?.clear();
      return;
    }
    setState(() => _saving = true);
    try {
      AppLock.instance.unlock(); // so the gate goes straight to the app after saving
      await Api.instance.completeOnboarding(fullName: widget.fullName, email: widget.email, pin: pin);
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } on ApiException catch (e) {
      AppLock.instance.lock();
      if (!mounted) return;
      setState(() {
        _saving = false;
        _first = null;
      });
      _pad.currentState?.clear();
      showMessage(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            children: [
              Text(_first == null ? 'Create your PIN' : 'Confirm your PIN',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text('You will use this 4-digit PIN to unlock Lumora and approve payments.',
                  textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
              const Spacer(),
              if (_saving) const CircularProgressIndicator() else PinPad(key: _pad, onComplete: _onPin),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
