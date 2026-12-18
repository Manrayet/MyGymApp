import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../features/profile/domain/entities/user_profile.dart';
import '../../../../features/records/domain/entities/personal_record.dart';
import '../../../../features/schedule/domain/entities/workout_schedule.dart';
import '../../data/json_storage_repository.dart';
import '../../domain/app_data.dart';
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
  Future<AppData> build() => ref.read(storageRepositoryProvider).load();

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
