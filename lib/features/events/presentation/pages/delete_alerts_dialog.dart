import 'package:flutter/material.dart';

import '../../../../core/utils/extensions.dart';

class DeleteAlertsDialog extends StatefulWidget {
  const DeleteAlertsDialog({
    super.key,
    required this.ids,
    required this.deleteAlerts,
  });

  final List<String> ids;
  final Future<void> Function(List<String>) deleteAlerts;

  @override
  State<DeleteAlertsDialog> createState() => _DeleteAlertsDialogState();
}

class _DeleteAlertsDialogState extends State<DeleteAlertsDialog> {
  bool _busy = false;
  bool _failed = false;

  Future<void> _confirm() async {
    if (_busy || _failed) return;
    setState(() => _busy = true);
    try {
      await widget.deleteAlerts(widget.ids);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final title = widget.ids.length == 1 ? l.deleteEvent : l.clearEventResults;
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        scrollable: true,
        title: Text('$title (${widget.ids.length})'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.deleteEventWarning),
            if (_failed) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(
                  l.deleteEventFailed,
                  style: TextStyle(color: colors.error),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context),
            child: Text(
              _failed
                  ? MaterialLocalizations.of(context).closeButtonLabel
                  : l.cancel,
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            onPressed: _busy || _failed ? null : _confirm,
            child: _busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l.deleteEventConfirm),
          ),
        ],
      ),
    );
  }
}
