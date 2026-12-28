import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/app_dates.dart';
import '../../../../shared/storage/presentation/providers/storage_providers.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../domain/entities/workout_schedule.dart';

class SelectedDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => AppDates.dateOnly(DateTime.now());

  void setDate(DateTime date) => state = AppDates.dateOnly(date);
}

/// Day selected in the Home calendar (date-only).
final selectedDateProvider =
    NotifierProvider<SelectedDateNotifier, DateTime>(SelectedDateNotifier.new);

final schedulesProvider = Provider<List<WorkoutSchedule>>(
  (ref) =>
      ref.watch(appDataProvider.select((a) => a.value?.schedules)) ??
      const <WorkoutSchedule>[],
);

/// Workouts planned on the selected day.
final schedulesForSelectedDateProvider = Provider<List<WorkoutSchedule>>((ref) {
  final day = ref.watch(selectedDateProvider);
  return ref
      .watch(schedulesProvider)
      .where((s) => AppDates.isSameDay(s.scheduledDate, day))
      .toList();
});

/// Last day shown in "Upcoming": the Sunday of [day]'s week + [extraDays].
DateTime upcomingWindowEnd(DateTime day, int extraDays) =>
    AppDates.addDays(day, DateTime.sunday - day.weekday + extraDays);

/// Workouts after the selected day, inside its week (+ configured days).
final upcomingSchedulesProvider = Provider<List<WorkoutSchedule>>((ref) {
  final day = ref.watch(selectedDateProvider);
  final extra =
      ref.watch(userProfileProvider.select((p) => p.upcomingExtraDays));
  final end = upcomingWindowEnd(day, extra);

  return ref.watch(schedulesProvider).where((s) {
    final date = AppDates.dateOnly(s.scheduledDate);
    return date.isAfter(day) && !date.isAfter(end);
  }).toList()
    ..sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
});

/// Days that have at least one workout (used for calendar markers).
final scheduledDaysProvider = Provider<Set<DateTime>>(
  (ref) => ref
      .watch(schedulesProvider)
      .map((s) => AppDates.dateOnly(s.scheduledDate))
      .toSet(),
);
