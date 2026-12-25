import 'package:flutter/material.dart';

import 'wheel_picker.dart';

/// Scrollable "Minutes : Seconds" picker.
class DurationPicker extends StatelessWidget {
  const DurationPicker({
    super.key,
    required this.seconds,
    required this.onChanged,
  });

  /// Total duration in seconds.
  final int seconds;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final minutes = seconds ~/ 60;
    final rest = seconds % 60;

    Widget label(String text) => SizedBox(
          width: 96,
          child: Center(
            child: Text(text, style: TextStyle(color: scheme.onSurfaceVariant)),
          ),
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [label('Minutes'), const SizedBox(width: 24), label('Seconds')],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            WheelPicker(
              count: 60,
              value: minutes,
              onChanged: (m) => onChanged(m * 60 + rest),
            ),
            const SizedBox(
              width: 24,
              child: Center(
                child: Text(
                  ':',
                  style: TextStyle(fontSize: 36, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            WheelPicker(
              count: 60,
              value: rest,
              onChanged: (s) => onChanged(minutes * 60 + s),
            ),
          ],
        ),
      ],
    );
  }
}
