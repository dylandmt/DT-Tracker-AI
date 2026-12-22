import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../injection_container.dart';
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
    final en = Localizations.localeOf(context).languageCode != 'es';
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              en
                  ? 'Could not confirm sign-out. Try again.'
                  : 'No se pudo confirmar el cierre. Vuelve a intentarlo.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final en = Localizations.localeOf(context).languageCode != 'es';
    return ListTile(
      leading: const Icon(Icons.devices),
      title: Text(en ? 'Sign out on all devices' : 'Cerrar todas las sesiones'),
      subtitle: Text(
        en
            ? 'Includes this device. You will need to sign in again.'
            : 'Incluye este dispositivo. Deberás volver a iniciar sesión.',
      ),
      enabled: !busy,
      onTap: busy ? null : _revoke,
    );
  }
}
