import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_routes.dart';
import '../../../core/utils/format_utils.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../core/widgets/pill_toggle.dart';
import '../../../shared/storage/presentation/providers/storage_providers.dart';
import '../../onboarding/presentation/providers/onboarding_provider.dart';
import '../../onboarding/presentation/screens/splash_screen.dart';
import '../../onboarding/presentation/steps/goal_step.dart';
import '../../profile/domain/entities/user_profile.dart';
import '../../profile/presentation/providers/profile_providers.dart';
import '../../settings/presentation/providers/theme_provider.dart';

/// Temporary Account tab: profile summary + theme switch.
/// (Full profile editing, backup and restore come in a later task.)
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final profile = ref.watch(userProfileProvider);

    final weight = UnitConverter.weightToDisplay(profile.weightKg, profile.weightUnit);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            profile.name.isEmpty ? 'Athlete' : profile.name,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Goal: ${profile.goal.label}',
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                ListTile(
                  title: const Text('Weight'),
                  trailing: Text(
                    '${formatNumber(weight.roundToDouble())} ${UnitConverter.weightLabel(profile.weightUnit)}',
                  ),
                ),
                const Divider(),
                ListTile(
                  title: const Text('Height'),
                  trailing: Text(
                    formatHeight(profile.heightCm, profile.heightUnit),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Timer header',
            style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: PillToggle<TimerHeaderStyle>(
              values: TimerHeaderStyle.values,
              selected: profile.timerHeader,
              labelOf: (h) => h == TimerHeaderStyle.dots
                  ? 'Minimal Header'
                  : 'Labeled Header',
              onChanged: (h) => ref
                  .read(appDataProvider.notifier)
                  .updateProfile((p) => p.copyWith(timerHeader: h)),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Theme',
            style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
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
              onChanged: (m) => ref.read(themeModeProvider.notifier).setThemeMode(m),
            ),
          ),
          if (kDebugMode) ...[
            const SizedBox(height: 32),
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
              child: const Text('Reset data & replay onboarding (debug only)'),
            ),
          ],
        ],
      ),
    );
  }
}
