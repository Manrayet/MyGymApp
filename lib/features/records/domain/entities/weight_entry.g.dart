// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weight_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WeightEntry _$WeightEntryFromJson(Map<String, dynamic> json) => WeightEntry(
  id: json['id'] as String,
  weightKg: (json['weightKg'] as num).toDouble(),
  date: DateTime.parse(json['date'] as String),
  photo: json['photo'] as String?,
  heightCm: (json['heightCm'] as num?)?.toDouble(),
);

Map<String, dynamic> _$WeightEntryToJson(WeightEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'weightKg': instance.weightKg,
      'date': instance.date.toIso8601String(),
      'photo': instance.photo,
      'heightCm': instance.heightCm,
    };
