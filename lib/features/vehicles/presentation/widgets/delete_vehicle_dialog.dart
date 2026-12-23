import '../../../../core/errors/exceptions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/security/tracker_security_dialogs.dart';
import '../../../../injection_container.dart';
import '../../data/datasources/tracker_backend_datasource.dart';
import '../../domain/entities/deletion_intent.dart';
import '../bloc/vehicles_bloc.dart';

import '../../domain/entities/vehicle.dart';
import '../../../../core/utils/extensions.dart';

/// Dialog for confirming vehicle deletion
class DeleteVehicleDialog extends StatelessWidget {
  final VehicleEntity vehicle;

  final DeletionIntent? intent;
  const DeleteVehicleDialog({super.key, required this.vehicle, this.intent});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final exclusive = intent?.exclusive ?? 0;
    final shared = intent?.shared ?? 0;
    return AlertDialog(
      scrollable: true,
      title: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: colorScheme.error),
          const SizedBox(width: 12),
          Flexible(child: Text(context.l10n.deleteVehicle)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            vehicle.hasTracker
                ? context.l10n.unlinkTrackerBeforeDelete
                : context.l10n.deleteVehicleConfirmation(vehicle.name),
            style: textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          if (vehicle.hasTracker) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 20,
                    color: colorScheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      context.l10n.unlinkTrackerOnDelete(vehicle.trackerId!),
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            if (exclusive > 0) ...[
              Text(
                context.l10n.deleteExclusiveZones(exclusive),
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (shared > 0) ...[
              Text(context.l10n.keepSharedZones(shared)),
              const SizedBox(height: 12),
            ],
            Text(
              context.l10n.cannotUndo,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(
            vehicle.hasTracker ? context.l10n.ok : context.l10n.cancel,
          ),
        ),
        if (!vehicle.hasTracker)
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            child: Text(
              exclusive > 0
                  ? context.l10n.deleteWithZones(exclusive)
                  : context.l10n.delete,
            ),
          ),
      ],
    );
  }
}

/// Show delete vehicle confirmation dialog
Future<bool?> showDeleteVehicleDialog(
  BuildContext context,
  VehicleEntity vehicle, {
  DeletionIntent? intent,
}) {
  return showDialog<bool>(
    context: context,
    builder: (context) => DeleteVehicleDialog(vehicle: vehicle, intent: intent),
  );
}

Future<void> confirmVehicleDeletion(
  BuildContext context,
  VehicleEntity vehicle,
) async {
  if (vehicle.hasTracker) {
    await showDeleteVehicleDialog(context, vehicle);
    return;
  }
  final DeletionIntent intent;
  try {
    intent = await sl<TrackerBackendDataSource>().prepareDeletion(
      vehicleId: vehicle.id,
      name: vehicle.name,
      plateNumber: vehicle.plateNumber,
    );
  } catch (error) {
    if (context.mounted) {
      context.showErrorSnackBar(
        error is ServerException && error.errorCode == 'GEOFENCE_LIMIT'
            ? context.l10n.geofenceDeletionLimit
            : 'No se pudo verificar el vehículo. Actualiza la lista antes de eliminarlo.',
      );
    }
    return;
  }
  if (!context.mounted) return;
  final confirmed = await showDeleteVehicleDialog(
    context,
    vehicle,
    intent: intent,
  );
  if (confirmed != true || !context.mounted) return;
  final authorization = await authorizeTrackerUnlink(
    context,
    instructions: context.l10n.deleteVehicle,
  );
  if (authorization == null || !context.mounted) return;
  context.read<VehiclesBloc>().add(
    DeleteVehicleRequested(
      vehicleId: vehicle.id,
      intent: intent,
      pin: authorization.pin,
    ),
  );
}
