// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'DT Tracker';

  @override
  String get signOutEverywhere => 'Sign out on all devices';

  @override
  String get sessionSummary => 'End all sessions, including this one.';

  @override
  String get sessionInfo =>
      'Use this option if you lost a device or suspect someone else is using your account. After you confirm your identity, you’ll need to sign in again on every device, including this one. Your account and vehicles will be kept.';

  @override
  String get sessionError => 'Could not confirm sign-out. Try again.';

  @override
  String get bioSummary =>
      'Manage biometric sign-in and unlock on this device.';

  @override
  String get bioInfo =>
      'This setting applies only to this device. You can turn it off here at any time and continue signing in with your usual method.';

  @override
  String get markEventsRead => 'Mark all as read';

  @override
  String get eventDate => 'Filter by date';

  @override
  String get clearEventResults => 'Clear results';

  @override
  String get deleteEvent => 'Delete alert';

  @override
  String get deleteEventWarning =>
      'These alerts will be permanently deleted from your account on all devices. This cannot be undone.';

  @override
  String get deleteEventConfirm => 'Delete permanently';

  @override
  String get deleteEventFailed =>
      'Some alerts may remain. Close and review the list.';

  @override
  String get eventStatus => 'Status';

  @override
  String get eventType => 'Event type';

  @override
  String get allEventStatuses => 'All statuses';

  @override
  String get activeEvents => 'Active';

  @override
  String get unreadEvents => 'Unread';

  @override
  String get readEvents => 'Read';

  @override
  String get archivedEvents => 'Archived';

  @override
  String get allEventTypes => 'All types';

  @override
  String get restoreEvent => 'Restore';

  @override
  String get clearEventFilters => 'Clear filters';

  @override
  String get noMatchingEvents => 'No events match these filters';

  @override
  String get eventDetails => 'View details';

  @override
  String get noEventDetails => 'No additional details';

  @override
  String get unreadEvent => 'Unread';

  @override
  String get eventsError => 'Could not load events. Try again.';

  @override
  String get eventUpdateError => 'Could not update events. Try again.';

  @override
  String get bioAccess => 'Biometric access';

  @override
  String get bioFace => 'Face recognition';

  @override
  String get bioFinger => 'Fingerprint';

  @override
  String get bioSetup =>
      'Use biometrics to sign in and unlock after 15 minutes of inactivity. Anyone with biometrics registered on this device can access your account.';

  @override
  String get bioRegisterLogin => 'Finish setting up biometric sign-in';

  @override
  String get bioLogin => 'Sign in with biometrics';

  @override
  String get bioLoginFaceId => 'Sign in with Face ID';

  @override
  String get bioLoginTouchId => 'Sign in with Touch ID';

  @override
  String get bioLoginFinger => 'Sign in with fingerprint';

  @override
  String get bioLoginReason => 'Verify your identity to sign in to DT Tracker.';

  @override
  String get bioLoginFailed =>
      'Could not sign in with biometrics. Try again or use email or Google.';

  @override
  String get bioLoginRevoked =>
      'Sign in with email or Google and register biometrics again in Settings.';

  @override
  String get bioEnrollFirst =>
      'Set up a fingerprint or face in your device settings to enable this option.';

  @override
  String get bioUnavailable => 'Biometrics are unavailable on this device.';

  @override
  String get bioActivateReason =>
      'Verify your identity to enable biometric access to DT Tracker.';

  @override
  String get bioChangeFailed =>
      'Could not change biometric access. Please try again.';

  @override
  String get bioWarning =>
      'Your session will lock after 15 minutes of inactivity.';

  @override
  String get bioLocked => 'Session locked due to inactivity';

  @override
  String get bioUnlock => 'Unlock with biometrics';

  @override
  String get bioUnlockReason => 'Verify your identity to return to DT Tracker.';

  @override
  String get bioFailed =>
      'Could not verify your identity. Try again or sign out to log in with your account.';

  @override
  String get bioOffline =>
      'Could not verify your session. Check your connection and unlock again.';

  @override
  String get all => 'All';

  @override
  String get settings => 'Settings';

  @override
  String get social => 'Social';

  @override
  String get socialSettingsSubtitle =>
      'Connect and stay close to your friends.';

  @override
  String get manageFriends => 'Manage friends and friend requests.';

  @override
  String get settingsSubtitle =>
      'Manage your account, security and app preferences.';

  @override
  String get accountSettingsSubtitle =>
      'Manage your personal information and account.';

  @override
  String get securitySettingsSubtitle =>
      'Keep your account and devices secure.';

  @override
  String get appSettingsSubtitle => 'Customize your app experience.';

  @override
  String get versionLabel => 'Version';

  @override
  String get account => 'Account';

  @override
  String get tracking => 'Tracking';

  @override
  String get app => 'App';

  @override
  String get language => 'Language';

  @override
  String get languageSubtitle => 'Choose the app language';

  @override
  String get systemDefault => 'System default';

  @override
  String get english => 'English';

  @override
  String get spanish => 'Spanish';

  @override
  String get profile => 'Profile';

  @override
  String get editProfileInformation => 'Edit your profile information';

  @override
  String get trackerEvents => 'Tracker events';

  @override
  String get viewTrackerActivity => 'View geofence and tracker activity';

  @override
  String get speedAlerts => 'Speed alerts';

  @override
  String get configureSpeedAlerts => 'Configure speed limit alerts';

  @override
  String get speedAlertsComingSoon => 'Speed alerts coming soon';

  @override
  String get geofenceAlerts => 'Geofence alerts';

  @override
  String get geofenceAlertsDescription =>
      'Create events when vehicles enter or exit zones';

  @override
  String get emailAlerts => 'Email alerts';

  @override
  String get emailAlertsDescription =>
      'Receive tracker and geofence alerts by email';

  @override
  String get geofences => 'Geofences';

  @override
  String get manageGeofenceZones => 'Manage geofence zones';

  @override
  String get about => 'About';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyPolicyDescription => 'See how DT Tracker handles your data';

  @override
  String get privacyPolicyOpenFailed => 'Could not open the privacy policy.';

  @override
  String get helpAndSupport => 'Help & Support';

  @override
  String get getHelpWithApp => 'Get help with the app';

  @override
  String get helpComingSoon => 'Help & Support coming soon';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutConfirmation => 'Are you sure you want to sign out?';

  @override
  String get cancel => 'Cancel';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountDescription =>
      'Review the permanent consequences before deleting';

  @override
  String get deleteAccountConfirmationTitle => 'Delete account?';

  @override
  String get deleteAccountConfirmation =>
      'This action is permanent and cannot be undone. Your DT Tracker account will be removed.';

  @override
  String get deleteAccountIntro =>
      'Deleting your DT Tracker account is permanent. Please review what will happen before continuing.';

  @override
  String get deleteAccountConsequencesTitle =>
      'What happens when you delete your account?';

  @override
  String get deleteAccountAccessConsequence =>
      'Your account will no longer be accessible and you will lose access to DT Tracker with it.';

  @override
  String get deleteAccountServerConsequence =>
      'The server will permanently process the deletion of your account.';

  @override
  String get deleteAccountIrreversibleConsequence =>
      'This action cannot be undone.';

  @override
  String get statistics => 'Statistics';

  @override
  String get day => 'Day';

  @override
  String get week => 'Week';

  @override
  String get vehicle => 'Vehicle';

  @override
  String get statisticsLoadError => 'Unable to load statistics.';

  @override
  String get vehicleWithoutTrackerStatistics =>
      'This vehicle does not have a linked tracker.';

  @override
  String get addVehicleForStatistics => 'Add a vehicle to view statistics.';

  @override
  String get kmDriven => 'KM DRIVEN';

  @override
  String get totalDistance => 'Total distance';

  @override
  String get dailyAverage => 'Daily average';

  @override
  String get averageSpeed => 'Average speed';

  @override
  String get maximumSpeed => 'Maximum speed';

  @override
  String get movingTime => 'Moving time';

  @override
  String get retry => 'Retry';

  @override
  String get selectUpToSevenDays => 'Select up to 7 days';

  @override
  String get statisticsRangeMaximum => 'The maximum range is 7 days.';

  @override
  String get speedDuringDay => 'Speed during the day';

  @override
  String get noSpeedRecords => 'No speed records.';

  @override
  String get deletingAccount => 'Deleting account...';

  @override
  String get user => 'User';

  @override
  String get aboutDescription =>
      'Real-time GPS vehicle tracking app with geofencing and alerts.';

  @override
  String get vehicles => 'Vehicles';

  @override
  String get map => 'Map';

  @override
  String get myVehicles => 'My Vehicles';

  @override
  String get myVehiclesSubtitle => 'Manage your vehicles and linked trackers';

  @override
  String get searchVehicles => 'Search vehicles';

  @override
  String get addVehicle => 'Add Vehicle';

  @override
  String get addVehicleSubtitle => 'Add the essential details for your vehicle';

  @override
  String get editVehicleSubtitle => 'Keep your vehicle information up to date';

  @override
  String get vehicleDeleted => 'Vehicle deleted successfully';

  @override
  String get events => 'Events';

  @override
  String get noTrackerEvents => 'No tracker events yet';

  @override
  String get archiveEvent => 'Archive event';

  @override
  String get total => 'Total';

  @override
  String get online => 'Online';

  @override
  String get moving => 'Moving';

  @override
  String get dateFormat => 'MMM d, y';

  @override
  String get dateTimeFormat => 'MMM d, y HH:mm';

  @override
  String get justNow => 'Just now';

  @override
  String get vehicleImmobilized => 'Vehicle immobilized';

  @override
  String get vehicleActive => 'Vehicle active';

  @override
  String get activateVehicle => 'Activate vehicle';

  @override
  String get immobilizeVehicle => 'Immobilize vehicle';

  @override
  String get confirmingVehicleState => 'Confirming vehicle state change...';

  @override
  String get vehicleStateConfirmed => 'Vehicle state confirmed';

  @override
  String get enterPinToImmobilizeVehicle =>
      'Enter your PIN to immobilize the vehicle.';

  @override
  String get enterPinToActivateVehicle =>
      'Enter your PIN to activate the vehicle.';

  @override
  String get unableToChangeVehicleState => 'Unable to change vehicle state';

  @override
  String get subscriptionActive => 'Active';

  @override
  String get subscriptionExpiring => 'Expiring soon';

  @override
  String get subscriptionPending => 'Pending';

  @override
  String get subscriptionGrace => 'Grace period';

  @override
  String get subscriptionExpired => 'Expired';

  @override
  String get subscriptionSuspended => 'Suspended';

  @override
  String get subscriptionBlocked => 'Blocked';

  @override
  String get subscriptionUnknown => 'Subscription details unavailable';

  @override
  String subscriptionPeriod(Object fromDate, Object toDate) {
    return 'Valid from $fromDate to $toDate';
  }

  @override
  String subscriptionGraceEnd(Object date) {
    return 'Grace period ends $date';
  }

  @override
  String subscriptionRemaining(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get subscriptionToday => 'Less than a day left';

  @override
  String get vehiclePlan => 'Plan';

  @override
  String get planEssential => 'Essential';

  @override
  String get planProtect => 'Protect';

  @override
  String get planTotal => 'Total';

  @override
  String geofenceLimitReached(String vehicleName, int limit) {
    return '$vehicleName has reached its limit of $limit geofences.';
  }

  @override
  String timeAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String timeAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String timeAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String timeAgoMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months ago',
      one: '1 month ago',
    );
    return '$_temp0';
  }

  @override
  String timeAgoYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years ago',
      one: '1 year ago',
    );
    return '$_temp0';
  }

  @override
  String speedKilometersPerHour(String speed) {
    return '$speed km/h';
  }

  @override
  String distanceKilometers(String distance) {
    return '$distance km';
  }

  @override
  String distanceMeters(String distance) {
    return '$distance m';
  }

  @override
  String get speed => 'Speed';

  @override
  String get trackerResting => 'Likely resting';

  @override
  String get trackerDelayed => 'Signal delayed';

  @override
  String get trackerAuthentication => 'Last authentication';

  @override
  String get trackerHeartbeat => 'Last heartbeat';

  @override
  String get trackerContact => 'Last contact';

  @override
  String get trackerPosition => 'Last location';

  @override
  String get trackerExternalVolts => 'External power';

  @override
  String get trackerSatellites => 'Satellites';

  @override
  String get trackerGsm => 'Cellular signal';

  @override
  String get trackerMileageKm => 'Tracker distance';

  @override
  String get trackerAltitudeMeters => 'Altitude';

  @override
  String get trackerHeadingDegrees => 'Heading';

  @override
  String get battery => 'Battery';

  @override
  String get updated => 'Updated';

  @override
  String get history => 'History';

  @override
  String get navigate => 'Navigate';

  @override
  String get idle => 'Idle';

  @override
  String get offline => 'Offline';

  @override
  String vehicleSummary(int total, int online) {
    return '$total total - $online online';
  }

  @override
  String get noVehiclesWithTrackers => 'No vehicles with trackers';

  @override
  String get noTripDataForDate => 'No trip data for this date';

  @override
  String get locationServicesEnabled => 'Location services enabled';

  @override
  String get locationPermissionDenied => 'Location permission denied';

  @override
  String get tripReplay => 'Trip replay';

  @override
  String get realTimeGpsTracking => 'Real-time GPS Tracking';

  @override
  String get noGpsTracker => 'No GPS Tracker';

  @override
  String get linkGpsTrackerToTrack =>
      'Link a GPS tracker to enable real-time tracking';

  @override
  String get gpsTrackerLinked => 'GPS Tracker Linked';

  @override
  String get lastUpdate => 'Last Update';

  @override
  String get noVehiclesYet => 'No Vehicles Yet';

  @override
  String get addFirstVehicle =>
      'Add your first vehicle to start tracking its location and get real-time updates.';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get signInToContinueTracking => 'Sign in to continue tracking';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get signIn => 'Sign In';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get signUp => 'Sign Up';

  @override
  String get createAccount => 'Create Account';

  @override
  String get signUpToStartTracking => 'Sign up to start tracking';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get confirmYourPassword => 'Confirm your password';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get resetPasswordInstructions =>
      'Enter your email to receive a password reset link';

  @override
  String get sendResetLink => 'Send Reset Link';

  @override
  String get backToSignIn => 'Back to Sign In';

  @override
  String get checkYourEmail => 'Check Your Email';

  @override
  String get passwordResetSentTo =>
      'If an account exists, a reset link will be sent to';

  @override
  String get resetPasswordInboxInstructions =>
      'Check your inbox and follow the link to reset your password.';

  @override
  String get checkSpamFolder =>
      'If you don\'t see the email, check your spam folder.';

  @override
  String get resendEmail => 'Resend Email';

  @override
  String get email => 'Email';

  @override
  String get enterYourEmail => 'Enter your email';

  @override
  String get password => 'Password';

  @override
  String get enterYourPassword => 'Enter your password';

  @override
  String get fullName => 'Full Name';

  @override
  String get enterYourFullName => 'Enter your full name';

  @override
  String get profileUpdated => 'Profile updated';

  @override
  String get cameraPermissionDenied => 'Camera permission denied';

  @override
  String get unableToSelectProfilePhoto => 'Unable to select profile photo';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get changeProfilePhoto => 'Change profile photo';

  @override
  String get emailCannotBeChanged =>
      'Your email address cannot be changed here.';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get pinLookupFailed =>
      'Could not check your PIN. Check your connection and try again.';

  @override
  String get setupPermissions => 'Optional permissions';

  @override
  String get whyWeAsk => 'Why we ask';

  @override
  String get permissionsIntro =>
      'You can view your vehicles without these permissions. Change them anytime in Settings.';

  @override
  String get locationWhileUsingApp => 'Location while using the app';

  @override
  String get locationTrackingRequired => 'Center the map on your position.';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsRequired => 'Receive alerts about your vehicles.';

  @override
  String get requestAll => 'Request All';

  @override
  String get continueLabel => 'Continue';

  @override
  String get refresh => 'Refresh';

  @override
  String get whyWeNeedThese => 'How permissions are used';

  @override
  String get permissionsExplanation =>
      'Phone location shows your position on the map. Notifications alert you to tracker events. Both are optional.';

  @override
  String get ok => 'OK';

  @override
  String get granted => 'Granted';

  @override
  String get requiresSettings => 'Requires Settings';

  @override
  String get denied => 'Denied';

  @override
  String get allow => 'Allow';

  @override
  String get openSettings => 'Open settings';

  @override
  String get locationServices => 'Phone location';

  @override
  String get locationServicesRequired =>
      'Enable to see your position on the map.';

  @override
  String get on => 'On';

  @override
  String get off => 'Off';

  @override
  String get editGeofence => 'Edit Geofence';

  @override
  String get addGeofence => 'Add Geofence';

  @override
  String get geofenceUpdated => 'Geofence updated';

  @override
  String get geofenceCreated => 'Geofence created';

  @override
  String get name => 'Name';

  @override
  String get radiusMeters => 'Radius (meters)';

  @override
  String get center => 'Center';

  @override
  String get tapMapToSetCenter => 'Tap the map to set the center.';

  @override
  String get trackerEvaluationDelay =>
      'Changes can take up to one minute to affect tracker evaluation.';

  @override
  String get noLinkedVehicles =>
      'No linked vehicles are available. Link a tracker to a vehicle first.';

  @override
  String get triggerOnEnter => 'Trigger on enter';

  @override
  String get triggerOnExit => 'Trigger on exit';

  @override
  String get active => 'Active';

  @override
  String get createGeofence => 'Create geofence';

  @override
  String get selectLinkedVehicle => 'Select at least one linked vehicle';

  @override
  String get enableGeofenceTrigger => 'Enable an enter or exit trigger';

  @override
  String get noGeofencesYet => 'No geofences yet';

  @override
  String get createZoneToMonitor => 'Create a zone to monitor linked vehicles.';

  @override
  String get deleteGeofence => 'Delete geofence?';

  @override
  String deleteNamedGeofence(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get delete => 'Delete';

  @override
  String geofenceVehicleSummary(String radius, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vehicles',
      one: 'vehicle',
    );
    return '$radius m | $count linked $_temp0';
  }

  @override
  String get editVehicle => 'Edit Vehicle';

  @override
  String get vehicleDetails => 'Vehicle Details';

  @override
  String get vehicleNotFound => 'Vehicle not found';

  @override
  String get color => 'Color';

  @override
  String get added => 'Added';

  @override
  String get trackerLinkedSuccessfully => 'Tracker linked successfully';

  @override
  String get trackerUnlinkedSuccessfully => 'Tracker unlinked successfully';

  @override
  String get unlinkTracker => 'Unlink Tracker';

  @override
  String get unlinkTrackerConfirmation =>
      'Are you sure you want to unlink the GPS tracker from this vehicle? The tracker will become available for linking to another vehicle.';

  @override
  String get unlink => 'Unlink';

  @override
  String get vehicleUpdatedSuccessfully => 'Vehicle updated successfully';

  @override
  String get vehicleCreatedSuccessfully => 'Vehicle created successfully';

  @override
  String get addImagesAfterVehicle =>
      'You can add images after creating the vehicle.';

  @override
  String get addPhotosAfterVehicle =>
      'You can add photos after creating the vehicle.';

  @override
  String get createVehicle => 'Create Vehicle';

  @override
  String get requiredInformation => 'Required Information';

  @override
  String get vehicleDetailsOptional => 'Vehicle Details (Optional)';

  @override
  String get vehicleName => 'Vehicle Name *';

  @override
  String get vehicleNameHint => 'e.g., My Car';

  @override
  String get plateNumber => 'Plate Number *';

  @override
  String get plateNumberHint => 'e.g., ABC-123';

  @override
  String get brand => 'Brand';

  @override
  String get brandHint => 'e.g., Toyota';

  @override
  String get model => 'Model';

  @override
  String get modelHint => 'e.g., Corolla';

  @override
  String get year => 'Year';

  @override
  String get yearHint => 'e.g., 2020';

  @override
  String get photos => 'Photos';

  @override
  String get add => 'Add';

  @override
  String get takePhotoTitle => 'Take Photo';

  @override
  String get cameraAccessRequired => 'Camera Access Required';

  @override
  String get photoLibraryAccessRequired => 'Photo Library Access Required';

  @override
  String enablePhotoPermission(String permission) {
    return 'Please enable $permission access in Settings to add photos.';
  }

  @override
  String get photoLibrary => 'Photo Library';

  @override
  String get photosPermissionDenied => 'Photos permission denied';

  @override
  String failedToPickImage(String error) {
    return 'Failed to pick image: $error';
  }

  @override
  String get deleteVehicle => 'Delete Vehicle';

  @override
  String deleteVehicleConfirmation(String name) {
    return 'Are you sure you want to delete \"$name\"?';
  }

  @override
  String unlinkTrackerOnDelete(String trackerId) {
    return 'The tracker ($trackerId) will be unlinked and become available for linking to another vehicle.';
  }

  @override
  String get cannotUndo => 'This action cannot be undone.';

  @override
  String get linkGpsTracker => 'Link GPS Tracker';

  @override
  String get howToLinkTracker => 'How to link a tracker';

  @override
  String get linkTrackerInstructions =>
      '1. Find the IMEI number on your GPS tracker device\n2. Enter the 15-digit IMEI number below\n3. Verify the tracker information\n4. Confirm to link the tracker';

  @override
  String get imeiNumber => 'IMEI Number';

  @override
  String get enterImei => 'Enter 15-digit IMEI';

  @override
  String get imeiRequired => 'Please enter the IMEI number';

  @override
  String get imeiLength => 'IMEI must be 15 digits';

  @override
  String get verifyTracker => 'Verify Tracker';

  @override
  String get trackerNotFound => 'Tracker not found or already in use';

  @override
  String get trackerFound => 'Tracker Found';

  @override
  String get provider => 'Provider';

  @override
  String get linkTrackerToVehicle => 'Link Tracker to Vehicle';

  @override
  String get imeiHelp =>
      'The IMEI number can usually be found on a sticker on the device or in the device documentation. QR code scanning will be available soon.';

  @override
  String get mapType => 'Map type';

  @override
  String get hideTraffic => 'Hide traffic';

  @override
  String get showTraffic => 'Show traffic';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get myLocation => 'My location';

  @override
  String get fitAllVehicles => 'Fit all vehicles';

  @override
  String get normal => 'Normal';

  @override
  String get satellite => 'Satellite';

  @override
  String get terrain => 'Terrain';

  @override
  String get hybrid => 'Hybrid';

  @override
  String get playbackSpeed => 'Playback speed';

  @override
  String speedMultiplier(String speed) {
    return '${speed}x speed';
  }

  @override
  String get closeReplay => 'Close replay';

  @override
  String get pauseReplay => 'Pause replay';

  @override
  String get playReplay => 'Play replay';

  @override
  String get restartReplay => 'Restart replay';

  @override
  String get locationPermissionRequired => 'Location Permission Required';

  @override
  String get locationPermissionPermanentlyDenied =>
      'Location permission is permanently denied. Please enable it in app settings to use this feature.';

  @override
  String get enableLocationServices => 'Enable Location Services';

  @override
  String get locationServicesTurnedOff =>
      'Location services are turned off.\n\nPlease enable them in system settings to use My Location and real-time updates.';

  @override
  String get locationServicesOffBanner =>
      'Location services are off. Enable them for accurate tracking.';

  @override
  String get enable => 'Enable';

  @override
  String get dismiss => 'Dismiss';

  @override
  String openingNavigation(String name) {
    return 'Opening navigation to $name...';
  }

  @override
  String get pageNotFound => 'Page not found';

  @override
  String get goHome => 'Go Home';

  @override
  String get grantPermission => 'Grant Permission';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get cameraAccessDescription =>
      'Please allow camera access to take photos of your vehicle.';

  @override
  String get photoLibraryAccessDescription =>
      'Please allow photo library access to select images for your vehicle.';

  @override
  String get locationAccessDescription =>
      'Please allow location access to track your vehicle.';

  @override
  String get backgroundLocationDescription =>
      'Please allow background location access for continuous tracking.';

  @override
  String get notificationsDescription =>
      'Please enable notifications to receive alerts about your vehicles.';

  @override
  String get storageAccessDescription =>
      'Please allow storage access to save vehicle images.';

  @override
  String get backgroundLocationRequired => 'Background Location Required';

  @override
  String get notificationsDisabled => 'Notifications Disabled';

  @override
  String get storageAccessRequired => 'Storage Access Required';

  @override
  String get cameraAccessShort => 'Camera access is required';

  @override
  String get photoLibraryAccessShort => 'Photo library access is required';

  @override
  String get locationAccessShort => 'Location access is required';

  @override
  String get notificationsDisabledShort => 'Notifications are disabled';

  @override
  String get storageAccessShort => 'Storage access is required';

  @override
  String get firstName => 'First name';

  @override
  String get enterYourFirstName => 'Enter your first name';

  @override
  String get lastName => 'Last name';

  @override
  String get enterYourLastName => 'Enter your last name';

  @override
  String get secondLastName => 'Second last name';

  @override
  String get enterYourSecondLastName => 'Enter your second last name';

  @override
  String get gender => 'Gender';

  @override
  String get birthDate => 'Date of birth';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get other => 'Other';

  @override
  String get preferNotToSay => 'Prefer not to say';

  @override
  String get selectGender => 'Select your gender';

  @override
  String get selectBirthDate => 'Select your date of birth';

  @override
  String get trips => 'Trips';

  @override
  String get tripHistory => 'Trip history';

  @override
  String get noTripsYet => 'No completed trips yet';

  @override
  String get startTrip => 'Start trip';

  @override
  String get endTrip => 'End trip';

  @override
  String get activeTrip => 'Active trip';

  @override
  String get selectVehicleToStartTrip =>
      'Select a linked vehicle to begin a trip.';

  @override
  String get start => 'Start';

  @override
  String get tracker => 'Tracker';

  @override
  String get tripDetails => 'Trip details';

  @override
  String get distance => 'Distance';

  @override
  String get duration => 'Duration';

  @override
  String get maxSpeed => 'Max speed';

  @override
  String get points => 'Points';

  @override
  String get theme => 'Theme';

  @override
  String get lightTheme => 'Light';

  @override
  String get darkTheme => 'Dark';

  @override
  String get loadingTripHistory => 'Loading route history...';

  @override
  String get colorWhite => 'White';

  @override
  String get colorBlack => 'Black';

  @override
  String get colorSilver => 'Silver';

  @override
  String get colorGray => 'Gray';

  @override
  String get colorRed => 'Red';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorYellow => 'Yellow';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorBrown => 'Brown';

  @override
  String get colorBeige => 'Beige';

  @override
  String get colorGold => 'Gold';

  @override
  String get vehicleYear => 'Year';

  @override
  String get geofenceEnterEventTitle => 'Geofence entered';

  @override
  String geofenceEnterEventMessage(String vehicleName, String geofenceName) {
    return 'Your vehicle $vehicleName entered $geofenceName.';
  }

  @override
  String geofenceEnterEventMessageWithoutGeofence(String vehicleName) {
    return 'Your vehicle $vehicleName entered a geofence.';
  }

  @override
  String get geofenceExitEventTitle => 'Geofence exited';

  @override
  String geofenceExitEventMessage(String vehicleName, String geofenceName) {
    return 'Your vehicle $vehicleName exited $geofenceName.';
  }

  @override
  String geofenceExitEventMessageWithoutGeofence(String vehicleName) {
    return 'Your vehicle $vehicleName exited a geofence.';
  }

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get getStarted => 'Let\'s go';

  @override
  String get onboardingVehiclesTitle => 'Your vehicles, always close';

  @override
  String get onboardingVehiclesBody =>
      'Keep the important vehicles in one simple place.';

  @override
  String get onboardingMapTitle => 'See what matters in real time';

  @override
  String get onboardingMapBody =>
      'Open the map to see each vehicle\'s latest location.';

  @override
  String get onboardingAlertsTitle => 'Stay one step ahead';

  @override
  String get onboardingAlertsBody =>
      'Get notified when a vehicle enters or leaves your important zones.';

  @override
  String get onboardingReadyTitle => 'You\'re ready to move with confidence';

  @override
  String get onboardingReadyBody => 'We\'ll help you keep every trip in sight.';

  @override
  String get restartGuide => 'View app guide';

  @override
  String get restartGuideSubtitle => 'See the welcome guide and tips again';

  @override
  String get setupSecurityPin => 'Set up your security PIN';

  @override
  String get changeSecurityPin => 'Change security PIN';

  @override
  String get confirmIdentity => 'Confirm your identity';

  @override
  String get identityFailed => 'Could not verify your identity. Try again.';

  @override
  String get pinRequestFailed =>
      'Could not complete the request. Check your PIN status.';

  @override
  String get pinTryLater => 'Too many attempts. Try again later.';

  @override
  String pinRetryAfter(int seconds) {
    return 'Too many attempts. Try again in $seconds s.';
  }

  @override
  String get securityPin => 'Security PIN';

  @override
  String get securityPinDescription =>
      'Protect tracker unlinking with a 6-digit PIN.';

  @override
  String get securityPinSettingsDescription =>
      'Set or change the PIN used to unlink trackers';

  @override
  String get securityPinLength => 'PIN must contain 6 digits';

  @override
  String get confirmSecurityPin => 'Confirm your PIN';

  @override
  String get securityPinDoesNotMatch => 'PINs do not match';

  @override
  String get enableBiometrics => 'Use biometrics';

  @override
  String get enableBiometricsDescription =>
      'Use Face ID, face recognition, or fingerprint to authorize unlinking.';

  @override
  String get securityPinRequired => 'Set up a security PIN';

  @override
  String get securityPinRequiredDescription =>
      'Set up a PIN in Settings before unlinking a tracker.';

  @override
  String get enterSecurityPinToUnlink =>
      'Enter your PIN to unlink the tracker.';

  @override
  String get incorrectSecurityPin => 'Incorrect PIN';

  @override
  String get biometricsFailedUsePin =>
      'We could not verify your identity. Enter your PIN manually.';

  @override
  String get biometricsAuthenticationReason =>
      'Confirm your identity to unlink the tracker.';

  @override
  String get revokeSecurityPin => 'Revoke security PIN';

  @override
  String get revokeSecurityPinConfirmation =>
      'Revoking the PIN will allow tracker unlinking without authentication. Do you want to continue?';

  @override
  String get revoke => 'Revoke';

  @override
  String get enterCurrentSecurityPin =>
      'Enter your current PIN to manage security.';

  @override
  String get unlinkTrackerBeforeDelete =>
      'You cannot delete this vehicle while it has a linked tracker. Unlink it first.';

  @override
  String get security => 'Security';

  @override
  String get manageAlerts => 'Manage alerts';

  @override
  String get manageAlertsDescription => 'Configure geofence alerts';

  @override
  String get friends => 'Friends';

  @override
  String get myFriends => 'My friends';

  @override
  String get requests => 'Requests';

  @override
  String get locationsTab => 'Locations';

  @override
  String get friendsStatus => 'Friends';

  @override
  String get locationSharing => 'Location sharing';

  @override
  String get friendRequests => 'Friend requests';

  @override
  String get friendSearchLabel => 'Exact username or email';

  @override
  String get search => 'Search';

  @override
  String get addFriend => 'Add friend';

  @override
  String get incomingRequests => 'Incoming requests';

  @override
  String get outgoingRequests => 'Outgoing requests';

  @override
  String get noIncomingRequests => 'No incoming requests.';

  @override
  String get noOutgoingRequests => 'No outgoing requests.';

  @override
  String get noFriendRequests => 'No friend requests.';

  @override
  String get noFriendsYet => 'No friends yet.';

  @override
  String get friendRequestReceived => 'Wants to be your friend';

  @override
  String get friendRequestPending => 'Request pending';

  @override
  String get accept => 'Accept';

  @override
  String get reject => 'Reject';

  @override
  String get removeFriend => 'Remove friend';

  @override
  String get block => 'Block';

  @override
  String get blocked => 'Blocked';

  @override
  String get blockedUsers => 'Blocked users';

  @override
  String get noBlockedUsers => 'No blocked users.';

  @override
  String get unblock => 'Unblock';

  @override
  String get receivedLocationShares => 'Received location shares';

  @override
  String get yourLocationShares => 'Your location shares';

  @override
  String get noReceivedShares => 'No received shares.';

  @override
  String get noLocationShares => 'No active or previous shares.';

  @override
  String get shareLocation => 'Share location';

  @override
  String get shareSelectFriendTitle => 'Select a friend';

  @override
  String get shareSelectVehiclesTitle => 'Select vehicles to share';

  @override
  String get shareSelectDurationTitle => 'Select sharing duration';

  @override
  String get shareNoFriends =>
      'Add an accepted friend before sharing a location.';

  @override
  String get shareNoLinkedVehicles =>
      'No vehicles with a linked tracker are available to share.';

  @override
  String get socialAuthenticationRequired =>
      'Sign in again to share a location.';

  @override
  String get shareDuration15Minutes => '15 minutes';

  @override
  String get shareDuration30Minutes => '30 minutes';

  @override
  String get shareDuration1Hour => '1 hour';

  @override
  String get shareDuration4Hours => '4 hours';

  @override
  String get shareDuration8Hours => '8 hours';

  @override
  String get shareDurationUntilRevoked => 'Until revoked';

  @override
  String get shareStatusActive => 'Active';

  @override
  String get shareStatusRevoked => 'Revoked';

  @override
  String get shareStatusExpired => 'Expired';

  @override
  String get shareStatusUnknown => 'Unknown';

  @override
  String shareSummary(int count, String duration, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vehicles',
      one: 'vehicle',
    );
    return '$count $_temp0 | $duration | $status';
  }

  @override
  String shareFrom(String name) {
    return 'Share from $name';
  }

  @override
  String shareTo(String name) {
    return 'To $name';
  }

  @override
  String get locations => 'Locations';

  @override
  String sharedLocationDetails(String vehicleId, String time) {
    return 'Vehicle $vehicleId | $time';
  }

  @override
  String get notAvailable => 'Not available';

  @override
  String get noTimestamp => 'No timestamp';

  @override
  String get temporarySharedLocation => 'Temporarily shared location';

  @override
  String get home => 'Home';

  @override
  String get guestUser => 'there';

  @override
  String homeGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get homeTagline => 'Your world, more secure';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get liveLocation => 'Live location';

  @override
  String get zonesAndAlerts => 'Zones & alerts';

  @override
  String get recentEvents => 'Recent events';

  @override
  String get usageAndReports => 'Usage & reports';

  @override
  String get realTime => 'Real time';

  @override
  String get alerts => 'Alerts';

  @override
  String get trackerPlans => 'DT Tracker plans';

  @override
  String get planSelectionIntro => 'Choose the protection each vehicle needs.';

  @override
  String get planEssentialDescription =>
      'Real-time location, 7 days of history, and 2 geofences.';

  @override
  String get planProtectDescription =>
      'Everything in Essential, 30 days, location sharing, and remote immobilization.';

  @override
  String get planTotalDescription =>
      'Everything in Protect, 12 months, unlimited geofences, and advanced protection.';

  @override
  String get planEssentialFeatureLocation => 'Real-time GPS location';

  @override
  String get planEssentialFeatureStatus => 'Vehicle and tracker status';

  @override
  String get planEssentialFeatureHistory => '7 days of history and 2 geofences';

  @override
  String get planProtectFeatureIncluded => 'Everything included in Essential';

  @override
  String get planProtectFeatureHistory => '30 days of history and 10 geofences';

  @override
  String get planProtectFeatureSharing =>
      'Location sharing and remote immobilization';

  @override
  String get planTotalFeatureIncluded => 'Everything included in Protect';

  @override
  String get planTotalFeatureHistory =>
      '12 months of history and unlimited geofences';

  @override
  String get planTotalFeatureProtection =>
      'Theft mode, intensive tracking, and authorized users';

  @override
  String get noData => 'No data';

  @override
  String get invalidYear => 'Enter a valid year';

  @override
  String get noGps => 'No GPS';

  @override
  String get gps => 'GPS';

  @override
  String get or => 'OR';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get closePreview => 'Close preview';

  @override
  String playbackProgress(int position, int total) {
    return '$position / $total';
  }

  @override
  String get addPhoto => 'Add photo';

  @override
  String get noPhotosYet => 'No photos yet';

  @override
  String deleteExclusiveZones(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count geofences assigned only to this vehicle will also be deleted.',
      one: '1 geofence assigned only to this vehicle will also be deleted.',
    );
    return '$_temp0';
  }

  @override
  String keepSharedZones(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shared geofences will be kept.',
      one: '1 shared geofence will be kept.',
    );
    return '$_temp0 Only this vehicle will be removed.';
  }

  @override
  String deleteWithZones(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete vehicle and geofences',
      one: 'Delete vehicle and geofence',
    );
    return '$_temp0';
  }

  @override
  String get geofenceDeletionLimit =>
      'More than 240 geofences are assigned. Contact support to review the assignments.';

  @override
  String get accessoryTitle => 'Immobilization';

  @override
  String get accessoryVerified => 'Installed and verified';

  @override
  String get accessoryPending => 'Installation pending';

  @override
  String get accessoryReview => 'New verification required';

  @override
  String get accessoryRemoved => 'Relay removed';

  @override
  String get accessoryInactive => 'No active subscription.';

  @override
  String get accessoryUpgrade => 'Requires Protect or Total.';

  @override
  String get accessoryInstall => 'Contact support to verify installation.';

  @override
  String get accessoryQualified => 'Plan and installation verified.';

  @override
  String get accessoryDisabled => 'Immobilization is disabled.';

  @override
  String get accessoryRetry => 'Refresh accessory';

  @override
  String get accessoryError => 'Could not verify accessory.';
}
