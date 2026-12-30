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

/// [system] follows the device (English when unsupported).
enum AppLanguage { system, en, it, es, fr, de }

/// End-of-timer vibration.
enum VibrationPattern { one, two, three, pulse }

enum VibrationIntensity { low, medium, high }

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
    this.avatar,
    this.language = AppLanguage.system,
    this.upcomingExtraDays = 0,
    this.retentionMonths = 9,
    this.hapticsEnabled = true,
    this.vibrationPattern = VibrationPattern.two,
    this.vibrationIntensity = VibrationIntensity.high,
    this.vibrationDurationMs = 500,
    this.vibrationEnabled = true,
    this.lastTimerSeconds = 90,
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

  /// Avatar file name inside the app's `photos` folder.
  final String? avatar;

  @JsonKey(
    defaultValue: AppLanguage.system,
    unknownEnumValue: AppLanguage.system,
  )
  final AppLanguage language;

  /// Days shown in "Upcoming" after the Sunday of the selected week.
  @JsonKey(defaultValue: 0)
  final int upcomingExtraDays;

  /// Workouts older than this are deleted at launch. 0 = keep forever.
  @JsonKey(defaultValue: 9)
  final int retentionMonths;

  /// Touch feedback. The end-of-timer vibration is always on.
  @JsonKey(defaultValue: true)
  final bool hapticsEnabled;

  /// Sets or removes the avatar (copyWith cannot set a field back to null).
  UserProfile withAvatar(String? file) =>
      UserProfile.fromJson({...toJson(), 'avatar': file});

  @JsonKey(
    defaultValue: VibrationPattern.two,
    unknownEnumValue: VibrationPattern.two,
  )
  final VibrationPattern vibrationPattern;

  @JsonKey(
    defaultValue: VibrationIntensity.high,
    unknownEnumValue: VibrationIntensity.high,
  )
  final VibrationIntensity vibrationIntensity;

  /// Length of each pulse.
  @JsonKey(defaultValue: 500)
  final int vibrationDurationMs;

  /// Master switch of the end-of-timer vibration.
  @JsonKey(defaultValue: true)
  final bool vibrationEnabled;

  /// Last duration set on the countdown.
  @JsonKey(defaultValue: 90)
  final int lastTimerSeconds;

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
    AppLanguage? language,
    int? upcomingExtraDays,
    int? retentionMonths,
    bool? hapticsEnabled,
    VibrationPattern? vibrationPattern,
    VibrationIntensity? vibrationIntensity,
    int? vibrationDurationMs,
    bool? vibrationEnabled,
    int? lastTimerSeconds,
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
      avatar: avatar,
      language: language ?? this.language,
      upcomingExtraDays: upcomingExtraDays ?? this.upcomingExtraDays,
      retentionMonths: retentionMonths ?? this.retentionMonths,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      vibrationPattern: vibrationPattern ?? this.vibrationPattern,
      vibrationIntensity: vibrationIntensity ?? this.vibrationIntensity,
      vibrationDurationMs: vibrationDurationMs ?? this.vibrationDurationMs,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      lastTimerSeconds: lastTimerSeconds ?? this.lastTimerSeconds,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);

  Map<String, dynamic> toJson() => _$UserProfileToJson(this);
}
