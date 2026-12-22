import 'package:dt_tracker_ai/core/constants/route_constants.dart';
import 'package:dt_tracker_ai/core/notifications/notification_service.dart';
import 'package:dt_tracker_ai/core/permissions/permission_handler.dart';
import 'package:dt_tracker_ai/core/permissions/permission_status.dart';
import 'package:dt_tracker_ai/core/security/tracker_security_service.dart';
import 'package:dt_tracker_ai/core/security/biometric_access.dart';
import 'package:dt_tracker_ai/features/setup/presentation/pages/setup_permissions_page.dart';
import 'package:dt_tracker_ai/injection_container.dart';
import 'package:dt_tracker_ai/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _Security extends Mock implements TrackerSecurityService {}

class _Permissions extends Mock implements AppPermissionHandler {}

class _Notifications extends Mock implements NotificationService {}

class _Biometrics extends Mock implements BiometricAccess {}

void main() {
  for (final location in [true, false]) {
    for (final alerts in [true, false]) {
      for (final pin in [true, false]) {
        testWidgets(
          'continue with location=$location, alerts=$alerts, PIN=$pin',
          (tester) async {
            final security = _Security();
            final biometrics = _Biometrics();
            when(() => biometrics.enabled).thenReturn(false);
            when(
              biometrics.method,
            ).thenAnswer((_) async => BiometricMethod.fingerprint);
            sl.registerSingleton<BiometricAccess>(biometrics);
            final permissions = _Permissions();
            final notifications = _Notifications();
            const channel = MethodChannel('flutter.baseflow.com/geolocator');
            final messenger = tester.binding.defaultBinaryMessenger;
            messenger.setMockMethodCallHandler(channel, (call) async => false);
            addTearDown(() async {
              messenger.setMockMethodCallHandler(channel, null);
              await sl.reset();
            });
            sl.registerSingleton<TrackerSecurityService>(security);
            sl.registerSingleton<AppPermissionHandler>(permissions);
            sl.registerSingleton<NotificationService>(notifications);
            when(security.hasPin).thenAnswer((_) async => pin);
            when(
              () => permissions.checkPermission(AppPermission.location),
            ).thenAnswer(
              (_) async => location
                  ? AppPermissionStatus.granted
                  : AppPermissionStatus.permanentlyDenied,
            );
            when(notifications.notificationPermissionStatus).thenAnswer(
              (_) async => alerts
                  ? AppPermissionStatus.granted
                  : AppPermissionStatus.denied,
            );
            final router = GoRouter(
              initialLocation: RouteConstants.setup,
              routes: [
                GoRoute(
                  path: RouteConstants.setup,
                  builder: (_, _) => const SetupPermissionsPage(),
                ),
                for (final route in [
                  RouteConstants.home,
                  RouteConstants.setupSecurityPin,
                ])
                  GoRoute(path: route, builder: (_, _) => Text(route)),
              ],
            );
            addTearDown(router.dispose);
            await tester.pumpWidget(
              MaterialApp.router(
                routerConfig: router,
                locale: const Locale('en'),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
              ),
            );
            await tester.pumpAndSettle();
            await tester.scrollUntilVisible(find.text('Continue'), 150);
            await tester.pumpAndSettle();
            expect(find.text('Fingerprint'), findsOneWidget);
            verifyNever(() => biometrics.setEnabled(any(), any()));
            await tester.tap(find.text('Continue'));
            await tester.pumpAndSettle();
            expect(
              find.text(
                pin ? RouteConstants.home : RouteConstants.setupSecurityPin,
              ),
              findsOneWidget,
            );
            verifyNever(
              () => permissions.ensurePermission(AppPermission.location),
            );
            verifyNever(notifications.requestPermissionAndRegister);
          },
        );
      }
    }
  }
}
