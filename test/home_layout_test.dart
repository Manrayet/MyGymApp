import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygymapp/app.dart';
import 'package:mygymapp/core/widgets/dumbbell_logo.dart';
import 'package:mygymapp/features/schedule/domain/entities/exercise_item.dart';
import 'package:mygymapp/features/schedule/domain/entities/workout_schedule.dart';
import 'package:mygymapp/features/schedule/presentation/widgets/workout_card.dart';
import 'package:mygymapp/features/shell/presentation/main_shell.dart';
import 'package:mygymapp/shared/storage/data/seed_data.dart';
import 'package:mygymapp/shared/storage/domain/app_data.dart';
import 'package:mygymapp/shared/storage/presentation/providers/storage_providers.dart';

import 'helpers/fake_storage_repository.dart';

Future<void> _pumpHome(WidgetTester tester, AppData data) async {
  tester.view.physicalSize = const Size(1080, 2400); // 360 x 800 logical
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        storageRepositoryProvider.overrideWithValue(
          FakeStorageRepository(initial: data),
        ),
      ],
      child: const MyGymApp(home: MainShell()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('logo is drawn at 45 degrees', () {
    expect(DumbbellLogo.defaultAngle, closeTo(-math.pi / 4, 1e-9));
  });

  testWidgets('a single workout fills the row with symmetric margins',
      (tester) async {
    await _pumpHome(tester, SeedData.build()); // one workout today

    expect(find.byType(WorkoutCard), findsOneWidget);
    expect(tester.getSize(find.byType(WorkoutCard)).width, closeTo(360 - 48, 0.5));
    expect(tester.getTopLeft(find.byType(WorkoutCard)).dx, closeTo(24, 0.5));
  });

  testWidgets('several workouts get narrower cards and leave room to scroll',
      (tester) async {
    final seed = SeedData.build();
    final today = seed.schedules.firstWhere((s) => s.title == 'Push Day');
    final extra = WorkoutSchedule(
      id: 'extra',
      title: 'Core Day',
      scheduledDate: today.scheduledDate,
      exercises: const [ExerciseItem(id: 'e1', name: 'Plank')],
    );

    await _pumpHome(
      tester,
      seed.copyWith(schedules: [...seed.schedules, extra]),
    );

    final width = tester.getSize(find.byType(WorkoutCard).first).width;
    expect(width, lessThan(360 - 48));
    expect(width, greaterThanOrEqualTo(240));
    // The second card peeks in from the right edge.
    expect(find.byType(WorkoutCard), findsNWidgets(2));
  });
}
