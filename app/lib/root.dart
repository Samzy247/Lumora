import 'package:flutter/material.dart';

import 'app_gate.dart';
import 'core/prefs.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/splash/splash_screen.dart';

/// Splash -> (first launch only) onboarding slides -> AppGate (login / app).
class Root extends StatefulWidget {
  const Root({super.key});
  @override
  State<Root> createState() => _RootState();
}

class _RootState extends State<Root> {
  bool _splash = true;
  bool _onboarding = !Prefs.instance.onboardingSeen;

  Future<void> _finishOnboarding() async {
    await Prefs.instance.setOnboardingSeen();
    if (mounted) setState(() => _onboarding = false);
  }

  @override
  Widget build(BuildContext context) {
    final Widget child;
    if (_splash) {
      child = SplashScreen(key: const ValueKey('splash'), onFinished: () => setState(() => _splash = false));
    } else if (_onboarding) {
      child = OnboardingScreen(key: const ValueKey('onboarding'), onDone: _finishOnboarding);
    } else {
      child = const AppGate(key: ValueKey('gate'));
    }
    return AnimatedSwitcher(duration: const Duration(milliseconds: 450), child: child);
  }
}
