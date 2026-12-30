// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserProfile _$UserProfileFromJson(Map<String, dynamic> json) => UserProfile(
  name: json['name'] as String? ?? '',
  weightKg: (json['weightKg'] as num?)?.toDouble() ?? 70.0,
  heightCm: (json['heightCm'] as num?)?.toDouble() ?? 170.0,
  weightUnit:
      $enumDecodeNullable(
        _$WeightUnitEnumMap,
        json['weightUnit'],
        unknownValue: WeightUnit.kg,
      ) ??
      WeightUnit.kg,
  heightUnit:
      $enumDecodeNullable(
        _$HeightUnitEnumMap,
        json['heightUnit'],
        unknownValue: HeightUnit.cm,
      ) ??
      HeightUnit.cm,
  themeMode:
      $enumDecodeNullable(
        _$AppThemeModeEnumMap,
        json['themeMode'],
        unknownValue: AppThemeMode.system,
      ) ??
      AppThemeMode.system,
  goal:
      $enumDecodeNullable(
        _$FitnessGoalEnumMap,
        json['goal'],
        unknownValue: FitnessGoal.buildMuscle,
      ) ??
      FitnessGoal.buildMuscle,
  onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
  timerHeader:
      $enumDecodeNullable(
        _$TimerHeaderStyleEnumMap,
        json['timerHeader'],
        unknownValue: TimerHeaderStyle.segmented,
      ) ??
      TimerHeaderStyle.segmented,
  timerPresets:
      (json['timerPresets'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      [30, 60, 120],
  avatar: json['avatar'] as String?,
  language:
      $enumDecodeNullable(
        _$AppLanguageEnumMap,
        json['language'],
        unknownValue: AppLanguage.system,
      ) ??
      AppLanguage.system,
  upcomingExtraDays: (json['upcomingExtraDays'] as num?)?.toInt() ?? 0,
  retentionMonths: (json['retentionMonths'] as num?)?.toInt() ?? 9,
  hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
  vibrationPattern:
      $enumDecodeNullable(
        _$VibrationPatternEnumMap,
        json['vibrationPattern'],
        unknownValue: VibrationPattern.two,
      ) ??
      VibrationPattern.two,
  vibrationIntensity:
      $enumDecodeNullable(
        _$VibrationIntensityEnumMap,
        json['vibrationIntensity'],
        unknownValue: VibrationIntensity.high,
      ) ??
      VibrationIntensity.high,
  vibrationDurationMs: (json['vibrationDurationMs'] as num?)?.toInt() ?? 500,
  vibrationEnabled: json['vibrationEnabled'] as bool? ?? true,
  lastTimerSeconds: (json['lastTimerSeconds'] as num?)?.toInt() ?? 90,
);

Map<String, dynamic> _$UserProfileToJson(UserProfile instance) =>
    <String, dynamic>{
      'name': instance.name,
      'weightKg': instance.weightKg,
      'heightCm': instance.heightCm,
      'weightUnit': _$WeightUnitEnumMap[instance.weightUnit]!,
      'heightUnit': _$HeightUnitEnumMap[instance.heightUnit]!,
      'themeMode': _$AppThemeModeEnumMap[instance.themeMode]!,
      'goal': _$FitnessGoalEnumMap[instance.goal]!,
      'onboardingCompleted': instance.onboardingCompleted,
      'timerHeader': _$TimerHeaderStyleEnumMap[instance.timerHeader]!,
      'timerPresets': instance.timerPresets,
      'avatar': instance.avatar,
      'language': _$AppLanguageEnumMap[instance.language]!,
      'upcomingExtraDays': instance.upcomingExtraDays,
      'retentionMonths': instance.retentionMonths,
      'hapticsEnabled': instance.hapticsEnabled,
      'vibrationPattern': _$VibrationPatternEnumMap[instance.vibrationPattern]!,
      'vibrationIntensity':
          _$VibrationIntensityEnumMap[instance.vibrationIntensity]!,
      'vibrationDurationMs': instance.vibrationDurationMs,
      'vibrationEnabled': instance.vibrationEnabled,
      'lastTimerSeconds': instance.lastTimerSeconds,
    };

const _$WeightUnitEnumMap = {WeightUnit.kg: 'kg', WeightUnit.lbs: 'lbs'};

const _$HeightUnitEnumMap = {HeightUnit.cm: 'cm', HeightUnit.ftIn: 'inch'};

const _$AppThemeModeEnumMap = {
  AppThemeMode.system: 'system',
  AppThemeMode.light: 'light',
  AppThemeMode.dark: 'dark',
};

const _$FitnessGoalEnumMap = {
  FitnessGoal.buildMuscle: 'buildMuscle',
  FitnessGoal.loseFat: 'loseFat',
  FitnessGoal.getStronger: 'getStronger',
  FitnessGoal.stayFit: 'stayFit',
};

const _$TimerHeaderStyleEnumMap = {
  TimerHeaderStyle.dots: 'dots',
  TimerHeaderStyle.segmented: 'segmented',
};

const _$AppLanguageEnumMap = {
  AppLanguage.system: 'system',
  AppLanguage.en: 'en',
  AppLanguage.it: 'it',
  AppLanguage.es: 'es',
  AppLanguage.fr: 'fr',
  AppLanguage.de: 'de',
};

const _$VibrationPatternEnumMap = {
  VibrationPattern.one: 'one',
  VibrationPattern.two: 'two',
  VibrationPattern.three: 'three',
  VibrationPattern.pulse: 'pulse',
};

const _$VibrationIntensityEnumMap = {
  VibrationIntensity.low: 'low',
  VibrationIntensity.medium: 'medium',
  VibrationIntensity.high: 'high',
};
