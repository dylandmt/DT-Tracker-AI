import 'dart:async';
import 'package:dt_tracker_ai/config/environment/environment.dart';
import 'package:dt_tracker_ai/core/errors/exceptions.dart';
import 'package:dt_tracker_ai/core/security/session_guard.dart';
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

void main() {
  late _Auth auth;
  late _User user;
  late _Service service;
  late int now;
  setUp(() {
    auth = _Auth();
    user = _User();
    service = _Service();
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
        home: SessionGuard(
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
