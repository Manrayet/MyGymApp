import 'package:flutter_test/flutter_test.dart';
import 'package:mygymapp/features/schedule/domain/entities/exercise_item.dart';
import 'package:mygymapp/features/schedule/domain/entities/workout_schedule.dart';
import 'package:mygymapp/features/schedule/domain/schedule_sync.dart';

final _today = DateTime(2026, 12, 23);

ExerciseItem _ex(String id, String name, {String? key, double kg = 50}) =>
    ExerciseItem(id: id, name: name, weightKg: kg, templateId: key);

WorkoutSchedule _copy(String id, DateTime date, {bool completed = false}) =>
    WorkoutSchedule(
      id: id,
      title: 'Push',
      scheduledDate: date,
      seriesId: 'src',
      completed: completed,
      notes: 'note $id',
      exercises: [
        _ex('$id-a', 'Dips', key: 'a', kg: 10),
        _ex('$id-b', 'Bench', key: 'b', kg: 80),
      ],
    );

void main() {
  final source = WorkoutSchedule(
    id: 'src',
    title: 'Push',
    scheduledDate: _today,
    seriesId: 'src',
    exercises: [_ex('a', 'Dips'), _ex('b', 'Bench')],
  );
  final future = _copy('future', DateTime(2026, 12, 30));
  final all = [
    source,
    future,
    _copy('past', DateTime(2026, 12, 16)),
    _copy('done', DateTime(2027, 1, 6), completed: true),
  ];

  List<WorkoutSchedule> run(WorkoutSchedule after) {
    var n = 0;
    return ScheduleSync.propagate(
      before: source,
      after: after,
      all: all,
      today: _today,
      newId: () => 'new${n++}',
    );
  }

  test('only open future duplicates receive structural changes', () {
    final result = run(
      source.copyWith(
        exercises: [_ex('b', 'Bench'), _ex('c', 'Fly'), _ex('a', 'Ring Dips')],
      ),
    );

    expect(result.map((s) => s.id), ['future']);
    final synced = result.single;
    expect(synced.exercises.map((e) => e.name), ['Bench', 'Fly', 'Ring Dips']);
    // Local data is untouched.
    expect(synced.notes, 'note future');
    expect(synced.exercises.first.weightKg, 80);
    expect(synced.exercises.last.weightKg, 10);
  });

  test('load, reps and sets changes are not propagated', () {
    final result = run(
      source.copyWith(
        exercises: [
          source.exercises.first.copyWith(weightKg: 99, reps: 3, sets: 7),
          source.exercises.last,
        ],
      ),
    );
    expect(result, isEmpty);
  });

  test('removed exercises disappear from open duplicates', () {
    final result = run(source.copyWith(exercises: [source.exercises.last]));
    expect(result.single.exercises.map((e) => e.name), ['Bench']);
  });
}
