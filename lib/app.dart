import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/security/session_guard.dart';
import 'core/security/biometric_access.dart';
import 'core/security/tracker_security_service.dart';
import 'dart:async';

import 'config/router/app_router.dart';
import 'core/constants/route_constants.dart';
import 'core/localization/locale_controller.dart';
import 'core/notifications/notification_payload.dart';
import 'core/notifications/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'core/widgets/environment_banner.dart';
import 'injection_container.dart';
import 'l10n/app_localizations.dart';

/// Main application widget
class DTTrackerApp extends StatefulWidget {
  const DTTrackerApp({
    super.key,
    required this.localeController,
    required this.themeController,
  });

  final LocaleController localeController;
  final ThemeController themeController;

  @override
  State<DTTrackerApp> createState() => _DTTrackerAppState();
}

class _DTTrackerAppState extends State<DTTrackerApp> {
  StreamSubscription<NotificationPayload>? _notificationSubscription;

  @override
  void initState() {
    super.initState();
    final notifications = sl<NotificationService>();
    _notificationSubscription = notifications.notificationActions.listen((
      payload,
    ) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || sl<FirebaseAuth>().currentUser == null) return;
        AppRouter.router.go(
          payload.isSocialEvent
              ? RouteConstants.friends
              : RouteConstants.alerts,
        );
      });
    });
    notifications.initialize();
  }

  @override
  void dispose() {
    _notificationSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.localeController,
        widget.themeController,
      ]),
      builder: (context, child) => MaterialApp.router(
        onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
        locale: widget.localeController.locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: widget.themeController.themeMode,
        routerConfig: AppRouter.router,
        builder: (context, child) {
          return EnvironmentBanner(
            child: SessionGuard(
              biometrics: sl<BiometricAccess>(),
              auth: sl<FirebaseAuth>(),
              security: sl<TrackerSecurityService>(),
              prefs: sl<SharedPreferences>(),
              onSignOut: () => AppRouter.router.go(RouteConstants.login),
              child: child ?? const SizedBox.shrink(),
            ),
          );
        },
      ),
    );
  }
}
