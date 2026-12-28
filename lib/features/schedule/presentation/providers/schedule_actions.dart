import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/app_dates.dart';
import '../../../../core/utils/id_generator.dart';
import '../../../../shared/storage/presentation/providers/storage_providers.dart';
import '../../domain/entities/exercise_item.dart';
import '../../domain/entities/workout_schedule.dart';
import '../../domain/schedule_sync.dart';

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

  /// Saves [after] and pushes its structural changes (compared with [before])
  /// to the duplicates that are still open, in a single write.
  Future<void> _saveStructural(WorkoutSchedule before, WorkoutSchedule after) {
    final synced = ScheduleSync.propagate(
      before: before,
      after: after,
      all: _ref.read(appDataProvider).requireValue.schedules,
      today: DateTime.now(),
      newId: generateId,
    );
    return _data.upsertSchedules([after, ...synced]);
  }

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
    await _saveStructural(s, updated);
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
    await _saveStructural(s, _recomputed(s.copyWith(exercises: exercises)));
  }

  Future<void> deleteExercise(String scheduleId, String exerciseId) async {
    final s = _byId(scheduleId);
    if (s == null) return;
    final exercises = s.exercises.where((e) => e.id != exerciseId).toList();
    await _saveStructural(s, _recomputed(s.copyWith(exercises: exercises)));
  }

  /// [newIndex] is already adjusted (see ReorderableListView.onReorderItem).
  Future<void> reorderExercise(
    String scheduleId,
    int oldIndex,
    int newIndex,
  ) async {
    final s = _byId(scheduleId);
    if (s == null || oldIndex == newIndex) return;
    final exercises = [...s.exercises];
    exercises.insert(newIndex, exercises.removeAt(oldIndex));
    await _saveStructural(s, s.copyWith(exercises: exercises));
  }

  Future<void> setNotes(String scheduleId, String notes) async {
    final s = _byId(scheduleId);
    if (s == null) return;
    await _data.upsertSchedule(s.withNotes(notes));
  }

  /// Creates a fresh (not completed, no notes) copy of [source] on each of
  /// [dates]. Source and copies share a series, so they stay structurally
  /// in sync.
  Future<int> scheduleCopies(
    WorkoutSchedule source,
    Iterable<DateTime> dates,
  ) async {
    final current = _byId(source.id) ?? source;
    final series = current.seriesId ?? current.id;
    final copies = [
      for (final d in dates)
        WorkoutSchedule(
          id: generateId(),
          title: current.title,
          scheduledDate: AppDates.dateOnly(d),
          seriesId: series,
          exercises: [
            for (final e in current.exercises)
              e.copyWith(id: generateId(), templateId: e.syncKey, completed: false),
          ],
        ),
    ];
    await _data.upsertSchedules([current.copyWith(seriesId: series), ...copies]);
    return copies.length;
  }
}
