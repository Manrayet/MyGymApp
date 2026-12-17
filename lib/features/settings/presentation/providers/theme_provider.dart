import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/storage/presentation/providers/storage_providers.dart';
import '../../../profile/domain/entities/user_profile.dart';

extension AppThemeModeX on AppThemeMode {
  ThemeMode toThemeMode() => switch (this) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      };
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

/// Derives [ThemeMode] from the persisted profile and writes changes back.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final mode = ref.watch(
      appDataProvider.select(
        (async) => async.whenOrNull(data: (d) => d.profile.themeMode),
      ),
    );
    return (mode ?? AppThemeMode.system).toThemeMode();
  }

  Future<void> setThemeMode(AppThemeMode mode) => ref
      .read(appDataProvider.notifier)
      .updateProfile((p) => p.copyWith(themeMode: mode));
}
