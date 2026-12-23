import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/prefs.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../services/api.dart';
import '../../services/app_lock.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});
  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  bool _bio = false;
  bool _bioAvailable = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final enabled = await AppLock.instance.biometricEnabled;
    final available = await AppLock.instance.biometricAvailable;
    if (mounted) setState(() { _bio = enabled; _bioAvailable = available; });
  }

  Future<void> _toggleBio(bool v) async {
    if (v && !await AppLock.instance.authenticateBiometric()) {
      if (mounted) showMessage(context, 'Could not verify your fingerprint or face.', error: true);
      return;
    }
    await AppLock.instance.setBiometricEnabled(v);
    setState(() => _bio = v);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: Api.instance.userStream(),
      builder: (context, snap) {
        final u = snap.data?.data() ?? {};
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Profile', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 20),
            Center(
              child: CircleAvatar(
                radius: 38,
                backgroundColor: context.c.mintStrong,
                child: Text(
                  ((u['fullName'] as String?) ?? '?').trim().isEmpty ? '?' : (u['fullName'] as String).trim()[0].toUpperCase(),
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: context.c.brand),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(child: Text(u['fullName'] ?? '', style: Theme.of(context).textTheme.titleMedium)),
            const SizedBox(height: 24),
            _row(Icons.phone_outlined, 'Phone', u['phone'] ?? ''),
            _row(Icons.mail_outline, 'Email', u['email'] ?? ''),
            const Divider(height: 32),
            Text('Appearance', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            ValueListenableBuilder<ThemeMode>(
              valueListenable: Prefs.instance.themeMode,
              builder: (context, mode, _) => SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: ThemeMode.system, label: Text('System')),
                  ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                  ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                ],
                selected: {mode},
                onSelectionChanged: (s) => Prefs.instance.setThemeMode(s.first),
              ),
            ),
            const SizedBox(height: 12),
            if (_bioAvailable)
              SwitchListTile(
                value: _bio,
                onChanged: _toggleBio,
                activeColor: LumoraColors.primary,
                contentPadding: EdgeInsets.zero,
                title: const Text('Unlock with fingerprint or face'),
              ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.lock_outline, color: context.c.brand),
              title: const Text('Lock app now'),
              onTap: AppLock.instance.lock,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.logout, color: LumoraColors.error),
              title: const Text('Sign out', style: TextStyle(color: LumoraColors.error)),
              onTap: () async {
                await AppLock.instance.reset();
                await FirebaseAuth.instance.signOut();
              },
            ),
          ],
        );
      },
    );
  }

  Widget _row(IconData icon, String label, String value) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon, color: context.c.brand),
        title: Text(label, style: Theme.of(context).textTheme.bodySmall),
        subtitle: Text(value, style: Theme.of(context).textTheme.bodyMedium),
      );
}
