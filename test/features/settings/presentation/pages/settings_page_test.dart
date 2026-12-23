import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:dt_tracker_ai/config/environment/environment.dart';
import 'package:dt_tracker_ai/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dt_tracker_ai/core/localization/locale_controller.dart';
import 'package:dt_tracker_ai/core/security/biometric_access.dart';
import 'package:dt_tracker_ai/core/theme/app_theme.dart';
import 'package:dt_tracker_ai/core/theme/theme_controller.dart';
import 'package:dt_tracker_ai/features/auth/domain/entities/user.dart';
import 'package:dt_tracker_ai/features/auth/domain/usecases/auth_state_changes.dart';
import 'package:dt_tracker_ai/features/auth/domain/usecases/delete_account.dart';
import 'package:dt_tracker_ai/features/auth/domain/usecases/delete_profile_image.dart';
import 'package:dt_tracker_ai/features/auth/domain/usecases/get_current_user.dart';
import 'package:dt_tracker_ai/features/auth/domain/usecases/send_password_reset.dart';
import 'package:dt_tracker_ai/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:dt_tracker_ai/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:dt_tracker_ai/features/auth/domain/usecases/sign_out.dart';
import 'package:dt_tracker_ai/features/auth/domain/usecases/sign_up_with_email.dart';
import 'package:dt_tracker_ai/features/auth/domain/usecases/update_user_profile.dart';
import 'package:dt_tracker_ai/features/auth/domain/usecases/update_user_settings.dart';
import 'package:dt_tracker_ai/features/auth/domain/usecases/upload_profile_image.dart';
import 'package:dt_tracker_ai/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:dt_tracker_ai/features/settings/presentation/pages/settings_page.dart';
import 'package:dt_tracker_ai/features/settings/presentation/pages/access_settings_page.dart';
import 'package:dt_tracker_ai/features/settings/presentation/pages/delete_account_page.dart';
import 'package:dt_tracker_ai/injection_container.dart';
import 'package:dt_tracker_ai/l10n/app_localizations.dart';

class _AuthSource extends Mock implements AuthRemoteDataSource {}

class _Biometrics extends Mock implements BiometricAccess {}

class _ActiveUser extends Mock implements fb.User {}

class _TokenResult extends Mock implements fb.IdTokenResult {}

class _ReauthResult extends Mock implements fb.UserCredential {}

class _MockSignInWithEmail extends Mock implements SignInWithEmail {}

class _MockSignInWithGoogle extends Mock implements SignInWithGoogle {}

class _MockSignUpWithEmail extends Mock implements SignUpWithEmail {}

class _MockSignOut extends Mock implements SignOut {}

class _MockDeleteAccount extends Mock implements DeleteAccount {}

class _MockGetCurrentUser extends Mock implements GetCurrentUser {}

class _MockSendPasswordReset extends Mock implements SendPasswordReset {}

class _MockAuthStateChanges extends Mock implements AuthStateChanges {}

class _MockUpdateUserProfile extends Mock implements UpdateUserProfile {}

class _MockUploadProfileImage extends Mock implements UploadProfileImage {}

class _MockDeleteProfileImage extends Mock implements DeleteProfileImage {}

class _MockUpdateUserSettings extends Mock implements UpdateUserSettings {}

class _TestAuthBloc extends AuthBloc {
  _TestAuthBloc(AuthState initialState)
    : super(
        signInWithEmail: _MockSignInWithEmail(),
        signInWithGoogle: _MockSignInWithGoogle(),
        signUpWithEmail: _MockSignUpWithEmail(),
        signOut: _MockSignOut(),
        deleteAccount: _MockDeleteAccount(),
        getCurrentUser: _MockGetCurrentUser(),
        sendPasswordReset: _MockSendPasswordReset(),
        authStateChanges: _MockAuthStateChanges(),
        updateUserProfile: _MockUpdateUserProfile(),
        uploadProfileImage: _MockUploadProfileImage(),
        deleteProfileImage: _MockDeleteProfileImage(),
        updateUserSettings: _MockUpdateUserSettings(),
      ) {
    emit(initialState);
  }

  final events = <AuthEvent>[];

  @override
  void add(AuthEvent event) {
    events.add(event);
  }

  void emitState(AuthState state) => emit(state);
}

void main() {
  late _TestAuthBloc bloc;

  final user = UserEntity(
    id: 'uid-123',
    email: 'user@example.com',
    createdAt: DateTime(2026),
    settings: const UserSettings(),
  );

  setUp(() async {
    await sl.reset();
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    sl.registerSingleton<LocaleController>(LocaleController(preferences));
    sl.registerSingleton<ThemeController>(ThemeController(preferences));
    final biometrics = _Biometrics();
    when(() => biometrics.enabled).thenReturn(false);
    when(biometrics.method).thenAnswer((_) async => BiometricMethod.faceId);
    sl.registerSingleton<BiometricAccess>(biometrics);

    bloc = _TestAuthBloc(AuthState.initial());
  });

  tearDown(() async {
    await bloc.close();
    await sl.reset();
  });

  Future<void> pumpSettings(WidgetTester tester, AuthState initialState) async {
    bloc.emitState(initialState);
    final router = GoRouter(
      initialLocation: '/settings',
      routes: [
        GoRoute(
          path: '/home/settings/biometrics',
          builder: (_, _) => const AccessSettingsPage.biometrics(),
        ),
        GoRoute(
          path: '/home/settings/sessions',
          builder: (_, _) => const AccessSettingsPage.sessions(),
        ),
        GoRoute(
          path: '/home/settings/delete-account',
          builder: (_, _) => BlocProvider<AuthBloc>.value(
            value: bloc,
            child: const DeleteAccountPage(),
          ),
        ),
        GoRoute(
          path: '/settings',
          builder: (_, _) => BlocProvider<AuthBloc>.value(
            value: bloc,
            child: const SettingsPage(),
          ),
        ),
        GoRoute(
          path: '/login',
          builder: (_, _) => const Scaffold(body: Text('Login page')),
        ),
        GoRoute(
          path: '/home/friends',
          builder: (_, _) => const Scaffold(body: Text('Friends page')),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pump();
    if (!initialState.accountDeletionInProgress) {
      await tester.pumpAndSettle();
    }
  }

  Finder deleteAccountTile() => find.widgetWithText(ListTile, 'Delete account');

  testWidgets('security settings offer optional Face ID', (tester) async {
    final access = sl<BiometricAccess>();
    when(() => access.setEnabled(true, any())).thenAnswer((_) async => true);
    await pumpSettings(tester, AuthState.authenticated(user));
    expect(find.byType(SwitchListTile), findsNothing);
    await tester.scrollUntilVisible(find.text('Biometric access'), 250);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Biometric access'));
    await tester.pumpAndSettle();
    verifyNever(() => access.setEnabled(true, any()));
    expect(find.byType(SwitchListTile), findsOneWidget);
    await tester.tap(find.text('Face ID'));
    await tester.pump();
    verify(() => access.setEnabled(true, any())).called(1);
  });

  testWidgets('account opens a separate explanation before sign-out', (
    tester,
  ) async {
    await pumpSettings(tester, AuthState.authenticated(user));
    final option = find.text('Sign out on all devices');
    expect(
      tester.getTopLeft(option).dy,
      lessThan(tester.getTopLeft(deleteAccountTile()).dy),
    );
    await tester.tap(option);
    await tester.pumpAndSettle();
    expect(find.textContaining('lost a device'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Sign out on all devices'),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
    expect(bloc.events, isEmpty);
  });

  testWidgets('shows account deletion for an authenticated user', (
    tester,
  ) async {
    await pumpSettings(tester, AuthState.authenticated(user));

    expect(deleteAccountTile(), findsOneWidget);
  });

  testWidgets('renders profile and all settings sections for long user data', (
    tester,
  ) async {
    final longUser = user.copyWith(
      displayName: 'Alexandria Montgomery-Rutherford Longname',
      email: 'alexandria.montgomery-rutherford@example-domain.test',
    );
    await pumpSettings(tester, AuthState.authenticated(longUser));

    expect(
      find.text('Alexandria Montgomery-Rutherford Longname'),
      findsOneWidget,
    );
    expect(
      find.text('alexandria.montgomery-rutherford@example-domain.test'),
      findsOneWidget,
    );
    expect(find.text('Account'), findsOneWidget);

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -360));
    await tester.pumpAndSettle();
    expect(find.text('Security'), findsOneWidget);
    expect(find.text('Social'), findsOneWidget);

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
    await tester.pumpAndSettle();

    expect(find.text('App'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sign out keeps its confirmation flow', (tester) async {
    await pumpSettings(tester, AuthState.authenticated(user));

    await tester.scrollUntilVisible(find.text('Sign out'), 300);
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Are you sure you want to sign out?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(bloc.events, isEmpty);
  });

  testWidgets('shows Social and reuses the Friends route', (tester) async {
    await pumpSettings(tester, AuthState.authenticated(user));

    await tester.scrollUntilVisible(find.text('Friends'), 300);
    expect(find.text('Social'), findsOneWidget);
    expect(find.text('Manage friends and friend requests.'), findsOneWidget);
    await tester.tap(find.text('Friends'));
    await tester.pumpAndSettle();

    expect(find.text('Friends page'), findsOneWidget);
  });

  testWidgets(
    'opens the dedicated deletion page and cancel does not send an event',
    (tester) async {
      await pumpSettings(tester, AuthState.authenticated(user));

      await tester.tap(deleteAccountTile());
      await tester.pumpAndSettle();
      expect(
        find.text('What happens when you delete your account?'),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Delete account'));
      await tester.pumpAndSettle();
      expect(find.text('Delete account?'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Delete account?'), findsNothing);
      expect(bloc.events, isEmpty);
    },
  );

  testWidgets(
    'deletion requires reauthentication before dispatching a single event',
    (tester) async {
      final source = _AuthSource();
      final current = _ActiveUser();
      final token = _TokenResult();
      sl.registerSingleton<AuthRemoteDataSource>(source);
      registerFallbackValue(
        fb.EmailAuthProvider.credential(email: user.email, password: 'fixture'),
      );
      when(() => source.getCurrentUser()).thenReturn(current);
      when(() => current.email).thenReturn(user.email);
      when(() => current.uid).thenReturn(user.id);
      when(
        () => current.tenantId,
      ).thenReturn(EnvironmentConfig.firebaseAuthTenantId);
      when(() => current.getIdTokenResult()).thenAnswer((_) async => token);
      when(() => token.signInProvider).thenReturn('password');
      when(
        () => current.reauthenticateWithCredential(any()),
      ).thenAnswer((_) async => _ReauthResult());
      when(() => current.getIdToken(true)).thenAnswer((_) async => 'refreshed');
      await pumpSettings(tester, AuthState.authenticated(user));

      await tester.tap(deleteAccountTile());
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete account'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FilledButton, 'Delete account').last,
      );
      await tester.pumpAndSettle();

      expect(bloc.events, isEmpty);
      expect(find.byType(TextField), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'test-password');
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(FilledButton),
        ),
      );
      await tester.pumpAndSettle();
      verify(() => current.reauthenticateWithCredential(any())).called(1);
      verify(() => current.getIdToken(true)).called(1);
      expect(bloc.events, hasLength(1));
      expect(bloc.events.single, isA<AccountDeletionRequested>());
    },
  );

  testWidgets('disables account deletion while auth is loading', (
    tester,
  ) async {
    await pumpSettings(
      tester,
      AuthState(status: AuthStatus.loading, user: user),
    );

    await tester.tap(deleteAccountTile());
    await tester.pumpAndSettle();
    expect(find.text('Delete account?'), findsNothing);
    expect(bloc.events, isEmpty);
  });

  testWidgets('shows account deletion progress on the dedicated page', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/home/settings/delete-account',
      routes: [
        GoRoute(
          path: '/home/settings/delete-account',
          builder: (_, _) => BlocProvider<AuthBloc>.value(
            value: bloc,
            child: const DeleteAccountPage(),
          ),
        ),
      ],
    );
    bloc.emitState(
      AuthState(
        status: AuthStatus.loading,
        user: user,
        accountDeletionInProgress: true,
      ),
    );
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Deleting account...'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Delete account'),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('error preserves settings and user without navigating to login', (
    tester,
  ) async {
    await pumpSettings(tester, AuthState.authenticated(user));

    bloc.emitState(AuthState.error('Deletion failed', user: user));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('user@example.com'), findsOneWidget);
    expect(find.text('Deletion failed'), findsOneWidget);
    expect(find.text('Login page'), findsNothing);
  });

  testWidgets('unauthenticated state navigates to login', (tester) async {
    await pumpSettings(tester, AuthState.authenticated(user));

    bloc.emitState(AuthState.unauthenticated());
    await tester.pumpAndSettle();

    expect(find.text('Login page'), findsOneWidget);
  });
}
