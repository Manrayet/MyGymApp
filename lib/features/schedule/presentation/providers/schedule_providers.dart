import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/app_dates.dart';
import '../../../../shared/storage/presentation/providers/storage_providers.dart';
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

/// Workouts after the selected day (closest first).
final upcomingSchedulesProvider = Provider<List<WorkoutSchedule>>((ref) {
  final day = ref.watch(selectedDateProvider);
  final list = ref
      .watch(schedulesProvider)
      .where((s) => AppDates.dateOnly(s.scheduledDate).isAfter(day))
      .toList()
    ..sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
  return list.take(6).toList();
});

/// Days that have at least one workout (used for calendar markers).
final scheduledDaysProvider = Provider<Set<DateTime>>(
  (ref) => ref
      .watch(schedulesProvider)
      .map((s) => AppDates.dateOnly(s.scheduledDate))
      .toSet(),
);
