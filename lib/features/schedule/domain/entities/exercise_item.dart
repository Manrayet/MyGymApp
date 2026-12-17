import 'package:json_annotation/json_annotation.dart';

part 'exercise_item.g.dart';

@JsonSerializable()
class ExerciseItem {
  const ExerciseItem({
    required this.id,
    required this.name,
    this.sets = 3,
    this.reps = 10,
    this.weightKg = 0,
    this.completed = false,
  });

  final String id;
  final String name;

  @JsonKey(defaultValue: 3)
  final int sets;

  @JsonKey(defaultValue: 10)
  final int reps;

  /// Load in kg (0 = bodyweight).
  @JsonKey(defaultValue: 0.0)
  final double weightKg;

  @JsonKey(defaultValue: false)
  final bool completed;

  ExerciseItem copyWith({
    String? id,
    String? name,
    int? sets,
    int? reps,
    double? weightKg,
    bool? completed,
  }) {
    return ExerciseItem(
      id: id ?? this.id,
      name: name ?? this.name,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      weightKg: weightKg ?? this.weightKg,
      completed: completed ?? this.completed,
    );
  }

  factory ExerciseItem.fromJson(Map<String, dynamic> json) =>
      _$ExerciseItemFromJson(json);

  Map<String, dynamic> toJson() => _$ExerciseItemToJson(this);
}
