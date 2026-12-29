import 'dart:convert';

import '../../../core/utils/app_dates.dart';
import '../../../core/utils/format_utils.dart';
import '../../profile/domain/entities/user_profile.dart';
import 'entities/workout_schedule.dart';
import '../../../core/l10n/app_strings.dart';

abstract final class WorkoutExporter {
  static String toText(WorkoutSchedule s, WeightUnit unit) {
    final b = StringBuffer()
      ..writeln(s.title)
      ..writeln(AppDates.full(s.scheduledDate))
      ..writeln();
    for (var i = 0; i < s.exercises.length; i++) {
      final e = s.exercises[i];
      b.write('${i + 1}. ${e.name} - ${e.sets}x${e.reps}');
      if (e.weightKg > 0) b.write(' @ ${formatLoad(e.weightKg, unit)}');
      if (e.completed) b.write(' (${AppStrings.of(AppDates.language, 'done')})');
      b.writeln();
    }
    b
      ..writeln()
      ..write(AppStrings.of(AppDates.language, 'Shared from MyGymApp'));
    return b.toString();
  }

  /// Notes are private to the device, so they are never exported.
  static String toJson(WorkoutSchedule s) {
    final json = s.toJson()
      ..remove('notes')
      ..remove('seriesId');
    return const JsonEncoder.withIndent('  ').convert(json);
  }
}
