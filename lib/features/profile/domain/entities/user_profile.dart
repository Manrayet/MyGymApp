import 'package:json_annotation/json_annotation.dart';

part 'user_profile.g.dart';

enum WeightUnit { kg, lbs }

/// [ftIn] = feet + inches (e.g. 5' 7"). Values are edited as *total inches*.
/// It is serialized as "inch" so JSON files written by older builds still load.
enum HeightUnit {
  cm,
  @JsonValue('inch')
  ftIn,
}

enum AppThemeMode { system, light, dark }

enum FitnessGoal { buildMuscle, loseFat, getStronger, stayFit }

/// User profile. Weight and height are ALWAYS stored in kg / cm.
/// [weightUnit] and [heightUnit] only affect how values are displayed/edited.
@JsonSerializable()
class UserProfile {
  const UserProfile({
    this.name = '',
    this.weightKg = 70,
    this.heightCm = 170,
    this.weightUnit = WeightUnit.kg,
    this.heightUnit = HeightUnit.cm,
    this.themeMode = AppThemeMode.system,
    this.goal = FitnessGoal.buildMuscle,
    this.onboardingCompleted = false,
  });

  @JsonKey(defaultValue: '')
  final String name;

  @JsonKey(defaultValue: 70.0)
  final double weightKg;

  @JsonKey(defaultValue: 170.0)
  final double heightCm;

  @JsonKey(defaultValue: WeightUnit.kg, unknownEnumValue: WeightUnit.kg)
  final WeightUnit weightUnit;

  @JsonKey(defaultValue: HeightUnit.cm, unknownEnumValue: HeightUnit.cm)
  final HeightUnit heightUnit;

  @JsonKey(
    defaultValue: AppThemeMode.system,
    unknownEnumValue: AppThemeMode.system,
  )
  final AppThemeMode themeMode;

  @JsonKey(
    defaultValue: FitnessGoal.buildMuscle,
    unknownEnumValue: FitnessGoal.buildMuscle,
  )
  final FitnessGoal goal;

  @JsonKey(defaultValue: false)
  final bool onboardingCompleted;

  UserProfile copyWith({
    String? name,
    double? weightKg,
    double? heightCm,
    WeightUnit? weightUnit,
    HeightUnit? heightUnit,
    AppThemeMode? themeMode,
    FitnessGoal? goal,
    bool? onboardingCompleted,
  }) {
    return UserProfile(
      name: name ?? this.name,
      weightKg: weightKg ?? this.weightKg,
      heightCm: heightCm ?? this.heightCm,
      weightUnit: weightUnit ?? this.weightUnit,
      heightUnit: heightUnit ?? this.heightUnit,
      themeMode: themeMode ?? this.themeMode,
      goal: goal ?? this.goal,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);

  Map<String, dynamic> toJson() => _$UserProfileToJson(this);
}
