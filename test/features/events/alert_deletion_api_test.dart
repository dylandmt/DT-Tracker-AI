import 'dart:convert';
import 'dart:io';

import 'package:dt_tracker_ai/config/environment/environment.dart';
import 'package:dt_tracker_ai/core/errors/exceptions.dart';
import 'package:dt_tracker_ai/features/events/data/datasources/alert_deletion_api.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

void main() {
  late _Auth auth;
  late AlertDeletionApi api;
  late HttpServer server;
  late List<List<String>> requests;
  final ids = List.generate(201, (i) => 'event-$i');

  setUp(() async {
    requests = [];
    auth = _Auth();
    final user = _User();
    when(() => auth.currentUser).thenReturn(user);
    when(() => user.uid).thenReturn('uid');
    when(
      () => user.tenantId,
    ).thenReturn(EnvironmentConfig.firebaseAuthTenantId);
    when(() => user.getIdToken()).thenAnswer((_) async => 'test');
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    api = AlertDeletionApi.loopback(auth, server.port);
  });

  void serve({bool logout = false, bool fail = false}) {
    server.listen((request) async {
      expect(request.method, 'DELETE');
      expect(request.uri.toString(), '/api/v1/users/me/alerts');
      expect(request.headers.value('authorization'), 'Bearer test');
      final body = jsonDecode(await utf8.decoder.bind(request).join()) as Map;
      expect(body.keys, ['ids']);
      requests.add(List<String>.from(body['ids'] as List));
      if (logout) when(() => auth.currentUser).thenReturn(null);
      request.response.statusCode = fail ? 500 : 204;
      await request.response.close();
    });
  }

  test('deletes confirmed ids only in batches of at most 100', () async {
    serve();
    await api.delete(ids);
    expect(requests.map((batch) => batch.length), [100, 100, 1]);
    expect(requests.expand((batch) => batch), ids);
  });

  test('stops when the user signs out between batches', () async {
    serve(logout: true);
    await expectLater(api.delete(ids), throwsA(isA<AuthException>()));
    expect(requests, hasLength(1));
  });

  test('stops without resending after a server failure', () async {
    serve(fail: true);
    await expectLater(api.delete(ids), throwsA(isA<ServerException>()));
    expect(requests, hasLength(1));
  });
}
