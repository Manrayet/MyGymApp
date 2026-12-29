import 'package:flutter/material.dart';

import '../../../../core/widgets/app_dialog.dart';
import 'duration_picker.dart';
import '../../../../core/l10n/tr.dart';

/// Edits one quick preset. Same modal style as the exercise editor.
/// Returns the new duration in seconds, or null if cancelled.
Future<int?> showPresetDialog(BuildContext context, {required int seconds}) {
  return showAppDialog<int>(
    context: context,
    builder: (_) => _PresetDialog(initialSeconds: seconds),
  );
}

class _PresetDialog extends StatefulWidget {
  const _PresetDialog({required this.initialSeconds});

  final int initialSeconds;

  @override
  State<_PresetDialog> createState() => _PresetDialogState();
}

class _PresetDialogState extends State<_PresetDialog> {
  late int _seconds = widget.initialSeconds;

  @override
  Widget build(BuildContext context) {
    return AppDialogSurface(
      title: 'Edit preset',
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Tr('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
          onPressed:
              _seconds == 0 ? null : () => Navigator.of(context).pop(_seconds),
          child: const Tr('Save'),
        ),
      ],
      child: DurationPicker(
        seconds: _seconds,
        onChanged: (value) => setState(() => _seconds = value),
      ),
    );
  }
}
