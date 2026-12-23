import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import '../../config/environment/environment.dart';
import '../errors/exceptions.dart';
import '../utils/image_compressor.dart';

const maxPhotoBytes = 5 * 1024 * 1024;

/// Old references are decoded locally. Only the configured API receives credentials.
String photoPath(String source) {
  final bucket = EnvironmentConfig.storageUrl.substring(5);
  final prefix = 'https://firebasestorage.googleapis.com/v0/b/$bucket/o/';
  final path = source.startsWith(prefix)
      ? Uri.decodeComponent(source.substring(prefix.length).split('?').first)
      : source;
  if (!RegExp(
    r'^users/[\w-]{1,128}/(profile|vehicles/[\w-]{1,128})/(private-images|images)/[\w-][\w.-]{0,199}$',
  ).hasMatch(path)) {
    throw const FormatException('Invalid photo reference');
  }
  return path;
}

class PhotoApi {
  final FirebaseAuth auth;
  final String _base;
  PhotoApi(this.auth) : _base = EnvironmentConfig.apiBaseUrl;

  @visibleForTesting
  PhotoApi.loopback(this.auth, int port)
    : _base = 'http://127.0.0.1:$port/api/v1';

  Future<Uint8List> read(String source) => _request('GET', photoPath(source));

  Future<void> remove(String source) async {
    await _request('DELETE', photoPath(source));
  }

  Future<String> upload(
    ImageCompressor compressor,
    String filePath,
    String uid, {
    String? vehicleId,
  }) async {
    if (vehicleId != null && !RegExp(r'^[\w-]{1,128}$').hasMatch(vehicleId)) {
      throw const FormatException('Invalid vehicle');
    }
    final target = vehicleId == null ? 'profile' : 'vehicles/$vehicleId';
    // Re-encode from the original selection, never from a previous lossy pass.
    // Aim for a sub-MiB vehicle upload before falling back to the API limit.
    const sizes = [(1600, 85), (1280, 76), (960, 68)];
    final attempts = vehicleId == null ? sizes.take(1) : sizes;
    for (final (side, quality) in attempts) {
      final bytes = await compressor.compressFileToBytes(
        filePath: filePath,
        quality: quality,
        maxWidth: side,
        maxHeight: side,
      );
      final last = side == attempts.last.$1;
      if (bytes == null || bytes.isEmpty) {
        throw const ServerException(message: 'Could not open this photo.');
      }
      if (!last && bytes.length >= 1024 * 1024) continue;
      if (bytes.length > maxPhotoBytes) {
        throw const ServerException(message: 'Choose a photo up to 5 MB.');
      }
      try {
        final result = await _request('POST', target, bytes: bytes, uid: uid);
        final path = photoPath(
          jsonDecode(utf8.decode(result))['path'] as String,
        );
        if (!path.startsWith('users/$uid/$target/private-images/')) {
          throw const FormatException('Unexpected photo');
        }
        return path;
      } on ServerException catch (error) {
        // Only retry explicit rejections before storage. An ambiguous failure
        // could already have committed the photo to the vehicle.
        if (last || (error.statusCode != 413 && error.statusCode != 415)) {
          rethrow;
        }
      }
    }
    throw const ServerException(message: 'Could not prepare this photo.');
  }

  Future<Uint8List> _request(
    String method,
    String path, {
    Uint8List? bytes,
    String? uid,
  }) async {
    final user = auth.currentUser;
    if (user == null ||
        user.tenantId == null ||
        user.tenantId != EnvironmentConfig.firebaseAuthTenantId ||
        (uid != null && uid != user.uid)) {
      throw const AuthException(message: 'Sign in again.');
    }
    final client = HttpClient();
    Future<Uint8List> send() async {
      final token = await user.getIdToken();
      if (token == null || token.isEmpty || auth.currentUser?.uid != user.uid) {
        throw const AuthException(message: 'Sign in again.');
      }
      final uri = Uri.parse('$_base/photos/$path');
      final request = await client.openUrl(method, uri);
      request.followRedirects = false;
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      if (bytes != null) {
        // Match the API's signature check even if the native encoder
        // returns a different supported format from the file extension.
        final mime = switch (bytes) {
          [0xff, 0xd8, 0xff, ...] => 'image/jpeg',
          [0x89, 0x50, 0x4e, 0x47, 13, 10, 26, 10, ...] => 'image/png',
          [82, 73, 70, 70, _, _, _, _, 87, 69, 66, 80, ...] => 'image/webp',
          _ => throw const ServerException(
            message: 'Unsupported photo. Choose a different image.',
          ),
        };
        request.headers.set(HttpHeaders.contentTypeHeader, mime);
        request.contentLength = bytes.length;
        request.add(bytes);
      }
      final response = await request.close();
      if (response.statusCode !=
              const {'GET': 200, 'DELETE': 204, 'POST': 201}[method] ||
          (method == 'GET' &&
              response.headers.contentType?.mimeType != 'image/jpeg')) {
        throw ServerException(
          statusCode: response.statusCode,
          message: switch (response.statusCode) {
            413 => 'Photo too large. Choose a smaller image.',
            415 => 'Unsupported photo. Choose a different image.',
            409 => 'Maximum number of images (5) reached',
            429 => 'Too many requests. Please try again later.',
            _ => 'Photo unavailable. Please try again.',
          },
        );
      }
      final result = BytesBuilder(copy: false);
      await for (final chunk in response) {
        if (result.length + chunk.length > maxPhotoBytes) {
          throw const FormatException('Photo too large');
        }
        result.add(chunk);
      }
      if (auth.currentUser?.uid != user.uid) {
        throw const AuthException(message: 'Sign in again.');
      }
      return result.takeBytes();
    }

    try {
      return await send().timeout(const Duration(seconds: 15));
    } finally {
      client.close(force: true);
    }
  }
}
