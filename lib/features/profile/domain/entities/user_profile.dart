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

/// Header of the Timer tab: [dots] = minimal page indicator,
/// [segmented] = labelled "Timer / Stopwatch / Rep Timer".
enum TimerHeaderStyle { dots, segmented }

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
    this.timerHeader = TimerHeaderStyle.segmented,
    this.timerPresets = defaultTimerPresets,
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
    defaultValue: TimerHeaderStyle.segmented,
    unknownEnumValue: TimerHeaderStyle.segmented,
  )
  final TimerHeaderStyle timerHeader;

  /// Quick presets of the countdown timer, in seconds.
  @JsonKey(defaultValue: defaultTimerPresets)
  final List<int> timerPresets;

  static const List<int> defaultTimerPresets = [30, 60, 120];

  UserProfile copyWith({
    String? name,
    double? weightKg,
    double? heightCm,
    WeightUnit? weightUnit,
    HeightUnit? heightUnit,
    AppThemeMode? themeMode,
    FitnessGoal? goal,
    bool? onboardingCompleted,
    TimerHeaderStyle? timerHeader,
    List<int>? timerPresets,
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
      timerHeader: timerHeader ?? this.timerHeader,
      timerPresets: timerPresets ?? this.timerPresets,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);

  Map<String, dynamic> toJson() => _$UserProfileToJson(this);
}
