import 'package:flutter/material.dart';

import '../../../../core/design/dt_components.dart';
import '../../../../core/design/dt_design_tokens.dart';

class VehicleDetailsCard extends StatelessWidget {
  const VehicleDetailsCard({
    super.key,
    required this.title,
    required this.rows,
  });

  final String title;
  final List<(IconData, String, String)> rows;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: DTSpacing.sm),
      DTGlassCard(
        child: Column(
          children: [
            for (final (index, (icon, label, value)) in rows.indexed) ...[
              if (index > 0) const Divider(height: DTSpacing.lg),
              _buildDetailRow(context, icon, label, value),
            ],
          ],
        ),
      ),
    ],
  );

  Widget _buildDetailRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Icon(icon, size: 18, color: context.dtColors.textSecondary),
        const SizedBox(width: DTSpacing.xs),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: context.dtColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: DTSpacing.xs),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
