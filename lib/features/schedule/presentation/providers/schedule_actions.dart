import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/app_dates.dart';
import '../../../../core/utils/id_generator.dart';
import '../../../../shared/storage/presentation/providers/storage_providers.dart';
import '../../domain/entities/exercise_item.dart';
import '../../domain/entities/workout_schedule.dart';

final scheduleActionsProvider =
    Provider<ScheduleActions>((ref) => ScheduleActions(ref));

/// All mutations on workouts. Each one updates memory first, then the JSON.
class ScheduleActions {
  ScheduleActions(this._ref);

  final Ref _ref;

  AppDataNotifier get _data => _ref.read(appDataProvider.notifier);

  WorkoutSchedule? _byId(String id) {
    final all = _ref.read(appDataProvider).requireValue.schedules;
    for (final s in all) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// A workout is completed when it has exercises and all of them are done.
  WorkoutSchedule _recomputed(WorkoutSchedule s) => s.copyWith(
        completed: s.exercises.isNotEmpty && s.exercises.every((e) => e.completed),
      );

  Future<WorkoutSchedule> create({
    required String title,
    required DateTime date,
  }) async {
    final schedule = WorkoutSchedule(
      id: generateId(),
      title: title.trim(),
      scheduledDate: AppDates.dateOnly(date),
    );
    await _data.upsertSchedule(schedule);
    return schedule;
  }

  Future<WorkoutSchedule?> updateDetails(
    String id, {
    required String title,
    required DateTime date,
  }) async {
    final s = _byId(id);
    if (s == null) return null;
    final updated = s.copyWith(
      title: title.trim(),
      scheduledDate: AppDates.dateOnly(date),
    );
    await _data.upsertSchedule(updated);
    return updated;
  }

  Future<void> delete(String id) => _data.deleteSchedule(id);

  Future<void> toggleExercise(String scheduleId, String exerciseId) async {
    final s = _byId(scheduleId);
    if (s == null) return;
    final exercises = [
      for (final e in s.exercises)
        e.id == exerciseId ? e.copyWith(completed: !e.completed) : e,
    ];
    await _data.upsertSchedule(_recomputed(s.copyWith(exercises: exercises)));
  }

  /// Replaces the exercise with the same id, or appends it if it is new.
  Future<void> saveExercise(String scheduleId, ExerciseItem item) async {
    final s = _byId(scheduleId);
    if (s == null) return;
    final exists = s.exercises.any((e) => e.id == item.id);
    final exercises = exists
        ? [for (final e in s.exercises) e.id == item.id ? item : e]
        : [...s.exercises, item];
    await _data.upsertSchedule(_recomputed(s.copyWith(exercises: exercises)));
  }

  Future<void> deleteExercise(String scheduleId, String exerciseId) async {
    final s = _byId(scheduleId);
    if (s == null) return;
    final exercises = s.exercises.where((e) => e.id != exerciseId).toList();
    await _data.upsertSchedule(_recomputed(s.copyWith(exercises: exercises)));
  }

  /// Creates a fresh (not completed) copy of [source] on each of [dates].
  Future<int> scheduleCopies(
    WorkoutSchedule source,
    Iterable<DateTime> dates,
  ) async {
    final copies = [
      for (final d in dates)
        WorkoutSchedule(
          id: generateId(),
          title: source.title,
          scheduledDate: AppDates.dateOnly(d),
          exercises: [
            for (final e in source.exercises)
              e.copyWith(id: generateId(), completed: false),
          ],
        ),
    ];
    await _data.upsertSchedules(copies);
    return copies.length;
  }
}
