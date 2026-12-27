import 'package:dartz/dartz.dart';
import 'package:dt_tracker_ai/features/events/domain/entities/tracker_event.dart';
import 'package:dt_tracker_ai/features/events/domain/repositories/event_repository.dart';
import 'package:dt_tracker_ai/features/events/domain/usecases/event_usecases.dart';
import 'package:dt_tracker_ai/features/events/presentation/bloc/events_bloc.dart';
import 'package:dt_tracker_ai/features/events/presentation/pages/events_page.dart';
import 'package:dt_tracker_ai/features/vehicles/domain/entities/vehicle.dart';
import 'package:dt_tracker_ai/features/vehicles/domain/repositories/vehicle_repository.dart';
import 'package:dt_tracker_ai/features/vehicles/domain/usecases/watch_vehicles.dart';
import 'package:dt_tracker_ai/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Events extends Mock implements EventRepository {}

class _Vehicles extends Mock implements VehicleRepository {}

void main() {
  late _Events events;
  late List<List<String>> deleted;
  bool failDelete = false;
  late _Vehicles vehicles;
  final today = DateUtils.dateOnly(DateTime.now());
  TrackerEventEntity event(
    String id, {
    String status = 'new',
    String type = 'unknown',
    DateTime? time,
  }) => TrackerEventEntity(
    id: id,
    type: type,
    status: status,
    isRead: status != 'new',
    vehicleId: id,
    vehicleName: 'Saved $id',
    trackerId: 'tracker',
    title: 'Alert $id',
    message: 'Details $id',
    occurredAt: time ?? today,
    location: const EventLocation(latitude: 12.5, longitude: -41.5),
  );

  setUp(() {
    events = _Events();
    deleted = [];
    failDelete = false;
    vehicles = _Vehicles();
    when(vehicles.watchVehicles).thenAnswer(
      (_) => Stream.value(
        Right([
          VehicleEntity(
            id: 'a',
            name: 'Blue Van',
            plateNumber: '123',
            createdAt: today,
            updatedAt: today,
          ),
        ]),
      ),
    );
    when(
      () => events.markAsRead(any()),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => events.archive(any()),
    ).thenAnswer((_) async => const Right(null));
  });

  Future<void> pump(WidgetTester tester, List<TrackerEventEntity> items) async {
    when(events.watchEvents).thenAnswer((_) => Stream.value(Right(items)));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider(
          create: (_) => EventsBloc(
            watchEvents: WatchEvents(events),
            watchVehicles: WatchVehicles(vehicles),
            markEventAsRead: MarkEventAsRead(events),
            archiveEvent: ArchiveEvent(events),
          ),
          child: EventsPage(
            deleteAlerts: (ids) async {
              deleted.add(ids);
              if (failDelete) throw StateError('failed');
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows current vehicle and reads only on opening details', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 620));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pump(tester, [event('a'), event('b', status: 'archived')]);
    expect(find.text('Blue Van'), findsOneWidget);
    expect(find.text('Alert b'), findsNothing);
    expect(find.text('Details a'), findsNothing);
    verifyNever(() => events.markAsRead(any()));
    await tester.tap(find.text('Blue Van'));
    await tester.pumpAndSettle();
    expect(find.text('Details a'), findsOneWidget);
    expect(find.text('12.5, -41.5'), findsOneWidget);
    expect(find.text('Vehicle Details'), findsOneWidget);
    verify(() => events.markAsRead(['a'])).called(1);
  });

  testWidgets('combines date with name and reads only matching unread events', (
    tester,
  ) async {
    await pump(tester, [
      event('a'),
      event('b'),
      event('c', status: 'read'),
      event('d', time: today.subtract(const Duration(days: 1))),
      event('e', status: 'archived'),
    ]);
    await tester.tap(find.byTooltip('Filter by date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), ' SAVED ');
    await tester.pumpAndSettle();
    expect(find.text('Saved b'), findsOneWidget);
    expect(find.text('Saved d'), findsNothing);
    await tester.tap(find.byTooltip('Mark all as read'));
    await tester.pumpAndSettle();
    verify(() => events.markAsRead(['b'])).called(1);
    await tester.enterText(find.byType(TextField), 'absent');
    await tester.pumpAndSettle();
    expect(find.text('No events match these filters'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('Blue Van'), findsOneWidget);
    expect(find.byType(InputChip), findsNothing);
  });

  testWidgets('archive does not open details or send a separate read', (
    tester,
  ) async {
    await pump(tester, [event('a')]);
    await tester.tap(find.byTooltip('Archive event'));
    await tester.pumpAndSettle();
    verify(() => events.archive('a')).called(1);
    verifyNever(() => events.markAsRead(any()));
  });

  Future<void> select(WidgetTester tester, String filter, String option) async {
    await tester.tap(find.byTooltip(filter));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckedPopupMenuItem<String>, option));
    await tester.pumpAndSettle();
  }

  testWidgets('filters by type and status, restores, and resets to active', (
    tester,
  ) async {
    await pump(tester, [
      event('a'),
      event('b', status: 'archived', type: 'geofence_exit'),
      event('c', status: 'archived'),
    ]);
    await select(tester, 'Status', 'Archived');
    await select(tester, 'Event type', 'Geofence exited');
    expect(find.text('Saved b'), findsOneWidget);
    expect(find.text('Saved c'), findsNothing);
    await tester.tap(find.byTooltip('Restore'));
    await tester.pumpAndSettle();
    verify(() => events.markAsRead(['b'])).called(1);
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('All types'), findsOneWidget);
    expect(find.text('Blue Van'), findsOneWidget);
    expect(find.text('Saved b'), findsNothing);
    expect(deleted, isEmpty);
  });

  testWidgets(
    'clear results confirms only matching alerts and supports cancel',
    (tester) async {
      await pump(tester, [
        event('a'),
        event('b'),
        event('c', status: 'read'),
        event('d', status: 'archived'),
      ]);
      await tester.enterText(find.byType(TextField), 'saved');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Clear results (2)'));
      await tester.pumpAndSettle();
      expect(find.textContaining('cannot be undone'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(deleted, isEmpty);
      await tester.tap(find.byTooltip('Clear results (2)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete permanently'));
      await tester.pumpAndSettle();
      expect(deleted, [
        ['b', 'c'],
      ]);
      expect(find.byType(AlertDialog), findsNothing);
    },
  );

  testWidgets(
    'individual deletion does not mark read and blocks retry on failure',
    (tester) async {
      failDelete = true;
      await pump(tester, [event('a'), event('b')]);
      await tester.tap(find.byTooltip('Delete alert').first);
      await tester.pumpAndSettle();
      expect(find.text('Delete alert (1)'), findsOneWidget);
      await tester.tap(find.text('Delete permanently'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Some alerts may remain'), findsOneWidget);
      expect(deleted, [
        ['a'],
      ]);
      verifyNever(() => events.markAsRead(any()));
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Delete permanently'),
            )
            .onPressed,
        isNull,
      );
    },
  );
}
