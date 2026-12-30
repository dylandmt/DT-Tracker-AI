import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/deletion_intent.dart';
import '../../domain/entities/tracker_subscription.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../config/environment/environment.dart';
import '../models/tracker_info_model.dart';

/// Minimal backend data source that calls secure server endpoints
/// Uses Firebase ID token for Authorization header
class TrackerBackendDataSource {
  final FirebaseAuth _auth;
  final String _baseUrl;

  TrackerBackendDataSource({
    required FirebaseAuth firebaseAuth,
    String? baseUrl,
  }) : _auth = firebaseAuth,
       _baseUrl = baseUrl ?? EnvironmentConfig.apiBaseUrl;

  Future<Map<String, dynamic>> _send(
    String path, {
    String method = 'POST',
    String? expectedOwner,
    Map<String, dynamic>? body,
  }) async {
    final user = _auth.currentUser;
    if (user == null || (expectedOwner != null && expectedOwner != user.uid)) {
      throw const AuthException(message: 'User not authenticated');
    }

    final idToken = await user.getIdToken();

    final client = HttpClient();
    HttpClientRequest request;
    try {
      final url = Uri.parse('$_baseUrl$path');
      request = await client.openUrl(method, url);
      request.followRedirects = false;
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

      if (method == 'DELETE' &&
          response.statusCode >= 200 &&
          response.statusCode < 300 &&
          response.statusCode != HttpStatus.noContent) {
        throw const ServerException(message: 'unexpected_delete_response');
      }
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
          message: 'HTTP ${response.statusCode}',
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
        retryAfterSeconds: int.tryParse(
          response.headers.value(HttpHeaders.retryAfterHeader) ?? '',
        ),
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
      final res = await _send('/trackers/validate', body: {'imei': imei});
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
      await _send('/vehicles/$vehicleId/link', body: {'imei': imei});
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: 'Failed to link tracker: $e');
    }
  }

  Future<DeletionIntent> prepareDeletion({
    required String vehicleId,
    required String name,
    required String plateNumber,
  }) async {
    final owner = _auth.currentUser?.uid;
    if (owner == null || !RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(vehicleId)) {
      throw const AuthException(message: 'invalid_deletion_context');
    }
    final preview = await _send(
      '/vehicles/$vehicleId/deletion-preview',
      method: 'GET',
      expectedOwner: owner,
    );
    final id = preview['operationId'];
    // Backends without impact metadata block deletion when zones exist.
    final impact = preview.containsKey('geofenceImpact')
        ? preview['geofenceImpact']
        : const {'exclusive': 0, 'shared': 0};
    final exclusive = impact is Map ? impact['exclusive'] : null;
    final shared = impact is Map ? impact['shared'] : null;
    if (_auth.currentUser?.uid != owner ||
        exclusive is! int ||
        shared is! int ||
        exclusive < 0 ||
        shared < 0 ||
        exclusive + shared > 240 ||
        id is! String ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(id) ||
        preview['name'] != name ||
        preview['plateNumber'] != plateNumber) {
      throw const ServerException(
        message: 'STATE_CONFLICT',
        errorCode: 'STATE_CONFLICT',
      );
    }
    return DeletionIntent(
      owner: owner,
      operationId: id,
      exclusive: exclusive,
      shared: shared,
    );
  }

  Future<void> deleteVehicle({
    required String vehicleId,
    required DeletionIntent intent,
    String? pin,
  }) async {
    if (!RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(vehicleId)) {
      throw const ServerException(message: 'invalid_vehicle_id');
    }
    await _send(
      '/vehicles/$vehicleId',
      method: 'DELETE',
      expectedOwner: intent.owner,
      body: {
        'operationId': intent.operationId,
        if (intent.affectsGeofences)
          'geofenceImpact': {
            'exclusive': intent.exclusive,
            'shared': intent.shared,
          },
        if (pin != null) 'pin': pin,
      },
    );
  }

  /// Unlink tracker from vehicle
  Future<void> unlinkTracker({required String vehicleId, String? pin}) async {
    try {
      await _send(
        '/vehicles/$vehicleId/unlink',
        body: pin == null ? null : {'pin': pin},
      );
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: 'Failed to unlink tracker: $e');
    }
  }

  /// Request a physical relay state. The backend validates vehicle ownership
  /// and the security PIN before creating the asynchronous device command.
  Future<Map<String, dynamic>> requestRelayCommand({
    required String vehicleId,
    required String desiredState,
    required String pin,
  }) {
    return _send(
      '/vehicles/$vehicleId/relay-commands',
      body: {'desiredState': desiredState, 'pin': pin},
    );
  }

  Future<TrackerSubscription?> getSubscription(
    String vehicleId,
    String trackerId,
  ) async {
    final owner = _auth.currentUser?.uid;
    if (owner == null) {
      throw const AuthException(message: 'User not authenticated');
    }
    final response = await _send(
      '/vehicles/${Uri.encodeComponent(vehicleId)}/subscription',
      method: 'GET',
      expectedOwner: owner,
    ).timeout(const Duration(seconds: 15));
    if (_auth.currentUser?.uid != owner) return null;
    return TrackerSubscription.fromResponse(response, trackerId);
  }

  Future<Map<String, dynamic>> getRelayAccessory(String vehicleId) => _get(
    '/vehicles/${Uri.encodeComponent(vehicleId)}/accessories/immobilizerRelay',
  );

  Future<Map<String, dynamic>> getRelayState(String vehicleId) {
    return _get('/vehicles/$vehicleId/relay');
  }
}
