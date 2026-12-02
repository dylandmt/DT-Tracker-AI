import 'dart:convert';
import 'dart:io';

import 'package:dt_tracker_ai/core/errors/exceptions.dart';
import 'package:dt_tracker_ai/features/vehicles/data/datasources/tracker_backend_datasource.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

void main() {
  test(
    'resumes only the original account operation after an account change',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final auth = _Auth();
      final original = _User();
      final other = _User();
      User current = original;
      when(() => auth.currentUser).thenAnswer((_) => current);
      for (final user in [original, other]) {
        when(
          () => user.uid,
        ).thenReturn(identical(user, original) ? 'owner' : 'other');
        when(() => user.tenantId).thenReturn('dev-tenant');
        when(() => user.getIdToken()).thenAnswer((_) async => 'owner-token');
      }
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      TrackerBackendDataSource create() => TrackerBackendDataSource(
        firebaseAuth: auth,
        preferences: prefs,
        baseUrl: 'http://127.0.0.1:${server.port}',
      );
      final requests = <String>[];
      var changeAccount = true;
      server.listen((request) async {
        requests.add('${request.method} ${request.uri.path}');
        await request.drain<void>();
        if (request.method == 'GET' && changeAccount) {
          current = other;
        }
        request.response
          ..statusCode = request.method == 'POST' ? 202 : 200
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode({
              'ok': true,
              'operationId': 'owner-operation',
              'status': request.method == 'POST' ? 'PENDING' : 'COMPLETE',
            }),
          );
        await request.response.close();
      });
      await expectLater(
        create().unlinkTracker(vehicleId: 'vehicle', pin: '123456'),
        throwsA(isA<AuthException>()),
      );
      expect(create().hasPendingUnlink('vehicle'), isFalse);

      current = original;
      changeAccount = false;
      expect(create().hasPendingUnlink('vehicle'), isTrue);
      await create().unlinkTracker(vehicleId: 'vehicle');
      expect(create().hasPendingUnlink('vehicle'), isFalse);
      expect(requests, [
        'POST /vehicles/vehicle/unlink',
        'GET /vehicles/unlink-operations/owner-operation',
        'GET /vehicles/unlink-operations/owner-operation',
      ]);
    },
  );
}
