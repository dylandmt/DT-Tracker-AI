import 'package:flutter/material.dart';

import '../../../../core/design/dt_components.dart';
import '../../../../core/design/dt_design_tokens.dart';
import '../../../../core/utils/extensions.dart';
import '../../../map/domain/entities/vehicle_location.dart';
import '../../../map/presentation/utils/tracker_status_label.dart';
import '../../domain/entities/tracker_info.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/entities/tracker_subscription.dart';
import 'tracker_plan_summary.dart';

class TrackerStatusCard extends StatelessWidget {
  const TrackerStatusCard({
    super.key,
    required this.vehicle,
    this.trackerStatus,
    this.connection,
    this.loadSubscription,
    this.isLoading = false,
    this.onLinkTracker,
    this.onUnlinkTracker,
  });

  final VehicleEntity vehicle;
  final TrackerStatusEntity? trackerStatus;
  final TrackerConnection? connection;
  final Future<TrackerSubscription?> Function()? loadSubscription;
  final bool isLoading;
  final VoidCallback? onLinkTracker;
  final VoidCallback? onUnlinkTracker;

  @override
  Widget build(BuildContext context) {
    if (!vehicle.hasTracker) return _unlinked(context);
    return _linked(context);
  }

  Widget _unlinked(BuildContext context) => DTGlassCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.dtColors.muted.withValues(alpha: .12),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.gps_off, color: context.dtColors.muted),
            ),
            const SizedBox(width: DTSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.noGpsTracker,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: DTSpacing.xxs),
                  Text(
                    context.l10n.linkGpsTrackerToTrack,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: DTSpacing.md),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: isLoading ? null : onLinkTracker,
            icon: _progressOrIcon(Icons.link),
            label: Text(context.l10n.linkGpsTracker),
          ),
        ),
      ],
    ),
  );

  Widget _linked(BuildContext context) {
    final status = trackerStatus?.imei == vehicle.trackerId
        ? trackerStatus
        : null;
    final state = connection;
    final designStatus = switch (state) {
      TrackerConnection.moving => DTVehicleStatus.moving,
      TrackerConnection.stationary ||
      TrackerConnection.resting => DTVehicleStatus.idle,
      TrackerConnection.connected => DTVehicleStatus.online,
      TrackerConnection.delayed => DTVehicleStatus.alert,
      TrackerConnection.offline || null => DTVehicleStatus.offline,
    };
    final color = switch (designStatus) {
      DTVehicleStatus.online => context.dtColors.online,
      DTVehicleStatus.moving => context.dtColors.moving,
      DTVehicleStatus.idle => context.dtColors.idle,
      DTVehicleStatus.alert => context.dtColors.alert,
      DTVehicleStatus.offline => context.dtColors.offline,
    };
    return DTGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .12),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.gps_fixed, color: color),
              ),
              const SizedBox(width: DTSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.gpsTrackerLinked,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: DTSpacing.xxs),
                    Text(
                      vehicle.trackerId ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
                    ),
                  ],
                ),
              ),
              DTStatusPill(
                status: designStatus,
                label: state == null
                    ? '—'
                    : trackerStatusLabel(context.l10n, state),
              ),
            ],
          ),
          if (loadSubscription case final load?) ...[
            const SizedBox(height: DTSpacing.md),
            TrackerPlanSummary(
              key: ValueKey((vehicle.id, vehicle.trackerId)),
              load: load,
            ),
          ],
          if (status != null) ...[
            const SizedBox(height: DTSpacing.md),
            Divider(color: context.dtColors.border, height: 1),
            const SizedBox(height: DTSpacing.md),
            Row(
              children: [
                _metric(
                  context,
                  Icons.battery_full_outlined,
                  '${status.battery}%',
                  context.l10n.battery,
                  status.battery < 20
                      ? context.dtColors.alert
                      : context.dtColors.online,
                ),
                _metric(
                  context,
                  Icons.speed_outlined,
                  state == TrackerConnection.moving ||
                          state == TrackerConnection.stationary
                      ? status.speed.localizedSpeed(context)
                      : '—',
                  context.l10n.speed,
                  Theme.of(context).colorScheme.primary,
                ),
                _metric(
                  context,
                  Icons.schedule_outlined,
                  status.lastUpdate.localizedTimeAgo(context),
                  context.l10n.lastUpdate,
                  context.dtColors.textSecondary,
                ),
              ],
            ),
          ],
          const SizedBox(height: DTSpacing.md),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: isLoading ? null : onUnlinkTracker,
              icon: _progressOrIcon(Icons.link_off),
              label: Text(context.l10n.unlinkTracker),
              style: OutlinedButton.styleFrom(
                foregroundColor: context.dtColors.alert,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metric(
    BuildContext context,
    IconData icon,
    String value,
    String label,
    Color color,
  ) => Expanded(
    child: Column(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(height: DTSpacing.xxs),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );

  Widget _progressOrIcon(IconData icon) => isLoading
      ? const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        )
      : Icon(icon);
}
