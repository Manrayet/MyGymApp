import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/unit_converter.dart';
import '../../../../core/widgets/pill_toggle.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/measurement_card.dart';
import '../widgets/ruler_picker.dart';
import '../widgets/step_layout.dart';

class HeightStep extends ConsumerWidget {
  const HeightStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = ref.watch(onboardingDraftProvider.select((d) => d.heightUnit));
    final cm = ref.watch(onboardingDraftProvider.select((d) => d.heightCm));
    final notifier = ref.read(onboardingDraftProvider.notifier);

    final (min, max) = MeasurementRange.height(unit);
    final display =
        UnitConverter.heightToDisplay(cm, unit).round().clamp(min, max).toInt();

    return StepLayout(
      title: 'What is your\nheight?',
      child: Column(
        children: [
          PillToggle<HeightUnit>(
            values: const [HeightUnit.inch, HeightUnit.cm],
            selected: unit,
            labelOf: (u) => u == HeightUnit.cm ? 'cm' : 'inch',
            onChanged: notifier.setHeightUnit,
          ),
          const SizedBox(height: 32),
          MeasurementCard(
            // A slightly different gray than the weight card.
            color: Theme.of(context).colorScheme.outlineVariant,
            value: display,
            unitLabel: UnitConverter.heightLabel(unit),
            ruler: RulerPicker(
              key: ValueKey(unit),
              min: min,
              max: max,
              value: display,
              onChanged: notifier.setHeightDisplay,
            ),
          ),
        ],
      ),
    );
  }
}
