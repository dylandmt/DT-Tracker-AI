import 'dart:async';
import 'dart:convert';

import 'package:bloc_test/bloc_test.dart';
import 'package:dt_tracker_ai/config/environment/environment.dart';
import 'package:dt_tracker_ai/core/photos/photo_api.dart';
import 'package:dt_tracker_ai/core/photos/vehicle_photo_cache.dart';
import 'package:dt_tracker_ai/core/theme/app_theme.dart';
import 'package:dt_tracker_ai/core/utils/image_compressor.dart';
import 'package:dt_tracker_ai/features/map/domain/entities/vehicle_location.dart';
import 'package:dt_tracker_ai/features/map/presentation/widgets/vehicle_info_card.dart';
import 'package:dt_tracker_ai/features/vehicles/data/datasources/vehicle_image_datasource.dart';
import 'package:dt_tracker_ai/features/vehicles/domain/entities/vehicle.dart';
import 'package:dt_tracker_ai/features/vehicles/presentation/bloc/vehicles_bloc.dart';
import 'package:dt_tracker_ai/features/vehicles/presentation/pages/vehicles_page.dart';
import 'package:dt_tracker_ai/injection_container.dart';
import 'package:dt_tracker_ai/l10n/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

class _Api extends Mock implements PhotoApi {}

class _Compressor extends Mock implements ImageCompressor {}

class _Vehicles extends MockBloc<VehiclesEvent, VehiclesState>
    implements VehiclesBloc {}

void main() {
  const path = 'users/a/vehicles/v/private-images/photo.jpg';
  const other = 'users/a/vehicles/v/private-images/other.jpg';
  late _Api api;
  late _Auth auth;
  late _User user;
  late StreamController<User?> sessions;
  late VehiclePhotoCache cache;

  setUp(() {
    api = _Api();
    auth = _Auth();
    user = _User();
    sessions = StreamController<User?>.broadcast(sync: true);
    when(() => user.uid).thenReturn('a');
    when(
      () => user.tenantId,
    ).thenReturn(EnvironmentConfig.firebaseAuthTenantId);
    when(() => auth.currentUser).thenReturn(user);
    when(auth.authStateChanges).thenAnswer((_) => sessions.stream);
    when(() => api.auth).thenReturn(auth);
    cache = VehiclePhotoCache(api);
    sl.registerSingleton<VehiclePhotoCache>(cache);
  });

  tearDown(() async {
    await sl.unregister<VehiclePhotoCache>();
    cache.dispose();
    await sessions.close();
  });

  testWidgets(
    'confirmed deletion evicts only the current owner and exact vehicle',
    (tester) async {
      const neighbor = 'users/a/vehicles/v2/private-images/photo.jpg';
      final before = cache.providerFor(path);
      final retained = cache.providerFor(neighbor);
      expect(before, isNotNull);
      expect(cache.providerFor(other), isNotNull);
      cache.evictVehicle('other', 'v');
      expect(cache.providerFor(path), same(before));
      cache.evictVehicle('a', 'v');
      expect(cache.providerFor(path), isNull);
      expect(cache.providerFor(other), isNull);
      expect(cache.providerFor(neighbor), same(retained));
      cache.evictVehicle('a', 'v');
      expect(cache.providerFor(neighbor), same(retained));
    },
  );

  testWidgets(
    'map snaps, closing and revisiting Vehicles reuse one read until swipe',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      var reads = 0;
      when(() => api.read(path)).thenAnswer((_) async {
        reads++;
        return base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
        );
      });
      final now = DateTime.now();
      final bloc = _Vehicles();
      final state = VehiclesState(
        status: VehiclesStatus.loaded,
        vehicles: [
          VehicleEntity(
            id: 'v',
            name: 'Car',
            plateNumber: '123',
            imageUrls: const [path],
            createdAt: now,
            updatedAt: now,
          ),
        ],
      );
      whenListen(
        bloc,
        const Stream<VehiclesState>.empty(),
        initialState: state,
      );
      Widget subject(Widget child) => MaterialApp(
        theme: AppTheme.lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<VehiclesBloc>.value(value: bloc, child: child),
      );
      final sheet = VehicleInfoCard(
        vehicle: VehicleLocationEntity(
          vehicleId: 'v',
          vehicleName: 'Car',
          plateNumber: '123',
          trackerId: 't',
          latitude: 19,
          longitude: -99,
          speed: 42,
          battery: 82,
          isOnline: true,
          lastUpdate: now,
          imageUrl: path,
        ),
      );
      // Decoding is asynchronous in the engine, outside the fake test clock.
      Future<void> waitForPhoto() async {
        for (var i = 0; i < 50; i++) {
          await tester.pump(const Duration(milliseconds: 20));
          if (tester
              .widgetList<RawImage>(find.byType(RawImage))
              .any((image) => image.image != null)) {
            return;
          }
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
        }
        fail('The vehicle photo did not render');
      }

      await tester.pumpWidget(subject(Scaffold(body: sheet)));
      await waitForPhoto();
      await tester.pumpAndSettle();
      expect(reads, 1);
      await tester.dragFrom(const Offset(200, 520), const Offset(0, 420));
      await tester.pumpAndSettle();
      await tester.dragFrom(const Offset(200, 700), const Offset(0, -500));
      await tester.pumpAndSettle();
      for (var i = 0; i < 2; i++) {
        await tester.pumpWidget(subject(const SizedBox()));
        await tester.pumpWidget(subject(const VehiclesPage()));
        await tester.pumpAndSettle();
        expect(reads, 1);
        expect(find.byType(CircularProgressIndicator), findsNothing);
      }
      await tester.drag(find.byType(ListView), const Offset(0, 450));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await waitForPhoto();
      await tester.pumpAndSettle();
      expect(reads, 2);
      verify(() => bloc.add(const RefreshVehicles())).called(1);
    },
  );

  testWidgets('same-path upload and delete invalidate only that photo', (
    _,
  ) async {
    final compressor = _Compressor();
    final data = VehicleImageDataSourceImpl(
      api: api,
      imageCompressor: compressor,
      cache: cache,
    );
    final before = cache.providerFor(path);
    final unaffected = cache.providerFor(other);
    when(
      () => api.upload(compressor, 'local', 'a', vehicleId: 'v'),
    ).thenAnswer((_) async => path);
    await data.uploadImage(userId: 'a', filePath: 'local', vehicleId: 'v');
    final after = cache.providerFor(path);
    expect(after, isNot(same(before)));
    when(() => api.remove(path)).thenAnswer((_) async {});
    await data.deleteImage(path);
    expect(cache.providerFor(path), isNull);
    await data.uploadImage(userId: 'a', filePath: 'local', vehicleId: 'v');
    expect(cache.providerFor(path), isNotNull);
    expect(cache.providerFor(path), isNot(same(after)));
    expect(cache.providerFor(other), same(unaffected));
  });

  testWidgets('canonical path shares a key only within the active session', (
    _,
  ) async {
    final first = cache.providerFor(path);
    final bucket = EnvironmentConfig.storageUrl.substring(5);
    final url =
        'https://firebasestorage.googleapis.com/v0/b/$bucket/o/${Uri.encodeComponent(path)}?token=old';
    expect(cache.providerFor(url), same(first));
    when(() => auth.currentUser).thenReturn(null);
    sessions.add(null);
    expect(cache.providerFor(path), isNull);
    when(() => auth.currentUser).thenReturn(user);
    sessions.add(user);
    expect(cache.providerFor(path), isNot(same(first)));
  });
}
