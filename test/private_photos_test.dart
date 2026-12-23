import 'dart:io';
import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dt_tracker_ai/core/errors/exceptions.dart';
import 'package:dt_tracker_ai/core/utils/image_compressor.dart';
import 'package:dt_tracker_ai/config/environment/environment.dart';
import 'package:dt_tracker_ai/core/photos/photo_api.dart';
import 'package:flutter_test/flutter_test.dart';

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

class _Compressor extends Mock implements ImageCompressor {}

void main() {
  test(
    'authenticated profile upload, read and delete use only the API',
    () async {
      final auth = _Auth();
      final user = _User();
      final compressor = _Compressor();
      when(() => auth.currentUser).thenReturn(user);
      when(() => user.uid).thenReturn('a');
      when(
        () => user.tenantId,
      ).thenReturn(EnvironmentConfig.firebaseAuthTenantId);
      when(() => user.getIdToken()).thenAnswer((_) async => 'test-only');
      final bytes = Uint8List.fromList([255, 216, 255]);
      when(
        () => compressor.compressFileToBytes(
          filePath: 'local',
          quality: 85,
          maxWidth: 1600,
          maxHeight: 1600,
        ),
      ).thenAnswer((_) async => bytes);
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final api = PhotoApi.loopback(auth, server.port);
      const path = 'users/a/profile/private-images/photo.jpg';
      server.listen((req) async {
        expect(req.headers.value('authorization'), 'Bearer test-only');
        expect(req.uri.query, isEmpty);
        if (req.method == 'POST') {
          expect(req.uri.path, '/api/v1/photos/profile');
          expect(req.headers.contentType?.mimeType, 'image/jpeg');
          expect(await req.expand((part) => part).toList(), bytes);
          req.response.statusCode = 201;
          req.response.write('{"path":"$path"}');
        } else {
          expect(req.uri.path, '/api/v1/photos/$path');
          if (req.method == 'GET') {
            req.response.headers.contentType = ContentType('image', 'jpeg');
            req.response.add(bytes);
          } else {
            expect(req.method, 'DELETE');
            req.response.statusCode = 204;
          }
        }
        await req.response.close();
      });
      expect(await api.upload(compressor, 'local', 'a'), path);
      expect(await api.read(path), bytes);
      await api.remove(path);
      when(() => user.tenantId).thenReturn('other');
      await expectLater(api.read(path), throwsA(isA<AuthException>()));
      verify(() => user.getIdToken()).called(3);
    },
  );

  group('vehicle gallery uploads', () {
    late HttpServer server;
    late PhotoApi api;
    late _Compressor compressor;
    const path = 'users/a/vehicles/v/private-images/photo.jpg';

    setUp(() async {
      final auth = _Auth();
      final user = _User();
      when(() => auth.currentUser).thenReturn(user);
      when(() => user.uid).thenReturn('a');
      when(
        () => user.tenantId,
      ).thenReturn(EnvironmentConfig.firebaseAuthTenantId);
      when(() => user.getIdToken()).thenAnswer((_) async => 'test-only');
      compressor = _Compressor();
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      api = PhotoApi.loopback(auth, server.port);
    });

    void encode(int side, int quality, int size) {
      when(
        () => compressor.compressFileToBytes(
          filePath: 'gallery.heic',
          maxHeight: side,
          maxWidth: side,
          quality: quality,
        ),
      ).thenAnswer((_) async => Uint8List(size)..setAll(0, [255, 216, 255]));
    }

    Future<String> upload() =>
        api.upload(compressor, 'gallery.heic', 'a', vehicleId: 'v');

    test(
      'downsizes a large selection locally before sending it once',
      () async {
        encode(1600, 85, 2 * 1024 * 1024);
        encode(1280, 76, 3000);
        var posts = 0;
        server.listen((req) async {
          posts++;
          expect(req.uri.path, '/api/v1/photos/vehicles/v');
          expect(req.headers.contentType?.mimeType, 'image/jpeg');
          expect(req.contentLength, 3000);
          await req.drain<void>();
          req.response.statusCode = 201;
          req.response.write('{"path":"$path"}');
          await req.response.close();
        });
        expect(await upload(), path);
        expect(posts, 1);
      },
    );

    test(
      'uses the encoded bytes for the upload type, not the extension',
      () async {
        final png = Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10]);
        when(
          () => compressor.compressFileToBytes(
            filePath: 'gallery.heic',
            maxHeight: 1600,
            maxWidth: 1600,
            quality: 85,
          ),
        ).thenAnswer((_) async => png);
        server.listen((req) async {
          expect(req.headers.contentType?.mimeType, 'image/png');
          await req.drain<void>();
          req.response.statusCode = 201;
          req.response.write('{"path":"$path"}');
          await req.response.close();
        });
        expect(await upload(), path);
      },
    );

    for (final status in [413, 415, 500]) {
      test('retries only definite rejections (HTTP $status)', () async {
        encode(1600, 85, 3000);
        encode(1280, 76, 1500);
        final lengths = <int>[];
        server.listen((req) async {
          lengths.add(req.contentLength);
          await req.drain<void>();
          req.response.statusCode = lengths.length == 1 ? status : 201;
          req.response.write('{"path":"$path"}');
          await req.response.close();
        });
        if (status == 500) {
          await expectLater(
            upload(),
            throwsA(
              isA<ServerException>().having((e) => e.statusCode, 'status', 500),
            ),
          );
          expect(lengths, [3000]);
        } else {
          expect(await upload(), path);
          expect(lengths, [3000, 1500]);
        }
      });
    }
  });

  test('private paths and old links resolve without a token', () {
    const path = 'users/a/vehicles/v/images/old.jpg';
    final bucket = EnvironmentConfig.storageUrl.substring(5);
    expect(
      photoPath(
        'https://firebasestorage.googleapis.com/v0/b/$bucket/o/${Uri.encodeComponent(path)}?alt=media&token=fake',
      ),
      path,
    );
    const avatar = 'users/a/profile/private-images/photo.jpg';
    expect(photoPath(avatar), avatar);
  });
  test('reject off-origin links and ambiguous paths before authentication', () {
    for (final value in [
      'https://example.org/a.jpg',
      'users/../profile/images/file',
      'users/a/profile/images/img.jpg?token=secret',
      'users/a/profile/images/%2f',
      'users/a/profile/images/a/b',
      'https://firebasestorage.googleapis.com/v0/b/wrong/o/users/a/profile/images/a',
    ]) {
      expect(() => photoPath(value), throwsFormatException);
    }
  });
}
