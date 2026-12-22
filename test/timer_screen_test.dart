import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygymapp/app.dart';
import 'package:mygymapp/features/profile/domain/entities/user_profile.dart';
import 'package:mygymapp/features/timer/presentation/timer_screen.dart';
import 'package:mygymapp/shared/storage/presentation/providers/storage_providers.dart';

import 'helpers/fake_storage_repository.dart';

void main() {
  testWidgets('view preference is saved and laps work', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storageRepositoryProvider.overrideWithValue(FakeStorageRepository()),
        ],
        child: const MyGymApp(home: Scaffold(body: TimerScreen())),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('Sets'), findsNothing);

    await tester.tap(find.text('Advanced'));
    await tester.pumpAndSettle();
    expect(find.text('Sets'), findsOneWidget);
    final container =
        ProviderScope.containerOf(tester.element(find.byType(TimerScreen)));
    expect(
      container.read(appDataProvider).requireValue.profile.timerView,
      TimerViewMode.advanced,
    );

    await tester.tap(find.text('Stopwatch'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Lap'));
    await tester.pump();
    expect(find.textContaining('Lap 1'), findsOneWidget);

    await tester.tap(find.text('Pause'));
    await tester.pump();
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('No laps yet'), findsOneWidget);
  });
}
