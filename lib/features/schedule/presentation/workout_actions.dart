import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_dialog.dart';
import '../../../shared/share/share_service.dart';
import '../../profile/presentation/providers/profile_providers.dart';
import '../domain/entities/workout_schedule.dart';
import '../domain/workout_exporter.dart';
import 'dialogs/exercise_dialog.dart';
import 'dialogs/note_dialog.dart';
import 'dialogs/schedule_planner_dialog.dart';
import 'dialogs/share_dialog.dart';
import 'dialogs/workout_edit_dialog.dart';
import 'providers/schedule_actions.dart';
import '../../../core/l10n/app_strings.dart';

enum WorkoutMenuAction { addExercise, editNote, edit, delete, share, schedule }

/// Runs one of the options of the 3-dots menu. Shared by cards and session.
Future<void> handleWorkoutAction(
  BuildContext context,
  WidgetRef ref,
  WorkoutSchedule schedule,
  WorkoutMenuAction action, {
  VoidCallback? onDeleted,
}) async {
  // Capture everything needed from `ref` before the first await.
  final actions = ref.read(scheduleActionsProvider);
  final unit = ref.read(userProfileProvider).weightUnit;

  switch (action) {
    case WorkoutMenuAction.addExercise:
      await showExerciseDialog(context, ref, scheduleId: schedule.id);

    case WorkoutMenuAction.editNote:
      final text = await showNoteDialog(context, initial: schedule.notes);
      if (text != null) await actions.setNotes(schedule.id, text);

    case WorkoutMenuAction.edit:
      await showWorkoutEditDialog(context, ref, schedule: schedule);

    case WorkoutMenuAction.delete:
      final confirmed = await showConfirmDialog(
        context,
        title: 'Delete workout?',
        message:
            '"${schedule.title}" ${context.tr('will be removed permanently.')}',
        confirmLabel: 'Delete',
      );
      if (!confirmed) return;
      await actions.delete(schedule.id);
      onDeleted?.call();

    case WorkoutMenuAction.share:
      final format = await showShareFormatDialog(context);
      if (format == null) return;
      final text = switch (format) {
        ShareFormat.text => WorkoutExporter.toText(schedule, unit),
        ShareFormat.json => WorkoutExporter.toJson(schedule),
      };
      await ShareService.shareText(text, subject: schedule.title);

    case WorkoutMenuAction.schedule:
      final dates = await showSchedulePlanner(context, source: schedule);
      if (dates == null || dates.isEmpty) return;
      final count = await actions.scheduleCopies(schedule, dates);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            count == 1
                ? context.tr('Workout scheduled')
                : context.tr('{n} workouts scheduled', count),
          ),
        ),
      );
  }
}
