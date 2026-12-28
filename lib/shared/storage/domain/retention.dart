import '../../../core/utils/app_dates.dart';
import 'app_data.dart';

/// Removes workouts older than `profile.retentionMonths` (0 = keep all).
/// Records and body weights are never touched.
abstract final class Retention {
  /// Number of workouts that [months] would delete.
  static int expiredCount(AppData data, int months, DateTime today) {
    if (months <= 0) return 0;
    final cutoff = AppDates.addMonths(AppDates.dateOnly(today), -months);
    return data.schedules.where((s) => s.scheduledDate.isBefore(cutoff)).length;
  }

  /// Returns [data] itself when nothing expired.
  static AppData apply(AppData data, DateTime today) {
    final months = data.profile.retentionMonths;
    if (expiredCount(data, months, today) == 0) return data;
    final cutoff = AppDates.addMonths(AppDates.dateOnly(today), -months);
    return data.copyWith(
      schedules: data.schedules
          .where((s) => !s.scheduledDate.isBefore(cutoff))
          .toList(),
    );
  }
}
