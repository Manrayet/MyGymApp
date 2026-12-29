import 'package:flutter/material.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../../core/widgets/dumbbell_logo.dart';
import '../../../../core/widgets/glow_background.dart';
import '../widgets/slide_to_action.dart';
import 'onboarding_flow_screen.dart';
import '../../../../core/l10n/tr.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: GlowBackground(
        alignment: const Alignment(0.5, 0.35),
        child: Stack(
          children: [
            const Positioned(
              right: -90,
              bottom: 150,
              child: Hero(
                tag: DumbbellLogo.heroTag,
                child: DumbbellLogo(size: 340),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Tr(
                      'Start your\nFitness Journey',
                      style: textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Tr(
                      'Track your workouts and follow your progress.\nEverything stays on your device.',
                      style: textTheme.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const Spacer(),
                    SlideToAction(
                      label: "Let's start",
                      onCompleted: () => Navigator.of(context)
                          .push(slideRoute(const OnboardingFlowScreen())),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
