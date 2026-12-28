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
    this.templateId,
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

  /// Identity shared by the same exercise across duplicated workouts.
  final String? templateId;

  /// Key used to match exercises between duplicates.
  String get syncKey => templateId ?? id;

  ExerciseItem copyWith({
    String? id,
    String? name,
    int? sets,
    int? reps,
    double? weightKg,
    bool? completed,
    String? templateId,
  }) {
    return ExerciseItem(
      id: id ?? this.id,
      name: name ?? this.name,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      weightKg: weightKg ?? this.weightKg,
      completed: completed ?? this.completed,
      templateId: templateId ?? this.templateId,
    );
  }

  factory ExerciseItem.fromJson(Map<String, dynamic> json) =>
      _$ExerciseItemFromJson(json);

  Map<String, dynamic> toJson() => _$ExerciseItemToJson(this);
}
