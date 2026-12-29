import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../profile/domain/entities/user_profile.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/step_layout.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/tr.dart';

extension FitnessGoalX on FitnessGoal {
  String get label => switch (this) {
        FitnessGoal.buildMuscle => 'Build muscle',
        FitnessGoal.loseFat => 'Lose fat',
        FitnessGoal.getStronger => 'Get stronger',
        FitnessGoal.stayFit => 'Stay fit',
      };

  String get description => switch (this) {
        FitnessGoal.buildMuscle => 'Hypertrophy-focused training',
        FitnessGoal.loseFat => 'Higher volume, shorter rests',
        FitnessGoal.getStronger => 'Heavy lifts, low reps',
        FitnessGoal.stayFit => 'Stay active and consistent',
      };

  IconData get icon => switch (this) {
        FitnessGoal.buildMuscle => Icons.fitness_center,
        FitnessGoal.loseFat => Icons.local_fire_department_outlined,
        FitnessGoal.getStronger => Icons.trending_up_rounded,
        FitnessGoal.stayFit => Icons.favorite_border_rounded,
      };
}

class GoalStep extends ConsumerStatefulWidget {
  const GoalStep({super.key});

  @override
  ConsumerState<GoalStep> createState() => _GoalStepState();
}

class _GoalStepState extends ConsumerState<GoalStep> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: ref.read(onboardingDraftProvider).name);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final goal = ref.watch(onboardingDraftProvider.select((d) => d.goal));
    final notifier = ref.read(onboardingDraftProvider.notifier);

    return StepLayout(
      title: 'What do you want\nto achieve?',
      subtitle: 'What you are going to select will\naffect your workout program',
      child: Column(
        children: [
          TextField(
            controller: _nameController,
            onChanged: notifier.setName,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            maxLength: 30,
            decoration: InputDecoration(
              hintText: context.tr('Enter your name'),
              counterText: '',
            ),
          ),
          const SizedBox(height: 20),
          for (final g in FitnessGoal.values) ...[
            _GoalTile(
              goal: g,
              selected: g == goal,
              onTap: () => notifier.setGoal(g),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _GoalTile extends StatelessWidget {
  const _GoalTile({
    required this.goal,
    required this.selected,
    required this.onTap,
  });

  final FitnessGoal goal;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: goal.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(goal.icon, color: scheme.onSurface),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Tr(
                      goal.label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Tr(
                      goal.description,
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected ? scheme.primary : scheme.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
