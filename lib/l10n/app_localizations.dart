import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'DT Tracker'**
  String get appTitle;

  /// No description provided for @signOutEverywhere.
  ///
  /// In en, this message translates to:
  /// **'Sign out on all devices'**
  String get signOutEverywhere;

  /// No description provided for @sessionSummary.
  ///
  /// In en, this message translates to:
  /// **'End all sessions, including this one.'**
  String get sessionSummary;

  /// No description provided for @sessionInfo.
  ///
  /// In en, this message translates to:
  /// **'Use this option if you lost a device or suspect someone else is using your account. After you confirm your identity, you’ll need to sign in again on every device, including this one. Your account and vehicles will be kept.'**
  String get sessionInfo;

  /// No description provided for @sessionError.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm sign-out. Try again.'**
  String get sessionError;

  /// No description provided for @bioSummary.
  ///
  /// In en, this message translates to:
  /// **'Manage biometric sign-in and unlock on this device.'**
  String get bioSummary;

  /// No description provided for @bioInfo.
  ///
  /// In en, this message translates to:
  /// **'This setting applies only to this device. You can turn it off here at any time and continue signing in with your usual method.'**
  String get bioInfo;

  /// No description provided for @markEventsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markEventsRead;

  /// No description provided for @eventDate.
  ///
  /// In en, this message translates to:
  /// **'Filter by date'**
  String get eventDate;

  /// No description provided for @clearEventResults.
  ///
  /// In en, this message translates to:
  /// **'Clear results'**
  String get clearEventResults;

  /// No description provided for @deleteEvent.
  ///
  /// In en, this message translates to:
  /// **'Delete alert'**
  String get deleteEvent;

  /// No description provided for @deleteEventWarning.
  ///
  /// In en, this message translates to:
  /// **'These alerts will be permanently deleted from your account on all devices. This cannot be undone.'**
  String get deleteEventWarning;

  /// No description provided for @deleteEventConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get deleteEventConfirm;

  /// No description provided for @deleteEventFailed.
  ///
  /// In en, this message translates to:
  /// **'Some alerts may remain. Close and review the list.'**
  String get deleteEventFailed;

  /// No description provided for @eventStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get eventStatus;

  /// No description provided for @eventType.
  ///
  /// In en, this message translates to:
  /// **'Event type'**
  String get eventType;

  /// No description provided for @allEventStatuses.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get allEventStatuses;

  /// No description provided for @activeEvents.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeEvents;

  /// No description provided for @unreadEvents.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get unreadEvents;

  /// No description provided for @readEvents.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get readEvents;

  /// No description provided for @archivedEvents.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archivedEvents;

  /// No description provided for @allEventTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get allEventTypes;

  /// No description provided for @restoreEvent.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreEvent;

  /// No description provided for @clearEventFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearEventFilters;

  /// No description provided for @noMatchingEvents.
  ///
  /// In en, this message translates to:
  /// **'No events match these filters'**
  String get noMatchingEvents;

  /// No description provided for @eventDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get eventDetails;

  /// No description provided for @noEventDetails.
  ///
  /// In en, this message translates to:
  /// **'No additional details'**
  String get noEventDetails;

  /// No description provided for @unreadEvent.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get unreadEvent;

  /// No description provided for @eventsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load events. Try again.'**
  String get eventsError;

  /// No description provided for @eventUpdateError.
  ///
  /// In en, this message translates to:
  /// **'Could not update events. Try again.'**
  String get eventUpdateError;

  /// No description provided for @bioAccess.
  ///
  /// In en, this message translates to:
  /// **'Biometric access'**
  String get bioAccess;

  /// No description provided for @bioFace.
  ///
  /// In en, this message translates to:
  /// **'Face recognition'**
  String get bioFace;

  /// No description provided for @bioFinger.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint'**
  String get bioFinger;

  /// No description provided for @bioSetup.
  ///
  /// In en, this message translates to:
  /// **'Use biometrics to sign in and unlock after 15 minutes of inactivity. Anyone with biometrics registered on this device can access your account.'**
  String get bioSetup;

  /// No description provided for @bioRegisterLogin.
  ///
  /// In en, this message translates to:
  /// **'Finish setting up biometric sign-in'**
  String get bioRegisterLogin;

  /// No description provided for @bioLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign in with biometrics'**
  String get bioLogin;

  /// No description provided for @bioLoginFaceId.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Face ID'**
  String get bioLoginFaceId;

  /// No description provided for @bioLoginTouchId.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Touch ID'**
  String get bioLoginTouchId;

  /// No description provided for @bioLoginFinger.
  ///
  /// In en, this message translates to:
  /// **'Sign in with fingerprint'**
  String get bioLoginFinger;

  /// No description provided for @bioLoginReason.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity to sign in to DT Tracker.'**
  String get bioLoginReason;

  /// No description provided for @bioLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in with biometrics. Try again or use email or Google.'**
  String get bioLoginFailed;

  /// No description provided for @bioLoginRevoked.
  ///
  /// In en, this message translates to:
  /// **'Sign in with email or Google and register biometrics again in Settings.'**
  String get bioLoginRevoked;

  /// No description provided for @bioEnrollFirst.
  ///
  /// In en, this message translates to:
  /// **'Set up a fingerprint or face in your device settings to enable this option.'**
  String get bioEnrollFirst;

  /// No description provided for @bioUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Biometrics are unavailable on this device.'**
  String get bioUnavailable;

  /// No description provided for @bioActivateReason.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity to enable biometric access to DT Tracker.'**
  String get bioActivateReason;

  /// No description provided for @bioChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not change biometric access. Please try again.'**
  String get bioChangeFailed;

  /// No description provided for @bioWarning.
  ///
  /// In en, this message translates to:
  /// **'Your session will lock after 15 minutes of inactivity.'**
  String get bioWarning;

  /// No description provided for @bioLocked.
  ///
  /// In en, this message translates to:
  /// **'Session locked due to inactivity'**
  String get bioLocked;

  /// No description provided for @bioUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock with biometrics'**
  String get bioUnlock;

  /// No description provided for @bioUnlockReason.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity to return to DT Tracker.'**
  String get bioUnlockReason;

  /// No description provided for @bioFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not verify your identity. Try again or sign out to log in with your account.'**
  String get bioFailed;

  /// No description provided for @bioOffline.
  ///
  /// In en, this message translates to:
  /// **'Could not verify your session. Check your connection and unlock again.'**
  String get bioOffline;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @social.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get social;

  /// No description provided for @socialSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Connect and stay close to your friends.'**
  String get socialSettingsSubtitle;

  /// No description provided for @manageFriends.
  ///
  /// In en, this message translates to:
  /// **'Manage friends and friend requests.'**
  String get manageFriends;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your account, security and app preferences.'**
  String get settingsSubtitle;

  /// No description provided for @accountSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your personal information and account.'**
  String get accountSettingsSubtitle;

  /// No description provided for @securitySettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your account and devices secure.'**
  String get securitySettingsSubtitle;

  /// No description provided for @appSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Customize your app experience.'**
  String get appSettingsSubtitle;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get versionLabel;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @tracking.
  ///
  /// In en, this message translates to:
  /// **'Tracking'**
  String get tracking;

  /// No description provided for @app.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get app;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the app language'**
  String get languageSubtitle;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemDefault;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @spanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get spanish;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @editProfileInformation.
  ///
  /// In en, this message translates to:
  /// **'Edit your profile information'**
  String get editProfileInformation;

  /// No description provided for @trackerEvents.
  ///
  /// In en, this message translates to:
  /// **'Tracker events'**
  String get trackerEvents;

  /// No description provided for @viewTrackerActivity.
  ///
  /// In en, this message translates to:
  /// **'View geofence and tracker activity'**
  String get viewTrackerActivity;

  /// No description provided for @speedAlerts.
  ///
  /// In en, this message translates to:
  /// **'Speed alerts'**
  String get speedAlerts;

  /// No description provided for @configureSpeedAlerts.
  ///
  /// In en, this message translates to:
  /// **'Configure speed limit alerts'**
  String get configureSpeedAlerts;

  /// No description provided for @speedAlertsComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Speed alerts coming soon'**
  String get speedAlertsComingSoon;

  /// No description provided for @geofenceAlerts.
  ///
  /// In en, this message translates to:
  /// **'Geofence alerts'**
  String get geofenceAlerts;

  /// No description provided for @geofenceAlertsDescription.
  ///
  /// In en, this message translates to:
  /// **'Create events when vehicles enter or exit zones'**
  String get geofenceAlertsDescription;

  /// No description provided for @emailAlerts.
  ///
  /// In en, this message translates to:
  /// **'Email alerts'**
  String get emailAlerts;

  /// No description provided for @emailAlertsDescription.
  ///
  /// In en, this message translates to:
  /// **'Receive tracker and geofence alerts by email'**
  String get emailAlertsDescription;

  /// No description provided for @geofences.
  ///
  /// In en, this message translates to:
  /// **'Geofences'**
  String get geofences;

  /// No description provided for @manageGeofenceZones.
  ///
  /// In en, this message translates to:
  /// **'Manage geofence zones'**
  String get manageGeofenceZones;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicyDescription.
  ///
  /// In en, this message translates to:
  /// **'See how DT Tracker handles your data'**
  String get privacyPolicyDescription;

  /// No description provided for @privacyPolicyOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the privacy policy.'**
  String get privacyPolicyOpenFailed;

  /// No description provided for @helpAndSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get helpAndSupport;

  /// No description provided for @getHelpWithApp.
  ///
  /// In en, this message translates to:
  /// **'Get help with the app'**
  String get getHelpWithApp;

  /// No description provided for @helpComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Help & Support coming soon'**
  String get helpComingSoon;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get signOutConfirmation;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountDescription.
  ///
  /// In en, this message translates to:
  /// **'Review the permanent consequences before deleting'**
  String get deleteAccountDescription;

  /// No description provided for @deleteAccountConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get deleteAccountConfirmationTitle;

  /// No description provided for @deleteAccountConfirmation.
  ///
  /// In en, this message translates to:
  /// **'This action is permanent and cannot be undone. Your DT Tracker account will be removed.'**
  String get deleteAccountConfirmation;

  /// No description provided for @deleteAccountIntro.
  ///
  /// In en, this message translates to:
  /// **'Deleting your DT Tracker account is permanent. Please review what will happen before continuing.'**
  String get deleteAccountIntro;

  /// No description provided for @deleteAccountConsequencesTitle.
  ///
  /// In en, this message translates to:
  /// **'What happens when you delete your account?'**
  String get deleteAccountConsequencesTitle;

  /// No description provided for @deleteAccountAccessConsequence.
  ///
  /// In en, this message translates to:
  /// **'Your account will no longer be accessible and you will lose access to DT Tracker with it.'**
  String get deleteAccountAccessConsequence;

  /// No description provided for @deleteAccountServerConsequence.
  ///
  /// In en, this message translates to:
  /// **'The server will permanently process the deletion of your account.'**
  String get deleteAccountServerConsequence;

  /// No description provided for @deleteAccountIrreversibleConsequence.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get deleteAccountIrreversibleConsequence;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get week;

  /// No description provided for @vehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get vehicle;

  /// No description provided for @statisticsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load statistics.'**
  String get statisticsLoadError;

  /// No description provided for @vehicleWithoutTrackerStatistics.
  ///
  /// In en, this message translates to:
  /// **'This vehicle does not have a linked tracker.'**
  String get vehicleWithoutTrackerStatistics;

  /// No description provided for @addVehicleForStatistics.
  ///
  /// In en, this message translates to:
  /// **'Add a vehicle to view statistics.'**
  String get addVehicleForStatistics;

  /// No description provided for @kmDriven.
  ///
  /// In en, this message translates to:
  /// **'KM DRIVEN'**
  String get kmDriven;

  /// No description provided for @totalDistance.
  ///
  /// In en, this message translates to:
  /// **'Total distance'**
  String get totalDistance;

  /// No description provided for @dailyAverage.
  ///
  /// In en, this message translates to:
  /// **'Daily average'**
  String get dailyAverage;

  /// No description provided for @averageSpeed.
  ///
  /// In en, this message translates to:
  /// **'Average speed'**
  String get averageSpeed;

  /// No description provided for @maximumSpeed.
  ///
  /// In en, this message translates to:
  /// **'Maximum speed'**
  String get maximumSpeed;

  /// No description provided for @movingTime.
  ///
  /// In en, this message translates to:
  /// **'Moving time'**
  String get movingTime;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @selectUpToSevenDays.
  ///
  /// In en, this message translates to:
  /// **'Select up to 7 days'**
  String get selectUpToSevenDays;

  /// No description provided for @statisticsRangeMaximum.
  ///
  /// In en, this message translates to:
  /// **'The maximum range is 7 days.'**
  String get statisticsRangeMaximum;

  /// No description provided for @speedDuringDay.
  ///
  /// In en, this message translates to:
  /// **'Speed during the day'**
  String get speedDuringDay;

  /// No description provided for @noSpeedRecords.
  ///
  /// In en, this message translates to:
  /// **'No speed records.'**
  String get noSpeedRecords;

  /// No description provided for @deletingAccount.
  ///
  /// In en, this message translates to:
  /// **'Deleting account...'**
  String get deletingAccount;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'Real-time GPS vehicle tracking app with geofencing and alerts.'**
  String get aboutDescription;

  /// No description provided for @vehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get vehicles;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @myVehicles.
  ///
  /// In en, this message translates to:
  /// **'My Vehicles'**
  String get myVehicles;

  /// No description provided for @myVehiclesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your vehicles and linked trackers'**
  String get myVehiclesSubtitle;

  /// No description provided for @searchVehicles.
  ///
  /// In en, this message translates to:
  /// **'Search vehicles'**
  String get searchVehicles;

  /// No description provided for @addVehicle.
  ///
  /// In en, this message translates to:
  /// **'Add Vehicle'**
  String get addVehicle;

  /// No description provided for @addVehicleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add the essential details for your vehicle'**
  String get addVehicleSubtitle;

  /// No description provided for @editVehicleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your vehicle information up to date'**
  String get editVehicleSubtitle;

  /// No description provided for @vehicleDeleted.
  ///
  /// In en, this message translates to:
  /// **'Vehicle deleted successfully'**
  String get vehicleDeleted;

  /// No description provided for @events.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get events;

  /// No description provided for @noTrackerEvents.
  ///
  /// In en, this message translates to:
  /// **'No tracker events yet'**
  String get noTrackerEvents;

  /// No description provided for @archiveEvent.
  ///
  /// In en, this message translates to:
  /// **'Archive event'**
  String get archiveEvent;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @moving.
  ///
  /// In en, this message translates to:
  /// **'Moving'**
  String get moving;

  /// No description provided for @dateFormat.
  ///
  /// In en, this message translates to:
  /// **'MMM d, y'**
  String get dateFormat;

  /// No description provided for @dateTimeFormat.
  ///
  /// In en, this message translates to:
  /// **'MMM d, y HH:mm'**
  String get dateTimeFormat;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @vehicleImmobilized.
  ///
  /// In en, this message translates to:
  /// **'Vehicle immobilized'**
  String get vehicleImmobilized;

  /// No description provided for @vehicleActive.
  ///
  /// In en, this message translates to:
  /// **'Vehicle active'**
  String get vehicleActive;

  /// No description provided for @activateVehicle.
  ///
  /// In en, this message translates to:
  /// **'Activate vehicle'**
  String get activateVehicle;

  /// No description provided for @immobilizeVehicle.
  ///
  /// In en, this message translates to:
  /// **'Immobilize vehicle'**
  String get immobilizeVehicle;

  /// No description provided for @confirmingVehicleState.
  ///
  /// In en, this message translates to:
  /// **'Confirming vehicle state change...'**
  String get confirmingVehicleState;

  /// No description provided for @vehicleStateConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Vehicle state confirmed'**
  String get vehicleStateConfirmed;

  /// No description provided for @enterPinToImmobilizeVehicle.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN to immobilize the vehicle.'**
  String get enterPinToImmobilizeVehicle;

  /// No description provided for @enterPinToActivateVehicle.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN to activate the vehicle.'**
  String get enterPinToActivateVehicle;

  /// No description provided for @unableToChangeVehicleState.
  ///
  /// In en, this message translates to:
  /// **'Unable to change vehicle state'**
  String get unableToChangeVehicleState;

  /// No description provided for @subscriptionActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get subscriptionActive;

  /// No description provided for @subscriptionExpiring.
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get subscriptionExpiring;

  /// No description provided for @subscriptionPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get subscriptionPending;

  /// No description provided for @subscriptionGrace.
  ///
  /// In en, this message translates to:
  /// **'Grace period'**
  String get subscriptionGrace;

  /// No description provided for @subscriptionExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get subscriptionExpired;

  /// No description provided for @subscriptionSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get subscriptionSuspended;

  /// No description provided for @subscriptionBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get subscriptionBlocked;

  /// No description provided for @subscriptionUnknown.
  ///
  /// In en, this message translates to:
  /// **'Subscription details unavailable'**
  String get subscriptionUnknown;

  /// No description provided for @subscriptionPeriod.
  ///
  /// In en, this message translates to:
  /// **'Valid from {fromDate} to {toDate}'**
  String subscriptionPeriod(Object fromDate, Object toDate);

  /// No description provided for @subscriptionGraceEnd.
  ///
  /// In en, this message translates to:
  /// **'Grace period ends {date}'**
  String subscriptionGraceEnd(Object date);

  /// No description provided for @subscriptionRemaining.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day left} other{{days} days left}}'**
  String subscriptionRemaining(num days);

  /// No description provided for @subscriptionToday.
  ///
  /// In en, this message translates to:
  /// **'Less than a day left'**
  String get subscriptionToday;

  /// No description provided for @vehiclePlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get vehiclePlan;

  /// No description provided for @planEssential.
  ///
  /// In en, this message translates to:
  /// **'Essential'**
  String get planEssential;

  /// No description provided for @planProtect.
  ///
  /// In en, this message translates to:
  /// **'Protect'**
  String get planProtect;

  /// No description provided for @planTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get planTotal;

  /// No description provided for @geofenceLimitReached.
  ///
  /// In en, this message translates to:
  /// **'{vehicleName} has reached its limit of {limit} geofences.'**
  String geofenceLimitReached(String vehicleName, int limit);

  /// No description provided for @timeAgoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String timeAgoMinutes(int count);

  /// No description provided for @timeAgoHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String timeAgoHours(int count);

  /// No description provided for @timeAgoDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String timeAgoDays(int count);

  /// No description provided for @timeAgoMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month ago} other{{count} months ago}}'**
  String timeAgoMonths(int count);

  /// No description provided for @timeAgoYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year ago} other{{count} years ago}}'**
  String timeAgoYears(int count);

  /// No description provided for @speedKilometersPerHour.
  ///
  /// In en, this message translates to:
  /// **'{speed} km/h'**
  String speedKilometersPerHour(String speed);

  /// No description provided for @distanceKilometers.
  ///
  /// In en, this message translates to:
  /// **'{distance} km'**
  String distanceKilometers(String distance);

  /// No description provided for @distanceMeters.
  ///
  /// In en, this message translates to:
  /// **'{distance} m'**
  String distanceMeters(String distance);

  /// No description provided for @speed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get speed;

  /// No description provided for @trackerResting.
  ///
  /// In en, this message translates to:
  /// **'Likely resting'**
  String get trackerResting;

  /// No description provided for @trackerDelayed.
  ///
  /// In en, this message translates to:
  /// **'Signal delayed'**
  String get trackerDelayed;

  /// No description provided for @trackerAuthentication.
  ///
  /// In en, this message translates to:
  /// **'Last authentication'**
  String get trackerAuthentication;

  /// No description provided for @trackerHeartbeat.
  ///
  /// In en, this message translates to:
  /// **'Last heartbeat'**
  String get trackerHeartbeat;

  /// No description provided for @trackerContact.
  ///
  /// In en, this message translates to:
  /// **'Last contact'**
  String get trackerContact;

  /// No description provided for @trackerPosition.
  ///
  /// In en, this message translates to:
  /// **'Last location'**
  String get trackerPosition;

  /// No description provided for @trackerExternalVolts.
  ///
  /// In en, this message translates to:
  /// **'External power'**
  String get trackerExternalVolts;

  /// No description provided for @trackerSatellites.
  ///
  /// In en, this message translates to:
  /// **'Satellites'**
  String get trackerSatellites;

  /// No description provided for @trackerGsm.
  ///
  /// In en, this message translates to:
  /// **'Cellular signal'**
  String get trackerGsm;

  /// No description provided for @trackerMileageKm.
  ///
  /// In en, this message translates to:
  /// **'Tracker distance'**
  String get trackerMileageKm;

  /// No description provided for @trackerAltitudeMeters.
  ///
  /// In en, this message translates to:
  /// **'Altitude'**
  String get trackerAltitudeMeters;

  /// No description provided for @trackerHeadingDegrees.
  ///
  /// In en, this message translates to:
  /// **'Heading'**
  String get trackerHeadingDegrees;

  /// No description provided for @battery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get battery;

  /// No description provided for @updated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get updated;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @navigate.
  ///
  /// In en, this message translates to:
  /// **'Navigate'**
  String get navigate;

  /// No description provided for @idle.
  ///
  /// In en, this message translates to:
  /// **'Idle'**
  String get idle;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @vehicleSummary.
  ///
  /// In en, this message translates to:
  /// **'{total} total - {online} online'**
  String vehicleSummary(int total, int online);

  /// No description provided for @noVehiclesWithTrackers.
  ///
  /// In en, this message translates to:
  /// **'No vehicles with trackers'**
  String get noVehiclesWithTrackers;

  /// No description provided for @noTripDataForDate.
  ///
  /// In en, this message translates to:
  /// **'No trip data for this date'**
  String get noTripDataForDate;

  /// No description provided for @locationServicesEnabled.
  ///
  /// In en, this message translates to:
  /// **'Location services enabled'**
  String get locationServicesEnabled;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied'**
  String get locationPermissionDenied;

  /// No description provided for @tripReplay.
  ///
  /// In en, this message translates to:
  /// **'Trip replay'**
  String get tripReplay;

  /// No description provided for @realTimeGpsTracking.
  ///
  /// In en, this message translates to:
  /// **'Real-time GPS Tracking'**
  String get realTimeGpsTracking;

  /// No description provided for @noGpsTracker.
  ///
  /// In en, this message translates to:
  /// **'No GPS Tracker'**
  String get noGpsTracker;

  /// No description provided for @linkGpsTrackerToTrack.
  ///
  /// In en, this message translates to:
  /// **'Link a GPS tracker to enable real-time tracking'**
  String get linkGpsTrackerToTrack;

  /// No description provided for @gpsTrackerLinked.
  ///
  /// In en, this message translates to:
  /// **'GPS Tracker Linked'**
  String get gpsTrackerLinked;

  /// No description provided for @lastUpdate.
  ///
  /// In en, this message translates to:
  /// **'Last Update'**
  String get lastUpdate;

  /// No description provided for @noVehiclesYet.
  ///
  /// In en, this message translates to:
  /// **'No Vehicles Yet'**
  String get noVehiclesYet;

  /// No description provided for @addFirstVehicle.
  ///
  /// In en, this message translates to:
  /// **'Add your first vehicle to start tracking its location and get real-time updates.'**
  String get addFirstVehicle;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @signInToContinueTracking.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue tracking'**
  String get signInToContinueTracking;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @signUpToStartTracking.
  ///
  /// In en, this message translates to:
  /// **'Sign up to start tracking'**
  String get signUpToStartTracking;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @confirmYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password'**
  String get confirmYourPassword;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @resetPasswordInstructions.
  ///
  /// In en, this message translates to:
  /// **'Enter your email to receive a password reset link'**
  String get resetPasswordInstructions;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get sendResetLink;

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to Sign In'**
  String get backToSignIn;

  /// No description provided for @checkYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Check Your Email'**
  String get checkYourEmail;

  /// No description provided for @passwordResetSentTo.
  ///
  /// In en, this message translates to:
  /// **'If an account exists, a reset link will be sent to'**
  String get passwordResetSentTo;

  /// No description provided for @resetPasswordInboxInstructions.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox and follow the link to reset your password.'**
  String get resetPasswordInboxInstructions;

  /// No description provided for @checkSpamFolder.
  ///
  /// In en, this message translates to:
  /// **'If you don\'t see the email, check your spam folder.'**
  String get checkSpamFolder;

  /// No description provided for @resendEmail.
  ///
  /// In en, this message translates to:
  /// **'Resend Email'**
  String get resendEmail;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @enterYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get enterYourEmail;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @enterYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterYourPassword;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @enterYourFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get enterYourFullName;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileUpdated;

  /// No description provided for @cameraPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera permission denied'**
  String get cameraPermissionDenied;

  /// No description provided for @unableToSelectProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Unable to select profile photo'**
  String get unableToSelectProfilePhoto;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @changeProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change profile photo'**
  String get changeProfilePhoto;

  /// No description provided for @emailCannotBeChanged.
  ///
  /// In en, this message translates to:
  /// **'Your email address cannot be changed here.'**
  String get emailCannotBeChanged;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @pinLookupFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check your PIN. Check your connection and try again.'**
  String get pinLookupFailed;

  /// No description provided for @setupPermissions.
  ///
  /// In en, this message translates to:
  /// **'Optional permissions'**
  String get setupPermissions;

  /// No description provided for @whyWeAsk.
  ///
  /// In en, this message translates to:
  /// **'Why we ask'**
  String get whyWeAsk;

  /// No description provided for @permissionsIntro.
  ///
  /// In en, this message translates to:
  /// **'You can view your vehicles without these permissions. Change them anytime in Settings.'**
  String get permissionsIntro;

  /// No description provided for @locationWhileUsingApp.
  ///
  /// In en, this message translates to:
  /// **'Location while using the app'**
  String get locationWhileUsingApp;

  /// No description provided for @locationTrackingRequired.
  ///
  /// In en, this message translates to:
  /// **'Center the map on your position.'**
  String get locationTrackingRequired;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationsRequired.
  ///
  /// In en, this message translates to:
  /// **'Receive alerts about your vehicles.'**
  String get notificationsRequired;

  /// No description provided for @requestAll.
  ///
  /// In en, this message translates to:
  /// **'Request All'**
  String get requestAll;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @whyWeNeedThese.
  ///
  /// In en, this message translates to:
  /// **'How permissions are used'**
  String get whyWeNeedThese;

  /// No description provided for @permissionsExplanation.
  ///
  /// In en, this message translates to:
  /// **'Phone location shows your position on the map. Notifications alert you to tracker events. Both are optional.'**
  String get permissionsExplanation;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @granted.
  ///
  /// In en, this message translates to:
  /// **'Granted'**
  String get granted;

  /// No description provided for @requiresSettings.
  ///
  /// In en, this message translates to:
  /// **'Requires Settings'**
  String get requiresSettings;

  /// No description provided for @denied.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get denied;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @locationServices.
  ///
  /// In en, this message translates to:
  /// **'Phone location'**
  String get locationServices;

  /// No description provided for @locationServicesRequired.
  ///
  /// In en, this message translates to:
  /// **'Enable to see your position on the map.'**
  String get locationServicesRequired;

  /// No description provided for @on.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get on;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @editGeofence.
  ///
  /// In en, this message translates to:
  /// **'Edit Geofence'**
  String get editGeofence;

  /// No description provided for @addGeofence.
  ///
  /// In en, this message translates to:
  /// **'Add Geofence'**
  String get addGeofence;

  /// No description provided for @geofenceUpdated.
  ///
  /// In en, this message translates to:
  /// **'Geofence updated'**
  String get geofenceUpdated;

  /// No description provided for @geofenceCreated.
  ///
  /// In en, this message translates to:
  /// **'Geofence created'**
  String get geofenceCreated;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @radiusMeters.
  ///
  /// In en, this message translates to:
  /// **'Radius (meters)'**
  String get radiusMeters;

  /// No description provided for @center.
  ///
  /// In en, this message translates to:
  /// **'Center'**
  String get center;

  /// No description provided for @tapMapToSetCenter.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to set the center.'**
  String get tapMapToSetCenter;

  /// No description provided for @trackerEvaluationDelay.
  ///
  /// In en, this message translates to:
  /// **'Changes can take up to one minute to affect tracker evaluation.'**
  String get trackerEvaluationDelay;

  /// No description provided for @noLinkedVehicles.
  ///
  /// In en, this message translates to:
  /// **'No linked vehicles are available. Link a tracker to a vehicle first.'**
  String get noLinkedVehicles;

  /// No description provided for @triggerOnEnter.
  ///
  /// In en, this message translates to:
  /// **'Trigger on enter'**
  String get triggerOnEnter;

  /// No description provided for @triggerOnExit.
  ///
  /// In en, this message translates to:
  /// **'Trigger on exit'**
  String get triggerOnExit;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @createGeofence.
  ///
  /// In en, this message translates to:
  /// **'Create geofence'**
  String get createGeofence;

  /// No description provided for @selectLinkedVehicle.
  ///
  /// In en, this message translates to:
  /// **'Select at least one linked vehicle'**
  String get selectLinkedVehicle;

  /// No description provided for @enableGeofenceTrigger.
  ///
  /// In en, this message translates to:
  /// **'Enable an enter or exit trigger'**
  String get enableGeofenceTrigger;

  /// No description provided for @noGeofencesYet.
  ///
  /// In en, this message translates to:
  /// **'No geofences yet'**
  String get noGeofencesYet;

  /// No description provided for @createZoneToMonitor.
  ///
  /// In en, this message translates to:
  /// **'Create a zone to monitor linked vehicles.'**
  String get createZoneToMonitor;

  /// No description provided for @deleteGeofence.
  ///
  /// In en, this message translates to:
  /// **'Delete geofence?'**
  String get deleteGeofence;

  /// No description provided for @deleteNamedGeofence.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String deleteNamedGeofence(String name);

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @geofenceVehicleSummary.
  ///
  /// In en, this message translates to:
  /// **'{radius} m | {count} linked {count, plural, =1{vehicle} other{vehicles}}'**
  String geofenceVehicleSummary(String radius, int count);

  /// No description provided for @editVehicle.
  ///
  /// In en, this message translates to:
  /// **'Edit Vehicle'**
  String get editVehicle;

  /// No description provided for @vehicleDetails.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Details'**
  String get vehicleDetails;

  /// No description provided for @vehicleNotFound.
  ///
  /// In en, this message translates to:
  /// **'Vehicle not found'**
  String get vehicleNotFound;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @added.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get added;

  /// No description provided for @trackerLinkedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Tracker linked successfully'**
  String get trackerLinkedSuccessfully;

  /// No description provided for @trackerUnlinkedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Tracker unlinked successfully'**
  String get trackerUnlinkedSuccessfully;

  /// No description provided for @unlinkTracker.
  ///
  /// In en, this message translates to:
  /// **'Unlink Tracker'**
  String get unlinkTracker;

  /// No description provided for @unlinkTrackerConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to unlink the GPS tracker from this vehicle? The tracker will become available for linking to another vehicle.'**
  String get unlinkTrackerConfirmation;

  /// No description provided for @unlink.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get unlink;

  /// No description provided for @vehicleUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Vehicle updated successfully'**
  String get vehicleUpdatedSuccessfully;

  /// No description provided for @vehicleCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Vehicle created successfully'**
  String get vehicleCreatedSuccessfully;

  /// No description provided for @addImagesAfterVehicle.
  ///
  /// In en, this message translates to:
  /// **'You can add images after creating the vehicle.'**
  String get addImagesAfterVehicle;

  /// No description provided for @addPhotosAfterVehicle.
  ///
  /// In en, this message translates to:
  /// **'You can add photos after creating the vehicle.'**
  String get addPhotosAfterVehicle;

  /// No description provided for @createVehicle.
  ///
  /// In en, this message translates to:
  /// **'Create Vehicle'**
  String get createVehicle;

  /// No description provided for @requiredInformation.
  ///
  /// In en, this message translates to:
  /// **'Required Information'**
  String get requiredInformation;

  /// No description provided for @vehicleDetailsOptional.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Details (Optional)'**
  String get vehicleDetailsOptional;

  /// No description provided for @vehicleName.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Name *'**
  String get vehicleName;

  /// No description provided for @vehicleNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., My Car'**
  String get vehicleNameHint;

  /// No description provided for @plateNumber.
  ///
  /// In en, this message translates to:
  /// **'Plate Number *'**
  String get plateNumber;

  /// No description provided for @plateNumberHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., ABC-123'**
  String get plateNumberHint;

  /// No description provided for @brand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get brand;

  /// No description provided for @brandHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Toyota'**
  String get brandHint;

  /// No description provided for @model.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get model;

  /// No description provided for @modelHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Corolla'**
  String get modelHint;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @yearHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., 2020'**
  String get yearHint;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @takePhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhotoTitle;

  /// No description provided for @cameraAccessRequired.
  ///
  /// In en, this message translates to:
  /// **'Camera Access Required'**
  String get cameraAccessRequired;

  /// No description provided for @photoLibraryAccessRequired.
  ///
  /// In en, this message translates to:
  /// **'Photo Library Access Required'**
  String get photoLibraryAccessRequired;

  /// No description provided for @enablePhotoPermission.
  ///
  /// In en, this message translates to:
  /// **'Please enable {permission} access in Settings to add photos.'**
  String enablePhotoPermission(String permission);

  /// No description provided for @photoLibrary.
  ///
  /// In en, this message translates to:
  /// **'Photo Library'**
  String get photoLibrary;

  /// No description provided for @photosPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Photos permission denied'**
  String get photosPermissionDenied;

  /// No description provided for @failedToPickImage.
  ///
  /// In en, this message translates to:
  /// **'Failed to pick image: {error}'**
  String failedToPickImage(String error);

  /// No description provided for @deleteVehicle.
  ///
  /// In en, this message translates to:
  /// **'Delete Vehicle'**
  String get deleteVehicle;

  /// No description provided for @deleteVehicleConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"?'**
  String deleteVehicleConfirmation(String name);

  /// No description provided for @unlinkTrackerOnDelete.
  ///
  /// In en, this message translates to:
  /// **'The tracker ({trackerId}) will be unlinked and become available for linking to another vehicle.'**
  String unlinkTrackerOnDelete(String trackerId);

  /// No description provided for @cannotUndo.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get cannotUndo;

  /// No description provided for @linkGpsTracker.
  ///
  /// In en, this message translates to:
  /// **'Link GPS Tracker'**
  String get linkGpsTracker;

  /// No description provided for @howToLinkTracker.
  ///
  /// In en, this message translates to:
  /// **'How to link a tracker'**
  String get howToLinkTracker;

  /// No description provided for @linkTrackerInstructions.
  ///
  /// In en, this message translates to:
  /// **'1. Find the IMEI number on your GPS tracker device\n2. Enter the 15-digit IMEI number below\n3. Verify the tracker information\n4. Confirm to link the tracker'**
  String get linkTrackerInstructions;

  /// No description provided for @imeiNumber.
  ///
  /// In en, this message translates to:
  /// **'IMEI Number'**
  String get imeiNumber;

  /// No description provided for @enterImei.
  ///
  /// In en, this message translates to:
  /// **'Enter 15-digit IMEI'**
  String get enterImei;

  /// No description provided for @imeiRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the IMEI number'**
  String get imeiRequired;

  /// No description provided for @imeiLength.
  ///
  /// In en, this message translates to:
  /// **'IMEI must be 15 digits'**
  String get imeiLength;

  /// No description provided for @verifyTracker.
  ///
  /// In en, this message translates to:
  /// **'Verify Tracker'**
  String get verifyTracker;

  /// No description provided for @trackerNotFound.
  ///
  /// In en, this message translates to:
  /// **'Tracker not found or already in use'**
  String get trackerNotFound;

  /// No description provided for @trackerFound.
  ///
  /// In en, this message translates to:
  /// **'Tracker Found'**
  String get trackerFound;

  /// No description provided for @provider.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get provider;

  /// No description provided for @linkTrackerToVehicle.
  ///
  /// In en, this message translates to:
  /// **'Link Tracker to Vehicle'**
  String get linkTrackerToVehicle;

  /// No description provided for @imeiHelp.
  ///
  /// In en, this message translates to:
  /// **'The IMEI number can usually be found on a sticker on the device or in the device documentation. QR code scanning will be available soon.'**
  String get imeiHelp;

  /// No description provided for @mapType.
  ///
  /// In en, this message translates to:
  /// **'Map type'**
  String get mapType;

  /// No description provided for @hideTraffic.
  ///
  /// In en, this message translates to:
  /// **'Hide traffic'**
  String get hideTraffic;

  /// No description provided for @showTraffic.
  ///
  /// In en, this message translates to:
  /// **'Show traffic'**
  String get showTraffic;

  /// No description provided for @zoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get zoomIn;

  /// No description provided for @zoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get zoomOut;

  /// No description provided for @myLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get myLocation;

  /// No description provided for @fitAllVehicles.
  ///
  /// In en, this message translates to:
  /// **'Fit all vehicles'**
  String get fitAllVehicles;

  /// No description provided for @normal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get normal;

  /// No description provided for @satellite.
  ///
  /// In en, this message translates to:
  /// **'Satellite'**
  String get satellite;

  /// No description provided for @terrain.
  ///
  /// In en, this message translates to:
  /// **'Terrain'**
  String get terrain;

  /// No description provided for @hybrid.
  ///
  /// In en, this message translates to:
  /// **'Hybrid'**
  String get hybrid;

  /// No description provided for @playbackSpeed.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get playbackSpeed;

  /// No description provided for @speedMultiplier.
  ///
  /// In en, this message translates to:
  /// **'{speed}x speed'**
  String speedMultiplier(String speed);

  /// No description provided for @closeReplay.
  ///
  /// In en, this message translates to:
  /// **'Close replay'**
  String get closeReplay;

  /// No description provided for @pauseReplay.
  ///
  /// In en, this message translates to:
  /// **'Pause replay'**
  String get pauseReplay;

  /// No description provided for @playReplay.
  ///
  /// In en, this message translates to:
  /// **'Play replay'**
  String get playReplay;

  /// No description provided for @restartReplay.
  ///
  /// In en, this message translates to:
  /// **'Restart replay'**
  String get restartReplay;

  /// No description provided for @locationPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Location Permission Required'**
  String get locationPermissionRequired;

  /// No description provided for @locationPermissionPermanentlyDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission is permanently denied. Please enable it in app settings to use this feature.'**
  String get locationPermissionPermanentlyDenied;

  /// No description provided for @enableLocationServices.
  ///
  /// In en, this message translates to:
  /// **'Enable Location Services'**
  String get enableLocationServices;

  /// No description provided for @locationServicesTurnedOff.
  ///
  /// In en, this message translates to:
  /// **'Location services are turned off.\n\nPlease enable them in system settings to use My Location and real-time updates.'**
  String get locationServicesTurnedOff;

  /// No description provided for @locationServicesOffBanner.
  ///
  /// In en, this message translates to:
  /// **'Location services are off. Enable them for accurate tracking.'**
  String get locationServicesOffBanner;

  /// No description provided for @enable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get enable;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @openingNavigation.
  ///
  /// In en, this message translates to:
  /// **'Opening navigation to {name}...'**
  String openingNavigation(String name);

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFound;

  /// No description provided for @goHome.
  ///
  /// In en, this message translates to:
  /// **'Go Home'**
  String get goHome;

  /// No description provided for @grantPermission.
  ///
  /// In en, this message translates to:
  /// **'Grant Permission'**
  String get grantPermission;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @cameraAccessDescription.
  ///
  /// In en, this message translates to:
  /// **'Please allow camera access to take photos of your vehicle.'**
  String get cameraAccessDescription;

  /// No description provided for @photoLibraryAccessDescription.
  ///
  /// In en, this message translates to:
  /// **'Please allow photo library access to select images for your vehicle.'**
  String get photoLibraryAccessDescription;

  /// No description provided for @locationAccessDescription.
  ///
  /// In en, this message translates to:
  /// **'Please allow location access to track your vehicle.'**
  String get locationAccessDescription;

  /// No description provided for @backgroundLocationDescription.
  ///
  /// In en, this message translates to:
  /// **'Please allow background location access for continuous tracking.'**
  String get backgroundLocationDescription;

  /// No description provided for @notificationsDescription.
  ///
  /// In en, this message translates to:
  /// **'Please enable notifications to receive alerts about your vehicles.'**
  String get notificationsDescription;

  /// No description provided for @storageAccessDescription.
  ///
  /// In en, this message translates to:
  /// **'Please allow storage access to save vehicle images.'**
  String get storageAccessDescription;

  /// No description provided for @backgroundLocationRequired.
  ///
  /// In en, this message translates to:
  /// **'Background Location Required'**
  String get backgroundLocationRequired;

  /// No description provided for @notificationsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications Disabled'**
  String get notificationsDisabled;

  /// No description provided for @storageAccessRequired.
  ///
  /// In en, this message translates to:
  /// **'Storage Access Required'**
  String get storageAccessRequired;

  /// No description provided for @cameraAccessShort.
  ///
  /// In en, this message translates to:
  /// **'Camera access is required'**
  String get cameraAccessShort;

  /// No description provided for @photoLibraryAccessShort.
  ///
  /// In en, this message translates to:
  /// **'Photo library access is required'**
  String get photoLibraryAccessShort;

  /// No description provided for @locationAccessShort.
  ///
  /// In en, this message translates to:
  /// **'Location access is required'**
  String get locationAccessShort;

  /// No description provided for @notificationsDisabledShort.
  ///
  /// In en, this message translates to:
  /// **'Notifications are disabled'**
  String get notificationsDisabledShort;

  /// No description provided for @storageAccessShort.
  ///
  /// In en, this message translates to:
  /// **'Storage access is required'**
  String get storageAccessShort;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get firstName;

  /// No description provided for @enterYourFirstName.
  ///
  /// In en, this message translates to:
  /// **'Enter your first name'**
  String get enterYourFirstName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get lastName;

  /// No description provided for @enterYourLastName.
  ///
  /// In en, this message translates to:
  /// **'Enter your last name'**
  String get enterYourLastName;

  /// No description provided for @secondLastName.
  ///
  /// In en, this message translates to:
  /// **'Second last name'**
  String get secondLastName;

  /// No description provided for @enterYourSecondLastName.
  ///
  /// In en, this message translates to:
  /// **'Enter your second last name'**
  String get enterYourSecondLastName;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @birthDate.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get birthDate;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @preferNotToSay.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get preferNotToSay;

  /// No description provided for @selectGender.
  ///
  /// In en, this message translates to:
  /// **'Select your gender'**
  String get selectGender;

  /// No description provided for @selectBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Select your date of birth'**
  String get selectBirthDate;

  /// No description provided for @trips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get trips;

  /// No description provided for @tripHistory.
  ///
  /// In en, this message translates to:
  /// **'Trip history'**
  String get tripHistory;

  /// No description provided for @noTripsYet.
  ///
  /// In en, this message translates to:
  /// **'No completed trips yet'**
  String get noTripsYet;

  /// No description provided for @startTrip.
  ///
  /// In en, this message translates to:
  /// **'Start trip'**
  String get startTrip;

  /// No description provided for @endTrip.
  ///
  /// In en, this message translates to:
  /// **'End trip'**
  String get endTrip;

  /// No description provided for @activeTrip.
  ///
  /// In en, this message translates to:
  /// **'Active trip'**
  String get activeTrip;

  /// No description provided for @selectVehicleToStartTrip.
  ///
  /// In en, this message translates to:
  /// **'Select a linked vehicle to begin a trip.'**
  String get selectVehicleToStartTrip;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @tracker.
  ///
  /// In en, this message translates to:
  /// **'Tracker'**
  String get tracker;

  /// No description provided for @tripDetails.
  ///
  /// In en, this message translates to:
  /// **'Trip details'**
  String get tripDetails;

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @maxSpeed.
  ///
  /// In en, this message translates to:
  /// **'Max speed'**
  String get maxSpeed;

  /// No description provided for @points.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get points;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkTheme;

  /// No description provided for @loadingTripHistory.
  ///
  /// In en, this message translates to:
  /// **'Loading route history...'**
  String get loadingTripHistory;

  /// No description provided for @colorWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get colorWhite;

  /// No description provided for @colorBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get colorBlack;

  /// No description provided for @colorSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get colorSilver;

  /// No description provided for @colorGray.
  ///
  /// In en, this message translates to:
  /// **'Gray'**
  String get colorGray;

  /// No description provided for @colorRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get colorRed;

  /// No description provided for @colorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get colorBlue;

  /// No description provided for @colorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get colorGreen;

  /// No description provided for @colorYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get colorYellow;

  /// No description provided for @colorOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get colorOrange;

  /// No description provided for @colorBrown.
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get colorBrown;

  /// No description provided for @colorBeige.
  ///
  /// In en, this message translates to:
  /// **'Beige'**
  String get colorBeige;

  /// No description provided for @colorGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get colorGold;

  /// No description provided for @vehicleYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get vehicleYear;

  /// No description provided for @geofenceEnterEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Geofence entered'**
  String get geofenceEnterEventTitle;

  /// No description provided for @geofenceEnterEventMessage.
  ///
  /// In en, this message translates to:
  /// **'Your vehicle {vehicleName} entered {geofenceName}.'**
  String geofenceEnterEventMessage(String vehicleName, String geofenceName);

  /// No description provided for @geofenceEnterEventMessageWithoutGeofence.
  ///
  /// In en, this message translates to:
  /// **'Your vehicle {vehicleName} entered a geofence.'**
  String geofenceEnterEventMessageWithoutGeofence(String vehicleName);

  /// No description provided for @geofenceExitEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Geofence exited'**
  String get geofenceExitEventTitle;

  /// No description provided for @geofenceExitEventMessage.
  ///
  /// In en, this message translates to:
  /// **'Your vehicle {vehicleName} exited {geofenceName}.'**
  String geofenceExitEventMessage(String vehicleName, String geofenceName);

  /// No description provided for @geofenceExitEventMessageWithoutGeofence.
  ///
  /// In en, this message translates to:
  /// **'Your vehicle {vehicleName} exited a geofence.'**
  String geofenceExitEventMessageWithoutGeofence(String vehicleName);

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Let\'s go'**
  String get getStarted;

  /// No description provided for @onboardingVehiclesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your vehicles, always close'**
  String get onboardingVehiclesTitle;

  /// No description provided for @onboardingVehiclesBody.
  ///
  /// In en, this message translates to:
  /// **'Keep the important vehicles in one simple place.'**
  String get onboardingVehiclesBody;

  /// No description provided for @onboardingMapTitle.
  ///
  /// In en, this message translates to:
  /// **'See what matters in real time'**
  String get onboardingMapTitle;

  /// No description provided for @onboardingMapBody.
  ///
  /// In en, this message translates to:
  /// **'Open the map to see each vehicle\'s latest location.'**
  String get onboardingMapBody;

  /// No description provided for @onboardingAlertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stay one step ahead'**
  String get onboardingAlertsTitle;

  /// No description provided for @onboardingAlertsBody.
  ///
  /// In en, this message translates to:
  /// **'Get notified when a vehicle enters or leaves your important zones.'**
  String get onboardingAlertsBody;

  /// No description provided for @onboardingReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re ready to move with confidence'**
  String get onboardingReadyTitle;

  /// No description provided for @onboardingReadyBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ll help you keep every trip in sight.'**
  String get onboardingReadyBody;

  /// No description provided for @restartGuide.
  ///
  /// In en, this message translates to:
  /// **'View app guide'**
  String get restartGuide;

  /// No description provided for @restartGuideSubtitle.
  ///
  /// In en, this message translates to:
  /// **'See the welcome guide and tips again'**
  String get restartGuideSubtitle;

  /// No description provided for @setupSecurityPin.
  ///
  /// In en, this message translates to:
  /// **'Set up your security PIN'**
  String get setupSecurityPin;

  /// No description provided for @changeSecurityPin.
  ///
  /// In en, this message translates to:
  /// **'Change security PIN'**
  String get changeSecurityPin;

  /// No description provided for @confirmIdentity.
  ///
  /// In en, this message translates to:
  /// **'Confirm your identity'**
  String get confirmIdentity;

  /// No description provided for @identityFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not verify your identity. Try again.'**
  String get identityFailed;

  /// No description provided for @pinRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the request. Check your PIN status.'**
  String get pinRequestFailed;

  /// No description provided for @pinTryLater.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later.'**
  String get pinTryLater;

  /// No description provided for @pinRetryAfter.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {seconds} s.'**
  String pinRetryAfter(int seconds);

  /// No description provided for @securityPin.
  ///
  /// In en, this message translates to:
  /// **'Security PIN'**
  String get securityPin;

  /// No description provided for @securityPinDescription.
  ///
  /// In en, this message translates to:
  /// **'Protect tracker unlinking with a 6-digit PIN.'**
  String get securityPinDescription;

  /// No description provided for @securityPinSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Set or change the PIN used to unlink trackers'**
  String get securityPinSettingsDescription;

  /// No description provided for @securityPinLength.
  ///
  /// In en, this message translates to:
  /// **'PIN must contain 6 digits'**
  String get securityPinLength;

  /// No description provided for @confirmSecurityPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm your PIN'**
  String get confirmSecurityPin;

  /// No description provided for @securityPinDoesNotMatch.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match'**
  String get securityPinDoesNotMatch;

  /// No description provided for @enableBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Use biometrics'**
  String get enableBiometrics;

  /// No description provided for @enableBiometricsDescription.
  ///
  /// In en, this message translates to:
  /// **'Use Face ID, face recognition, or fingerprint to authorize unlinking.'**
  String get enableBiometricsDescription;

  /// No description provided for @securityPinRequired.
  ///
  /// In en, this message translates to:
  /// **'Set up a security PIN'**
  String get securityPinRequired;

  /// No description provided for @securityPinRequiredDescription.
  ///
  /// In en, this message translates to:
  /// **'Set up a PIN in Settings before unlinking a tracker.'**
  String get securityPinRequiredDescription;

  /// No description provided for @enterSecurityPinToUnlink.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN to unlink the tracker.'**
  String get enterSecurityPinToUnlink;

  /// No description provided for @incorrectSecurityPin.
  ///
  /// In en, this message translates to:
  /// **'Incorrect PIN'**
  String get incorrectSecurityPin;

  /// No description provided for @biometricsFailedUsePin.
  ///
  /// In en, this message translates to:
  /// **'We could not verify your identity. Enter your PIN manually.'**
  String get biometricsFailedUsePin;

  /// No description provided for @biometricsAuthenticationReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm your identity to unlink the tracker.'**
  String get biometricsAuthenticationReason;

  /// No description provided for @revokeSecurityPin.
  ///
  /// In en, this message translates to:
  /// **'Revoke security PIN'**
  String get revokeSecurityPin;

  /// No description provided for @revokeSecurityPinConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Revoking the PIN will allow tracker unlinking without authentication. Do you want to continue?'**
  String get revokeSecurityPinConfirmation;

  /// No description provided for @revoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get revoke;

  /// No description provided for @enterCurrentSecurityPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your current PIN to manage security.'**
  String get enterCurrentSecurityPin;

  /// No description provided for @unlinkTrackerBeforeDelete.
  ///
  /// In en, this message translates to:
  /// **'You cannot delete this vehicle while it has a linked tracker. Unlink it first.'**
  String get unlinkTrackerBeforeDelete;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @manageAlerts.
  ///
  /// In en, this message translates to:
  /// **'Manage alerts'**
  String get manageAlerts;

  /// No description provided for @manageAlertsDescription.
  ///
  /// In en, this message translates to:
  /// **'Configure geofence alerts'**
  String get manageAlertsDescription;

  /// No description provided for @friends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get friends;

  /// No description provided for @myFriends.
  ///
  /// In en, this message translates to:
  /// **'My friends'**
  String get myFriends;

  /// No description provided for @requests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get requests;

  /// No description provided for @locationsTab.
  ///
  /// In en, this message translates to:
  /// **'Locations'**
  String get locationsTab;

  /// No description provided for @friendsStatus.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get friendsStatus;

  /// No description provided for @locationSharing.
  ///
  /// In en, this message translates to:
  /// **'Location sharing'**
  String get locationSharing;

  /// No description provided for @friendRequests.
  ///
  /// In en, this message translates to:
  /// **'Friend requests'**
  String get friendRequests;

  /// No description provided for @friendSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Exact username or email'**
  String get friendSearchLabel;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @addFriend.
  ///
  /// In en, this message translates to:
  /// **'Add friend'**
  String get addFriend;

  /// No description provided for @incomingRequests.
  ///
  /// In en, this message translates to:
  /// **'Incoming requests'**
  String get incomingRequests;

  /// No description provided for @outgoingRequests.
  ///
  /// In en, this message translates to:
  /// **'Outgoing requests'**
  String get outgoingRequests;

  /// No description provided for @noIncomingRequests.
  ///
  /// In en, this message translates to:
  /// **'No incoming requests.'**
  String get noIncomingRequests;

  /// No description provided for @noOutgoingRequests.
  ///
  /// In en, this message translates to:
  /// **'No outgoing requests.'**
  String get noOutgoingRequests;

  /// No description provided for @noFriendRequests.
  ///
  /// In en, this message translates to:
  /// **'No friend requests.'**
  String get noFriendRequests;

  /// No description provided for @noFriendsYet.
  ///
  /// In en, this message translates to:
  /// **'No friends yet.'**
  String get noFriendsYet;

  /// No description provided for @friendRequestReceived.
  ///
  /// In en, this message translates to:
  /// **'Wants to be your friend'**
  String get friendRequestReceived;

  /// No description provided for @friendRequestPending.
  ///
  /// In en, this message translates to:
  /// **'Request pending'**
  String get friendRequestPending;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @removeFriend.
  ///
  /// In en, this message translates to:
  /// **'Remove friend'**
  String get removeFriend;

  /// No description provided for @block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// No description provided for @blocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get blocked;

  /// No description provided for @blockedUsers.
  ///
  /// In en, this message translates to:
  /// **'Blocked users'**
  String get blockedUsers;

  /// No description provided for @noBlockedUsers.
  ///
  /// In en, this message translates to:
  /// **'No blocked users.'**
  String get noBlockedUsers;

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @receivedLocationShares.
  ///
  /// In en, this message translates to:
  /// **'Received location shares'**
  String get receivedLocationShares;

  /// No description provided for @yourLocationShares.
  ///
  /// In en, this message translates to:
  /// **'Your location shares'**
  String get yourLocationShares;

  /// No description provided for @noReceivedShares.
  ///
  /// In en, this message translates to:
  /// **'No received shares.'**
  String get noReceivedShares;

  /// No description provided for @noLocationShares.
  ///
  /// In en, this message translates to:
  /// **'No active or previous shares.'**
  String get noLocationShares;

  /// No description provided for @shareLocation.
  ///
  /// In en, this message translates to:
  /// **'Share location'**
  String get shareLocation;

  /// No description provided for @shareSelectFriendTitle.
  ///
  /// In en, this message translates to:
  /// **'Select a friend'**
  String get shareSelectFriendTitle;

  /// No description provided for @shareSelectVehiclesTitle.
  ///
  /// In en, this message translates to:
  /// **'Select vehicles to share'**
  String get shareSelectVehiclesTitle;

  /// No description provided for @shareSelectDurationTitle.
  ///
  /// In en, this message translates to:
  /// **'Select sharing duration'**
  String get shareSelectDurationTitle;

  /// No description provided for @shareNoFriends.
  ///
  /// In en, this message translates to:
  /// **'Add an accepted friend before sharing a location.'**
  String get shareNoFriends;

  /// No description provided for @shareNoLinkedVehicles.
  ///
  /// In en, this message translates to:
  /// **'No vehicles with a linked tracker are available to share.'**
  String get shareNoLinkedVehicles;

  /// No description provided for @socialAuthenticationRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to share a location.'**
  String get socialAuthenticationRequired;

  /// No description provided for @shareDuration15Minutes.
  ///
  /// In en, this message translates to:
  /// **'15 minutes'**
  String get shareDuration15Minutes;

  /// No description provided for @shareDuration30Minutes.
  ///
  /// In en, this message translates to:
  /// **'30 minutes'**
  String get shareDuration30Minutes;

  /// No description provided for @shareDuration1Hour.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get shareDuration1Hour;

  /// No description provided for @shareDuration4Hours.
  ///
  /// In en, this message translates to:
  /// **'4 hours'**
  String get shareDuration4Hours;

  /// No description provided for @shareDuration8Hours.
  ///
  /// In en, this message translates to:
  /// **'8 hours'**
  String get shareDuration8Hours;

  /// No description provided for @shareDurationUntilRevoked.
  ///
  /// In en, this message translates to:
  /// **'Until revoked'**
  String get shareDurationUntilRevoked;

  /// No description provided for @shareStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get shareStatusActive;

  /// No description provided for @shareStatusRevoked.
  ///
  /// In en, this message translates to:
  /// **'Revoked'**
  String get shareStatusRevoked;

  /// No description provided for @shareStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get shareStatusExpired;

  /// No description provided for @shareStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get shareStatusUnknown;

  /// No description provided for @shareSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{vehicle} other{vehicles}} | {duration} | {status}'**
  String shareSummary(int count, String duration, String status);

  /// No description provided for @shareFrom.
  ///
  /// In en, this message translates to:
  /// **'Share from {name}'**
  String shareFrom(String name);

  /// No description provided for @shareTo.
  ///
  /// In en, this message translates to:
  /// **'To {name}'**
  String shareTo(String name);

  /// No description provided for @locations.
  ///
  /// In en, this message translates to:
  /// **'Locations'**
  String get locations;

  /// No description provided for @sharedLocationDetails.
  ///
  /// In en, this message translates to:
  /// **'Vehicle {vehicleId} | {time}'**
  String sharedLocationDetails(String vehicleId, String time);

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get notAvailable;

  /// No description provided for @noTimestamp.
  ///
  /// In en, this message translates to:
  /// **'No timestamp'**
  String get noTimestamp;

  /// No description provided for @temporarySharedLocation.
  ///
  /// In en, this message translates to:
  /// **'Temporarily shared location'**
  String get temporarySharedLocation;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @guestUser.
  ///
  /// In en, this message translates to:
  /// **'there'**
  String get guestUser;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeTagline.
  ///
  /// In en, this message translates to:
  /// **'Your world, more secure'**
  String get homeTagline;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// No description provided for @liveLocation.
  ///
  /// In en, this message translates to:
  /// **'Live location'**
  String get liveLocation;

  /// No description provided for @zonesAndAlerts.
  ///
  /// In en, this message translates to:
  /// **'Zones & alerts'**
  String get zonesAndAlerts;

  /// No description provided for @recentEvents.
  ///
  /// In en, this message translates to:
  /// **'Recent events'**
  String get recentEvents;

  /// No description provided for @usageAndReports.
  ///
  /// In en, this message translates to:
  /// **'Usage & reports'**
  String get usageAndReports;

  /// No description provided for @realTime.
  ///
  /// In en, this message translates to:
  /// **'Real time'**
  String get realTime;

  /// No description provided for @alerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alerts;

  /// No description provided for @trackerPlans.
  ///
  /// In en, this message translates to:
  /// **'DT Tracker plans'**
  String get trackerPlans;

  /// No description provided for @planSelectionIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose the protection each vehicle needs.'**
  String get planSelectionIntro;

  /// No description provided for @planEssentialDescription.
  ///
  /// In en, this message translates to:
  /// **'Real-time location, 7 days of history, and 2 geofences.'**
  String get planEssentialDescription;

  /// No description provided for @planProtectDescription.
  ///
  /// In en, this message translates to:
  /// **'Everything in Essential, 30 days, location sharing, and remote immobilization.'**
  String get planProtectDescription;

  /// No description provided for @planTotalDescription.
  ///
  /// In en, this message translates to:
  /// **'Everything in Protect, 12 months, unlimited geofences, and advanced protection.'**
  String get planTotalDescription;

  /// No description provided for @planEssentialFeatureLocation.
  ///
  /// In en, this message translates to:
  /// **'Real-time GPS location'**
  String get planEssentialFeatureLocation;

  /// No description provided for @planEssentialFeatureStatus.
  ///
  /// In en, this message translates to:
  /// **'Vehicle and tracker status'**
  String get planEssentialFeatureStatus;

  /// No description provided for @planEssentialFeatureHistory.
  ///
  /// In en, this message translates to:
  /// **'7 days of history and 2 geofences'**
  String get planEssentialFeatureHistory;

  /// No description provided for @planProtectFeatureIncluded.
  ///
  /// In en, this message translates to:
  /// **'Everything included in Essential'**
  String get planProtectFeatureIncluded;

  /// No description provided for @planProtectFeatureHistory.
  ///
  /// In en, this message translates to:
  /// **'30 days of history and 10 geofences'**
  String get planProtectFeatureHistory;

  /// No description provided for @planProtectFeatureSharing.
  ///
  /// In en, this message translates to:
  /// **'Location sharing and remote immobilization'**
  String get planProtectFeatureSharing;

  /// No description provided for @planTotalFeatureIncluded.
  ///
  /// In en, this message translates to:
  /// **'Everything included in Protect'**
  String get planTotalFeatureIncluded;

  /// No description provided for @planTotalFeatureHistory.
  ///
  /// In en, this message translates to:
  /// **'12 months of history and unlimited geofences'**
  String get planTotalFeatureHistory;

  /// No description provided for @planTotalFeatureProtection.
  ///
  /// In en, this message translates to:
  /// **'Theft mode, intensive tracking, and authorized users'**
  String get planTotalFeatureProtection;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noData;

  /// No description provided for @invalidYear.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid year'**
  String get invalidYear;

  /// No description provided for @noGps.
  ///
  /// In en, this message translates to:
  /// **'No GPS'**
  String get noGps;

  /// No description provided for @gps.
  ///
  /// In en, this message translates to:
  /// **'GPS'**
  String get gps;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get or;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @closePreview.
  ///
  /// In en, this message translates to:
  /// **'Close preview'**
  String get closePreview;

  /// No description provided for @playbackProgress.
  ///
  /// In en, this message translates to:
  /// **'{position} / {total}'**
  String playbackProgress(int position, int total);

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @noPhotosYet.
  ///
  /// In en, this message translates to:
  /// **'No photos yet'**
  String get noPhotosYet;

  /// No description provided for @deleteExclusiveZones.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 geofence assigned only to this vehicle will also be deleted.} other{{count} geofences assigned only to this vehicle will also be deleted.}}'**
  String deleteExclusiveZones(int count);

  /// No description provided for @keepSharedZones.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 shared geofence will be kept.} other{{count} shared geofences will be kept.}} Only this vehicle will be removed.'**
  String keepSharedZones(int count);

  /// No description provided for @deleteWithZones.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Delete vehicle and geofence} other{Delete vehicle and geofences}}'**
  String deleteWithZones(int count);

  /// No description provided for @geofenceDeletionLimit.
  ///
  /// In en, this message translates to:
  /// **'More than 240 geofences are assigned. Contact support to review the assignments.'**
  String get geofenceDeletionLimit;

  /// No description provided for @accessoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Immobilization'**
  String get accessoryTitle;

  /// No description provided for @accessoryVerified.
  ///
  /// In en, this message translates to:
  /// **'Installed and verified'**
  String get accessoryVerified;

  /// No description provided for @accessoryPending.
  ///
  /// In en, this message translates to:
  /// **'Installation pending'**
  String get accessoryPending;

  /// No description provided for @accessoryReview.
  ///
  /// In en, this message translates to:
  /// **'New verification required'**
  String get accessoryReview;

  /// No description provided for @accessoryRemoved.
  ///
  /// In en, this message translates to:
  /// **'Relay removed'**
  String get accessoryRemoved;

  /// No description provided for @accessoryInactive.
  ///
  /// In en, this message translates to:
  /// **'No active subscription.'**
  String get accessoryInactive;

  /// No description provided for @accessoryUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Requires Protect or Total.'**
  String get accessoryUpgrade;

  /// No description provided for @accessoryInstall.
  ///
  /// In en, this message translates to:
  /// **'Contact support to verify installation.'**
  String get accessoryInstall;

  /// No description provided for @accessoryQualified.
  ///
  /// In en, this message translates to:
  /// **'Plan and installation verified.'**
  String get accessoryQualified;

  /// No description provided for @accessoryDisabled.
  ///
  /// In en, this message translates to:
  /// **'Immobilization is disabled.'**
  String get accessoryDisabled;

  /// No description provided for @accessoryRetry.
  ///
  /// In en, this message translates to:
  /// **'Refresh accessory'**
  String get accessoryRetry;

  /// No description provided for @accessoryError.
  ///
  /// In en, this message translates to:
  /// **'Could not verify accessory.'**
  String get accessoryError;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
