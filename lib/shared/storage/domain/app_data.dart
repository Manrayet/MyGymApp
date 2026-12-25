import 'package:json_annotation/json_annotation.dart';

import '../../../features/profile/domain/entities/user_profile.dart';
import '../../../features/records/domain/entities/personal_record.dart';
import '../../../features/records/domain/entities/weight_entry.dart';
import '../../../features/schedule/domain/entities/workout_schedule.dart';

part 'app_data.g.dart';

/// Root document persisted in the local JSON file.
@JsonSerializable(explicitToJson: true)
class AppData {
  const AppData({
    this.schemaVersion = currentSchemaVersion,
    required this.profile,
    this.schedules = const [],
    this.records = const [],
    this.weightEntries = const [],
    this.trackedExercises = const [],
  });

  static const int currentSchemaVersion = 1;

  @JsonKey(defaultValue: currentSchemaVersion)
  final int schemaVersion;

  final UserProfile profile;

  @JsonKey(defaultValue: <WorkoutSchedule>[])
  final List<WorkoutSchedule> schedules;

  @JsonKey(defaultValue: <PersonalRecord>[])
  final List<PersonalRecord> records;

  /// Body weight history.
  @JsonKey(defaultValue: <WeightEntry>[])
  final List<WeightEntry> weightEntries;

  /// Exercises shown in Statistics, even with no record yet.
  @JsonKey(defaultValue: <String>[])
  final List<String> trackedExercises;

  AppData copyWith({
    UserProfile? profile,
    List<WorkoutSchedule>? schedules,
    List<PersonalRecord>? records,
    List<WeightEntry>? weightEntries,
    List<String>? trackedExercises,
  }) {
    return AppData(
      schemaVersion: schemaVersion,
      profile: profile ?? this.profile,
      schedules: schedules ?? this.schedules,
      records: records ?? this.records,
      weightEntries: weightEntries ?? this.weightEntries,
      trackedExercises: trackedExercises ?? this.trackedExercises,
    );
  }

  factory AppData.fromJson(Map<String, dynamic> json) =>
      _$AppDataFromJson(json);

  Map<String, dynamic> toJson() => _$AppDataToJson(this);
}
