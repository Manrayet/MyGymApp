import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/unit_converter.dart';
import '../../../../shared/storage/presentation/providers/storage_providers.dart';
import '../../../profile/domain/entities/user_profile.dart';

/// Allowed picker ranges, expressed in the *displayed* unit.
abstract final class MeasurementRange {
  static (int, int) weight(WeightUnit unit) =>
      unit == WeightUnit.kg ? (30, 210) : (66, 460);

  static (int, int) height(HeightUnit unit) =>
      unit == HeightUnit.cm ? (100, 230) : (39, 91);
}

/// In-progress answers of the onboarding. Weight/height are canonical (kg/cm).
class OnboardingDraft {
  const OnboardingDraft({
    this.weightKg = 70,
    this.heightCm = 170,
    this.weightUnit = WeightUnit.kg,
    this.heightUnit = HeightUnit.cm,
    this.name = '',
    this.goal = FitnessGoal.buildMuscle,
  });

  final double weightKg;
  final double heightCm;
  final WeightUnit weightUnit;
  final HeightUnit heightUnit;
  final String name;
  final FitnessGoal goal;

  OnboardingDraft copyWith({
    double? weightKg,
    double? heightCm,
    WeightUnit? weightUnit,
    HeightUnit? heightUnit,
    String? name,
    FitnessGoal? goal,
  }) {
    return OnboardingDraft(
      weightKg: weightKg ?? this.weightKg,
      heightCm: heightCm ?? this.heightCm,
      weightUnit: weightUnit ?? this.weightUnit,
      heightUnit: heightUnit ?? this.heightUnit,
      name: name ?? this.name,
      goal: goal ?? this.goal,
    );
  }
}

final onboardingDraftProvider =
    NotifierProvider<OnboardingDraftNotifier, OnboardingDraft>(
  OnboardingDraftNotifier.new,
);

class OnboardingDraftNotifier extends Notifier<OnboardingDraft> {
  @override
  OnboardingDraft build() => const OnboardingDraft();

  // --- weight --------------------------------------------------------------

  void setWeightUnit(WeightUnit unit) {
    final (min, max) = MeasurementRange.weight(unit);
    final display = UnitConverter.weightToDisplay(state.weightKg, unit)
        .round()
        .clamp(min, max)
        .toInt();
    state = state.copyWith(
      weightUnit: unit,
      weightKg: UnitConverter.weightFromDisplay(display.toDouble(), unit),
    );
  }

  /// [value] is expressed in the currently selected weight unit.
  void setWeightDisplay(int value) {
    state = state.copyWith(
      weightKg: UnitConverter.weightFromDisplay(
        value.toDouble(),
        state.weightUnit,
      ),
    );
  }

  // --- height --------------------------------------------------------------

  void setHeightUnit(HeightUnit unit) {
    final (min, max) = MeasurementRange.height(unit);
    final display = UnitConverter.heightToDisplay(state.heightCm, unit)
        .round()
        .clamp(min, max)
        .toInt();
    state = state.copyWith(
      heightUnit: unit,
      heightCm: UnitConverter.heightFromDisplay(display.toDouble(), unit),
    );
  }

  /// [value] is expressed in the currently selected height unit.
  void setHeightDisplay(int value) {
    state = state.copyWith(
      heightCm: UnitConverter.heightFromDisplay(
        value.toDouble(),
        state.heightUnit,
      ),
    );
  }

  // --- name / goal ---------------------------------------------------------

  void setName(String name) => state = state.copyWith(name: name);

  void setGoal(FitnessGoal goal) => state = state.copyWith(goal: goal);

  // --- persist -------------------------------------------------------------

  /// Writes the answers to the local JSON file and marks onboarding as done.
  Future<void> complete() {
    final d = state;
    return ref.read(appDataProvider.notifier).updateProfile(
          (p) => p.copyWith(
            name: d.name.trim(),
            weightKg: d.weightKg,
            heightCm: d.heightCm,
            weightUnit: d.weightUnit,
            heightUnit: d.heightUnit,
            goal: d.goal,
            onboardingCompleted: true,
          ),
        );
  }
}
