import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/app_dates.dart';
import '../../../../core/utils/format_utils.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/widgets/hero_surface.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../domain/entities/exercise_item.dart';
import '../dialogs/exercise_dialog.dart';
import '../providers/schedule_actions.dart';
import '../providers/schedule_providers.dart';
import '../widgets/workout_menu_button.dart';
import '../workout_navigation.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/tr.dart';

/// Full-screen workout: checklist of exercises, quick edit, 3-dots menu.
class WorkoutSessionScreen extends ConsumerWidget {
  const WorkoutSessionScreen({super.key, required this.scheduleId});

  final String scheduleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(
      schedulesProvider.select((list) {
        for (final s in list) {
          if (s.id == scheduleId) return s;
        }
        return null;
      }),
    );
    // Deleted (the delete handler pops the route right after).
    if (schedule == null) return const Scaffold(backgroundColor: Colors.transparent);

    final scheme = Theme.of(context).colorScheme;
    final unit = ref.watch(userProfileProvider.select((p) => p.weightUnit));
    final actions = ref.read(scheduleActionsProvider);
    final exercises = schedule.exercises;

    return Scaffold(
      // The route paints the background (see containerRoute).
      backgroundColor: Colors.transparent,
      body: HeroSurface(
        tag: workoutHeroTag(scheduleId),
        borderRadius: 0,
        bordered: false,
        color: Theme.of(context).scaffoldBackgroundColor,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    RoundIconButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            schedule.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            AppDates.full(schedule.scheduledDate),
                            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    WorkoutMenuButton(
                      schedule: schedule,
                      circled: true,
                      onDeleted: () {
                        if (context.mounted) Navigator.of(context).pop();
                      },
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: schedule.progress,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${schedule.completedExercises}/${exercises.length} ${context.tr('done')}',
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                // Long press an exercise to drag it to a new position.
                child: ReorderableListView.builder(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                  buildDefaultDragHandles: false,
                  itemCount: exercises.length,
                  onReorderItem: (oldIndex, newIndex) => actions
                      .reorderExercise(scheduleId, oldIndex, newIndex),
                  proxyDecorator: (child, index, animation) => Material(
                    color: scheme.surfaceContainerHighest,
                    elevation: 6,
                    borderRadius: BorderRadius.circular(16),
                    child: child,
                  ),
                  itemBuilder: (context, i) => ReorderableDelayedDragStartListener(
                    key: ValueKey(exercises[i].id),
                    index: i,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _ExerciseRow(
                          exercise: exercises[i],
                          unit: unit,
                          onToggle: () {
                            Haptics.light();
                            actions.toggleExercise(scheduleId, exercises[i].id);
                          },
                          onEdit: () => showExerciseDialog(
                            context,
                            ref,
                            scheduleId: scheduleId,
                            exercise: exercises[i],
                          ),
                        ),
                        Divider(color: scheme.outlineVariant),
                      ],
                    ),
                  ),
                  footer: _Footer(
                    empty: exercises.isEmpty,
                    notes: schedule.notes,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Empty hint and, only when present, the private notes of this workout.
class _Footer extends StatelessWidget {
  const _Footer({required this.empty, required this.notes});

  final bool empty;
  final String? notes;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = notes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (empty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Tr(
              'No exercises yet. Add one from the ••• menu.',
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ),
        if (text != null) ...[
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Tr('Notes', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(text),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow({
    required this.exercise,
    required this.unit,
    required this.onToggle,
    required this.onEdit,
  });

  final ExerciseItem exercise;
  final WeightUnit unit;
  final VoidCallback onToggle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final done = exercise.completed;
    const duration = Duration(milliseconds: 250);

    return InkWell(
      onTap: onEdit,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            _CheckCircle(done: done, onTap: onToggle),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: duration,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: done ? scheme.outline : scheme.onSurface,
                      decoration: done ? TextDecoration.lineThrough : TextDecoration.none,
                      decorationColor: scheme.outline,
                    ),
                    child: Text(exercise.name),
                  ),
                  AnimatedDefaultTextStyle(
                    duration: duration,
                    style: TextStyle(
                      fontSize: 13,
                      color: done
                          ? scheme.outline.withValues(alpha: 0.7)
                          : scheme.onSurfaceVariant,
                    ),
                    child: Text(formatLoad(exercise.weightKg, unit)),
                  ),
                ],
              ),
            ),
            AnimatedDefaultTextStyle(
              duration: duration,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: done ? scheme.outline : scheme.onSurface,
              ),
              child: Text('${exercise.sets}x${exercise.reps}'),
            ),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}

class _CheckCircle extends StatelessWidget {
  const _CheckCircle({required this.done, required this.onTap});

  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      checked: done,
      label: context.tr('Completed'),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? scheme.primary : Colors.transparent,
              border: Border.all(
                color: done ? scheme.primary : scheme.outline,
                width: 1.5,
              ),
            ),
            child: AnimatedScale(
              scale: done ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutBack,
              child: Icon(Icons.check_rounded, size: 16, color: scheme.onPrimary),
            ),
          ),
        ),
      ),
    );
  }
}
