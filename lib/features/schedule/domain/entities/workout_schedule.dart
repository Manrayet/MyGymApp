import 'package:json_annotation/json_annotation.dart';

import 'exercise_item.dart';

part 'workout_schedule.g.dart';

@JsonSerializable(explicitToJson: true)
class WorkoutSchedule {
  const WorkoutSchedule({
    required this.id,
    required this.title,
    required this.scheduledDate,
    this.exercises = const [],
    this.completed = false,
    this.notes,
    this.seriesId,
  });

  final String id;

  /// e.g. "Push Day".
  final String title;

  /// Serialized as ISO-8601 string.
  final DateTime scheduledDate;

  @JsonKey(defaultValue: <ExerciseItem>[])
  final List<ExerciseItem> exercises;

  @JsonKey(defaultValue: false)
  final bool completed;

  /// Strictly local to this workout: never copied nor synced.
  final String? notes;

  /// Shared by a workout and its duplicates (null = never duplicated).
  final String? seriesId;

  /// Sets or clears the notes (copyWith cannot set a field back to null).
  WorkoutSchedule withNotes(String? value) {
    final text = value?.trim();
    return WorkoutSchedule(
      id: id,
      title: title,
      scheduledDate: scheduledDate,
      exercises: exercises,
      completed: completed,
      notes: text == null || text.isEmpty ? null : text,
      seriesId: seriesId,
    );
  }

  int get completedExercises => exercises.where((e) => e.completed).length;

  /// 0.0 - 1.0
  double get progress =>
      exercises.isEmpty ? 0 : completedExercises / exercises.length;

  WorkoutSchedule copyWith({
    String? id,
    String? title,
    DateTime? scheduledDate,
    List<ExerciseItem>? exercises,
    bool? completed,
    String? seriesId,
  }) {
    return WorkoutSchedule(
      id: id ?? this.id,
      title: title ?? this.title,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      exercises: exercises ?? this.exercises,
      completed: completed ?? this.completed,
      notes: notes,
      seriesId: seriesId ?? this.seriesId,
    );
  }

  factory WorkoutSchedule.fromJson(Map<String, dynamic> json) =>
      _$WorkoutScheduleFromJson(json);

  Map<String, dynamic> toJson() => _$WorkoutScheduleToJson(this);
}
