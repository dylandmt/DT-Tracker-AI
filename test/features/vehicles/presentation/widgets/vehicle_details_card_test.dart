import 'package:dt_tracker_ai/core/design/dt_design_tokens.dart';
import 'package:dt_tracker_ai/core/theme/app_theme.dart';
import 'package:dt_tracker_ai/features/vehicles/presentation/widgets/vehicle_details_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('labels stay beside icons and values share a right edge', (
    tester,
  ) async {
    const rows = [
      (Icons.sell_outlined, 'Marca', 'Kia'),
      (Icons.directions_car_outlined, 'Modelo', 'Sportage'),
      (Icons.gps_fixed, 'Rastreador', '123456789012345'),
      (Icons.explore_outlined, 'Rumbo', '0°'),
    ];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: SizedBox(
            width: 360,
            child: VehicleDetailsCard(title: 'Detalles', rows: rows),
          ),
        ),
      ),
    );

    Rect textBounds(String text) {
      final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: text.length),
      );
      return boxes.first.toRect().shift(paragraph.localToGlobal(Offset.zero));
    }

    final right = textBounds('Kia').right;
    for (final (icon, label, value) in rows) {
      final iconEnd = tester.getTopRight(find.byIcon(icon)).dx;
      // Allow subpixel rounding when Flutter positions the glyphs.
      expect(textBounds(label).left, closeTo(iconEnd + DTSpacing.xs, 1));
      expect(textBounds(value).right, closeTo(right, 1));
    }
  });
}
