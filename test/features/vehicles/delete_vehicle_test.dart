import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dt_tracker_ai/core/errors/exceptions.dart';
import 'package:dt_tracker_ai/features/vehicles/domain/entities/deletion_intent.dart';
import 'package:dt_tracker_ai/core/network/network_info.dart';
import 'package:dt_tracker_ai/features/vehicles/data/datasources/tracker_backend_datasource.dart';
import 'package:dt_tracker_ai/features/vehicles/data/datasources/vehicle_image_datasource.dart';
import 'package:dt_tracker_ai/features/vehicles/data/datasources/vehicle_remote_datasource.dart';
import 'package:dt_tracker_ai/features/vehicles/data/repositories/vehicle_repository_impl.dart';
import 'package:dt_tracker_ai/features/vehicles/domain/usecases/delete_vehicle.dart';

class Api extends Mock implements TrackerBackendDataSource {}

class Photos extends Mock implements VehicleImageDataSource {}

class Data extends Mock implements VehicleRemoteDataSource {}

class Auth extends Mock implements FirebaseAuth {}

class Network extends Mock implements NetworkInfo {}

class Account extends Mock implements User {}

const operation =
    'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
const intent = DeletionIntent(owner: 'owner', operationId: operation);
void main() {
  test(
    'authenticated DELETE sends PIN once and accepts an empty 204',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final auth = Auth();
      final account = Account();
      when(() => auth.currentUser).thenReturn(account);
      when(() => account.uid).thenReturn('owner');
      when(() => account.getIdToken()).thenAnswer((_) async => 'synthetic');
      final api = TrackerBackendDataSource(
        firebaseAuth: auth,
        baseUrl: 'http://127.0.0.1:${server.port}/api/v1',
      );
      final received = server.first.then((request) async {
        final body = await utf8.decoder.bind(request).join();
        request.response.statusCode = 204;
        await request.response.close();
        expect(request.method, 'DELETE');
        expect(request.uri.toString(), '/api/v1/vehicles/car');
        expect(request.headers.value('authorization'), 'Bearer synthetic');
        expect(jsonDecode(body), {'operationId': operation, 'pin': '123456'});
      });
      await Future.wait([
        received,
        api.deleteVehicle(vehicleId: 'car', intent: intent, pin: '123456'),
      ]);
    },
  );
  test(
    'preview refuses stale details, account switches and malformed revisions',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final auth = Auth();
      final account = Account();
      when(() => auth.currentUser).thenReturn(account);
      when(() => account.uid).thenReturn('owner');
      when(() => account.getIdToken()).thenAnswer((_) async => 'synthetic');
      final api = TrackerBackendDataSource(
        firebaseAuth: auth,
        baseUrl: 'http://127.0.0.1:${server.port}',
      );
      int calls = 0;
      server.listen((request) async {
        calls++;
        expect(request.method, 'GET');
        expect(request.uri.path, '/vehicles/car/deletion-preview');
        expect(request.headers.value('authorization'), 'Bearer synthetic');
        request.response.write(
          jsonEncode({
            'name': 'Car',
            'plateNumber': 'TEST',
            'operationId': calls == 2 ? 'bad' : operation,
          }),
        );
        await request.response.close();
      });
      Future<DeletionIntent> preview(String name) => api.prepareDeletion(
        vehicleId: 'car',
        name: name,
        plateNumber: 'TEST',
      );
      await expectLater(preview('Old'), throwsA(isA<ServerException>()));
      await expectLater(preview('Car'), throwsA(isA<ServerException>()));
      final confirmed = await preview('Car');
      expect(confirmed.operationId, operation);
      when(() => account.uid).thenReturn('changed');
      await expectLater(
        api.deleteVehicle(vehicleId: 'car', intent: confirmed),
        throwsA(isA<AuthException>()),
      );
      expect(calls, 3);
    },
  );

  test('a pending response cannot confirm deletion', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final auth = Auth();
    final account = Account();
    when(() => auth.currentUser).thenReturn(account);
    when(() => account.uid).thenReturn('owner');
    when(() => account.getIdToken()).thenAnswer((_) async => 'synthetic');
    final api = TrackerBackendDataSource(
      firebaseAuth: auth,
      baseUrl: 'http://127.0.0.1:${server.port}',
    );
    server.listen((request) async {
      await request.drain<void>();
      request.response.statusCode = 202;
      await request.response.close();
    });
    await expectLater(
      api.deleteVehicle(vehicleId: 'car', intent: intent),
      throwsA(isA<ServerException>()),
    );
  });

  final api = Api();
  final photos = Photos();
  final data = Data();
  final net = Network();
  final remove = DeleteVehicle(
    VehicleRepositoryImpl(
      vehicleDataSource: data,
      imageDataSource: photos,
      backendDataSource: api,
      firebaseAuth: Auth(),
      networkInfo: net,
    ),
  );
  const params = DeleteVehicleParams(id: 'car', intent: intent, pin: '123456');
  setUp(() {
    reset(api);
    reset(photos);
    when(() => net.isConnected).thenAnswer((_) async => true);
  });
  tearDown(() {
    verifyNoMoreInteractions(photos);
    verifyZeroInteractions(data);
    verifyNoMoreInteractions(api);
  });
  test('one authorized operation, no client deletion or unlink', () async {
    when(
      () => api.deleteVehicle(vehicleId: 'car', intent: intent, pin: '123456'),
    ).thenAnswer((_) async {});
    expect((await remove(params)).isRight(), true);
    verify(
      () => api.deleteVehicle(vehicleId: 'car', intent: intent, pin: '123456'),
    ).called(1);
    verify(() => photos.evictVehicle('owner', 'car')).called(1);
    expect(params.toString(), isNot(contains('123456')));
  });
  test('offline keeps local data', () async {
    when(() => net.isConnected).thenAnswer((_) async => false);
    expect((await remove(params)).isLeft(), true);
  });
  for (final code in [
    'VEHICLE_LINKED',
    'VEHICLE_SHARED',
    'VEHICLE_GEOFENCE',
    'STATE_CONFLICT',
    'RETRY',
  ]) {
    test('preserve data on $code', () async {
      when(
        () =>
            api.deleteVehicle(vehicleId: 'car', intent: intent, pin: '123456'),
      ).thenThrow(ServerException(errorCode: code, message: 'private'));
      final result = await remove(params);
      expect(result.isLeft(), true);
      expect(
        result.fold((f) => f.message, (_) => ''),
        isNot(contains('private')),
      );
      verify(
        () =>
            api.deleteVehicle(vehicleId: 'car', intent: intent, pin: '123456'),
      ).called(1);
    });
  }
}
