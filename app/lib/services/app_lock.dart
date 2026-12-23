import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

/// Session lock: the app asks for the PIN (or fingerprint/face) on launch and
/// after being in the background for more than [timeout].
class AppLock {
  AppLock._();
  static final instance = AppLock._();

  static const timeout = Duration(seconds: 60);
  static const _bioKey = 'biometric_enabled';

  final unlocked = ValueNotifier<bool>(false);
  final _storage = const FlutterSecureStorage();
  final _local = LocalAuthentication();
  DateTime? _pausedAt;

  void unlock() => unlocked.value = true;
  void lock() => unlocked.value = false;

  void onPaused() => _pausedAt = DateTime.now();
  void onResumed() {
    final p = _pausedAt;
    _pausedAt = null;
    if (p != null && DateTime.now().difference(p) > timeout) lock();
  }

  Future<bool> get biometricEnabled async => (await _storage.read(key: _bioKey)) == 'true';

  Future<bool> get biometricAvailable async {
    try {
      return await _local.canCheckBiometrics && (await _local.getAvailableBiometrics()).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<void> setBiometricEnabled(bool v) => _storage.write(key: _bioKey, value: v.toString());

  Future<bool> authenticateBiometric() async {
    try {
      return await _local.authenticate(
        localizedReason: 'Unlock Lumora',
        options: const AuthenticationOptions(biometricOnly: true, stickyAuth: true),
      );
    } catch (_) {
      return false;
    }
  }

  Future<void> reset() async {
    lock();
    await _storage.delete(key: _bioKey);
  }
}
