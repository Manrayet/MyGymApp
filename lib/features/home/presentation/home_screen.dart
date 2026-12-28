import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_surfaces.dart';
import '../../../core/widgets/smooth_switcher.dart';
import '../../schedule/domain/entities/workout_schedule.dart';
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
    final selected = ref.watch(selectedDateProvider);
    final todays = ref.watch(schedulesForSelectedDateProvider);
    final upcoming = ref.watch(upcomingSchedulesProvider);

    return SafeArea(
      bottom: false,
      child: ListView(
        // Content scrolls under the translucent bar; keep the end reachable.
        padding: EdgeInsets.only(
          top: 12,
          bottom: 24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          const HomeCalendar(),
          const SizedBox(height: 28),
          SectionHeader(
            title: context.tr('mySchedule'),
            onAdd: () => _addWorkout(context, ref),
          ),
          // Changing day cross-fades the cards and animates the height
          // (empty state <-> cards) instead of jumping.
          SmoothSwitcher(
            child: KeyedSubtree(
              key: ValueKey(selected),
              child: todays.isEmpty
                  ? _EmptyDay(onAdd: () => _addWorkout(context, ref))
                  : _ScheduleRow(schedules: todays),
            ),
          ),
          const SizedBox(height: 28),
          SectionHeader(title: context.tr('upcoming')),
          if (upcoming.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                context.tr('noUpcoming'),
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

/// Cards of the selected day.
///
/// * One workout: the card fills the row, with equal 24 px side margins.
/// * Several: each card is narrower (never below 240 px, so text keeps its
///   room) and a slice of the next one peeks out on the right.
class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({required this.schedules});

  final List<WorkoutSchedule> schedules;

  static const double _height = 224;
  static const double _side = 24;
  static const double _gap = 12;
  static const double _peek = 48;

  @override
  Widget build(BuildContext context) {
    if (schedules.length == 1) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: _side),
        child: SizedBox(
          height: _height,
          child: WorkoutCard(schedule: schedules.first),
        ),
      );
    }

    final screenWidth = MediaQuery.sizeOf(context).width;
    final cardWidth = math.min(
      math.max(240.0, screenWidth - _side - _gap - _peek),
      360.0,
    );

    return SizedBox(
      height: _height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: _side),
        itemCount: schedules.length,
        separatorBuilder: (_, __) => const SizedBox(width: _gap),
        itemBuilder: (_, i) => SizedBox(
          width: cardWidth,
          child: WorkoutCard(schedule: schedules[i]),
        ),
      ),
    );
  }
}

class _EmptyDay extends StatelessWidget {
  const _EmptyDay({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: scheme.cardFill,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('nothingPlanned'),
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: Text(context.tr('addWorkout')),
            ),
          ],
        ),
      ),
    );
  }
}
