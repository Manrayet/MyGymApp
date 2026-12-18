import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/format_utils.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../../../core/widgets/pill_toggle.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/measurement_card.dart';
import '../widgets/ruler_picker.dart';
import '../widgets/step_layout.dart';

/// Label of a foot mark on the ft/in ruler (value = total inches).
String _feetLabel(int totalInches) => "${totalInches ~/ 12}'";

class HeightStep extends ConsumerWidget {
  const HeightStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = ref.watch(onboardingDraftProvider.select((d) => d.heightUnit));
    final cm = ref.watch(onboardingDraftProvider.select((d) => d.heightCm));
    final notifier = ref.read(onboardingDraftProvider.notifier);

    final isCm = unit == HeightUnit.cm;
    final (min, max) = MeasurementRange.height(unit);
    // cm, or total inches when the unit is ft / in.
    final display =
        UnitConverter.heightToDisplay(cm, unit).round().clamp(min, max).toInt();

    return StepLayout(
      title: 'What is your\nheight?',
      child: Column(
        children: [
          PillToggle<HeightUnit>(
            values: const [HeightUnit.ftIn, HeightUnit.cm],
            selected: unit,
            labelOf: UnitConverter.heightLabel,
            onChanged: notifier.setHeightUnit,
          ),
          const SizedBox(height: 32),
          MeasurementCard(
            // A slightly different gray than the weight card.
            color: Theme.of(context).colorScheme.outlineVariant,
            valueText: isCm ? '$display' : formatFeetInches(display),
            unitLabel: UnitConverter.heightLabel(unit),
            ruler: RulerPicker(
              key: ValueKey(unit),
              min: min,
              max: max,
              value: display,
              // ft / in: a tick per inch, a labelled mark every foot.
              labelEvery: isCm ? 10 : 12,
              labelBuilder: isCm ? null : _feetLabel,
              onChanged: notifier.setHeightDisplay,
            ),
          ),
        ],
      ),
    );
  }
}
