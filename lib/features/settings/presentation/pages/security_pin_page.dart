import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/security/recent_auth.dart';
import '../../../../core/security/tracker_security_service.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../injection_container.dart';

class SecurityPinPage extends StatefulWidget {
  const SecurityPinPage({required this.isSetup, super.key});

  final bool isSetup;

  @override
  State<SecurityPinPage> createState() => _SecurityPinPageState();
}

class _SecurityPinPageState extends State<SecurityPinPage> {
  final _formKey = GlobalKey<FormState>();
  final _pinController = TextEditingController();
  final _confirmationController = TextEditingController();
  final _currentPinController = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  bool _hasPin = false;
  bool _loadFailed = false;
  bool _forceAuth = false;

  @override
  void initState() {
    super.initState();
    _loadSecurityState();
  }

  @override
  void dispose() {
    _pinController.dispose();
    _confirmationController.dispose();
    _currentPinController.dispose();
    super.dispose();
  }

  Future<void> _loadSecurityState() async {
    setState(() => _loading = true);
    try {
      _hasPin = await sl<TrackerSecurityService>().hasPin();
      _loadFailed = false;
    } catch (_) {
      _loadFailed = true;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await _apply(revoke: false);
  }

  Future<void> _apply({required bool revoke}) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      if (!await ensureRecentAuth(context, force: _forceAuth) || !mounted) {
        return;
      }
      _forceAuth = false;
      final security = sl<TrackerSecurityService>();
      if (revoke) {
        await security.revokePin(_currentPinController.text);
      } else {
        await security.savePin(
          _pinController.text,
          currentPin: _hasPin ? _currentPinController.text : null,
        );
      }
      if (mounted) _finish();
    } catch (error) {
      if (!mounted) return;
      _forceAuth =
          error is ServerException && error.errorCode == 'recent_auth_required';
      context.showErrorSnackBar(pinErrorMessage(context, error));
    } finally {
      if (mounted) {
        _currentPinController.clear();
        _pinController.clear();
        _confirmationController.clear();
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _revoke() async {
    if (_currentPinController.text.length != 6) {
      context.showErrorSnackBar(context.l10n.securityPinLength);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.revokeSecurityPin),
        content: Text(context.l10n.revokeSecurityPinConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.revoke),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _apply(revoke: true);
  }

  void _finish() {
    if (widget.isSetup) {
      context.go(RouteConstants.home);
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.securityPin)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadFailed
          ? Center(
              child: TextButton(
                onPressed: _loadSecurityState,
                child: Text(context.l10n.retry),
              ),
            )
          : SafeArea(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Icon(
                      Icons.lock_outline,
                      size: 56,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _hasPin
                          ? context.l10n.changeSecurityPin
                          : context.l10n.setupSecurityPin,
                      style: textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      context.l10n.securityPinDescription,
                      style: textTheme.bodyLarge?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    if (_hasPin) ...[
                      TextFormField(
                        controller: _currentPinController,
                        obscureText: true,
                        enabled: !_saving,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
                        decoration: InputDecoration(
                          labelText: context.l10n.enterCurrentSecurityPin,
                        ),
                        validator: (value) => value?.length == 6
                            ? null
                            : context.l10n.securityPinLength,
                      ),
                      const SizedBox(height: 16),
                    ],
                    TextFormField(
                      controller: _pinController,
                      autofocus: true,
                      obscureText: true,
                      enabled: !_saving,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      decoration: InputDecoration(
                        labelText: context.l10n.securityPin,
                      ),
                      validator: (value) => value?.length == 6
                          ? null
                          : context.l10n.securityPinLength,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _confirmationController,
                      obscureText: true,
                      enabled: !_saving,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      decoration: InputDecoration(
                        labelText: context.l10n.confirmSecurityPin,
                      ),
                      validator: (value) => value == _pinController.text
                          ? null
                          : context.l10n.securityPinDoesNotMatch,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(context.l10n.saveChanges),
                    ),
                    if (widget.isSetup) ...[
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: _saving ? null : _finish,
                        child: Text(context.l10n.skip),
                      ),
                    ],
                    if (_hasPin && !widget.isSetup) ...[
                      const SizedBox(height: 24),
                      OutlinedButton(
                        onPressed: _saving ? null : _revoke,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colorScheme.error,
                        ),
                        child: Text(context.l10n.revokeSecurityPin),
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }
}
