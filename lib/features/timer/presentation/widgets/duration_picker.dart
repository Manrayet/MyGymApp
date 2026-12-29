import 'package:flutter/material.dart';

import 'wheel_picker.dart';
import '../../../../core/l10n/tr.dart';

/// Scrollable "Minutes : Seconds" picker.
class DurationPicker extends StatelessWidget {
  const DurationPicker({
    super.key,
    required this.seconds,
    required this.onChanged,
    this.large = false,
  });

  /// Total duration in seconds.
  final int seconds;
  final ValueChanged<int> onChanged;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final minutes = seconds ~/ 60;
    final rest = seconds % 60;

    Widget label(String text) => SizedBox(
          width: large ? 116 : 96,
          child: Center(
            child: Tr(text, style: TextStyle(color: scheme.onSurfaceVariant)),
          ),
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            label('Minutes'),
            SizedBox(width: large ? 32 : 24),
            label('Seconds'),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            WheelPicker(
              count: 60,
              large: large,
              value: minutes,
              onChanged: (m) => onChanged(m * 60 + rest),
            ),
            SizedBox(
              width: large ? 32 : 24,
              child: Center(
                child: Text(
                  ':',
                  style: TextStyle(
                    fontSize: large ? 54 : 36,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            WheelPicker(
              count: 60,
              large: large,
              value: rest,
              onChanged: (s) => onChanged(minutes * 60 + s),
            ),
          ],
        ),
      ],
    );
  }
}
