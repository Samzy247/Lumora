import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'features/auth/lock_screen.dart';
import 'features/auth/phone_screen.dart';
import 'features/auth/profile_screen.dart';
import 'features/wallet/main_shell.dart';
import 'services/api.dart';
import 'services/app_lock.dart';

/// Decides which screen to show:
/// signed out -> phone login | no profile/PIN yet -> onboarding | locked -> PIN | unlocked -> app
class AppGate extends StatefulWidget {
  const AppGate({super.key});
  @override
  State<AppGate> createState() => _AppGateState();
}

class _AppGateState extends State<AppGate> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) AppLock.instance.onPaused();
    if (state == AppLifecycleState.resumed) AppLock.instance.onResumed();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnap) {
        if (authSnap.connectionState == ConnectionState.waiting) return const _Splash();
        if (authSnap.data == null) return const PhoneScreen();

        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: Api.instance.userStream(),
          builder: (context, userSnap) {
            if (!userSnap.hasData) return const _Splash();
            final data = userSnap.data!.data();
            if (data == null || data['hasPin'] != true) return const ProfileScreen();

            return ValueListenableBuilder<bool>(
              valueListenable: AppLock.instance.unlocked,
              builder: (context, unlocked, _) => unlocked
                  ? const MainShell()
                  : LockScreen(firstName: (data['fullName'] as String).split(' ').first),
            );
          },
        );
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: CircularProgressIndicator()));
}
