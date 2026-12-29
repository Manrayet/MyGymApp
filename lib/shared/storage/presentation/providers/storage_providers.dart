import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/id_generator.dart';
import '../../../../features/profile/domain/entities/user_profile.dart';
import '../../../../features/records/domain/entities/personal_record.dart';
import '../../../../features/records/domain/entities/weight_entry.dart';
import '../../../../features/schedule/domain/entities/workout_schedule.dart';
import '../../data/json_storage_repository.dart';
import '../../domain/app_data.dart';
import '../../domain/retention.dart';
import '../../domain/storage_repository.dart';

final storageRepositoryProvider = Provider<StorageRepository>(
  (ref) => JsonStorageRepository(),
);

final appDataProvider =
    AsyncNotifierProvider<AppDataNotifier, AppData>(AppDataNotifier.new);

/// Single source of truth for all persisted data.
/// Every mutation updates the in-memory state first, then persists to disk.
class AppDataNotifier extends AsyncNotifier<AppData> {
  @override
  Future<AppData> build() async {
    final repository = ref.read(storageRepositoryProvider);
    final data = await repository.load();
    // Retention runs once per launch.
    final cleaned = Retention.apply(data, DateTime.now());
    if (!identical(cleaned, data)) await repository.save(cleaned);
    return cleaned;
  }

  AppData get _current => state.requireValue;

  Future<void> _commit(AppData next) async {
    state = AsyncData(next);
    await ref.read(storageRepositoryProvider).save(next);
  }

  // Profile
  Future<void> updateProfile(UserProfile Function(UserProfile p) update) =>
      _commit(_current.copyWith(profile: update(_current.profile)));

  // Schedules
  Future<void> upsertSchedule(WorkoutSchedule schedule) {
    final list = [..._current.schedules];
    final i = list.indexWhere((s) => s.id == schedule.id);
    i == -1 ? list.add(schedule) : list[i] = schedule;
    return _commit(_current.copyWith(schedules: list));
  }

  /// Inserts/updates several schedules with a single disk write.
  Future<void> upsertSchedules(Iterable<WorkoutSchedule> schedules) {
    final list = [..._current.schedules];
    for (final schedule in schedules) {
      final i = list.indexWhere((s) => s.id == schedule.id);
      i == -1 ? list.add(schedule) : list[i] = schedule;
    }
    return _commit(_current.copyWith(schedules: list));
  }

  Future<void> deleteSchedule(String id) => _commit(_current.copyWith(
        schedules: _current.schedules.where((s) => s.id != id).toList(),
      ));

  // Records
  Future<void> upsertRecord(PersonalRecord record) {
    final list = [..._current.records];
    final i = list.indexWhere((r) => r.id == record.id);
    i == -1 ? list.add(record) : list[i] = record;
    return _commit(_current.copyWith(records: list));
  }

  Future<void> deleteRecord(String id) => _commit(_current.copyWith(
        records: _current.records.where((r) => r.id != id).toList(),
      ));

  // Statistics
  /// Adds or replaces (same id) a body weight entry.
  Future<void> upsertWeight(WeightEntry entry) => _commitWeights([
        ..._current.weightEntries.where((e) => e.id != entry.id),
        entry,
      ]);

  Future<void> deleteWeight(String id) => _commitWeights(
        _current.weightEntries.where((e) => e.id != id).toList(),
      );

  /// Sorts by date and keeps the profile weight on the latest entry.
  Future<void> _commitWeights(List<WeightEntry> entries) {
    entries.sort((a, b) => a.date.compareTo(b.date));
    return _commit(
      _current.copyWith(
        weightEntries: entries,
        profile: entries.isEmpty
            ? _current.profile
            : _current.profile.copyWith(weightKg: entries.last.weightKg),
      ),
    );
  }

  Future<void> trackExercise(String name) {
    final value = name.trim();
    final exists = _current.trackedExercises
        .any((e) => e.toLowerCase() == value.toLowerCase());
    if (value.isEmpty || exists) return Future<void>.value();
    return _commit(
      _current.copyWith(
        trackedExercises: [..._current.trackedExercises, value],
      ),
    );
  }

  // Account
  /// Deletes the workouts past the retention period. Returns how many.
  Future<int> cleanNow() async {
    final cleaned = Retention.apply(_current, DateTime.now());
    final count = _current.schedules.length - cleaned.schedules.length;
    if (count > 0) await _commit(cleaned);
    return count;
  }

  /// New main height, used by future weights only: entries without their own
  /// height keep the previous one, so past BMI values do not change.
  Future<void> setHeight(double cm) {
    final old = _current.profile.heightCm;
    if ((old - cm).abs() < 0.05) return Future<void>.value();
    return _commit(
      _current.copyWith(
        profile: _current.profile.copyWith(heightCm: cm),
        weightEntries: [
          for (final e in _current.weightEntries)
            e.heightCm != null
                ? e
                : WeightEntry(
                    id: e.id,
                    weightKg: e.weightKg,
                    date: e.date,
                    photo: e.photo,
                    heightCm: old,
                  ),
        ],
      ),
    );
  }

  /// Logs today's weight (replacing today's entry, if any).
  Future<void> setCurrentWeight(double kg) {
    final now = DateTime.now();
    final today = _current.weightEntries.where(
      (e) =>
          e.date.year == now.year &&
          e.date.month == now.month &&
          e.date.day == now.day,
    );
    final existing = today.isEmpty ? null : today.last;
    return upsertWeight(
      WeightEntry(
        id: existing?.id ?? generateId(),
        weightKg: kg,
        date: existing?.date ?? now,
        photo: existing?.photo,
        heightCm: existing?.heightCm,
      ),
    );
  }

  /// Replaces everything with an already validated backup.
  Future<void> replaceAll(AppData data) => _commit(data);

  /// Renames the exercise in the records and in the Statistics list.
  Future<void> renameExercise(String from, String to) {
    bool matches(String n) => n.toLowerCase() == from.toLowerCase();
    final value = to.trim();
    return _commit(
      _current.copyWith(
        records: [
          for (final r in _current.records)
            matches(r.exerciseName) ? r.copyWith(exerciseName: value) : r,
        ],
        trackedExercises: [
          for (final n in _current.trackedExercises) matches(n) ? value : n,
        ],
      ),
    );
  }

  /// Removes the exercise and its whole history (workouts are untouched).
  Future<void> deleteExercise(String name) {
    bool other(String n) => n.toLowerCase() != name.toLowerCase();
    return _commit(
      _current.copyWith(
        records:
            _current.records.where((r) => other(r.exerciseName)).toList(),
        trackedExercises: _current.trackedExercises.where(other).toList(),
      ),
    );
  }

  // Backup / restore / reset
  Future<void> importFromJsonString(String raw) async {
    final data =
        await ref.read(storageRepositoryProvider).importFromJsonString(raw);
    state = AsyncData(data);
  }

  Future<void> resetToSeed() async {
    final data = await ref.read(storageRepositoryProvider).reset();
    state = AsyncData(data);
  }
}
