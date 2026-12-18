import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/storage/presentation/providers/storage_providers.dart';
import '../../domain/entities/user_profile.dart';

/// Current profile (falls back to defaults while data is loading).
final userProfileProvider = Provider<UserProfile>(
  (ref) =>
      ref.watch(appDataProvider.select((a) => a.value?.profile)) ??
      const UserProfile(),
);
