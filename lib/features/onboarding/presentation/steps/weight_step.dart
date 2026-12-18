import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/unit_converter.dart';
import '../../../../core/widgets/pill_toggle.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/measurement_card.dart';
import '../widgets/ruler_picker.dart';
import '../widgets/step_layout.dart';

class WeightStep extends ConsumerWidget {
  const WeightStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = ref.watch(onboardingDraftProvider.select((d) => d.weightUnit));
    final kg = ref.watch(onboardingDraftProvider.select((d) => d.weightKg));
    final notifier = ref.read(onboardingDraftProvider.notifier);

    final (min, max) = MeasurementRange.weight(unit);
    final display =
        UnitConverter.weightToDisplay(kg, unit).round().clamp(min, max).toInt();

    return StepLayout(
      title: 'What is your\nweight?',
      child: Column(
        children: [
          PillToggle<WeightUnit>(
            values: const [WeightUnit.lbs, WeightUnit.kg],
            selected: unit,
            labelOf: UnitConverter.weightLabel,
            onChanged: notifier.setWeightUnit,
          ),
          const SizedBox(height: 32),
          MeasurementCard(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            valueText: '$display',
            unitLabel: UnitConverter.weightLabel(unit),
            ruler: RulerPicker(
              key: ValueKey(unit),
              min: min,
              max: max,
              value: display,
              onChanged: notifier.setWeightDisplay,
            ),
          ),
        ],
      ),
    );
  }
}
