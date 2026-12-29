import 'package:flutter/material.dart';

import '../../../../core/utils/app_dates.dart';
import '../../../../core/widgets/hero_surface.dart';
import '../../domain/entities/workout_schedule.dart';
import '../workout_navigation.dart';
import 'workout_menu_button.dart';

/// Compact card for the "Upcoming" list.
class UpcomingTile extends StatelessWidget {
  const UpcomingTile({super.key, required this.schedule});

  final WorkoutSchedule schedule;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Localizations.localeOf(context); // rebuild the date on language change
    final names = schedule.exercises.take(3).map((e) => e.name).join(' · ');

    return HeroSurface(
      tag: workoutHeroTag(schedule.id),
      child: InkWell(
        onTap: () => openWorkout(context, schedule.id),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 8, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          schedule.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          AppDates.short(schedule.scheduledDate),
                          style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  WorkoutMenuButton(schedule: schedule),
                ],
              ),
              if (names.isNotEmpty) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Text(
                    names,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
