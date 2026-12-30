import 'dart:convert';
import 'dart:io';

import 'package:dt_tracker_ai/features/vehicles/data/datasources/tracker_backend_datasource.dart';
import 'package:dt_tracker_ai/features/vehicles/domain/entities/vehicle.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Auth extends Mock implements FirebaseAuth {}

class _Account extends Mock implements User {}

void main() {
  const trackerId = '012345678901234';
  test(
    'loads only the authenticated backend summary and checks the linked tracker',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final auth = _Auth();
      final account = _Account();
      when(() => auth.currentUser).thenReturn(account);
      when(() => account.uid).thenReturn('owner');
      when(() => account.getIdToken()).thenAnswer((_) async => 'synthetic');
      final api = TrackerBackendDataSource(
        firebaseAuth: auth,
        baseUrl: 'http://127.0.0.1:${server.port}/api/v1',
      );
      server.listen((req) async {
        expect(req.method, 'GET');
        expect(req.uri.path, '/api/v1/vehicles/car/subscription');
        expect(req.headers.value('authorization'), 'Bearer synthetic');
        req.response.headers.contentType = ContentType.json;
        req.response.write(
          jsonEncode({
            'subscription': {
              'trackerId': trackerId,
              'tier': 'protect',
              'status': 'unknown',
            },
          }),
        );
        await req.response.close();
      });
      expect(
        (await api.getSubscription('car', trackerId))?.plan,
        VehiclePlan.protect,
      );
      expect(await api.getSubscription('car', 'other'), isNull);
    },
  );
}
