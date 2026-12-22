import '../../../core/constants/route_constants.dart';
import '../../../core/security/tracker_security_service.dart';

/// Only the account PIN determines the route after onboarding.
Future<String> resolvePostAuthRoute(TrackerSecurityService security) async {
  return await security.hasPin().timeout(const Duration(seconds: 15))
      ? RouteConstants.home
      : RouteConstants.setupSecurityPin;
}
