import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../core/onboarding/onboarding_controller.dart';
import '../../../../core/security/tracker_security_service.dart';
import '../../../../core/utils/extensions.dart';
import '../../utils/permission_gate.dart';
import '../../../../injection_container.dart';
import '../bloc/auth_bloc.dart';

/// Splash screen that checks authentication status
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) async {
        if (state.isAuthenticated) {
          final user = state.user!;
          if (!sl<OnboardingController>().hasCompletedGeneral(user.id)) {
            context.go('${RouteConstants.onboarding}?userId=${user.id}');
            return;
          }
          try {
            final target = await resolvePostAuthRoute(
              sl<TrackerSecurityService>(),
            );
            if (context.mounted) context.go(target);
          } catch (_) {
            // Setup allows retrying the PIN lookup without granting permissions.
            if (context.mounted) context.go(RouteConstants.setup);
          }
        } else if (state.isUnauthenticated) {
          context.go(RouteConstants.login);
        }
      },
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                isDark
                    ? 'assets/images/dt_tracker_logo_dark.png'
                    : 'assets/images/dt_tracker_logo_light.png',
                width: 144,
                height: 144,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 24),
              Text(
                AppConstants.appName,
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.realTimeGpsTracking,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 48),
              const CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}
