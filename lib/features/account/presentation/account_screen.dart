import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/theme/app_surfaces.dart';
import '../../../core/utils/format_utils.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../core/widgets/pill_toggle.dart';
import '../../../core/widgets/popover_menu.dart';
import '../../../core/widgets/smooth_switcher.dart';
import '../../../shared/storage/presentation/providers/photo_providers.dart';
import '../../../shared/storage/presentation/providers/storage_providers.dart';
import '../../onboarding/presentation/providers/onboarding_provider.dart';
import '../../onboarding/presentation/screens/splash_screen.dart';
import '../../profile/domain/entities/user_profile.dart';
import '../../profile/presentation/providers/profile_providers.dart';
import '../../settings/presentation/providers/theme_provider.dart';
import '../../stats/presentation/widgets/photo_thumb.dart';
import 'account_actions.dart';
import 'account_dialogs.dart';
import 'account_widgets.dart';
import '../../../core/services/vibration_service.dart';

const Map<AppLanguage, String> _languageNames = {
  AppLanguage.en: 'English',
  AppLanguage.it: 'Italiano',
  AppLanguage.es: 'Español',
  AppLanguage.fr: 'Français',
  AppLanguage.de: 'Deutsch',
};

const List<int> _retentionOptions = [3, 6, 9, 12, 24, 0];
const List<int> _upcomingOptions = [0, 7, 14, 28];

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final data = ref.read(appDataProvider.notifier);
    ref.watch(photoDirectoryProvider);

    void update(UserProfile Function(UserProfile p) change) =>
        data.updateProfile(change);

    String languageName(AppLanguage l) =>
        _languageNames[l] ?? context.tr('system');
    String months(int m) =>
        m == 0 ? context.tr('forever') : context.tr('months', m);

    final weight =
        '${formatNumber(UnitConverter.weightToDisplay(profile.weightKg, profile.weightUnit))} '
        '${UnitConverter.weightLabel(profile.weightUnit)}';
    final height = formatHeight(profile.heightCm, profile.heightUnit);
    final name =
        profile.name.isEmpty ? context.tr('athlete') : profile.name;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          24,
          16,
          24,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Center(child: _Avatar(file: profile.avatar)),
          const SizedBox(height: 12),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          Text(
            '$height · $weight',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),

          AccountSection(
            title: context.tr('profile'),
            children: [
              AccountRow(
                label: context.tr('nickname'),
                value: name,
                onTap: () async {
                  final value = await showNameDialog(context, profile.name);
                  if (value != null) update((p) => p.copyWith(name: value));
                },
              ),
              AccountRow(
                label: context.tr('weight'),
                value: weight,
                onTap: () async {
                  final kg = await showProfileWeightDialog(
                    context,
                    profile.weightKg,
                    profile.weightUnit,
                  );
                  if (kg != null && kg != profile.weightKg) {
                    await data.setCurrentWeight(kg);
                  }
                },
              ),
              AccountRow(
                label: context.tr('height'),
                hint: context.tr('heightHint'),
                value: height,
                onTap: () async {
                  final cm = await showHeightDialog(
                    context,
                    profile.heightCm,
                    profile.heightUnit,
                  );
                  if (cm != null) await data.setHeight(cm);
                },
              ),
            ],
          ),

          AccountSection(
            title: context.tr('preferences'),
            children: [
              AccountControl(
                label: context.tr('theme'),
                child: PillToggle<AppThemeMode>(
                  expand: true,
                  values: AppThemeMode.values,
                  selected: profile.themeMode,
                  labelOf: (m) => context.tr(m.name),
                  onChanged: (m) =>
                      ref.read(themeModeProvider.notifier).setThemeMode(m),
                ),
              ),
              AccountControl(
                label: context.tr('timerHeader'),
                child: PillToggle<TimerHeaderStyle>(
                  expand: true,
                  values: TimerHeaderStyle.values,
                  selected: profile.timerHeader,
                  labelOf: (h) => context.tr(h.name),
                  onChanged: (h) => update((p) => p.copyWith(timerHeader: h)),
                ),
              ),
              AccountRow(
                label: context.tr('language'),
                value: languageName(profile.language),
                onTap: () async {
                  final value = await showChoice<AppLanguage>(
                    context,
                    title: context.tr('language'),
                    options: AppLanguage.values,
                    selected: profile.language,
                    labelOf: languageName,
                  );
                  if (value != null) update((p) => p.copyWith(language: value));
                },
              ),
              AccountControl(
                label: context.tr('weightUnit'),
                child: PillToggle<WeightUnit>(
                  expand: true,
                  values: WeightUnit.values,
                  selected: profile.weightUnit,
                  labelOf: UnitConverter.weightLabel,
                  onChanged: (u) => update((p) => p.copyWith(weightUnit: u)),
                ),
              ),
              AccountControl(
                label: context.tr('heightUnit'),
                child: PillToggle<HeightUnit>(
                  expand: true,
                  values: HeightUnit.values,
                  selected: profile.heightUnit,
                  labelOf: UnitConverter.heightLabel,
                  onChanged: (u) => update((p) => p.copyWith(heightUnit: u)),
                ),
              ),
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                title: Text(context.tr('haptics')),
                subtitle: Text(context.tr('hapticsHint')),
                value: profile.hapticsEnabled,
                onChanged: (v) => update((p) => p.copyWith(hapticsEnabled: v)),
              ),
            ],
          ),

          AccountSection(
            title: context.tr('Vibration'),
            children: [
              Column(
                children: [
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    title: Text(context.tr('Vibration')),
                    value: profile.vibrationEnabled,
                    onChanged: (v) =>
                        update((p) => p.copyWith(vibrationEnabled: v)),
                  ),
                  // Customisation only exists while vibration is on; the
                  // saved values come back untouched.
                  SmoothSwitcher(
                    child: profile.vibrationEnabled
                        ? Column(
                            key: const ValueKey('vibration-options'),
                            children: [
                          const Divider(indent: 20, endIndent: 20),
              AccountControl(
                label: context.tr('Pattern'),
                child: PillToggle<VibrationPattern>(
                  expand: true,
                  values: VibrationPattern.values,
                  selected: profile.vibrationPattern,
                  labelOf: (v) => switch (v) {
                    VibrationPattern.one => '1',
                    VibrationPattern.two => '2',
                    VibrationPattern.three => '3',
                    VibrationPattern.pulse => context.tr('Double'),
                  },
                  onChanged: (v) =>
                      update((p) => p.copyWith(vibrationPattern: v)),
                ),
              ),
                          const Divider(indent: 20, endIndent: 20),
              AccountControl(
                label: context.tr('Intensity'),
                child: PillToggle<VibrationIntensity>(
                  expand: true,
                  values: VibrationIntensity.values,
                  selected: profile.vibrationIntensity,
                  labelOf: (v) => context.tr(switch (v) {
                    VibrationIntensity.low => 'Low',
                    VibrationIntensity.medium => 'Medium',
                    VibrationIntensity.high => 'High',
                  }),
                  onChanged: (v) =>
                      update((p) => p.copyWith(vibrationIntensity: v)),
                ),
              ),
                          const Divider(indent: 20, endIndent: 20),
              AccountControl(
                label: context.tr('Pulse length'),
                child: PillToggle<int>(
                  expand: true,
                  values: const [200, 500, 1000],
                  selected: profile.vibrationDurationMs,
                  labelOf: (ms) => '$ms ms',
                  onChanged: (ms) =>
                      update((p) => p.copyWith(vibrationDurationMs: ms)),
                ),
              ),
                          const Divider(indent: 20, endIndent: 20),
              AccountRow(
                label: context.tr('Test vibration'),
                hint: context.tr('Intensity applies while the app is open'),
                icon: Icons.vibration_rounded,
                onTap: () => vibrateForProfile(profile),
              ),
                            ],
                          )
                        : const SizedBox(
                            key: ValueKey('vibration-off'),
                            width: double.infinity,
                          ),
                  ),
                ],
              ),
            ],
          ),

          AccountSection(
            title: context.tr('workouts'),
            children: [
              AccountControl(
                label: context.tr('upcomingWindow'),
                child: PillToggle<int>(
                  expand: true,
                  values: _upcomingOptions,
                  selected: profile.upcomingExtraDays,
                  labelOf: (d) => d == 0 ? '0' : '+$d',
                  onChanged: (d) =>
                      update((p) => p.copyWith(upcomingExtraDays: d)),
                ),
              ),
              AccountRow(
                label: context.tr('retention'),
                hint: context.tr('retentionHint'),
                value: months(profile.retentionMonths),
                onTap: () async {
                  final value = await showChoice<int>(
                    context,
                    title: context.tr('retention'),
                    options: _retentionOptions,
                    selected: profile.retentionMonths,
                    labelOf: months,
                  );
                  if (value != null && context.mounted) {
                    await setRetention(context, ref, value);
                  }
                },
              ),
              AccountRow(
                label: context.tr('cleanNow'),
                icon: Icons.cleaning_services_outlined,
                danger: true,
                onTap: () => cleanNow(context, ref),
              ),
            ],
          ),

          AccountSection(
            title: context.tr('data'),
            children: [
              Builder(
                builder: (c) => AccountRow(
                  label: c.tr('export'),
                  hint: c.tr('exportHint'),
                  icon: Icons.file_upload_outlined,
                  onTap: () => exportData(c, ref),
                ),
              ),
              AccountRow(
                label: context.tr('import'),
                icon: Icons.file_download_outlined,
                onTap: () => importData(context, ref),
              ),
            ],
          ),

          AccountSection(
            title: context.tr('about'),
            children: [
              AccountRow(
                label: context.tr('notifications'),
                onTap: () => showInfo(
                  context,
                  title: context.tr('notifications'),
                  message: context.tr('notificationsInfo'),
                ),
              ),
              AccountRow(
                label: context.tr('repository'),
                onTap: () {
                  final messenger = ScaffoldMessenger.of(context);
                  final copied = context.tr('copied');
                  showInfo(
                    context,
                    title: context.tr('repository'),
                    message: AppConstants.repositoryUrl,
                    action: TextButton(
                      onPressed: () {
                        Clipboard.setData(
                          const ClipboardData(text: AppConstants.repositoryUrl),
                        );
                        messenger.showSnackBar(
                          SnackBar(content: Text(copied)),
                        );
                      },
                      child: Text(context.tr('copyLink')),
                    ),
                  );
                },
              ),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                title: Text(context.tr('version')),
                trailing: const Text(AppConstants.version),
              ),
            ],
          ),

          if (kDebugMode) ...[
            const SizedBox(height: 24),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.danger,
              ),
              onPressed: () async {
                await data.resetToSeed();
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

/// Round avatar with an edit badge. Tap to change or remove the photo.
class _Avatar extends ConsumerWidget {
  const _Avatar({required this.file});

  final String? file;

  Future<void> _tap(BuildContext context, WidgetRef ref) async {
    if (file == null) return changeAvatar(context, ref);

    final action = await showPopoverMenu<bool>(
      anchorContext: context,
      width: 220,
      entries: [
        PopoverMenuEntry.item(
          value: true,
          icon: Icons.photo_outlined,
          label: context.tr('changePhoto'),
        ),
        PopoverMenuEntry.item(
          value: false,
          icon: Icons.delete_outline_rounded,
          label: context.tr('removePhoto'),
          destructive: true,
        ),
      ],
    );
    if (action == null || !context.mounted) return;
    return action ? changeAvatar(context, ref) : removeAvatar(ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final name = file;

    return Semantics(
      button: true,
      label: context.tr('changePhoto'),
      child: GestureDetector(
        onTap: () => _tap(context, ref),
        child: SizedBox.square(
          dimension: 112,
          child: Stack(
            children: [
              Positioned.fill(
                child: ClipOval(
                  child: ColoredBox(
                    color: scheme.cardFill,
                    child: name == null
                        ? Icon(Icons.person_outline_rounded,
                            size: 60, color: scheme.onSurfaceVariant)
                        : StoredPhoto(name: name, cacheWidth: 360),
                  ),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: CircleAvatar(
                  radius: 17,
                  backgroundColor: scheme.primary,
                  child: Icon(Icons.edit_rounded,
                      size: 17, color: scheme.onPrimary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
