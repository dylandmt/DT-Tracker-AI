import 'dart:convert';
import 'dart:io';

import 'package:biometric_signature/biometric_signature.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../config/environment/environment.dart';

class BiometricApi {
  Future<Map<String, dynamic>> post(
    String operation,
    Map<String, String> body, {
    String? bearer,
  }) async {
    final client = HttpClient();
    Future<Map<String, dynamic>> send() async {
      final request = await client.postUrl(
        Uri.parse('${EnvironmentConfig.apiBaseUrl}/biometrics/$operation'),
      );
      request.followRedirects = false;
      request.headers.contentType = ContentType.json;
      if (bearer != null) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $bearer');
      }
      request.write(jsonEncode(body));
      final response = await request.close();
      if (response.statusCode == 204) {
        await response.drain<void>();
        return {};
      }
      if (response.statusCode == 401 && bearer == null) {
        throw const CredentialRevoked();
      }
      if (response.statusCode != 200 ||
          response.headers.contentType?.mimeType != 'application/json') {
        throw const HttpException('Biometric service unavailable');
      }
      return jsonDecode(await response.transform(utf8.decoder).join())
          as Map<String, dynamic>;
    }

    try {
      return await send().timeout(const Duration(seconds: 15));
    } finally {
      client.close(force: true);
    }
  }
}

class CredentialRevoked implements Exception {
  const CredentialRevoked();
}

/// Only credential identifiers are persisted. Signing keys stay in the OS.
class BiometricLogin {
  BiometricLogin(this.auth, this.prefs, this.keys, this.api);
  final FirebaseAuth auth;
  final SharedPreferences prefs;
  final BiometricSignature keys;
  final BiometricApi api;

  String get _tenant => EnvironmentConfig.firebaseAuthTenantId!;
  String get _last => 'dt.biometric.last.$_tenant';
  String _key(String uid) => 'dt.biometric.credential.$_tenant.$uid';
  String _alias(String id) => 'dt-login-$id';

  /// Only suggest the account most recently used on this device.
  Future<void> selectAccount(User user) async {
    if (user.tenantId != _tenant) return;
    final id = prefs.getString(_key(user.uid));
    if (id == null) {
      await prefs.remove(_last);
    } else {
      await prefs.setString(_last, id);
    }
  }

  bool get registered {
    final user = auth.currentUser;
    return user != null &&
        user.tenantId == _tenant &&
        prefs.containsKey(_key(user.uid));
  }

  Future<bool> available() async {
    final id = prefs.getString(_last);
    if (id == null || auth.currentUser != null) return false;
    try {
      final info = await keys.getKeyInfo(
        keyAlias: _alias(id),
        checkValidity: true,
      );
      if (info.exists == false || info.isValid == false) {
        await _forget(id);
        return false;
      }
      return info.exists == true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _forget(String id) async {
    if (prefs.getString(_last) == id) await prefs.remove(_last);
    for (final key in prefs.getKeys().where((k) => k.startsWith(_key('')))) {
      if (prefs.getString(key) == id) await prefs.remove(key);
    }
    await keys.deleteKeys(keyAlias: _alias(id));
  }

  Future<String> _sign(String id, String payload, String reason) async {
    final result = await keys.createSignature(
      keyAlias: _alias(id),
      payload: payload,
      promptMessage: reason,
      config: CreateSignatureConfig(allowDeviceCredentials: false),
    );
    if (result.signature == null) throw StateError('Signature unavailable');
    return result.signature!;
  }

  Future<String> _token(User user) async {
    final token = await user.getIdToken(true);
    if (token == null ||
        token.isEmpty ||
        auth.currentUser?.uid != user.uid ||
        auth.currentUser?.tenantId != _tenant) {
      throw StateError('Session changed');
    }
    return token;
  }

  Future<bool> enroll(String reason) async {
    final user = auth.currentUser;
    if (user == null || user.tenantId != _tenant) return false;
    final id = const Uuid().v4();
    final previous = prefs.getString(_key(user.uid));
    final created = await keys.createKeys(
      keyAlias: _alias(id),
      config: CreateKeysConfig(
        keyTypes: [KeyType.ecdsaP256],
        requireAuthentication: true,
        enforceBiometric: false, // The registration signature prompts once.
        setInvalidatedByBiometricEnrollment: true,
        useDeviceCredentials: false,
        failIfExists: true,
      ),
    );
    final publicKey = created.publicKey;
    if (publicKey == null) return false;
    try {
      final proof = await _sign(
        id,
        'dt-register-v1:$_tenant:${user.uid}:$id',
        reason,
      );
      await api.post('register', {
        'id': id,
        'publicKey': publicKey,
        'signature': proof,
      }, bearer: await _token(user));
      if (auth.currentUser?.uid != user.uid ||
          auth.currentUser?.tenantId != _tenant ||
          !await prefs.setString(_key(user.uid), id) ||
          !await prefs.setString(_last, id)) {
        throw StateError('Registration incomplete');
      }
    } catch (_) {
      await keys.deleteKeys(keyAlias: _alias(id));
      rethrow;
    }
    if (previous != null) {
      await keys.deleteKeys(keyAlias: _alias(previous));
    }
    return true;
  }

  Future<void> disable() async {
    final user = auth.currentUser;
    if (user == null || user.tenantId != _tenant) return;
    final key = _key(user.uid);
    final id = prefs.getString(key);
    if (id == null) return;
    await api.post('remove', {'id': id}, bearer: await _token(user));
    await _forget(id);
  }

  Future<bool> signIn(String reason) async {
    final id = prefs.getString(_last);
    if (id == null || auth.currentUser != null || auth.tenantId != _tenant) {
      return false;
    }
    try {
      final challenge = await api.post('challenge', {'id': id});
      final nonce = challenge['nonce'];
      if (nonce is! String || !RegExp(r'^[a-f0-9]{64}$').hasMatch(nonce)) {
        return false;
      }
      final proof = await _sign(id, 'dt-login-v1:$_tenant:$id:$nonce', reason);
      final response = await api.post('login', {'id': id, 'signature': proof});
      final token = response['token'];
      if (token is! String ||
          token.isEmpty ||
          auth.currentUser != null ||
          auth.tenantId != _tenant ||
          prefs.getString(_last) != id) {
        return false;
      }
      final credential = await auth.signInWithCustomToken(token);
      final user = credential.user;
      if (user == null ||
          user.tenantId != _tenant ||
          prefs.getString(_key(user.uid)) != id) {
        await auth.signOut();
        return false;
      }
      return true;
    } on CredentialRevoked {
      await _forget(id);
      rethrow;
    }
  }
}
