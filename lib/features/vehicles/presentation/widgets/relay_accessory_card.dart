import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/utils/extensions.dart';

/// This view never sends a device command. Only an explicit legacy response
/// can mount the pre-existing control for another device family.
class RelayAccessoryCard extends StatefulWidget {
  const RelayAccessoryCard({
    super.key,
    required this.load,
    required this.legacy,
  });
  final Future<Map<String, dynamic>> Function() load;
  final Widget legacy;

  @override
  State<RelayAccessoryCard> createState() => _RelayAccessoryCardState();
}

class _RelayAccessoryCardState extends State<RelayAccessoryCard>
    with WidgetsBindingObserver {
  Timer? expiry;
  Map<String, dynamic>? info;
  bool loading = true;
  int request = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    expiry?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    final generation = ++request;
    expiry?.cancel();
    if (!loading) {
      setState(() {
        loading = true;
        info = null;
      });
    }
    Map<String, dynamic>? result;
    try {
      result = await widget.load().timeout(const Duration(seconds: 12));
    } catch (_) {
      result = null;
    }
    if (!mounted || generation != request) return;
    final until = result?['validUntil'];
    final checked = result?['checkedAt'];
    if (until is int && checked is int && until > checked) {
      expiry = Timer(
        Duration(milliseconds: (until - checked).clamp(1, 2147483647).toInt()),
        _refresh,
      );
    }
    setState(() {
      info = result;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = info;
    if (data?['legacy'] == true && data?.length == 1) return widget.legacy;
    final l = context.l10n;
    final state = switch (data?['installation']) {
      'verified' => l.accessoryVerified,
      'removed' => l.accessoryRemoved,
      'pending' => l.accessoryPending,
      'review' => l.accessoryReview,
      _ => null,
    };
    final plan = switch (data?['eligibility']) {
      'upgrade' => l.accessoryUpgrade,
      'installation' => l.accessoryInstall,
      'inactive' => l.accessoryInactive,
      'qualified' => l.accessoryQualified,
      _ => null,
    };
    final valid =
        data?['model'] == 'G12L' &&
        data?['commandsEnabled'] == false &&
        state != null &&
        plan != null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.electrical_services_outlined),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.accessoryTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: loading ? null : _refresh,
                  tooltip: l.accessoryRetry,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            if (loading)
              const LinearProgressIndicator()
            else if (valid) ...[
              Text(state, style: Theme.of(context).textTheme.titleSmall),
              Text(plan),
              const SizedBox(height: 8),
              Text(l.accessoryDisabled),
            ] else
              Text(l.accessoryError),
          ],
        ),
      ),
    );
  }
}
