/// Route path constants for navigation
class RouteConstants {
  RouteConstants._();

  // Auth Routes
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String setup = '/setup';
  static const String setupSecurityPin = '/setup/security-pin';
  static const String onboarding = '/onboarding';

  // Main Routes (with bottom nav)
  static const String home = '/home';
  static const String homeDashboard = '/home/dashboard';
  static const String homeVehicles = '/home/vehicles';
  static const String homeMap = '/home/map';
  static const String homeFriends = '/home/friends';
  static const String homeTrips = '/home/trips';
  static const String homeSettings = '/home/settings';

  // Vehicle Routes (nested under home)
  static const String vehicleAdd = '/home/vehicles/add';
  static const String vehicleDetail = '/home/vehicles/:id';
  static const String vehicleEdit = '/home/vehicles/:id/edit';
  static const String vehicleLinkTracker = '/home/vehicles/:id/link-tracker';

  // Legacy route aliases (for backwards compatibility)
  static const String vehicles = '/home/vehicles';
  static const String map = '/home/map';

  // Geofence Routes
  static const String geofences = '/geofences';
  static const String geofenceAdd = '/geofences/add';
  static const String geofenceEdit = '/geofences/:id/edit';

  // Alert Routes
  static const String alerts = '/alerts';
  static const String alertDetail = '/alerts/:id';

  // Settings Routes
  static const String settings = '/settings';
  static const String profile = '/home/settings/profile';
  static const String sessions = '/home/settings/sessions';
  static const String biometrics = '/home/settings/biometrics';
  static const String securityPin = '/home/settings/security-pin';
  static const String alertsSettings = '/home/settings/alerts';
  static const String deleteAccount = '/home/settings/delete-account';
  static const String friends = homeFriends;
  static const String shareLocation = '/share-location';
  static const String statistics = '/statistics';
  static const String dailyStatistics = '/statistics/daily';

  // Route Names
  static const String splashName = 'splash';
  static const String loginName = 'login';
  static const String registerName = 'register';
  static const String forgotPasswordName = 'forgotPassword';
  static const String setupName = 'setup';
  static const String setupSecurityPinName = 'setupSecurityPin';
  static const String onboardingName = 'onboarding';
  static const String homeName = 'home';
  static const String homeDashboardName = 'homeDashboard';
  static const String homeVehiclesName = 'homeVehicles';
  static const String homeMapName = 'homeMap';
  static const String homeFriendsName = 'homeFriends';
  static const String homeTripsName = 'homeTrips';
  static const String homeSettingsName = 'homeSettings';
  static const String vehiclesName = 'vehicles';
  static const String vehicleDetailName = 'vehicleDetail';
  static const String vehicleAddName = 'vehicleAdd';
  static const String vehicleEditName = 'vehicleEdit';
  static const String vehicleLinkTrackerName = 'vehicleLinkTracker';
  static const String mapName = 'map';
  static const String geofencesName = 'geofences';
  static const String geofenceAddName = 'geofenceAdd';
  static const String geofenceEditName = 'geofenceEdit';
  static const String alertsName = 'alerts';
  static const String alertDetailName = 'alertDetail';
  static const String settingsName = 'settings';
  static const String profileName = 'profile';
  static const String securityPinName = 'securityPin';
  static const String alertsSettingsName = 'alertsSettings';
  static const String deleteAccountName = 'deleteAccount';
  static const String friendsName = 'friends';
  static const String shareLocationName = 'shareLocation';
  static const String statisticsName = 'statistics';
  static const String dailyStatisticsName = 'dailyStatistics';
}
