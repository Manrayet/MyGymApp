// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_schedule.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WorkoutSchedule _$WorkoutScheduleFromJson(Map<String, dynamic> json) =>
    WorkoutSchedule(
      id: json['id'] as String,
      title: json['title'] as String,
      scheduledDate: DateTime.parse(json['scheduledDate'] as String),
      exercises:
          (json['exercises'] as List<dynamic>?)
              ?.map((e) => ExerciseItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      completed: json['completed'] as bool? ?? false,
      notes: json['notes'] as String?,
      seriesId: json['seriesId'] as String?,
    );

Map<String, dynamic> _$WorkoutScheduleToJson(WorkoutSchedule instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'scheduledDate': instance.scheduledDate.toIso8601String(),
      'exercises': instance.exercises.map((e) => e.toJson()).toList(),
      'completed': instance.completed,
      'notes': instance.notes,
      'seriesId': instance.seriesId,
    };
