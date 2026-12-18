import 'package:flutter/material.dart';

/// Rounded tinted card: big value + ruler + unit label (steps 1 and 2).
class MeasurementCard extends StatelessWidget {
  const MeasurementCard({
    super.key,
    required this.color,
    required this.valueText,
    required this.unitLabel,
    required this.ruler,
  });

  final Color color;
  final String valueText;
  final String unitLabel;
  final Widget ruler;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            valueText,
            style: TextStyle(
              fontSize: 76,
              height: 1,
              fontWeight: FontWeight.w500,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          ruler,
          const SizedBox(height: 8),
          Text(
            unitLabel,
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
