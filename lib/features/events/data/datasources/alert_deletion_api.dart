import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../../config/environment/environment.dart';
import '../../../../core/errors/exceptions.dart';

/// Bound to the account that opened the events page, including across batches.
class AlertDeletionApi {
  AlertDeletionApi(this._auth)
    : _owner = _auth.currentUser,
      _uri = Uri.parse('${EnvironmentConfig.apiBaseUrl}/users/me/alerts');

  @visibleForTesting
  AlertDeletionApi.loopback(this._auth, int port)
    : _owner = _auth.currentUser,
      _uri = Uri.parse('http://127.0.0.1:$port/api/v1/users/me/alerts');

  final FirebaseAuth _auth;
  final User? _owner;
  final Uri _uri;

  Future<void> delete(List<String> ids) async {
    final owner = _owner;
    if (owner == null ||
        owner.tenantId != EnvironmentConfig.firebaseAuthTenantId) {
      throw const AuthException(message: 'Invalid session');
    }
    final client = HttpClient();
    try {
      for (var start = 0; start < ids.length; start += 100) {
        final batch = ids.skip(start).take(100).toList();
        await _send(client, owner, batch).timeout(const Duration(seconds: 15));
      }
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _send(HttpClient client, User owner, List<String> batch) async {
    if (_auth.currentUser?.uid != owner.uid ||
        _auth.currentUser?.tenantId != owner.tenantId) {
      throw const AuthException(message: 'Session changed');
    }
    final token = await owner.getIdToken();
    if (token == null ||
        token.isEmpty ||
        _auth.currentUser?.uid != owner.uid ||
        _auth.currentUser?.tenantId != owner.tenantId) {
      throw const AuthException(message: 'Session changed');
    }
    final request = await client.deleteUrl(_uri);
    request.followRedirects = false;
    request.headers.contentType = ContentType.json;
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    request.add(utf8.encode(jsonEncode({'ids': batch})));
    final response = await request.close();
    await response.drain<void>();
    if (response.statusCode != HttpStatus.noContent) {
      throw ServerException(statusCode: response.statusCode);
    }
  }
}
