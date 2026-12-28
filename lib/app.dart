import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/l10n/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_dates.dart';
import 'core/utils/haptics.dart';
import 'features/profile/domain/entities/user_profile.dart';
import 'features/profile/presentation/providers/profile_providers.dart';
import 'features/settings/presentation/providers/theme_provider.dart';

class MyGymApp extends ConsumerWidget {
  const MyGymApp({super.key, required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final language =
        ref.watch(userProfileProvider.select((p) => p.language));
    Haptics.enabled =
        ref.watch(userProfileProvider.select((p) => p.hapticsEnabled));

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      // null = follow the device (first supported locale is the fallback).
      locale: language == AppLanguage.system ? null : Locale(language.name),
      supportedLocales: AppStrings.supported,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) {
        AppDates.useLanguage(Localizations.localeOf(context).languageCode);
        return child!;
      },
      home: home,
    );
  }
}
