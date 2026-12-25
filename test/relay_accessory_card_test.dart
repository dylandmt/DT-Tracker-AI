import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dt_tracker_ai/l10n/app_localizations.dart';
import 'package:dt_tracker_ai/features/vehicles/presentation/widgets/relay_accessory_card.dart';

import 'package:dt_tracker_ai/features/vehicles/presentation/widgets/relay_control_card.dart';

Widget view(Future<Map<String, dynamic>> Function() load) => MaterialApp(
  locale: const Locale('es'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: Scaffold(body: RelayAccessoryCard(load: load)),
);
Map<String, dynamic> state(String installation, String eligibility) => {
  'model': 'G12L',
  'commandsEnabled': false,
  'installation': installation,
  'eligibility': eligibility,
};
void main() {
  for (final example in [
    (
      'verified',
      'upgrade',
      'Instalado y verificado',
      'Se requiere Protect o Total.',
    ),
    (
      'pending',
      'installation',
      'Instalación pendiente',
      'Contacta a soporte para verificar la instalación.',
    ),
    (
      'review',
      'inactive',
      'Se requiere una nueva verificación',
      'Sin suscripción vigente.',
    ),
    (
      'verified',
      'qualified',
      'Instalado y verificado',
      'Plan e instalación verificados.',
    ),
    ('removed', 'inactive', 'Relevador retirado', 'Sin suscripción vigente.'),
  ]) {
    testWidgets('display only: ${example.$1} ${example.$2}', (tester) async {
      await tester.pumpWidget(view(() async => state(example.$1, example.$2)));
      await tester.pumpAndSettle();
      expect(find.text(example.$3), findsOneWidget);
      expect(find.text(example.$4), findsOneWidget);
      expect(
        find.text('La inmovilización está deshabilitada.'),
        findsOneWidget,
      );
      expect(find.byType(RelayControlCard), findsNothing);
    });
  }
  testWidgets(
    'network errors fail closed, refresh and expiry fetch current state',
    (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        view(() async {
          calls++;
          if (calls == 1) throw Exception();
          if (calls == 2) {
            return {
              ...state('verified', 'qualified'),
              'validUntil': 1200,
              'checkedAt': 200,
            };
          }
          return state('verified', 'inactive');
        }),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RelayControlCard), findsNothing);
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pumpAndSettle();
      expect(find.text('Plan e instalación verificados.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Sin suscripción vigente.'), findsOneWidget);
    },
  );
  for (final response in [
    {'legacy': true},
    {...state('verified', 'qualified'), 'legacy': true},
    {...state('verified', 'qualified'), 'model': 'A18'},
    {...state('verified', 'qualified'), 'commandsEnabled': true},
    {'model': 'G12L'},
  ]) {
    testWidgets('rejects ambiguous profile $response', (tester) async {
      await tester.pumpWidget(view(() async => response));
      await tester.pumpAndSettle();
      expect(find.text('No se pudo verificar el complemento.'), findsOneWidget);
      expect(find.text('Plan e instalaci\u00f3n verificados.'), findsNothing);
      expect(find.byType(RelayControlCard), findsNothing);
      expect(find.byType(IconButton), findsOneWidget);
      expect(find.byIcon(Icons.refresh), findsOneWidget);
    });
  }
}
