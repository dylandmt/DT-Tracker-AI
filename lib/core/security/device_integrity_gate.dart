import 'dart:io';

import 'package:flutter/material.dart';
import 'package:jailbreak_root_detection/jailbreak_root_detection.dart';

Future<bool> isDeviceCompromised() async {
  if (!Platform.isAndroid && !Platform.isIOS) return false;
  return JailbreakRootDetection.instance.isJailBroken;
}

/// Start the authenticated application only after a successful local check.
/// This complements store filtering and server-side attestation.
class DeviceIntegrityGate extends StatefulWidget {
  const DeviceIntegrityGate({
    super.key,
    required this.start,
    this.check = isDeviceCompromised,
  });

  final Future<Widget> Function() start;
  final Future<bool> Function() check;

  @override
  State<DeviceIntegrityGate> createState() => _DeviceIntegrityGateState();
}

enum _Status { checking, allowed, blocked, unavailable }

class _DeviceIntegrityGateState extends State<DeviceIntegrityGate>
    with WidgetsBindingObserver {
  _Status _status = _Status.checking;
  Future<Widget>? _startup;
  Widget? _app;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _verify();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_status == _Status.blocked) return;
    if (state == AppLifecycleState.paused) {
      ++_generation;
      setState(() => _status = _Status.checking);
    } else if (state == AppLifecycleState.resumed) {
      _verify();
    }
  }

  Future<void> _verify() async {
    final generation = ++_generation;
    setState(() => _status = _Status.checking);
    try {
      final compromised = await widget.check().timeout(
        const Duration(seconds: 8),
      );
      if (!mounted || generation != _generation) return;
      if (compromised) {
        setState(() {
          _app = null;
          _startup = null;
          _status = _Status.blocked;
        });
        return;
      }
      final app = await (_startup ??= widget.start().catchError((Object error) {
        _startup = null;
        throw error;
      }));
      if (!mounted || generation != _generation) return;
      setState(() {
        _app = app;
        _status = _Status.allowed;
      });
    } catch (_) {
      if (!mounted || generation != _generation) return;
      setState(() => _status = _Status.unavailable);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hidden = _status != _Status.allowed;
    final es =
        WidgetsBinding.instance.platformDispatcher.locale.languageCode == 'es';
    return Stack(
      textDirection: TextDirection.ltr,
      fit: StackFit.expand,
      children: [
        if (_app != null)
          ExcludeFocus(
            excluding: hidden,
            child: Offstage(offstage: hidden, child: _app),
          ),
        if (hidden)
          MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: SafeArea(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: switch (_status) {
                      _Status.blocked => Text(
                        es
                            ? 'Por seguridad, DT Tracker no está disponible en dispositivos con root, jailbreak o modificaciones detectadas.'
                            : 'For your security, DT Tracker is unavailable on devices with detected root, jailbreak or system modifications.',
                        textAlign: TextAlign.center,
                      ),
                      _Status.unavailable => Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            es
                                ? 'No se pudo iniciar DT Tracker de forma segura.'
                                : 'Unable to start DT Tracker securely.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: _verify,
                            child: Text(es ? 'Reintentar' : 'Retry'),
                          ),
                        ],
                      ),
                      _ => const CircularProgressIndicator(),
                    },
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
