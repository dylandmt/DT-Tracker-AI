import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/environment/environment.dart';
import '../../l10n/app_localizations.dart';
import '../errors/exceptions.dart';
import 'biometric_access.dart';
import 'tracker_security_service.dart';

enum SessionPhase { checking, active, warning, locked, offline, expired }

const idleLimit = Duration(minutes: 15);
const sessionCheckInterval = Duration(minutes: 1);

SessionPhase idlePhase(int last, int now) {
  final age = now - last;
  if (last <= 0 || age < 0 || age >= idleLimit.inMilliseconds) {
    return SessionPhase.expired;
  }
  if (age >= (idleLimit - const Duration(minutes: 1)).inMilliseconds) {
    return SessionPhase.warning;
  }
  return SessionPhase.active;
}

bool invalidSession(Object error) =>
    error is AuthException ||
    error is ServerException && error.statusCode == 401 ||
    error is FirebaseAuthException &&
        const {
          'user-disabled',
          'user-token-expired',
          'invalid-user-token',
          'user-not-found',
        }.contains(error.code);

class SessionGuard extends StatefulWidget {
  const SessionGuard({
    super.key,
    this.clock,
    required this.auth,
    required this.biometrics,
    required this.security,
    required this.prefs,
    required this.onSignOut,
    required this.child,
  });
  final int Function()? clock;
  final FirebaseAuth auth;
  final BiometricAccess biometrics;
  final TrackerSecurityService security;
  final SharedPreferences prefs;
  final VoidCallback onSignOut;
  final Widget child;
  @override
  State<SessionGuard> createState() => _SessionGuardState();
}

class _SessionGuardState extends State<SessionGuard>
    with WidgetsBindingObserver {
  late final StreamSubscription<User?> _subscription;
  late final Timer _timer;
  String? _uid;
  String _key = '';
  int _last = 0, _verified = 0, _generation = 0;
  bool _pending = false, _ending = false;
  bool _visible = true;
  bool _unlocking = false;
  bool _awaitingResume = false;
  String? _unlockError;
  SessionPhase _phase = SessionPhase.checking;
  int get _now => widget.clock?.call() ?? DateTime.now().millisecondsSinceEpoch;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    HardwareKeyboard.instance.addHandler(_keyEvent);
    _visible =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    _subscription = widget.auth.authStateChanges().listen(_changed);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_uid == null || _ending || !_visible || !_checkIdle()) return;
      if (!_pending &&
          _phase != SessionPhase.offline &&
          _now - _verified >= sessionCheckInterval.inMilliseconds) {
        unawaited(_validate());
      }
    });
  }

  void _changed(User? user) {
    if (!mounted) return;
    final previous = _uid;
    _uid = user?.uid;
    _generation++;
    _pending = false;
    _ending = false;
    _unlocking = false;
    _awaitingResume = false;
    _unlockError = null;
    _verified = 0;
    if (user == null) {
      if (previous != null) {
        widget.onSignOut();
        unawaited(widget.prefs.remove(_key));
      }
      _show(SessionPhase.active);
      return;
    }
    final login = user.metadata.lastSignInTime?.millisecondsSinceEpoch ?? 0;
    _key = 'dt.session.${user.tenantId}.${user.uid}';
    final data = widget.prefs.getStringList(_key);
    _last = data != null && data.length == 2 && data.first == login.toString()
        ? int.tryParse(data.last) ?? 0
        : login;
    if (user.tenantId != EnvironmentConfig.firebaseAuthTenantId ||
        user.tenantId == null) {
      unawaited(_exit());
      return;
    }
    unawaited(widget.biometrics.login?.selectAccount(user));
    _show(SessionPhase.checking);
    unawaited(_validate());
  }

  void _show(SessionPhase next) {
    if (mounted && _phase != next) setState(() => _phase = next);
  }

  bool _checkIdle() {
    if (_phase == SessionPhase.locked) return false;
    final now = _now;
    final state = idlePhase(_last, now);
    if (state == SessionPhase.expired) {
      if (_last > 0 && now >= _last && widget.biometrics.enabled) {
        _generation++;
        _pending = false;
        _show(SessionPhase.locked);
        return false;
      }
      unawaited(_exit());
      return false;
    }
    if (state == SessionPhase.warning && _phase == SessionPhase.active) {
      _show(state);
    }
    return true;
  }

  Future<void> _unlock(AppLocalizations strings) async {
    if (_unlocking || !_visible || _ending || _phase != SessionPhase.locked) {
      return;
    }
    final generation = _generation;
    setState(() {
      _unlocking = true;
      _unlockError = null;
    });
    final verified = await widget.biometrics.unlock(strings.bioUnlockReason);
    if (!mounted || generation != _generation) return;
    if (!verified) {
      setState(() {
        _unlocking = false;
        _unlockError = strings.bioFailed;
      });
      return;
    }
    // Face ID may finish while iOS is still returning from its system prompt.
    if (!_visible) {
      _awaitingResume = true;
      return;
    }
    await _finishUnlock(strings);
  }

  Future<void> _finishUnlock(AppLocalizations strings) async {
    _awaitingResume = false;
    final generation = _generation;
    try {
      await widget.security.checkSession().timeout(const Duration(seconds: 15));
      if (!mounted || generation != _generation || !_visible) return;
      final user = widget.auth.currentUser;
      if (user == null ||
          user.uid != _uid ||
          user.tenantId != EnvironmentConfig.firebaseAuthTenantId ||
          !widget.biometrics.enabled) {
        return;
      }
      _verified = _now;
      _recordActivity(user, _verified);
    } catch (error) {
      if (!mounted || generation != _generation) return;
      if (invalidSession(error)) {
        await _exit();
      } else {
        _unlockError = strings.bioOffline;
      }
    } finally {
      if (mounted && generation == _generation) {
        setState(() => _unlocking = false);
      }
    }
  }

  Future<void> _exit() async {
    if (!mounted ||
        _ending ||
        _uid == null ||
        _uid != widget.auth.currentUser?.uid) {
      return;
    }
    _ending = true;
    _generation++;
    _show(SessionPhase.expired);
    try {
      await widget.auth.signOut();
    } catch (_) {
      if (mounted) _ending = false;
    }
  }

  Future<void> _validate() async {
    if (_uid == null || _pending || !_visible || _ending || !_checkIdle()) {
      return;
    }
    if (_phase == SessionPhase.offline) _show(SessionPhase.checking);
    final generation = _generation;
    _pending = true;
    try {
      await widget.security.checkSession().timeout(const Duration(seconds: 15));
      if (!mounted ||
          generation != _generation ||
          _uid != widget.auth.currentUser?.uid ||
          !_checkIdle()) {
        return;
      }
      _verified = _now;
      _show(idlePhase(_last, _verified));
    } catch (error) {
      if (!mounted || generation != _generation) return;
      if (invalidSession(error)) {
        await _exit();
      } else {
        _show(SessionPhase.offline);
      }
    } finally {
      if (generation == _generation) _pending = false;
    }
  }

  bool _keyEvent(KeyEvent event) {
    if (event is KeyDownEvent) _touch();
    return false;
  }

  void _touch({bool resume = false}) {
    if (!_visible ||
        _uid == null ||
        _ending ||
        !_checkIdle() ||
        (!resume && _phase != SessionPhase.active)) {
      return;
    }
    final user = widget.auth.currentUser;
    if (user == null || user.uid != _uid) return;
    final now = _now;
    if (!resume && now - _last < 1000) return;
    _recordActivity(user, now);
  }

  void _recordActivity(User user, int now) {
    _last = now;
    final login = user.metadata.lastSignInTime?.millisecondsSinceEpoch ?? 0;
    unawaited(
      widget.prefs.setStringList(_key, [login.toString(), now.toString()]),
    );
    _show(SessionPhase.active);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _visible = state == AppLifecycleState.resumed;
    if (_uid == null || _ending) return;
    if (_phase == SessionPhase.locked) {
      // A native biometric prompt can cause inactive/resumed. Going into the
      // background, however, invalidates both the prompt and server response.
      if (state == AppLifecycleState.paused ||
          state == AppLifecycleState.hidden ||
          state == AppLifecycleState.detached) {
        _generation++;
        _awaitingResume = false;
        setState(() => _unlocking = false);
      } else if (_visible && _awaitingResume) {
        unawaited(_finishUnlock(AppLocalizations.of(context)!));
      }
      return;
    }
    // Drop responses from a previous foreground interval, including on quick switches.
    _generation++;
    _pending = false;
    _show(SessionPhase.checking);
    if (_visible) unawaited(_validate());
  }

  @override
  void dispose() {
    _generation++;
    _timer.cancel();
    _subscription.cancel();
    WidgetsBinding.instance.removeObserver(this);
    HardwareKeyboard.instance.removeHandler(_keyEvent);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final en = Localizations.localeOf(context).languageCode != 'es';
    final blocked = _phase != SessionPhase.active;
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeFocus(
          excluding: blocked,
          child: Offstage(
            offstage: blocked,
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (_) => _touch(),
              onPointerSignal: (_) => _touch(),
              child: widget.child,
            ),
          ),
        ),
        if (blocked)
          Material(
            child: SafeArea(
              child: Center(
                child: _phase == SessionPhase.checking
                    ? const CircularProgressIndicator()
                    : Padding(
                        padding: const EdgeInsets.all(24),
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.lock_clock_outlined, size: 40),
                              const SizedBox(height: 16),
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  switch (_phase) {
                                    SessionPhase.warning =>
                                      widget.biometrics.enabled
                                          ? strings.bioWarning
                                          : en
                                          ? 'After 15 minutes of inactivity you will be signed out.'
                                          : 'Tu sesión se cerrará tras 15 minutos de inactividad.',
                                    SessionPhase.locked => strings.bioLocked,
                                    SessionPhase.offline =>
                                      en
                                          ? 'Unable to verify your session.'
                                          : 'No pudimos verificar tu sesión.',
                                    _ =>
                                      en ? 'Session expired' : 'Sesión vencida',
                                  },
                                  textAlign: TextAlign.center,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                              ),
                              const SizedBox(height: 20),
                              if (_phase == SessionPhase.locked) ...[
                                if (_unlockError != null)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: Text(
                                      _unlockError!,
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                if (_unlocking)
                                  const CircularProgressIndicator()
                                else
                                  FilledButton.icon(
                                    icon: const Icon(Icons.lock_open_outlined),
                                    onPressed: () => _unlock(strings),
                                    label: Text(strings.bioUnlock),
                                  ),
                              ],
                              if (_phase == SessionPhase.warning)
                                FilledButton(
                                  onPressed: () => _touch(resume: true),
                                  child: Text(
                                    en ? 'Stay signed in' : 'Continuar sesión',
                                  ),
                                ),
                              if (_phase == SessionPhase.offline)
                                FilledButton(
                                  onPressed: _validate,
                                  child: Text(en ? 'Retry' : 'Reintentar'),
                                ),
                              TextButton(
                                onPressed: _exit,
                                child: Text(en ? 'Sign out' : 'Cerrar sesión'),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ),
          ),
      ],
    );
  }
}
