import 'dart:async';

import 'package:dt_tracker_ai/config/environment/environment.dart';
import 'package:dt_tracker_ai/core/security/biometric_access.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

class _Local extends Mock implements LocalAuthentication {}

void main() {
  late BiometricAccess access;
  late _Auth auth;
  late _Local local;
  late _User user;
  late SharedPreferences prefs;

  setUpAll(() => registerFallbackValue(const AuthenticationOptions()));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    auth = _Auth();
    local = _Local();
    user = _User();
    when(() => auth.currentUser).thenReturn(user);
    when(() => user.uid).thenReturn('first');
    when(
      () => user.tenantId,
    ).thenReturn(EnvironmentConfig.firebaseAuthTenantId);
    access = BiometricAccess(auth, local, prefs);
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    access.dispose();
  });

  Future<bool> prompt() => local.authenticate(
    localizedReason: any(named: 'localizedReason'),
    options: any(named: 'options'),
  );

  test(
    'activation requires biometrics and is scoped to the current account',
    () async {
      expect(access.enabled, isFalse);
      expect(await access.unlock('unlock'), isFalse);
      verifyNever(prompt);
      when(prompt).thenAnswer((invocation) async {
        final options =
            invocation.namedArguments[#options] as AuthenticationOptions;
        expect(options.biometricOnly, isTrue);
        return true;
      });
      expect(await access.setEnabled(true, 'activate'), isTrue);
      expect(prefs.getKeys(), hasLength(1));
      expect(prefs.get(prefs.getKeys().single), isTrue);
      final restored = BiometricAccess(auth, local, prefs);
      addTearDown(restored.dispose);
      expect(await restored.unlock('unlock'), isTrue);
      when(() => user.uid).thenReturn('second');
      expect(await restored.unlock('unlock'), isFalse);
      when(() => user.uid).thenReturn('first');
      expect(await access.setEnabled(false, 'disable'), isTrue);
      expect(restored.enabled, isFalse);
      verify(prompt).called(2);
    },
  );

  test(
    'cancellation, lockout and account switch cannot enable access',
    () async {
      when(prompt).thenAnswer((_) async => false);
      expect(await access.setEnabled(true, 'activate'), isFalse);
      when(prompt).thenThrow(PlatformException(code: 'LockedOut'));
      expect(await access.setEnabled(true, 'activate'), isFalse);
      final result = Completer<bool>();
      when(prompt).thenAnswer((_) => result.future);
      final pending = access.setEnabled(true, 'activate');
      when(() => user.uid).thenReturn('second');
      result.complete(true);
      expect(await pending, isFalse);
      expect(prefs.getKeys(), isEmpty);
    },
  );

  test('identifies available iOS and Android authenticators', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    when(
      local.getAvailableBiometrics,
    ).thenAnswer((_) async => [BiometricType.face]);
    expect(await access.method(), BiometricMethod.faceId);
    when(
      local.getAvailableBiometrics,
    ).thenAnswer((_) async => [BiometricType.fingerprint]);
    expect(await access.method(), BiometricMethod.touchId);
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(await access.method(), BiometricMethod.fingerprint);
    when(
      local.getAvailableBiometrics,
    ).thenAnswer((_) async => [BiometricType.strong]);
    expect(await access.method(), BiometricMethod.system);
    when(local.getAvailableBiometrics).thenAnswer((_) async => []);
    when(() => local.canCheckBiometrics).thenAnswer((_) async => true);
    expect(await access.method(), BiometricMethod.notEnrolled);
    when(() => local.canCheckBiometrics).thenAnswer((_) async => false);
    expect(await access.method(), BiometricMethod.unavailable);
    verifyNever(prompt);
  });
}
