import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/prefs.dart';
import '../../core/soft.dart';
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
    final p = context.c;
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: Api.instance.userStream(),
      builder: (context, snap) {
        final u = snap.data?.data() ?? {};
        final name = ((u['fullName'] as String?) ?? '').trim();
        return ListView(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
          children: [
            Text('Profile', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 22),
            Center(
              child: SoftBox(
                circle: true,
                depth: 10,
                padding: const EdgeInsets.all(10),
                child: Container(
                  height: 84,
                  width: 84,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [LumoraColors.primaryLight, LumoraColors.primaryDeep],
                    ),
                  ),
                  child: Center(
                    child: Text(name.isEmpty ? '?' : name[0].toUpperCase(),
                        style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: Colors.white)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(child: Text(name, style: Theme.of(context).textTheme.titleMedium)),
            const SizedBox(height: 24),
            SoftBox(
              radius: 24,
              depth: 7,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              child: Material(
                type: MaterialType.transparency,
                child: Column(
                  children: [
                    _row(Icons.phone_outlined, 'Phone', u['phone'] ?? ''),
                    Divider(height: 1, indent: 16, endIndent: 16, color: p.shadowDark.withOpacity(0.2)),
                    _row(Icons.mail_outline, 'Email', u['email'] ?? ''),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            SoftBox(
              radius: 24,
              depth: 7,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Appearance', style: TextStyle(fontWeight: FontWeight.w700, color: p.text)),
                  const SizedBox(height: 12),
                  ValueListenableBuilder<ThemeMode>(
                    valueListenable: Prefs.instance.themeMode,
                    builder: (context, mode, _) => SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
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
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            SoftBox(
              radius: 24,
              depth: 7,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              child: Material(
                type: MaterialType.transparency,
                child: Column(
                  children: [
                    if (_bioAvailable) ...[
                      SwitchListTile(
                        value: _bio,
                        onChanged: _toggleBio,
                        activeColor: LumoraColors.primary,
                        secondary: Icon(Icons.fingerprint, color: p.brand),
                        title: Text('Unlock with fingerprint or face', style: TextStyle(color: p.text)),
                      ),
                      Divider(height: 1, indent: 16, endIndent: 16, color: p.shadowDark.withOpacity(0.2)),
                    ],
                    ListTile(
                      leading: Icon(Icons.lock_outline, color: p.brand),
                      title: Text('Lock app now', style: TextStyle(color: p.text)),
                      onTap: AppLock.instance.lock,
                    ),
                    Divider(height: 1, indent: 16, endIndent: 16, color: p.shadowDark.withOpacity(0.2)),
                    ListTile(
                      leading: const Icon(Icons.logout, color: LumoraColors.error),
                      title: const Text('Sign out', style: TextStyle(color: LumoraColors.error, fontWeight: FontWeight.w600)),
                      onTap: () async {
                        await AppLock.instance.reset();
                        await FirebaseAuth.instance.signOut();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _row(IconData icon, String label, String value) => ListTile(
        leading: Icon(icon, color: context.c.brand),
        title: Text(label, style: Theme.of(context).textTheme.bodySmall),
        subtitle: Text(value, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: context.c.text)),
      );
}
