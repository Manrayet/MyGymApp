import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/app_dates.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../domain/entities/workout_schedule.dart';
import '../providers/schedule_actions.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/tr.dart';

/// Creates ([schedule] == null) or edits a workout (title + date).
/// Returns the created/updated workout, or null if cancelled.
Future<WorkoutSchedule?> showWorkoutEditDialog(
  BuildContext context,
  WidgetRef ref, {
  WorkoutSchedule? schedule,
  DateTime? initialDate,
}) async {
  final actions = ref.read(scheduleActionsProvider);

  final result = await showAppDialog<({String title, DateTime date})>(
    context: context,
    builder: (_) => _WorkoutEditDialog(
      isNew: schedule == null,
      initialTitle: schedule?.title ?? '',
      initialDate: schedule?.scheduledDate ?? initialDate ?? DateTime.now(),
    ),
  );
  if (result == null) return null;

  if (schedule == null) {
    return actions.create(title: result.title, date: result.date);
  }
  return actions.updateDetails(
    schedule.id,
    title: result.title,
    date: result.date,
  );
}

class _WorkoutEditDialog extends StatefulWidget {
  const _WorkoutEditDialog({
    required this.isNew,
    required this.initialTitle,
    required this.initialDate,
  });

  final bool isNew;
  final String initialTitle;
  final DateTime initialDate;

  @override
  State<_WorkoutEditDialog> createState() => _WorkoutEditDialogState();
}

class _WorkoutEditDialogState extends State<_WorkoutEditDialog> {
  late final TextEditingController _title =
      TextEditingController(text: widget.initialTitle);
  late DateTime _date = AppDates.dateOnly(widget.initialDate);
  bool _titleError = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 3, 12, 31),
    );
    if (picked != null) setState(() => _date = AppDates.dateOnly(picked));
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = true);
      return;
    }
    Navigator.of(context).pop((title: title, date: _date));
  }

  @override
  Widget build(BuildContext context) {
    return AppDialogSurface(
      title: widget.isNew ? 'New workout' : 'Edit workout',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _title,
            autofocus: widget.isNew,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) {
              if (_titleError) setState(() => _titleError = false);
            },
            decoration: InputDecoration(
              labelText: context.tr('Title'),
              hintText: context.tr('e.g. Push Day'),
              errorText: _titleError ? context.tr('Enter a title') : null,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today_rounded, size: 18),
              label: Text(AppDates.full(_date)),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Tr('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
          onPressed: _save,
          child: Tr(widget.isNew ? 'Create' : 'Save'),
        ),
      ],
    );
  }
}
