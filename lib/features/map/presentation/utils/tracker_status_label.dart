import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/vehicle_location.dart';

String trackerStatusLabel(
  AppLocalizations l10n,
  VehicleLocationEntity vehicle,
) => switch (vehicle.connection) {
  TrackerConnection.resting => l10n.trackerResting,
  TrackerConnection.delayed => l10n.trackerDelayed,
  TrackerConnection.connected => l10n.online,
  TrackerConnection.moving => l10n.moving,
  TrackerConnection.stationary => l10n.idle,
  TrackerConnection.offline => l10n.offline,
};
