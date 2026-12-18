import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../schedule/presentation/dialogs/workout_edit_dialog.dart';
import '../../schedule/presentation/providers/schedule_providers.dart';
import '../../schedule/presentation/widgets/upcoming_tile.dart';
import '../../schedule/presentation/widgets/workout_card.dart';
import '../../schedule/presentation/workout_navigation.dart';
import 'widgets/home_calendar.dart';
import 'widgets/section_header.dart';

/// Home tab: calendar header, "My schedule" and "Upcoming".
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _addWorkout(BuildContext context, WidgetRef ref) async {
    final date = ref.read(selectedDateProvider);
    final created = await showWorkoutEditDialog(context, ref, initialDate: date);
    if (created != null && context.mounted) openWorkout(context, created.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final todays = ref.watch(schedulesForSelectedDateProvider);
    final upcoming = ref.watch(upcomingSchedulesProvider);
    final cardWidth = math.min(MediaQuery.sizeOf(context).width * 0.78, 340.0);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(top: 12, bottom: 24),
        children: [
          const HomeCalendar(),
          const SizedBox(height: 28),
          SectionHeader(
            title: 'My schedule',
            onAdd: () => _addWorkout(context, ref),
          ),
          if (todays.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nothing planned for this day.',
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => _addWorkout(context, ref),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add workout'),
                    ),
                  ],
                ),
              ),
            )
          else
            SizedBox(
              height: 224,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: todays.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) => SizedBox(
                  width: cardWidth,
                  child: WorkoutCard(schedule: todays[i]),
                ),
              ),
            ),
          const SizedBox(height: 28),
          const SectionHeader(title: 'Upcoming'),
          if (upcoming.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'No upcoming workouts.',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            )
          else
            for (final s in upcoming)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                child: UpcomingTile(schedule: s),
              ),
        ],
      ),
    );
  }
}
