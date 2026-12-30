import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/design/dt_design_tokens.dart';
import '../../../../core/utils/extensions.dart';
import '../../domain/entities/tracker_subscription.dart';
import '../../domain/entities/vehicle.dart';

class TrackerPlanSummary extends StatefulWidget {
  const TrackerPlanSummary({super.key, required this.load});

  final Future<TrackerSubscription?> Function() load;

  @override
  State<TrackerPlanSummary> createState() => _TrackerPlanSummaryState();
}

class _TrackerPlanSummaryState extends State<TrackerPlanSummary>
    with WidgetsBindingObserver {
  TrackerSubscription? _subscription;
  Timer? _refresh;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _refresh?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    if (_loading || !mounted) return;
    _refresh?.cancel();
    setState(() => _loading = true);
    TrackerSubscription? value;
    try {
      value = await widget.load();
    } catch (_) {
      // Never infer an active subscription from the local vehicle entitlement.
    }
    if (!mounted) return;
    setState(() {
      _subscription = value;
      _loading = false;
    });
    // Refresh at a visible time boundary, independently of GPS updates.
    final remaining = value?.remaining;
    final untilStart = value?.status == SubscriptionStatus.pending
        ? value!.start!.difference(value.asOf!)
        : null;
    final until = untilStart ?? remaining;
    if (until != null && until > Duration.zero) {
      final delay = untilStart != null || until.inDays == 0
          ? until
          : until - Duration(days: until.inDays);
      _refresh = Timer(delay + const Duration(seconds: 1), _load);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final sub = _subscription;
    final caption = theme.textTheme.bodySmall?.copyWith(
      color: context.dtColors.textSecondary,
    );
    if (_loading) return const LinearProgressIndicator(minHeight: 2);
    if (sub == null) {
      return Row(
        children: [
          Expanded(child: Text(l.subscriptionUnknown, style: caption)),
          IconButton(
            tooltip: l.retry,
            icon: const Icon(Icons.refresh, size: 18),
            onPressed: _load,
          ),
        ],
      );
    }
    final (name, icon) = switch (sub.plan) {
      VehiclePlan.essential => (l.planEssential, Icons.location_on_outlined),
      VehiclePlan.protect => (l.planProtect, Icons.shield_outlined),
      VehiclePlan.total => (l.planTotal, Icons.workspace_premium_outlined),
    };
    final (status, tint) = switch (sub.status) {
      SubscriptionStatus.active => (
        l.subscriptionActive,
        context.dtColors.online,
      ),
      SubscriptionStatus.expiring => (
        l.subscriptionExpiring,
        context.dtColors.idle,
      ),
      SubscriptionStatus.grace => (l.subscriptionGrace, context.dtColors.idle),
      SubscriptionStatus.expired => (l.subscriptionExpired, colors.error),
      SubscriptionStatus.suspended => (l.subscriptionSuspended, colors.error),
      SubscriptionStatus.blocked => (l.subscriptionBlocked, colors.error),
      SubscriptionStatus.pending => (l.subscriptionPending, colors.primary),
      SubscriptionStatus.unknown => (
        l.subscriptionUnknown,
        context.dtColors.textSecondary,
      ),
    };
    final remaining = sub.remaining;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: colors.primary),
        const SizedBox(width: DTSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: DTSpacing.xs,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${l.vehiclePlan} $name',
                    style: theme.textTheme.labelLarge,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: tint.withValues(alpha: .10),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      child: Text(
                        status,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: tint,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (sub.start != null && sub.end != null) ...[
                const SizedBox(height: 4),
                Text(
                  l.subscriptionPeriod(
                    sub.start!.localizedDate(context),
                    sub.end!.localizedDate(context),
                  ),
                  style: caption,
                ),
              ],
              if (sub.status == SubscriptionStatus.grace)
                Text(
                  l.subscriptionGraceEnd(
                    sub.graceEnd!.localizedDateTime(context),
                  ),
                  style: caption,
                ),
              if (remaining != null && remaining > Duration.zero)
                Text(
                  remaining.inDays == 0
                      ? l.subscriptionToday
                      : l.subscriptionRemaining(remaining.inDays),
                  style: caption,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
