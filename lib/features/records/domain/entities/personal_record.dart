import 'package:json_annotation/json_annotation.dart';

part 'personal_record.g.dart';

@JsonSerializable()
class PersonalRecord {
  const PersonalRecord({
    required this.id,
    required this.exerciseName,
    required this.weightKg,
    required this.reps,
    required this.date,
  });

  final String id;
  final String exerciseName;
  final double weightKg;
  final int reps;
  final DateTime date;

  PersonalRecord copyWith({
    String? id,
    String? exerciseName,
    double? weightKg,
    int? reps,
    DateTime? date,
  }) {
    return PersonalRecord(
      id: id ?? this.id,
      exerciseName: exerciseName ?? this.exerciseName,
      weightKg: weightKg ?? this.weightKg,
      reps: reps ?? this.reps,
      date: date ?? this.date,
    );
  }

  factory PersonalRecord.fromJson(Map<String, dynamic> json) =>
      _$PersonalRecordFromJson(json);

  Map<String, dynamic> toJson() => _$PersonalRecordToJson(this);
}
