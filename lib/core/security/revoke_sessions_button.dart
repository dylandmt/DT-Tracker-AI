import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../injection_container.dart';
import '../utils/extensions.dart';
import 'recent_auth.dart';
import 'tracker_security_service.dart';

class RevokeSessionsButton extends StatefulWidget {
  const RevokeSessionsButton({super.key});
  @override
  State<RevokeSessionsButton> createState() => _RevokeSessionsButtonState();
}

class _RevokeSessionsButtonState extends State<RevokeSessionsButton> {
  bool busy = false;
  Future<void> _revoke() async {
    final auth = sl<FirebaseAuth>();
    final uid = auth.currentUser?.uid;
    if (uid == null || busy) return;
    setState(() => busy = true);
    try {
      if (!await ensureRecentAuth(context, force: true) ||
          !mounted ||
          auth.currentUser?.uid != uid) {
        return;
      }
      await sl<TrackerSecurityService>().revokeSessions();
      if (auth.currentUser?.uid == uid) await auth.signOut();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.sessionError)));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: busy ? null : _revoke,
      icon: busy
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.logout),
      label: Text(context.l10n.signOutEverywhere),
    );
  }
}
