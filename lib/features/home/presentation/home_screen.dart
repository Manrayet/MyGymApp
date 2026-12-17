import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_routes.dart';
import '../../../core/widgets/pill_toggle.dart';
import '../../../shared/storage/presentation/providers/storage_providers.dart';
import '../../onboarding/presentation/providers/onboarding_provider.dart';
import '../../onboarding/presentation/screens/splash_screen.dart';
import '../../profile/domain/entities/user_profile.dart';
import '../../settings/presentation/providers/theme_provider.dart';

/// Temporary home: greets the user, shows today's workout and lets you test the
/// theme switch. To be replaced by the real home in a later task.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataProvider).requireValue;
    final profile = data.profile;
    final textTheme = Theme.of(context).textTheme;

    final now = DateTime.now();
    final today = data.schedules.where((s) {
      final d = s.scheduledDate;
      return d.year == now.year && d.month == now.month && d.day == now.day;
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Hi, ${profile.name.isEmpty ? 'athlete' : profile.name}',
              style: textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'The real home screen comes in the next task.',
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            if (today.isEmpty)
              const Card(
                child: ListTile(title: Text('No workout scheduled today')),
              )
            else
              for (final w in today)
                Card(
                  child: ListTile(
                    title: Text(w.title),
                    subtitle: Text(
                      '${w.completedExercises}/${w.exercises.length} exercises',
                    ),
                  ),
                ),
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: PillToggle<AppThemeMode>(
                values: AppThemeMode.values,
                selected: profile.themeMode,
                labelOf: (m) => switch (m) {
                  AppThemeMode.system => 'System',
                  AppThemeMode.light => 'Light',
                  AppThemeMode.dark => 'Dark',
                },
                onChanged: (m) =>
                    ref.read(themeModeProvider.notifier).setThemeMode(m),
              ),
            ),
            if (kDebugMode) ...[
              const SizedBox(height: 24),
              TextButton(
                onPressed: () async {
                  await ref.read(appDataProvider.notifier).resetToSeed();
                  ref.invalidate(onboardingDraftProvider);
                  if (!context.mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    fadeRoute(const SplashScreen()),
                    (_) => false,
                  );
                },
                child: const Text('Replay onboarding (debug only)'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
