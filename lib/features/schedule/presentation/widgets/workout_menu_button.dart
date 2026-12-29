import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/popover_menu.dart';
import '../../domain/entities/workout_schedule.dart';
import '../workout_actions.dart';
import '../../../../core/l10n/app_strings.dart';

/// 3-dots button: opens an anchored popover with Edit, Duplicate / Schedule,
/// Share and Delete (see [showPopoverMenu] for the transition).
class WorkoutMenuButton extends ConsumerWidget {
  const WorkoutMenuButton({
    super.key,
    required this.schedule,
    this.onDeleted,
    this.circled = false,
  });

  final WorkoutSchedule schedule;
  final VoidCallback? onDeleted;

  /// Draws the button as an outlined circle (session header).
  final bool circled;

  static const List<PopoverMenuEntry<WorkoutMenuAction>> _entries = [
    PopoverMenuEntry.item(
      value: WorkoutMenuAction.edit,
      icon: Icons.edit_outlined,
      label: 'Edit',
    ),
    PopoverMenuEntry.item(
      value: WorkoutMenuAction.schedule,
      icon: Icons.event_repeat_rounded,
      label: 'Duplicate / Schedule',
    ),
    PopoverMenuEntry.item(
      value: WorkoutMenuAction.share,
      icon: Icons.ios_share_rounded,
      label: 'Share',
    ),
    PopoverMenuEntry.divider(),
    PopoverMenuEntry.item(
      value: WorkoutMenuAction.delete,
      icon: Icons.delete_outline_rounded,
      label: 'Delete',
      destructive: true,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;

    // Builder: the popover is anchored to the button itself.
    return Builder(
      builder: (buttonContext) {
        Future<void> open() async {
          final hasNotes = schedule.notes != null;
          final action = await showPopoverMenu<WorkoutMenuAction>(
            anchorContext: buttonContext,
            entries: [
              // Session header only.
              if (circled) ...[
                const PopoverMenuEntry.item(
                  value: WorkoutMenuAction.addExercise,
                  icon: Icons.add_rounded,
                  label: 'Add exercise',
                ),
                PopoverMenuEntry.item(
                  value: WorkoutMenuAction.editNote,
                  icon: Icons.sticky_note_2_outlined,
                  label: hasNotes ? 'Edit note' : 'Add note',
                ),
                const PopoverMenuEntry.divider(),
              ],
              ..._entries,
            ],
          );
          if (action == null || !buttonContext.mounted) return;
          await handleWorkoutAction(
            buttonContext,
            ref,
            schedule,
            action,
            onDeleted: onDeleted,
          );
        }

        if (circled) {
          return Tooltip(
            message: buttonContext.tr('Options'),
            child: Material(
              color: scheme.surface,
              shape: CircleBorder(side: BorderSide(color: scheme.outlineVariant)),
              child: InkResponse(
                onTap: open,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(Icons.more_horiz_rounded, size: 20, color: scheme.onSurface),
                ),
              ),
            ),
          );
        }

        return IconButton(
          tooltip: buttonContext.tr('Options'),
          onPressed: open,
          icon: const Icon(Icons.more_horiz_rounded),
        );
      },
    );
  }
}
