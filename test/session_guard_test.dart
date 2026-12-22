import 'dart:async';
import 'package:dt_tracker_ai/config/environment/environment.dart';
import 'package:dt_tracker_ai/core/errors/exceptions.dart';
import 'package:dt_tracker_ai/core/security/session_guard.dart';
import 'package:dt_tracker_ai/core/security/biometric_access.dart';
import 'package:dt_tracker_ai/l10n/app_localizations.dart';
import 'package:dt_tracker_ai/core/security/tracker_security_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

class _Meta extends Mock implements UserMetadata {}

class _Service extends Mock implements TrackerSecurityService {}

class _Biometrics extends Mock implements BiometricAccess {}

void main() {
  late _Auth auth;
  late _User user;
  late _Service service;
  late _Biometrics biometrics;
  late int now;
  setUp(() {
    auth = _Auth();
    user = _User();
    service = _Service();
    biometrics = _Biometrics();
    when(() => biometrics.enabled).thenReturn(false);
    now = 1700000000000;
    final metadata = _Meta();
    final signedIn = DateTime.fromMillisecondsSinceEpoch(now);
    when(() => metadata.lastSignInTime).thenReturn(signedIn);
    when(() => user.metadata).thenReturn(metadata);
    when(() => user.uid).thenReturn('demo');
    when(
      () => user.tenantId,
    ).thenReturn(EnvironmentConfig.firebaseAuthTenantId);
    when(() => auth.currentUser).thenReturn(user);
    when(() => auth.authStateChanges()).thenAnswer((_) => Stream.value(user));
    when(() => auth.signOut()).thenAnswer((_) async {});
    when(() => service.checkSession()).thenAnswer((_) async {});
    SharedPreferences.setMockInitialValues({});
  });
  Future<void> mount(WidgetTester t) async {
    final prefs = await SharedPreferences.getInstance();
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SessionGuard(
          biometrics: biometrics,
          auth: auth,
          security: service,
          prefs: prefs,
          clock: () => now,
          onSignOut: () {},
          child: const Text('Private'),
        ),
      ),
    );
    await t.pump();
    await t.pump();
  }

  test('inactivity rejects invalid timestamps and expiry at the boundary', () {
    expect(idlePhase(0, now), SessionPhase.expired);
    expect(idlePhase(now, now - 1), SessionPhase.expired);
    expect(idlePhase(now, now + 839999), SessionPhase.active);
    expect(idlePhase(now, now + 840000), SessionPhase.warning);
    expect(idlePhase(now, now + 900000), SessionPhase.expired);
  });

  Future<void> lock(WidgetTester t) async {
    when(() => biometrics.enabled).thenReturn(true);
    await mount(t);
    now += idleLimit.inMilliseconds;
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Private'), findsNothing);
    expect(find.text('Unlock with biometrics'), findsOneWidget);
    verifyNever(auth.signOut);
  }

  testWidgets('reopening after inactivity starts locked for opted-in users', (
    t,
  ) async {
    when(() => biometrics.enabled).thenReturn(true);
    now += idleLimit.inMilliseconds;
    await mount(t);
    expect(find.text('Private'), findsNothing);
    expect(find.text('Unlock with biometrics'), findsOneWidget);
    verifyNever(auth.signOut);
    verifyNever(() => biometrics.unlock(any()));
    when(() => biometrics.unlock(any())).thenAnswer((_) async => true);
    await t.tap(find.text('Unlock with biometrics'));
    await t.pump();
    expect(find.text('Private'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    now += 60000;
    await mount(t);
    expect(find.text('Private'), findsOneWidget);
  });

  testWidgets('cancellation stays locked and retry needs server approval', (
    t,
  ) async {
    await lock(t);
    when(() => biometrics.unlock(any())).thenAnswer((_) async => false);
    await t.tap(find.text('Unlock with biometrics'));
    await t.pump();
    expect(find.text('Private'), findsNothing);
    verify(service.checkSession).called(1);
    final response = Completer<void>();
    when(service.checkSession).thenAnswer((_) => response.future);
    when(() => biometrics.unlock(any())).thenAnswer((_) async => true);
    await t.tap(find.text('Unlock with biometrics'));
    await t.pump();
    expect(find.text('Private'), findsNothing);
    response.complete();
    await t.pump();
    expect(find.text('Private'), findsOneWidget);
    now += 1000;
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Private'), findsOneWidget);
    verifyNever(auth.signOut);
  });

  testWidgets('offline and revoked sessions cannot be unlocked locally', (
    t,
  ) async {
    await lock(t);
    when(() => biometrics.unlock(any())).thenAnswer((_) async => true);
    when(
      service.checkSession,
    ).thenThrow(const ServerException(statusCode: 503));
    await t.tap(find.text('Unlock with biometrics'));
    await t.pump();
    expect(find.text('Private'), findsNothing);
    verifyNever(auth.signOut);
    when(
      service.checkSession,
    ).thenThrow(const ServerException(statusCode: 401));
    await t.tap(find.text('Unlock with biometrics'));
    await t.pump();
    verify(auth.signOut).called(1);
    expect(find.text('Private'), findsNothing);
  });

  testWidgets('native prompt can finish before the app resumes', (t) async {
    await lock(t);
    final prompt = Completer<bool>();
    when(() => biometrics.unlock(any())).thenAnswer((_) => prompt.future);
    await t.tap(find.text('Unlock with biometrics'));
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    prompt.complete(true);
    await t.pump();
    expect(find.text('Private'), findsNothing);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump();
    expect(find.text('Private'), findsOneWidget);
  });

  testWidgets('backgrounding discards a pending biometric result', (t) async {
    await lock(t);
    final prompt = Completer<bool>();
    when(() => biometrics.unlock(any())).thenAnswer((_) => prompt.future);
    await t.tap(find.text('Unlock with biometrics'));
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    prompt.complete(true);
    await t.pump();
    expect(find.text('Private'), findsNothing);
    await t.tap(find.text('Sign out'));
    await t.pump();
    verify(auth.signOut).called(1);
  });
  testWidgets('warning requires explicit extension and idle expiry signs out', (
    t,
  ) async {
    await mount(t);
    expect(find.text('Private'), findsOneWidget);
    now += 840000;
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Private'), findsNothing);
    await t.tap(find.text('Stay signed in'));
    await t.pump();
    expect(find.text('Private'), findsOneWidget);
    now += 900000;
    await t.pump(const Duration(seconds: 1));
    verify(() => auth.signOut()).called(1);
    expect(find.text('Private'), findsNothing);
  });
  testWidgets('background time counts without any user event', (t) async {
    await mount(t);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await t.pump();
    expect(find.text('Private'), findsNothing);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    now += 900000;
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump();
    verify(() => auth.signOut()).called(1);
    expect(find.text('Private'), findsNothing);
  });
  testWidgets(
    'offline check shields data until retry, revoked session signs out',
    (t) async {
      when(
        () => service.checkSession(),
      ).thenThrow(const ServerException(statusCode: 503));
      await mount(t);
      expect(find.text('Private'), findsNothing);
      verifyNever(() => auth.signOut());
      when(() => service.checkSession()).thenAnswer((_) async {});
      await t.tap(find.text('Retry'));
      await t.pump();
      expect(find.text('Private'), findsOneWidget);
      when(
        () => service.checkSession(),
      ).thenThrow(const ServerException(statusCode: 401));
      now += 60000;
      await t.pump(const Duration(seconds: 1));
      verify(() => auth.signOut()).called(1);
      expect(find.text('Private'), findsNothing);
    },
  );
}
