import 'package:flutter/material.dart';

import '../../../../core/security/biometric_access.dart';
import '../../../../core/security/biometric_access_tile.dart';
import '../../../../core/security/revoke_sessions_button.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../injection_container.dart';

class AccessSettingsPage extends StatelessWidget {
  const AccessSettingsPage.sessions({super.key}) : _sessions = true;
  const AccessSettingsPage.biometrics({super.key}) : _sessions = false;

  final bool _sessions;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(_sessions ? strings.account : strings.security),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: CircleAvatar(
                radius: 28,
                backgroundColor: colors.primaryContainer,
                foregroundColor: colors.onPrimaryContainer,
                child: Icon(
                  _sessions ? Icons.devices_outlined : Icons.fingerprint,
                  size: 30,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _sessions ? strings.signOutEverywhere : strings.bioAccess,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text(
              _sessions ? strings.sessionInfo : strings.bioInfo,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            if (_sessions)
              const RevokeSessionsButton()
            else
              Card(child: BiometricAccessTile(access: sl<BiometricAccess>())),
          ],
        ),
      ),
    );
  }
}
