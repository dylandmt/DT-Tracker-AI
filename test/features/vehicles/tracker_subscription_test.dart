import 'package:dt_tracker_ai/core/theme/app_theme.dart';
import 'package:dt_tracker_ai/features/vehicles/domain/entities/tracker_subscription.dart';
import 'package:dt_tracker_ai/features/vehicles/domain/entities/vehicle.dart';
import 'package:dt_tracker_ai/features/vehicles/presentation/widgets/tracker_status_card.dart';
import 'package:dt_tracker_ai/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime(2026, 1, 1, 12);
  final end = DateTime(2026, 1, 31, 12);
  final vehicle = VehicleEntity(
    id: 'car',
    name: 'Car',
    plateNumber: 'ABC',
    trackerId: '012345678901234',
    createdAt: start,
    updatedAt: start,
    plan: VehiclePlan.total,
  );
  Map<String, dynamic> response(String tier, String status) => {
    'subscription': {
      'trackerId': vehicle.trackerId,
      'tier': tier,
      'status': status,
      'asOf': end
          .subtract(const Duration(days: 10, hours: 2))
          .millisecondsSinceEpoch,
      'startsAt': start.millisecondsSinceEpoch,
      'endsAt': end.millisecondsSinceEpoch,
      'graceEndsAt': end.add(const Duration(days: 2)).millisecondsSinceEpoch,
    },
  };

  for (final (tier, icon, status, label) in [
    ('essential', Icons.location_on_outlined, 'active', 'Active'),
    ('protect', Icons.shield_outlined, 'suspended', 'Suspended'),
    ('total', Icons.workspace_premium_outlined, 'expired', 'Expired'),
  ]) {
    testWidgets(
      'linked card shows $tier and $status without refetching on rebuild',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(320, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        var calls = 0;
        Widget subject() => MaterialApp(
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: TrackerStatusCard(
                vehicle: vehicle,
                loadSubscription: () async {
                  calls++;
                  return TrackerSubscription.fromResponse(
                    response(tier, status),
                    vehicle.trackerId!,
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpWidget(subject());
        await tester.pumpAndSettle();
        await tester.pumpWidget(subject());
        expect(calls, 1);
        expect(find.byIcon(icon), findsOneWidget);
        expect(find.text(label), findsOneWidget);
        expect(
          find.text('Valid from Jan 1, 2026 to Jan 31, 2026'),
          findsOneWidget,
        );
        expect(
          find.text('10 days left'),
          status == 'active' ? findsOneWidget : findsNothing,
        );
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  test('legacy plans never imply a confirmed subscription', () {
    final data = TrackerSubscription.fromResponse({
      'subscription': {
        'trackerId': vehicle.trackerId,
        'tier': 'total',
        'status': 'unknown',
      },
    }, vehicle.trackerId!);
    expect(data?.status, SubscriptionStatus.unknown);
    expect(data?.remaining, isNull);
    expect(data?.end, isNull);
  });
}
