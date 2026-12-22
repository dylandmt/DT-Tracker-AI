import 'dart:async';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../permissions/permission_status.dart';
import 'notification_payload.dart';
import 'push_device_backend_datasource.dart';

class NotificationService {
  static const _deviceIdKey = 'push_device_id';
  static const _channelId = 'dt_tracker_geofence';

  final FirebaseAuth _auth;
  final FirebaseMessaging _messaging;
  final FlutterLocalNotificationsPlugin _localNotifications;
  final SharedPreferences _preferences;
  final Uuid _uuid;
  final PushDeviceBackendDataSource _backendDataSource;

  final _notificationActions =
      StreamController<NotificationPayload>.broadcast();

  StreamSubscription<User?>? _session;
  StreamSubscription<String>? _tokenRefreshSubscription;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<RemoteMessage>? _openedAppSubscription;

  bool _initialized = false;

  NotificationService({
    required FirebaseAuth auth,
    required FirebaseMessaging messaging,
    required FlutterLocalNotificationsPlugin localNotifications,
    required SharedPreferences preferences,
    required Uuid uuid,
    required PushDeviceBackendDataSource backendDataSource,
  }) : _auth = auth,
       _messaging = messaging,
       _localNotifications = localNotifications,
       _preferences = preferences,
       _uuid = uuid,
       _backendDataSource = backendDataSource;

  Stream<NotificationPayload> get notificationActions =>
      _notificationActions.stream;

  Future<void> initialize() async {
    if (_initialized || (!Platform.isAndroid && !Platform.isIOS)) {
      return;
    }

    _initialized = true;

    if (Platform.isAndroid) {
      const initializationSettings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );

      await _localNotifications.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (response) {
          final payload = NotificationPayload.tryFromJson(response.payload);

          if (_auth.currentUser != null && payload != null) {
            _notificationActions.add(payload);
          }
        },
      );

      const channel = AndroidNotificationChannel(
        _channelId,
        'Geofence alerts',
        description: 'Notifications when a vehicle enters or exits a geofence.',
        importance: Importance.high,
      );

      await _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(channel);
    }

    _foregroundSubscription = FirebaseMessaging.onMessage.listen(
      _handleForegroundMessage,
    );

    _openedAppSubscription = FirebaseMessaging.onMessageOpenedApp.listen(
      _handleOpenedMessage,
    );

    _tokenRefreshSubscription = _messaging.onTokenRefresh.listen(
      _registerToken,
      onError: (Object _) {
        /* Retry on the next session. */
      },
    );
    var wasAuthenticated = _auth.currentUser != null;
    _session = _auth.authStateChanges().listen((user) {
      if (user != null) {
        unawaited(syncIfAuthorized());
      } else if (wasAuthenticated) {
        unawaited(_clearNotifications());
      }
      wasAuthenticated = user != null;
    });
    unawaited(_processInitialMessage());
  }

  Future<void> _clearNotifications() async {
    try {
      await _localNotifications.cancelAll();
    } catch (_) {
      /* OS unavailable */
    }
    try {
      if (_auth.currentUser == null) await _messaging.deleteToken();
    } catch (_) {
      /* Offline device */
    }
  }

  Future<void> syncIfAuthorized() async {
    try {
      if ((await notificationPermissionStatus()).isGranted) {
        await _syncCurrentToken();
      }
    } catch (_) {
      // Push registration must never block login.
    }
  }

  Future<AppPermissionStatus> notificationPermissionStatus() async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      return AppPermissionStatus.denied;
    }

    final settings = await _messaging.getNotificationSettings();

    return switch (settings.authorizationStatus) {
      AuthorizationStatus.authorized ||
      AuthorizationStatus.provisional => AppPermissionStatus.granted,

      AuthorizationStatus.denied => AppPermissionStatus.denied,

      AuthorizationStatus.notDetermined => AppPermissionStatus.unknown,
    };
  }

  /// This is the sole notification permission request
  /// in the setup flow.
  Future<AppPermissionStatus> requestPermissionAndRegister() async {
    await initialize();

    if (!Platform.isAndroid && !Platform.isIOS) {
      return AppPermissionStatus.denied;
    }

    final currentStatus = await notificationPermissionStatus();

    if (currentStatus.isGranted) {
      await _syncCurrentToken();
      return currentStatus;
    }

    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    final status = switch (settings.authorizationStatus) {
      AuthorizationStatus.authorized ||
      AuthorizationStatus.provisional => AppPermissionStatus.granted,

      AuthorizationStatus.denied => AppPermissionStatus.denied,

      AuthorizationStatus.notDetermined => AppPermissionStatus.unknown,
    };

    if (status.isGranted) {
      await _syncCurrentToken();
    }

    return status;
  }

  Future<void> _syncCurrentToken() async {
    try {
      if (Platform.isIOS) {
        final apns = await _messaging.getAPNSToken();
        if (apns == null || apns.isEmpty) return;
      }
      final token = await _messaging.getToken();
      if (token != null && token.isNotEmpty) await _registerToken(token);
    } catch (_) {
      // FCM may be temporarily unavailable.
    }
  }

  Future<void> _registerToken(String token) async {
    try {
      if (_auth.currentUser == null ||
          !(await notificationPermissionStatus()).isGranted) {
        return;
      }
      await _backendDataSource.registerPushToken(
        deviceId: await _getDeviceId(),
        pushToken: token,
      );
    } catch (_) {
      // Retry on refresh or the next session. Never log identifiers or tokens.
    }
  }

  Future<String> _getDeviceId() async {
    final existingId = _preferences.getString(_deviceIdKey);

    if (existingId != null && existingId.isNotEmpty) {
      return existingId;
    }

    final deviceId = _uuid.v4();

    await _preferences.setString(_deviceIdKey, deviceId);

    return deviceId;
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final payload = NotificationPayload.fromData(message.data);

    if (_auth.currentUser == null || !payload.isSupportedEvent) {
      return;
    }

    if (Platform.isAndroid) {
      await _localNotifications.show(
        DateTime.now().millisecondsSinceEpoch.remainder(1 << 31),
        message.notification?.title ?? 'DT Tracker',
        message.notification?.body ?? 'Geofence alert received.',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            'Geofence alerts',
            channelDescription:
                'Notifications when a vehicle enters or exits a geofence.',
            importance: Importance.high,
            priority: Priority.high,
            visibility: NotificationVisibility.secret,
          ),
        ),
        payload: payload.toJson(),
      );
    }
  }

  void _handleOpenedMessage(RemoteMessage message) {
    final payload = NotificationPayload.fromData(message.data);

    if (_auth.currentUser == null || !payload.isSupportedEvent) {
      return;
    }

    _notificationActions.add(payload);
  }

  Future<void> dispose() async {
    await _session?.cancel();
    await _tokenRefreshSubscription?.cancel();

    await _foregroundSubscription?.cancel();

    await _openedAppSubscription?.cancel();

    await _notificationActions.close();
  }

  Future<void> _processInitialMessage() async {
    try {
      final initialMessage = await _messaging.getInitialMessage().timeout(
        const Duration(seconds: 5),
      );

      if (initialMessage != null) {
        _handleOpenedMessage(initialMessage);
      }
    } catch (_) {
      // Opening a push notification must not prevent a normal launch.
    }
  }
}
