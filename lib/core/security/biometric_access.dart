import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/environment/environment.dart';

enum BiometricMethod {
  unavailable,
  notEnrolled,
  faceId,
  touchId,
  face,
  fingerprint,
  system,
}

/// Device-local opt-in. The OS owns biometric enrollment and verification.
/// This never creates a Firebase session or replaces recent authentication.
class BiometricAccess extends ChangeNotifier {
  BiometricAccess(this._auth, this._local, this._prefs);

  final FirebaseAuth _auth;
  final LocalAuthentication _local;
  final SharedPreferences _prefs;
  bool _prompting = false;

  String? get _key {
    final user = _auth.currentUser;
    if (user == null ||
        user.tenantId == null ||
        user.tenantId != EnvironmentConfig.firebaseAuthTenantId) {
      return null;
    }
    return 'dt.biometric.${user.tenantId}.${user.uid}';
  }

  bool get enabled {
    final key = _key;
    return key != null && _prefs.getBool(key) == true;
  }

  Future<BiometricMethod> method() async {
    try {
      final methods = await _local.getAvailableBiometrics();
      if (methods.isEmpty) {
        return await _local.canCheckBiometrics
            ? BiometricMethod.notEnrolled
            : BiometricMethod.unavailable;
      }
      final ios = defaultTargetPlatform == TargetPlatform.iOS;
      if (methods.contains(BiometricType.face)) {
        return ios ? BiometricMethod.faceId : BiometricMethod.face;
      }
      if (methods.contains(BiometricType.fingerprint)) {
        return ios ? BiometricMethod.touchId : BiometricMethod.fingerprint;
      }
      // Android often reports only the strength of the available authenticators.
      return BiometricMethod.system;
    } catch (_) {
      return BiometricMethod.unavailable;
    }
  }

  Future<bool> _verify(String reason) async {
    if (_prompting) return false;
    _prompting = true;
    try {
      return await _local.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          useErrorDialogs: false,
          stickyAuth: false,
        ),
      );
    } catch (_) {
      return false;
    } finally {
      _prompting = false;
    }
  }

  Future<bool> setEnabled(bool value, String reason) async {
    final key = _key;
    if (key == null || _prompting) return false;
    if (value && !await _verify(reason)) return false;
    if (key != _key) return false;
    try {
      final saved = await _prefs.setBool(key, value);
      notifyListeners();
      return saved;
    } catch (_) {
      return false;
    }
  }

  Future<bool> unlock(String reason) async {
    final key = _key;
    return enabled && await _verify(reason) && key == _key && enabled;
  }
}
