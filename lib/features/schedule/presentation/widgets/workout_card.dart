import 'package:flutter/material.dart';

import '../../../../core/widgets/hero_surface.dart';
import '../../domain/entities/workout_schedule.dart';
import '../workout_navigation.dart';
import 'workout_menu_button.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/tr.dart';

/// "My schedule" card: title, first exercises, progress. Expands (Hero) into
/// the full-screen session on tap.
class WorkoutCard extends StatelessWidget {
  const WorkoutCard({super.key, required this.schedule});

  final WorkoutSchedule schedule;

  static const int _maxRows = 3;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final exercises = schedule.exercises;
    final extra = exercises.length - _maxRows;

    return HeroSurface(
      tag: workoutHeroTag(schedule.id),
      child: InkWell(
        onTap: () => openWorkout(context, schedule.id),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 8, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      schedule.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                    ),
                  ),
                  WorkoutMenuButton(schedule: schedule),
                ],
              ),
              const SizedBox(height: 4),
              if (exercises.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Tr(
                    'No exercises yet. Tap to add some.',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                )
              else ...[
                for (final e in exercises.take(_maxRows))
                  Padding(
                    padding: const EdgeInsets.only(right: 12, bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            e.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: e.completed ? scheme.outline : scheme.onSurface,
                              decoration: e.completed ? TextDecoration.lineThrough : null,
                              decorationColor: scheme.outline,
                            ),
                          ),
                        ),
                        Text(
                          '${e.sets}x${e.reps}',
                          style: TextStyle(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (extra > 0)
                  Text(
                    '+$extra ${context.tr('more')}',
                    style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
                  ),
              ],
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: schedule.progress,
                        minHeight: 6,
                        // Visible on the gray card.
                        backgroundColor: scheme.surface,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${schedule.completedExercises}/${exercises.length}',
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
