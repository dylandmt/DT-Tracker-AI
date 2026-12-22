import 'package:biometric_signature/biometric_signature.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:dt_tracker_ai/config/environment/environment.dart';
import 'package:dt_tracker_ai/core/constants/route_constants.dart';
import 'package:dt_tracker_ai/core/security/biometric_access.dart';
import 'package:dt_tracker_ai/core/security/biometric_login.dart';
import 'package:dt_tracker_ai/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:dt_tracker_ai/features/auth/presentation/pages/login_page.dart';
import 'package:dt_tracker_ai/injection_container.dart';
import 'package:dt_tracker_ai/l10n/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

class _Credential extends Mock implements UserCredential {}

class _Keys extends Mock implements BiometricSignature {}

class _Api extends Mock implements BiometricApi {}

class _Access extends Mock implements BiometricAccess {}

class _Login extends Mock implements BiometricLogin {}

class _Bloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  final tenant = EnvironmentConfig.firebaseAuthTenantId!;
  late _Auth auth;
  late _User user;
  late _Api api;
  late _Keys keys;
  late SharedPreferences prefs;
  late BiometricLogin login;
  late String id;
  final nonce = 'a' * 64;

  setUpAll(() {
    registerFallbackValue(CreateKeysConfig());
    registerFallbackValue(CreateSignatureConfig());
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    auth = _Auth();
    user = _User();
    keys = _Keys();
    api = _Api();
    login = BiometricLogin(auth, prefs, keys, api);
    when(() => auth.tenantId).thenReturn(tenant);
    when(() => auth.currentUser).thenReturn(user);
    when(() => user.tenantId).thenReturn(tenant);
    when(() => user.uid).thenReturn('alice');
    when(() => user.getIdToken(true)).thenAnswer((_) async => 'session');
    when(
      () => keys.createKeys(
        keyAlias: any(named: 'keyAlias'),
        config: any(named: 'config'),
      ),
    ).thenAnswer((i) async {
      final config = i.namedArguments[#config] as CreateKeysConfig;
      expect(config.requireAuthentication, isTrue);
      expect(config.useDeviceCredentials, isFalse);
      expect(config.setInvalidatedByBiometricEnrollment, isTrue);
      id = (i.namedArguments[#keyAlias] as String).substring(
        'dt-login-'.length,
      );
      return KeyCreationResult(publicKey: 'public');
    });
    when(
      () => keys.createSignature(
        keyAlias: any(named: 'keyAlias'),
        payload: any(named: 'payload'),
        promptMessage: any(named: 'promptMessage'),
        config: any(named: 'config'),
      ),
    ).thenAnswer((i) async {
      expect(
        i.namedArguments[#payload],
        anyOf(
          'dt-register-v1:$tenant:alice:$id',
          'dt-login-v1:$tenant:$id:$nonce',
        ),
      );
      return SignatureResult(signature: 'proof');
    });
    when(
      () => keys.deleteKeys(keyAlias: any(named: 'keyAlias')),
    ).thenAnswer((_) async => true);
    when(
      () => keys.getKeyInfo(
        keyAlias: any(named: 'keyAlias'),
        checkValidity: true,
      ),
    ).thenAnswer((_) async => KeyInfo(exists: true, isValid: true));
    when(
      () => api.post('register', any(), bearer: 'session'),
    ).thenAnswer((_) async => {});
    when(
      () => api.post('challenge', any()),
    ).thenAnswer((_) async => {'nonce': nonce});
    when(
      () => api.post('login', any()),
    ).thenAnswer((_) async => {'token': 'temporary'});
  });

  test(
    'registration survives sign-out and a new session uses a signed challenge',
    () async {
      expect(await login.enroll('register'), isTrue);
      expect(login.registered, isTrue);
      when(() => auth.currentUser).thenReturn(null);
      final next = BiometricLogin(auth, prefs, keys, api);
      expect(await next.available(), isTrue);
      final result = _Credential();
      when(() => result.user).thenReturn(user);
      when(
        () => auth.signInWithCustomToken('temporary'),
      ).thenAnswer((_) async => result);
      expect(await next.signIn('login'), isTrue);
      verify(
        () => api.post('login', {'id': id, 'signature': 'proof'}),
      ).called(1);
      expect(prefs.getKeys().map(prefs.get), everyElement(id));
      when(() => auth.currentUser).thenReturn(user);
      when(
        () => api.post('remove', any(), bearer: 'session'),
      ).thenAnswer((_) async => {});
      await next.disable();
      expect(prefs.getKeys(), isEmpty);
      verify(() => keys.deleteKeys(keyAlias: 'dt-login-$id')).called(1);
    },
  );

  test('revocation clears registration and does not open a session', () async {
    await login.enroll('register');
    when(() => auth.currentUser).thenReturn(null);
    when(() => api.post('login', any())).thenThrow(const CredentialRevoked());
    await expectLater(login.signIn('login'), throwsA(isA<CredentialRevoked>()));
    expect(await login.available(), isFalse);
    verifyNever(() => auth.signInWithCustomToken(any()));
  });

  test(
    'switching accounts only offers login for the last active account',
    () async {
      await login.enroll('register');
      when(() => user.uid).thenReturn('bob');
      await login.selectAccount(user);
      when(() => auth.currentUser).thenReturn(null);
      expect(await login.available(), isFalse);
      when(() => user.uid).thenReturn('alice');
      when(() => auth.currentUser).thenReturn(user);
      await login.selectAccount(user);
      when(() => auth.currentUser).thenReturn(null);
      expect(await login.available(), isTrue);
    },
  );

  test(
    'failed enrollment removes the new key and never advertises sign-in',
    () async {
      when(
        () => api.post('register', any(), bearer: 'session'),
      ).thenThrow(StateError('offline'));
      await expectLater(login.enroll('register'), throwsStateError);
      verify(() => keys.deleteKeys(keyAlias: 'dt-login-$id')).called(1);
      expect(prefs.getKeys(), isEmpty);
    },
  );

  for (final registered in [true, false]) {
    testWidgets('login biometric option follows registration=$registered', (
      tester,
    ) async {
      final device = _Login();
      final access = _Access();
      final bloc = _Bloc();
      whenListen(
        bloc,
        const Stream<AuthState>.empty(),
        initialState: AuthState.initial(),
      );
      when(device.available).thenAnswer((_) async => registered);
      when(access.method).thenAnswer((_) async => BiometricMethod.faceId);
      when(() => device.signIn(any())).thenAnswer((_) async => true);
      sl.registerSingleton<BiometricLogin>(device);
      sl.registerSingleton<BiometricAccess>(access);
      addTearDown(sl.reset);
      final router = GoRouter(
        initialLocation: RouteConstants.login,
        routes: [
          GoRoute(
            path: RouteConstants.login,
            builder: (_, _) => BlocProvider<AuthBloc>.value(
              value: bloc,
              child: const LoginPage(),
            ),
          ),
          GoRoute(
            path: RouteConstants.splash,
            builder: (_, _) => const Text('Checking account'),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      );
      await tester.pumpAndSettle();
      final button = find.text('Sign in with Face ID');
      expect(button, registered ? findsOneWidget : findsNothing);
      verifyNever(() => device.signIn(any()));
      if (registered) {
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(find.text('Checking account'), findsOneWidget);
      }
    });
  }
}
