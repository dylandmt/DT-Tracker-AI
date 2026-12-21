import 'package:dt_tracker_ai/config/environment/environment.dart';
import 'package:dt_tracker_ai/core/security/recent_auth.dart';
import 'package:dt_tracker_ai/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:dt_tracker_ai/injection_container.dart';
import 'package:dt_tracker_ai/l10n/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Source extends Mock implements AuthRemoteDataSource {}

class _User extends Mock implements User {}

class _Token extends Mock implements IdTokenResult {}

class _Result extends Mock implements UserCredential {}

void main() {
  late _User user;
  setUp(() {
    user = _User();
    when(() => user.uid).thenReturn('owner');
    when(
      () => user.tenantId,
    ).thenReturn(EnvironmentConfig.firebaseAuthTenantId);
    when(() => user.getIdToken()).thenAnswer((_) async => 'test-only');
  });

  test('auth freshness rejects stale, future and missing times', () {
    final now = DateTime.utc(2026);
    expect(needsAuthentication(now, now), isFalse);
    expect(
      needsAuthentication(now.subtract(const Duration(seconds: 270)), now),
      isTrue,
    );
    expect(
      needsAuthentication(now.add(const Duration(seconds: 1)), now),
      isTrue,
    );
    expect(needsAuthentication(null, now), isTrue);
  });

  for (final google in [false, true]) {
    testWidgets(
      google
          ? 'Google reauth refreshes the token'
          : 'password confirmation can be cancelled',
      (tester) async {
        final source = _Source();
        sl.registerSingleton<AuthRemoteDataSource>(source);
        addTearDown(() => sl.reset());
        final info = _Token();
        when(() => source.getCurrentUser()).thenReturn(user);
        when(() => user.getIdTokenResult()).thenAnswer((_) async => info);
        when(
          () => info.signInProvider,
        ).thenReturn(google ? 'google.com' : 'password');
        final credential = GoogleAuthProvider.credential(idToken: 'local-test');
        when(
          () => source.googleCredential(),
        ).thenAnswer((_) async => credential);
        when(
          () => user.reauthenticateWithCredential(credential),
        ).thenAnswer((_) async => _Result());
        when(() => user.getIdToken(true)).thenAnswer((_) async => 'fresh');
        bool? result;
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('es'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () async {
                    result = await ensureRecentAuth(context, force: true);
                  },
                  child: const Text('start'),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('start'));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.byType(TextField), google ? findsNothing : findsOneWidget);
        await tester.tap(
          find.text(google ? 'Continuar con Google' : 'Cancelar'),
        );
        await tester.pumpAndSettle();
        expect(result, google);
        if (google) {
          verify(() => user.getIdToken(true)).called(1);
        } else {
          verifyNever(() => user.getIdToken(true));
        }
      },
    );
  }
}
