import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dt_tracker_ai/core/errors/exceptions.dart';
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

void main() {
  test(
    'authenticated DELETE sends PIN once and accepts an empty 204',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final auth = Auth();
      final account = Account();
      when(() => auth.currentUser).thenReturn(account);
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
        expect(jsonDecode(body), {'pin': '123456'});
      });
      await Future.wait([
        received,
        api.deleteVehicle(vehicleId: 'car', pin: '123456'),
      ]);
    },
  );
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
  const params = DeleteVehicleParams(id: 'car', pin: '123456');
  setUp(() {
    reset(api);
    when(() => net.isConnected).thenAnswer((_) async => true);
  });
  tearDown(() {
    verifyZeroInteractions(photos);
    verifyZeroInteractions(data);
    verifyNoMoreInteractions(api);
  });
  test('one authorized operation, no client deletion or unlink', () async {
    when(
      () => api.deleteVehicle(vehicleId: 'car', pin: '123456'),
    ).thenAnswer((_) async {});
    expect((await remove(params)).isRight(), true);
    verify(() => api.deleteVehicle(vehicleId: 'car', pin: '123456')).called(1);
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
        () => api.deleteVehicle(vehicleId: 'car', pin: '123456'),
      ).thenThrow(ServerException(errorCode: code, message: 'private'));
      final result = await remove(params);
      expect(result.isLeft(), true);
      expect(
        result.fold((f) => f.message, (_) => ''),
        isNot(contains('private')),
      );
      verify(
        () => api.deleteVehicle(vehicleId: 'car', pin: '123456'),
      ).called(1);
    });
  }
}
