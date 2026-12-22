import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/permissions/permission_handler.dart';
import '../../../../core/permissions/permission_status.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../core/security/tracker_security_service.dart';
import '../../../../core/security/biometric_access.dart';
import '../../../../core/security/biometric_access_tile.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../injection_container.dart';

import '../../../auth/utils/permission_gate.dart';

/// Optional preferences, also available from Settings.
class SetupPermissionsPage extends StatefulWidget {
  const SetupPermissionsPage({super.key});

  @override
  State<SetupPermissionsPage> createState() => _SetupPermissionsPageState();
}

class _SetupPermissionsPageState extends State<SetupPermissionsPage>
    with WidgetsBindingObserver {
  final _handler = sl<AppPermissionHandler>();
  final _notificationService = sl<NotificationService>();

  AppPermissionStatus _location = AppPermissionStatus.unknown;
  AppPermissionStatus _notification = AppPermissionStatus.unknown;
  bool _locationServicesEnabled = true;

  bool _continuing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshStatuses();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshStatuses();
      _notificationService.syncIfAuthorized();
    }
  }

  Future<void> _refreshStatuses() async {
    try {
      final loc = await _handler.checkPermission(AppPermission.location);
      final noti = await _notificationService.notificationPermissionStatus();
      final servicesEnabled = await Geolocator.isLocationServiceEnabled();
      if (!mounted) return;
      setState(() {
        _location = loc;
        _notification = noti;
        _locationServicesEnabled = servicesEnabled;
      });
    } catch (_) {
      // Permission APIs may be unavailable. Continue remains accessible.
    }
  }

  Future<void> _request(AppPermission permission) async {
    if (permission == AppPermission.notification) {
      final result = await _notificationService.requestPermissionAndRegister();
      if (mounted && !result.isGranted) {
        setState(() => _notification = AppPermissionStatus.permanentlyDenied);
        return;
      }
    } else {
      await _handler.ensurePermission(permission);
    }
    await _refreshStatuses();
  }

  Future<void> _openSettings(AppPermission permission) async {
    await _handler.openSettings();
  }

  Future<void> _continueSetup() async {
    if (context.canPop()) {
      context.pop();
      return;
    }
    setState(() => _continuing = true);
    try {
      final route = await resolvePostAuthRoute(sl<TrackerSecurityService>());
      if (mounted) context.go(route);
    } catch (_) {
      if (mounted) context.showErrorSnackBar(context.l10n.pinLookupFailed);
    } finally {
      if (mounted) setState(() => _continuing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.setupPermissions),
        actions: [
          IconButton(
            tooltip: context.l10n.whyWeAsk,
            icon: const Icon(Icons.info_outline),
            onPressed: _showExplainer,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              context.l10n.permissionsIntro,
              style: textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 16),
          if (_location.isGranted)
            _ServicesTile(
              enabled: _locationServicesEnabled,
              onOpenSettings: () async {
                await Geolocator.openLocationSettings();
              },
            ),
          const SizedBox(height: 8),
          _PermissionTile(
            icon: Icons.location_on,
            title: context.l10n.locationWhileUsingApp,
            subtitle: context.l10n.locationTrackingRequired,
            status: _location,
            onRequest: () => _request(AppPermission.location),
            onOpenSettings: () => _openSettings(AppPermission.location),
          ),
          const SizedBox(height: 8),
          _PermissionTile(
            icon: Icons.notifications_active,
            title: context.l10n.notifications,
            subtitle: context.l10n.notificationsRequired,
            status: _notification,
            onRequest: () => _request(AppPermission.notification),
            onOpenSettings: () => _openSettings(AppPermission.notification),
          ),
          const SizedBox(height: 8),
          BiometricAccessTile(access: sl<BiometricAccess>()),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _continuing ? null : _continueSetup,
            child: Text(context.l10n.continueLabel),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _refreshStatuses,
            child: Text(context.l10n.refresh),
          ),
        ],
      ),
    );
  }

  void _showExplainer() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.whyWeNeedThese),
        content: Text(context.l10n.permissionsExplanation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.ok),
          ),
        ],
      ),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final AppPermissionStatus status;
  final VoidCallback onRequest;
  final VoidCallback onOpenSettings;

  const _PermissionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.onRequest,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final granted = status.isGranted;
    final needsSettings = status.requiresSettings;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: granted ? colorScheme.primary : colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: granted
                            ? colorScheme.primary
                            : colorScheme.error,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        granted
                            ? context.l10n.granted
                            : (needsSettings
                                  ? context.l10n.requiresSettings
                                  : context.l10n.denied),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (!granted && !needsSettings)
                      OutlinedButton(
                        onPressed: onRequest,
                        child: Text(context.l10n.allow),
                      ),
                    if (needsSettings ||
                        granted ||
                        status == AppPermissionStatus.denied)
                      OutlinedButton(
                        onPressed: onOpenSettings,
                        child: Text(context.l10n.openSettings),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ServicesTile extends StatelessWidget {
  final bool enabled;
  final VoidCallback onOpenSettings;

  const _ServicesTile({required this.enabled, required this.onOpenSettings});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            enabled ? Icons.gps_fixed : Icons.gps_off,
            color: enabled ? colorScheme.primary : colorScheme.error,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.locationServices,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.locationServicesRequired,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: enabled
                            ? colorScheme.primary
                            : colorScheme.error,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        enabled ? context.l10n.on : context.l10n.off,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (!enabled)
                      OutlinedButton(
                        onPressed: onOpenSettings,
                        child: Text(context.l10n.openSettings),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
