import 'package:dt_tracker_ai/features/vehicles/domain/entities/deletion_intent.dart';
import 'package:dt_tracker_ai/features/vehicles/domain/entities/vehicle.dart';
import 'package:dt_tracker_ai/features/vehicles/presentation/widgets/delete_vehicle_dialog.dart';
import 'package:dt_tracker_ai/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final exclusive in [0, 1, 2]) {
    testWidgets(
      'shows the impact for $exclusive exclusive zones before confirmation',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final vehicle = VehicleEntity(
          id: 'car',
          name: 'Demo',
          plateNumber: 'TEST',
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026),
        );
        bool? confirmed;
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('es'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () async {
                    confirmed = await showDeleteVehicleDialog(
                      context,
                      vehicle,
                      intent: DeletionIntent(
                        owner: 'test',
                        operationId: 'demo',
                        exclusive: exclusive,
                        shared: 2,
                      ),
                    );
                  },
                  child: const Text('Test'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Test'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Se conservarán 2 geocercas compartidas'),
          findsOneWidget,
        );
        expect(
          find.textContaining('También se eliminar'),
          exclusive == 0 ? findsNothing : findsOneWidget,
        );
        expect(
          find.text(
            exclusive == 1
                ? 'Eliminar vehículo y geocerca'
                : 'Eliminar vehículo y geocercas',
          ),
          exclusive == 0 ? findsNothing : findsOneWidget,
        );
        await tester.tap(find.text('Cancelar'));
        await tester.pumpAndSettle();
        expect(confirmed, isFalse);
      },
    );
  }
}
