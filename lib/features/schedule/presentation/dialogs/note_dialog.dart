import 'package:flutter/material.dart';

import '../../../../core/widgets/app_dialog.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/tr.dart';

/// Returns the new text ('' removes the note), or null if cancelled.
Future<String?> showNoteDialog(BuildContext context, {String? initial}) {
  return showAppDialog<String>(
    context: context,
    builder: (_) => _NoteDialog(initial: initial),
  );
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({required this.initial});

  final String? initial;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppDialogSurface(
      title: widget.initial == null ? 'Add note' : 'Edit note',
      subtitle: 'Only for this workout',
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Tr('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
          onPressed: () => Navigator.of(context).pop(_text.text),
          child: const Tr('Save'),
        ),
      ],
      child: TextField(
        controller: _text,
        autofocus: true,
        minLines: 3,
        maxLines: 6,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: context.tr('Write a note')),
      ),
    );
  }
}
