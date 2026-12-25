import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/format_utils.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../../../shared/storage/presentation/providers/storage_providers.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../records/domain/entities/personal_record.dart';
import '../../../records/domain/entities/weight_entry.dart';

/// Body weight history, oldest first.
final weightEntriesProvider = Provider<List<WeightEntry>>((ref) {
  final list =
      ref.watch(appDataProvider.select((a) => a.value?.weightEntries)) ??
          const <WeightEntry>[];
  return [...list]..sort((a, b) => a.date.compareTo(b.date));
});

/// All exercise records, oldest first.
final recordsProvider = Provider<List<PersonalRecord>>((ref) {
  final list = ref.watch(appDataProvider.select((a) => a.value?.records)) ??
      const <PersonalRecord>[];
  return [...list]..sort((a, b) => a.date.compareTo(b.date));
});

/// Exercises added by the user plus the ones that already have records.
final exerciseNamesProvider = Provider<List<String>>((ref) {
  final tracked =
      ref.watch(appDataProvider.select((a) => a.value?.trackedExercises)) ??
          const <String>[];
  final names = <String, String>{};
  for (final name in [
    ...tracked,
    ...ref.watch(recordsProvider).map((r) => r.exerciseName),
  ]) {
    names.putIfAbsent(name.toLowerCase(), () => name);
  }
  return names.values.toList()
    ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
});

/// "72.5 kg" / "159.8 lbs" (used for body weight).
String formatBodyWeight(double kg, WeightUnit unit) =>
    '${formatNumber(UnitConverter.weightToDisplay(kg, unit))} '
    '${UnitConverter.weightLabel(unit)}';
