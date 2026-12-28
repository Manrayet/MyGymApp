// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exercise_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExerciseItem _$ExerciseItemFromJson(Map<String, dynamic> json) => ExerciseItem(
  id: json['id'] as String,
  name: json['name'] as String,
  sets: (json['sets'] as num?)?.toInt() ?? 3,
  reps: (json['reps'] as num?)?.toInt() ?? 10,
  weightKg: (json['weightKg'] as num?)?.toDouble() ?? 0.0,
  completed: json['completed'] as bool? ?? false,
  templateId: json['templateId'] as String?,
);

Map<String, dynamic> _$ExerciseItemToJson(ExerciseItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'sets': instance.sets,
      'reps': instance.reps,
      'weightKg': instance.weightKg,
      'completed': instance.completed,
      'templateId': instance.templateId,
    };
