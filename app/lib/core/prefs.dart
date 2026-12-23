import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Small on-device settings: theme choice and "has seen the onboarding slides".
class Prefs {
  Prefs._();
  static final instance = Prefs._();

  final _storage = const FlutterSecureStorage();
  final themeMode = ValueNotifier<ThemeMode>(ThemeMode.system);
  bool onboardingSeen = false;

  Future<void> load() async {
    try {
      final t = await _storage.read(key: 'theme_mode');
      themeMode.value = t == 'light' ? ThemeMode.light : (t == 'dark' ? ThemeMode.dark : ThemeMode.system);
      onboardingSeen = (await _storage.read(key: 'onboarded')) == 'true';
    } catch (_) {}
  }

  Future<void> setThemeMode(ThemeMode m) async {
    themeMode.value = m;
    try {
      await _storage.write(key: 'theme_mode', value: m.name);
    } catch (_) {}
  }

  Future<void> setOnboardingSeen() async {
    onboardingSeen = true;
    try {
      await _storage.write(key: 'onboarded', value: 'true');
    } catch (_) {}
  }
}
