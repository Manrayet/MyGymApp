import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygymapp/features/schedule/domain/entities/workout_schedule.dart';
import 'package:mygymapp/features/schedule/presentation/providers/schedule_actions.dart';
import 'package:mygymapp/shared/storage/presentation/providers/storage_providers.dart';

import 'helpers/fake_storage_repository.dart';

void main() {
  late ProviderContainer container;
  late ScheduleActions actions;

  WorkoutSchedule pushDay() => container
      .read(appDataProvider)
      .requireValue
      .schedules
      .firstWhere((s) => s.title == 'Push Day');

  setUp(() async {
    container = ProviderContainer(
      overrides: [
        storageRepositoryProvider.overrideWithValue(FakeStorageRepository()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(appDataProvider.future);
    actions = container.read(scheduleActionsProvider);
  });

  test('checking every exercise completes the workout', () async {
    final push = pushDay();
    expect(push.completed, isFalse);

    for (final e in push.exercises) {
      await actions.toggleExercise(push.id, e.id);
    }

    final updated = pushDay();
    expect(updated.exercises.every((e) => e.completed), isTrue);
    expect(updated.completed, isTrue);

    // Un-checking one exercise reopens the workout.
    await actions.toggleExercise(push.id, push.exercises.first.id);
    expect(pushDay().completed, isFalse);
  });

  test('scheduleCopies creates fresh, not-completed copies', () async {
    final push = pushDay();
    await actions.toggleExercise(push.id, push.exercises.first.id);
    final before = container.read(appDataProvider).requireValue.schedules.length;

    final created = await actions.scheduleCopies(pushDay(), [
      DateTime(2030, 1, 5),
      DateTime(2030, 1, 12),
    ]);

    final all = container.read(appDataProvider).requireValue.schedules;
    expect(created, 2);
    expect(all.length, before + 2);

    final copies = all.where((s) => s.scheduledDate.year == 2030).toList();
    expect(copies.every((c) => c.title == 'Push Day'), isTrue);
    expect(copies.every((c) => c.exercises.every((e) => !e.completed)), isTrue);
    expect(copies.first.id, isNot(push.id));
    expect(copies.first.exercises.first.id, isNot(push.exercises.first.id));
  });

  test('exercises can be added, edited and removed', () async {
    final push = pushDay();
    final first = push.exercises.first;

    await actions.saveExercise(push.id, first.copyWith(sets: 5, reps: 6));
    expect(pushDay().exercises.first.sets, 5);
    expect(pushDay().exercises.length, push.exercises.length);

    await actions.deleteExercise(push.id, first.id);
    expect(pushDay().exercises.length, push.exercises.length - 1);
  });
}
