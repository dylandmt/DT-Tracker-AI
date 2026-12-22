import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';

import '../../config/environment/environment.dart';
import '../errors/exceptions.dart';

/// Manages the server-backed unlink PIN and session checks.
class TrackerSecurityService {
  TrackerSecurityService({required FirebaseAuth firebaseAuth, String? baseUrl})
    : _firebaseAuth = firebaseAuth,
      _baseUrl = baseUrl ?? EnvironmentConfig.apiBaseUrl;

  final FirebaseAuth _firebaseAuth;
  final String _baseUrl;

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final user = _firebaseAuth.currentUser;
    if (user == null ||
        user.tenantId != EnvironmentConfig.firebaseAuthTenantId) {
      throw const AuthException(message: 'User not authenticated');
    }

    final client = HttpClient();
    try {
      final token = await user.getIdToken();
      if (token == null ||
          token.isEmpty ||
          _firebaseAuth.currentUser?.uid != user.uid) {
        throw const AuthException();
      }
      client.connectionTimeout = const Duration(seconds: 15);
      final request = await client.openUrl(method, Uri.parse('$_baseUrl$path'));
      request.followRedirects = false;
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      if (body != null) request.add(utf8.encode(jsonEncode(body)));

      final response = await request.close().timeout(
        const Duration(seconds: 15),
      );
      if (path.startsWith('/session')) {
        await response.drain<void>();
        if (response.statusCode != 204) {
          throw ServerException(
            message: 'Session check failed',
            statusCode: response.statusCode,
          );
        }
        return {};
      }
      final responseBody = await response.transform(utf8.decoder).join();
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return responseBody.isEmpty
            ? <String, dynamic>{}
            : jsonDecode(responseBody) as Map<String, dynamic>;
      }

      final decoded = responseBody.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(responseBody) as Map<String, dynamic>;
      throw ServerException(
        message:
            decoded['message']?.toString() ?? 'HTTP ${response.statusCode}',
        statusCode: response.statusCode,
        errorCode: decoded['error']?.toString(),
        retryAfterSeconds: int.tryParse(
          response.headers.value(HttpHeaders.retryAfterHeader) ?? '',
        ),
      );
    } on FirebaseAuthException {
      rethrow;
    } on AuthException {
      rethrow;
    } on ServerException {
      rethrow;
    } catch (_) {
      throw const ServerException(message: 'Security PIN request failed');
    } finally {
      client.close(force: true);
    }
  }

  Future<void> checkSession() async {
    await _request('GET', '/session');
  }

  Future<void> revokeSessions() async {
    await _request('POST', '/session/revoke-all');
  }

  Future<bool> hasPin() async {
    final response = await _request('GET', '/users/me/security-pin');
    final securityPin = response['securityPin'];
    if (securityPin is! Map<String, dynamic> ||
        securityPin['configured'] is! bool) {
      throw const ServerException(message: 'Invalid PIN status');
    }
    return securityPin['configured'] as bool;
  }

  Future<void> savePin(String pin, {String? currentPin}) async {
    await _request(
      'PUT',
      '/users/me/security-pin',
      body: {'pin': pin, if (currentPin != null) 'currentPin': currentPin},
    );
  }

  Future<bool> verifyPin(String pin) async {
    try {
      await _request(
        'POST',
        '/users/me/security-pin/verify',
        body: {'pin': pin},
      );
      return true;
    } on ServerException catch (error) {
      if (error.errorCode == 'security_pin_invalid') return false;
      rethrow;
    }
  }

  Future<void> revokePin(String currentPin) async {
    await _request(
      'DELETE',
      '/users/me/security-pin',
      body: {'currentPin': currentPin},
    );
  }
}
