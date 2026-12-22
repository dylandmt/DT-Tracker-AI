import 'dart:io';

import 'package:dt_tracker_ai/config/environment/environment.dart';
import 'package:dt_tracker_ai/core/errors/exceptions.dart';
import 'package:dt_tracker_ai/core/security/tracker_security_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _User extends Mock implements User {}

class _Auth extends Mock implements FirebaseAuth {}

void main() {
  late _User user;
  setUp(() {
    user = _User();
    when(() => user.uid).thenReturn('owner');
    when(
      () => user.tenantId,
    ).thenReturn(EnvironmentConfig.firebaseAuthTenantId);
    when(() => user.getIdToken()).thenAnswer((_) async => 'test-only');
  });

  test(
    'PIN lock duration is propagated without retrying the request',
    () async {
      final auth = _Auth();
      when(() => auth.currentUser).thenReturn(user);
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      var calls = 0;
      server.listen((req) async {
        calls++;
        await req.drain<void>();
        req.response.statusCode = 429;
        req.response.headers.set('Retry-After', '60');
        req.response.write('{"error":"security_pin_locked"}');
        await req.response.close();
      });
      final service = TrackerSecurityService(
        firebaseAuth: auth,
        baseUrl: 'http://127.0.0.1:${server.port}',
      );
      await expectLater(
        service.verifyPin('123456'),
        throwsA(
          isA<ServerException>()
              .having((e) => e.errorCode, 'code', 'security_pin_locked')
              .having((e) => e.retryAfterSeconds, 'retry', 60),
        ),
      );
      expect(calls, 1);
    },
  );

  test('a different tenant never sends a PIN', () async {
    final auth = _Auth();
    when(() => auth.currentUser).thenReturn(user);
    when(() => user.tenantId).thenReturn('other');
    final service = TrackerSecurityService(firebaseAuth: auth);
    await expectLater(service.savePin('123456'), throwsA(isA<AuthException>()));
    verifyNever(() => user.getIdToken());
  });
}
