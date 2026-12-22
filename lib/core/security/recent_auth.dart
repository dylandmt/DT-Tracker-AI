import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../config/environment/environment.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../injection_container.dart';
import '../errors/exceptions.dart';
import '../utils/extensions.dart';

// Leave time for the request to reach the API. Only the server authorizes it.
bool needsAuthentication(DateTime? authenticatedAt, DateTime now) {
  if (authenticatedAt == null) return true;
  final elapsed = now.difference(authenticatedAt);
  return elapsed.isNegative || elapsed >= const Duration(seconds: 270);
}

String pinErrorMessage(BuildContext context, Object error) {
  final l10n = context.l10n;
  if (error is ServerException) {
    switch (error.errorCode) {
      case 'security_pin_locked':
      case 'security_pin_rate_limited':
        final seconds = error.retryAfterSeconds;
        return seconds != null && seconds > 0 && seconds <= 900
            ? l10n.pinRetryAfter(seconds)
            : l10n.pinTryLater;
      case 'security_pin_invalid':
        return l10n.incorrectSecurityPin;
      case 'recent_auth_required':
        return l10n.confirmIdentity;
    }
  }
  return l10n.pinRequestFailed;
}

Future<bool> ensureRecentAuth(
  BuildContext context, {
  bool force = false,
}) async {
  final source = sl<AuthRemoteDataSource>();
  final user = source.getCurrentUser();
  bool sameUser() =>
      user != null &&
      source.getCurrentUser()?.uid == user.uid &&
      user.tenantId == EnvironmentConfig.firebaseAuthTenantId &&
      source.getCurrentUser()?.tenantId == user.tenantId;
  try {
    if (user == null || !sameUser()) throw const AuthException();
    final info = await user.getIdTokenResult();
    if (!context.mounted || !sameUser()) return false;
    final custom = info.signInProvider == 'custom';
    if (!custom &&
        !force &&
        !needsAuthentication(info.authTime, DateTime.now())) {
      return true;
    }
    final google =
        info.signInProvider == 'google.com' ||
        (custom &&
            user.providerData.any(
              (provider) => provider.providerId == 'google.com',
            ));
    final answer = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _IdentityDialog(google: google),
    );
    if (answer == null || !context.mounted || !sameUser()) return false;
    final credential = google
        ? await source.googleCredential()
        : EmailAuthProvider.credential(email: user.email!, password: answer);
    if (!context.mounted || !sameUser()) return false;
    await user.reauthenticateWithCredential(credential);
    await user.getIdToken(true);
    return sameUser();
  } catch (_) {
    if (context.mounted) context.showErrorSnackBar(context.l10n.identityFailed);
    return false;
  }
}

class _IdentityDialog extends StatefulWidget {
  const _IdentityDialog({required this.google});
  final bool google;

  @override
  State<_IdentityDialog> createState() => _IdentityDialogState();
}

class _IdentityDialogState extends State<_IdentityDialog> {
  final password = TextEditingController();

  @override
  void dispose() {
    password.dispose();
    super.dispose();
  }

  void submit() {
    if (widget.google || password.text.isNotEmpty) {
      Navigator.pop(context, password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.confirmIdentity),
      content: widget.google
          ? null
          : TextField(
              controller: password,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              autofillHints: const [AutofillHints.password],
              autofocus: true,
              decoration: InputDecoration(labelText: l10n.password),
              onSubmitted: (_) => submit(),
            ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: submit,
          child: Text(
            widget.google ? l10n.continueWithGoogle : l10n.continueLabel,
          ),
        ),
      ],
    );
  }
}
