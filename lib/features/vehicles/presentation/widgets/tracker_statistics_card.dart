import 'package:flutter/material.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/extensions.dart';
import '../../../map/domain/entities/vehicle_location.dart';
import '../../../map/domain/usecases/get_vehicle_location.dart';
import '../../../map/presentation/utils/tracker_status_label.dart';
import 'vehicle_details_card.dart';

class TrackerStatisticsCard extends StatefulWidget {
  const TrackerStatisticsCard({
    super.key,
    required this.vehicleId,
    required this.trackerId,
    required this.watch,
  });

  final String vehicleId;
  final String trackerId;
  final WatchVehicleLocation watch;

  @override
  State<TrackerStatisticsCard> createState() => _TrackerStatisticsCardState();
}

class _TrackerStatisticsCardState extends State<TrackerStatisticsCard> {
  late final _updates = widget
      .watch(IdParams(id: widget.vehicleId))
      .map(
        (result) => result.fold<VehicleLocationEntity?>(
          (_) => null,
          (location) => location,
        ),
      );

  @override
  Widget build(BuildContext context) => StreamBuilder<VehicleLocationEntity?>(
    stream: _updates,
    builder: (context, snapshot) {
      final l10n = context.l10n;
      final vehicle = snapshot.data;
      if (vehicle == null ||
          vehicle.trackerId != widget.trackerId ||
          vehicle.vehicleId != widget.vehicleId) {
        return VehicleDetailsCard(
          title: l10n.tracker,
          rows: [
            (Icons.gps_fixed, l10n.tracker, widget.trackerId),
            (Icons.wifi_outlined, l10n.tracking, '—'),
          ],
        );
      }
      final readings = vehicle.readings;
      final rows = [
        (Icons.gps_fixed, l10n.tracker, vehicle.trackerId),
        (Icons.wifi_outlined, l10n.tracking, trackerStatusLabel(l10n, vehicle)),
        if (vehicle.lastCommunicationAt case final at?) ...[
          (
            Icons.schedule_outlined,
            l10n.trackerContact,
            at.localizedTimeAgo(context),
          ),
          (
            Icons.verified_user_outlined,
            l10n.trackerAuthentication,
            vehicle.lastAuthenticatedAt?.localizedTimeAgo(context) ?? '—',
          ),
          (
            Icons.monitor_heart_outlined,
            l10n.trackerHeartbeat,
            vehicle.lastHeartbeatAt?.localizedTimeAgo(context) ?? '—',
          ),
          (
            Icons.location_on_outlined,
            l10n.trackerPosition,
            vehicle.hasFixTime
                ? vehicle.lastUpdate.localizedTimeAgo(context)
                : '—',
          ),
        ],
        if (readings?.externalVolts case final volts?)
          (
            Icons.power_outlined,
            l10n.trackerExternalVolts,
            '${volts.toStringAsFixed(2)} V',
          ),
        if (readings?.gsm case final signal?)
          (
            Icons.signal_cellular_alt,
            l10n.trackerGsm,
            '${signal.toStringAsFixed(0)} /33',
          ),
        if (readings?.mileageKm case final distance?)
          (
            Icons.route_outlined,
            l10n.trackerMileageKm,
            '${distance.toStringAsFixed(1)} km',
          ),
        if (readings?.altitudeMeters case final altitude?)
          (
            Icons.terrain_outlined,
            l10n.trackerAltitudeMeters,
            '${altitude.toStringAsFixed(0)} m',
          ),
        if (readings?.headingDegrees case final heading?)
          (
            Icons.explore_outlined,
            l10n.trackerHeadingDegrees,
            '${heading.toStringAsFixed(0)}°',
          ),
      ];
      return VehicleDetailsCard(title: l10n.tracker, rows: rows);
    },
  );
}
