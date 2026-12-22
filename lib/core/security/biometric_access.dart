import 'package:firebase_auth/firebase_auth.dart';
import 'package:biometric_signature/biometric_signature.dart' as signature;
import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/environment/environment.dart';
import 'biometric_login.dart';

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
/// An existing session can be unlocked independently of a new sign-in.
class BiometricAccess extends ChangeNotifier {
  BiometricAccess(this._auth, this._local, this._prefs, {this.login});
  final BiometricLogin? login;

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
      final registration = login;
      if (registration != null) {
        final available = await registration.keys.biometricAuthAvailable();
        if (available.canAuthenticate != true) {
          return BiometricMethod.unavailable;
        }
        final sensors = available.availableBiometrics;
        if (!ios && sensors != null && sensors.length == 1) {
          if (sensors.single == signature.BiometricType.fingerprint) {
            return BiometricMethod.fingerprint;
          }
          if (sensors.single == signature.BiometricType.face) {
            return BiometricMethod.face;
          }
        }
      }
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
    try {
      final registration = login;
      if (registration != null) {
        _prompting = true;
        if (value) {
          if (!await registration.enroll(reason)) return false;
        } else {
          await registration.disable();
        }
      } else if (value && !await _verify(reason)) {
        return false;
      }
      if (key != _key) return false;
      final saved = await _prefs.setBool(key, value);
      notifyListeners();
      return saved;
    } catch (_) {
      return false;
    } finally {
      _prompting = false;
    }
  }

  Future<bool> unlock(String reason) async {
    final key = _key;
    return enabled && await _verify(reason) && key == _key && enabled;
  }
}
