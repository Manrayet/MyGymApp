// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppData _$AppDataFromJson(Map<String, dynamic> json) => AppData(
  schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 1,
  profile: UserProfile.fromJson(json['profile'] as Map<String, dynamic>),
  schedules:
      (json['schedules'] as List<dynamic>?)
          ?.map((e) => WorkoutSchedule.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  records:
      (json['records'] as List<dynamic>?)
          ?.map((e) => PersonalRecord.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  weightEntries:
      (json['weightEntries'] as List<dynamic>?)
          ?.map((e) => WeightEntry.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  trackedExercises:
      (json['trackedExercises'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      [],
);

Map<String, dynamic> _$AppDataToJson(AppData instance) => <String, dynamic>{
  'schemaVersion': instance.schemaVersion,
  'profile': instance.profile.toJson(),
  'schedules': instance.schedules.map((e) => e.toJson()).toList(),
  'records': instance.records.map((e) => e.toJson()).toList(),
  'weightEntries': instance.weightEntries.map((e) => e.toJson()).toList(),
  'trackedExercises': instance.trackedExercises,
};
