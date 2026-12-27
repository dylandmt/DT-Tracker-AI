import 'dart:async';

import 'package:dt_tracker_ai/core/design/dt_components.dart';
import 'package:dt_tracker_ai/core/network/network_info.dart';
import 'package:dt_tracker_ai/core/theme/app_theme.dart';
import 'package:dt_tracker_ai/features/map/data/datasources/map_remote_datasource.dart';
import 'package:dt_tracker_ai/features/map/data/models/vehicle_location_model.dart';
import 'package:dt_tracker_ai/features/map/data/repositories/map_repository_impl.dart';
import 'package:dt_tracker_ai/features/map/domain/usecases/get_vehicle_location.dart';
import 'package:dt_tracker_ai/features/vehicles/domain/entities/vehicle.dart';
import 'package:dt_tracker_ai/features/vehicles/domain/entities/tracker_info.dart';
import 'package:dt_tracker_ai/features/vehicles/presentation/widgets/tracker_live_builder.dart';
import 'package:dt_tracker_ai/features/vehicles/presentation/widgets/tracker_status_card.dart';
import 'package:dt_tracker_ai/features/vehicles/presentation/widgets/tracker_statistics_card.dart';
import 'package:dt_tracker_ai/features/vehicles/presentation/widgets/vehicle_details_card.dart';
import 'package:dt_tracker_ai/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Source extends Mock implements MapRemoteDataSource {}

class _Network extends Mock implements NetworkInfo {}

void main() {
  testWidgets(
    'tracker details use the vehicle card and follow only the linked device',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final source = _Source();
      final network = _Network();
      when(() => network.isConnected).thenAnswer((_) async => true);
      final repository = MapRepositoryImpl(
        mapDataSource: source,
        networkInfo: network,
      );
      final updates = StreamController<VehicleLocationModel>();
      addTearDown(updates.close);
      when(
        () => source.watchVehicleLocation('car'),
      ).thenAnswer((_) => updates.stream);
      final now = DateTime.now();
      var current = now;
      final vehicle = VehicleEntity(
        id: 'car',
        name: 'Car',
        plateNumber: '123',
        trackerId: '123456789012345',
        createdAt: now,
        updatedAt: now,
      );
      final status = TrackerStatusEntity(
        imei: vehicle.trackerId!,
        battery: 82,
        online: true,
        speed: 42,
        lastUpdate: now,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: TrackerLiveBuilder(
                vehicleId: vehicle.id,
                trackerId: vehicle.trackerId,
                watch: WatchVehicleLocation(repository),
                now: () => current,
                builder: (location, connection) => Column(
                  children: [
                    TrackerStatusCard(
                      vehicle: vehicle,
                      trackerStatus: status,
                      connection: connection,
                    ),
                    TrackerStatisticsCard(
                      trackerId: vehicle.trackerId!,
                      location: location,
                      connection: connection,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text('Online'), findsNothing);
      VehicleLocationModel sample(
        String id, {
        DateTime? heartbeat,
        double speed = 42,
      }) => VehicleLocationModel(
        vehicleId: 'car',
        vehicleName: 'Car',
        plateNumber: '123',
        trackerId: id,
        latitude: 0,
        longitude: 0,
        speed: speed,
        battery: 82,
        isOnline: true,
        lastUpdate: now,
        lastCommunicationAt: heartbeat ?? now,
        lastAuthenticatedAt: now,
        lastHeartbeatAt: heartbeat ?? now,
        positionReceivedAt: now,
        readings: (
          externalVolts: 12.92,
          satellites: 8,
          gsm: 20,
          mileageKm: 271.6,
          altitudeMeters: 6,
          headingDegrees: 0,
        ),
      );
      updates.add(sample('123456789012345'));
      await tester.pumpAndSettle();
      final card = find.descendant(
        of: find.byType(VehicleDetailsCard),
        matching: find.byType(DTGlassCard),
      );
      for (final text in [
        'Tracker',
        'Tracking',
        'Moving',
        'Last contact',
        'Last authentication',
        'Last heartbeat',
        'Last location',
        'External power',
        'Cellular signal',
        'Tracker distance',
        'Altitude',
        'Heading',
        '12.92 V',
        '20 /33',
        '271.6 km',
        '6 m',
        '0°',
      ]) {
        expect(
          find.descendant(of: card, matching: find.text(text)),
          findsOneWidget,
        );
      }
      expect(find.text('Satellites'), findsNothing);
      // No new database events: both cards must age out together.
      expect(find.text('Moving'), findsNWidgets(2));
      for (final (seconds, label) in [
        (90, 'Online'),
        (330, 'Signal delayed'),
        (390, 'Offline'),
      ]) {
        current = now.add(Duration(seconds: seconds));
        await tester.pump(const Duration(seconds: 15));
        expect(find.text(label), findsNWidgets(2));
      }
      updates.add(sample(vehicle.trackerId!, heartbeat: current, speed: 0));
      await tester.pumpAndSettle();
      expect(find.text('Likely resting'), findsNWidgets(2));
      current = current.add(const Duration(minutes: 7));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(find.text('Offline'), findsNWidgets(2));
      verify(() => source.watchVehicleLocation('car')).called(1);
      updates.addError(StateError('no live data'));
      await tester.pumpAndSettle();
      expect(find.text('12.92 V'), findsNothing);
      updates.add(sample('123456789012345'));
      await tester.pumpAndSettle();
      expect(find.text('12.92 V'), findsOneWidget);
      updates.add(sample('different'));
      await tester.pumpAndSettle();
      expect(find.text('12.92 V'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(DTStatusPill),
          matching: find.text('—'),
        ),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
      expect(updates.hasListener, isFalse);
    },
  );
}
