import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../config/environment/environment.dart';
import '../models/tracker_info_model.dart';

/// Minimal backend data source that calls secure server endpoints
/// Uses Firebase ID token for Authorization header
class TrackerBackendDataSource {
  final FirebaseAuth _auth;
  final String _baseUrl;
  final SharedPreferences _preferences;

  TrackerBackendDataSource({
    required FirebaseAuth firebaseAuth,
    required SharedPreferences preferences,
    String? baseUrl,
  }) : _auth = firebaseAuth,
       _preferences = preferences,
       _baseUrl = baseUrl ?? EnvironmentConfig.apiBaseUrl;

  Future<Map<String, dynamic>> _post(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthException(message: 'User not authenticated');
    }

    final idToken = await user.getIdToken();

    final client = HttpClient();
    HttpClientRequest request;
    try {
      final url = Uri.parse('$_baseUrl$path');
      request = await client.openUrl('POST', url);
    } catch (e) {
      client.close(force: true);
      throw ServerException(message: 'Failed to create request: $e');
    }

    request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $idToken');

    if (body != null) {
      request.add(utf8.encode(jsonEncode(body)));
    }

    try {
      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (responseBody.isEmpty) return <String, dynamic>{};
        final decoded = jsonDecode(responseBody) as Map<String, dynamic>;
        return decoded;
      }

      Map<String, dynamic> decoded;
      try {
        decoded = jsonDecode(responseBody) as Map<String, dynamic>;
      } catch (_) {
        throw ServerException(
          message: 'HTTP ${response.statusCode}: $responseBody',
          statusCode: response.statusCode,
        );
      }
      final message =
          decoded['message'] as String? ??
          decoded['error']?.toString() ??
          'HTTP ${response.statusCode}';
      throw ServerException(
        message: message,
        statusCode: response.statusCode,
        errorCode:
            decoded['errorCode']?.toString() ?? decoded['error']?.toString(),
      );
    } finally {
      client.close();
    }
  }

  Future<Map<String, dynamic>> _get(String path) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthException(message: 'User not authenticated');
    }

    final client = HttpClient();
    try {
      final request = await client.openUrl('GET', Uri.parse('$_baseUrl$path'));
      request.headers.set(
        HttpHeaders.authorizationHeader,
        'Bearer ${await user.getIdToken()}',
      );
      final response = await request.close();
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
      );
    } catch (error) {
      if (error is ServerException) rethrow;
      throw ServerException(message: 'Failed to load relay state: $error');
    } finally {
      client.close();
    }
  }

  /// Validate tracker availability and info
  /// Returns (TrackerInfoModel?, isAvailable)
  Future<(TrackerInfoModel?, bool)> validateImei(String imei) async {
    try {
      final res = await _post('/trackers/validate', body: {'imei': imei});
      final trackerJson = res['tracker'];
      final info = trackerJson is Map<String, dynamic>
          ? TrackerInfoModel.fromJson(trackerJson)
          : null;
      final isAvailable = res['isAvailable'] == true;
      return (info, isAvailable);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: 'Failed to validate tracker: $e');
    }
  }

  /// Link tracker to vehicle
  Future<void> linkTracker({
    required String vehicleId,
    required String imei,
  }) async {
    try {
      await _post('/vehicles/$vehicleId/link', body: {'imei': imei});
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: 'Failed to link tracker: $e');
    }
  }

  String _unlinkKey(User user, String vehicleId) => jsonEncode([
    'tracker-unlink',
    _baseUrl,
    user.tenantId,
    user.uid,
    vehicleId,
  ]);

  bool hasPendingUnlink(String vehicleId) {
    final user = _auth.currentUser;
    return user != null &&
        _preferences.containsKey(_unlinkKey(user, vehicleId));
  }

  /// Requests unlink and waits briefly for the owner's asynchronous operation.
  Future<void> unlinkTracker({required String vehicleId, String? pin}) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthException(message: 'User not authenticated');
    }
    void verifySession() {
      if (_auth.currentUser?.uid != user.uid ||
          _auth.currentUser?.tenantId != user.tenantId) {
        throw const AuthException(message: 'La sesión cambió');
      }
    }

    final key = _unlinkKey(user, vehicleId);
    final String operationId;
    final existingOperation = _preferences.getString(key);
    if (existingOperation != null) {
      operationId = existingOperation;
    } else {
      final response = await _post(
        '/vehicles/${Uri.encodeComponent(vehicleId)}/unlink',
        body: pin == null ? null : {'pin': pin},
      );
      final id = response['operationId'];
      if (id == null && response['ok'] == true) {
        verifySession();
        return;
      }
      if (id is! String ||
          id.isEmpty ||
          response['ok'] != true ||
          response['status'] != 'PENDING') {
        throw const ServerException(
          message: 'Respuesta de desvinculación inválida',
        );
      }
      operationId = id;
      await _preferences.setString(key, operationId);
    }

    for (var attempt = 0; attempt < 4; attempt++) {
      verifySession();
      final result = await _get(
        '/vehicles/unlink-operations/${Uri.encodeComponent(operationId)}',
      ).timeout(const Duration(seconds: 10));
      verifySession();
      if (result['ok'] != true || result['operationId'] != operationId) {
        throw const ServerException(
          message: 'Operación de desvinculación incorrecta',
        );
      }
      switch (result['status']) {
        case 'COMPLETE':
          await _preferences.remove(key);
          return;
        case 'RECONCILIATION_REQUIRED':
          throw ServerException(
            message: 'La desvinculación requiere conciliación ($operationId)',
            errorCode: 'RECONCILIATION_REQUIRED',
          );
        case 'PENDING':
          await Future<void>.delayed(const Duration(seconds: 2));
          break;
        default:
          throw const ServerException(
            message: 'Estado de desvinculación inválido',
          );
      }
    }
    throw ServerException(
      message: 'Desvinculación pendiente ($operationId)',
      errorCode: 'PENDING',
    );
  }

  /// Request a physical relay state. The backend validates vehicle ownership
  /// and the security PIN before creating the asynchronous device command.
  Future<Map<String, dynamic>> requestRelayCommand({
    required String vehicleId,
    required String desiredState,
    required String pin,
  }) {
    return _post(
      '/vehicles/$vehicleId/relay-commands',
      body: {'desiredState': desiredState, 'pin': pin},
    );
  }

  Future<Map<String, dynamic>> getRelayState(String vehicleId) {
    return _get('/vehicles/$vehicleId/relay');
  }
}
