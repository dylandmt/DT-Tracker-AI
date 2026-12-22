import 'package:flutter/material.dart';

import '../utils/extensions.dart';
import 'biometric_access.dart';

class BiometricAccessTile extends StatefulWidget {
  const BiometricAccessTile({super.key, required this.access});
  final BiometricAccess access;

  @override
  State<BiometricAccessTile> createState() => _BiometricAccessTileState();
}

class _BiometricAccessTileState extends State<BiometricAccessTile>
    with WidgetsBindingObserver {
  BiometricMethod? _method;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final method = await widget.access.method();
    if (mounted) setState(() => _method = method);
  }

  Future<void> _change(bool value) async {
    setState(() => _busy = true);
    final ok = await widget.access.setEnabled(
      value,
      context.l10n.bioActivateReason,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) context.showErrorSnackBar(context.l10n.bioChangeFailed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = switch (_method) {
      BiometricMethod.faceId => 'Face ID',
      BiometricMethod.touchId => 'Touch ID',
      BiometricMethod.face => l10n.bioFace,
      BiometricMethod.fingerprint => l10n.bioFinger,
      _ => l10n.bioAccess,
    };
    final unavailable =
        _method == null ||
        _method == BiometricMethod.unavailable ||
        _method == BiometricMethod.notEnrolled;
    return ListenableBuilder(
      listenable: widget.access,
      builder: (context, _) => Material(
        type: MaterialType.transparency,
        child: SwitchListTile(
          secondary: Icon(switch (_method) {
            BiometricMethod.faceId ||
            BiometricMethod.face => Icons.face_outlined,
            _ => Icons.fingerprint,
          }),
          title: Text(title),
          subtitle: Text(switch (_method) {
            BiometricMethod.notEnrolled => l10n.bioEnrollFirst,
            BiometricMethod.unavailable => l10n.bioUnavailable,
            _ => l10n.bioSetup,
          }),
          value: widget.access.enabled,
          onChanged: _busy || (unavailable && !widget.access.enabled)
              ? null
              : _change,
        ),
      ),
    );
  }
}
