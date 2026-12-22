import 'dart:io';
import 'package:dt_tracker_ai/config/environment/environment.dart';
import 'package:dt_tracker_ai/core/security/session_guard.dart';
import 'package:dt_tracker_ai/core/security/tracker_security_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

void main() {
  test('session endpoints send a bearer token and honor revocation', () async {
    final user = _User();
    final auth = _Auth();
    when(
      () => user.tenantId,
    ).thenReturn(EnvironmentConfig.firebaseAuthTenantId);
    when(() => user.uid).thenReturn('demo');
    when(() => auth.currentUser).thenReturn(user);
    when(() => user.getIdToken()).thenAnswer((_) async => 'test-only');
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final api = TrackerSecurityService(
      firebaseAuth: auth,
      baseUrl: 'http://127.0.0.1:${server.port}',
    );
    final paths = <String>[];
    server.listen((r) async {
      expect(r.headers.value('authorization'), 'Bearer test-only');
      paths.add('${r.method} ${r.uri.path}');
      r.response.statusCode = paths.length < 3 ? 204 : 401;
      await r.response.close();
    });
    await api.checkSession();
    await api.revokeSessions();
    await expectLater(
      api.checkSession(),
      throwsA(predicate<Object>(invalidSession)),
    );
    expect(paths, ['GET /session', 'POST /session/revoke-all', 'GET /session']);
  });
}
