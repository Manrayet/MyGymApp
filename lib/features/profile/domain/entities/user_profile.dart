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

/// How much detail the Timer screen shows.
enum TimerViewMode { simple, advanced }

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
    this.timerView = TimerViewMode.simple,
    this.timerVibration = true,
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

  @JsonKey(
    defaultValue: TimerViewMode.simple,
    unknownEnumValue: TimerViewMode.simple,
  )
  final TimerViewMode timerView;

  @JsonKey(defaultValue: true)
  final bool timerVibration;

  UserProfile copyWith({
    String? name,
    double? weightKg,
    double? heightCm,
    WeightUnit? weightUnit,
    HeightUnit? heightUnit,
    AppThemeMode? themeMode,
    FitnessGoal? goal,
    bool? onboardingCompleted,
    TimerViewMode? timerView,
    bool? timerVibration,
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
      timerView: timerView ?? this.timerView,
      timerVibration: timerVibration ?? this.timerVibration,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);

  Map<String, dynamic> toJson() => _$UserProfileToJson(this);
}
