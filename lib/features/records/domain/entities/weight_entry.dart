import 'package:json_annotation/json_annotation.dart';

part 'weight_entry.g.dart';

/// One body weight measurement (always stored in kg).
@JsonSerializable()
class WeightEntry {
  const WeightEntry({
    required this.id,
    required this.weightKg,
    required this.date,
    this.photo,
    this.heightCm,
  });

  final String id;
  final double weightKg;
  final DateTime date;

  /// File name inside the app's `photos` folder (never an absolute path,
  /// which can change between app updates).
  final String? photo;

  /// Height at the time of this record (e.g. data from before the app).
  /// Null = use the profile height. Only affects this record's BMI.
  final double? heightCm;

  factory WeightEntry.fromJson(Map<String, dynamic> json) =>
      _$WeightEntryFromJson(json);

  Map<String, dynamic> toJson() => _$WeightEntryToJson(this);
}
