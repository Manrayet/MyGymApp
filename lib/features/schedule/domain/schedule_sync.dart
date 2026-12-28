import 'entities/exercise_item.dart';
import 'entities/workout_schedule.dart';

/// Keeps duplicated workouts structurally aligned.
///
/// Propagated: added / removed exercises, their order, exercise names and the
/// workout title. Never propagated: notes, load, reps, sets, completion.
/// Completed workouts and workouts before today are never touched.
abstract final class ScheduleSync {
  /// Returns the duplicates that must be saved after [before] became [after].
  /// Only the *difference* is applied, so local customisations survive.
  static List<WorkoutSchedule> propagate({
    required WorkoutSchedule before,
    required WorkoutSchedule after,
    required List<WorkoutSchedule> all,
    required DateTime today,
    required String Function() newId,
  }) {
    final series = after.seriesId;
    if (series == null) return const [];

    final oldByKey = {for (final e in before.exercises) e.syncKey: e};
    final newKeys = [for (final e in after.exercises) e.syncKey];
    final removed = oldByKey.keys.toSet().difference(newKeys.toSet());
    final added = [
      for (final e in after.exercises)
        if (!oldByKey.containsKey(e.syncKey)) e,
    ];
    final renamed = {
      for (final e in after.exercises)
        if (oldByKey[e.syncKey] != null && oldByKey[e.syncKey]!.name != e.name)
          e.syncKey: e.name,
    };
    final keptBefore = [
      for (final e in before.exercises)
        if (!removed.contains(e.syncKey)) e.syncKey,
    ];
    final keptAfter = newKeys.where(oldByKey.containsKey).toList();
    final reordered = keptBefore.join('|') != keptAfter.join('|');
    final retitled = before.title != after.title;

    if (removed.isEmpty &&
        added.isEmpty &&
        renamed.isEmpty &&
        !reordered &&
        !retitled) {
      return const [];
    }

    final firstOpenDay = DateTime(today.year, today.month, today.day);
    return [
      for (final target in all)
        if (target.id != after.id &&
            target.seriesId == series &&
            !target.completed &&
            !target.scheduledDate.isBefore(firstOpenDay))
          _apply(
            target,
            title: retitled ? after.title : target.title,
            removed: removed,
            added: added,
            renamed: renamed,
            order: reordered || added.isNotEmpty ? newKeys : null,
            reorder: reordered,
            newId: newId,
          ),
    ];
  }

  static WorkoutSchedule _apply(
    WorkoutSchedule target, {
    required String title,
    required Set<String> removed,
    required List<ExerciseItem> added,
    required Map<String, String> renamed,
    required List<String>? order,
    required bool reorder,
    required String Function() newId,
  }) {
    final list = [
      for (final e in target.exercises)
        if (!removed.contains(e.syncKey))
          e.copyWith(name: renamed[e.syncKey]),
    ];

    // Insert each new exercise after its closest predecessor.
    for (final item in added) {
      if (list.any((e) => e.syncKey == item.syncKey)) continue;
      var at = 0;
      for (var i = order!.indexOf(item.syncKey) - 1; i >= 0; i--) {
        final found = list.indexWhere((e) => e.syncKey == order[i]);
        if (found != -1) {
          at = found + 1;
          break;
        }
      }
      list.insert(
        at,
        item.copyWith(id: newId(), templateId: item.syncKey, completed: false),
      );
    }

    // Reorder the shared exercises inside the slots they already occupy.
    if (reorder && order != null) {
      final shared = list.where((e) => order.contains(e.syncKey)).toList()
        ..sort((a, b) =>
            order.indexOf(a.syncKey).compareTo(order.indexOf(b.syncKey)));
      var next = 0;
      for (var i = 0; i < list.length; i++) {
        if (order.contains(list[i].syncKey)) list[i] = shared[next++];
      }
    }

    return target.copyWith(
      title: title,
      exercises: list,
      completed: list.isNotEmpty && list.every((e) => e.completed),
    );
  }
}
