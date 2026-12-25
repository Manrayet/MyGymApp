import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygymapp/app.dart';
import 'package:mygymapp/features/profile/domain/entities/user_profile.dart';
import 'package:mygymapp/features/timer/presentation/timer_screen.dart';
import 'package:mygymapp/features/timer/presentation/widgets/stopwatch_view.dart';
import 'package:mygymapp/shared/storage/presentation/providers/storage_providers.dart';

import 'helpers/fake_storage_repository.dart';

Future<ProviderContainer> _pumpTimer(WidgetTester tester) async {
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
  return ProviderScope.containerOf(tester.element(find.byType(TimerScreen)));
}

void main() {
  testWidgets('header style comes from the profile; pages swipe and tap',
      (tester) async {
    final container = await _pumpTimer(tester);

    expect(find.text('Rep Timer'), findsOneWidget); // labelled header
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.byType(StopwatchDigits), findsOneWidget);

    await container
        .read(appDataProvider.notifier)
        .updateProfile((p) => p.copyWith(timerHeader: TimerHeaderStyle.dots));
    await tester.pumpAndSettle();
    expect(find.text('Rep Timer'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('timer-dot-repTimer')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Eccentric'), findsOneWidget);
  });

  testWidgets('long press edits and saves a preset', (tester) async {
    final container = await _pumpTimer(tester);

    await tester.longPress(find.text('0:30'));
    await tester.pumpAndSettle();
    expect(find.text('Edit preset'), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      container.read(appDataProvider).requireValue.profile.timerPresets,
      [30, 60, 120],
    );
    expect(find.text('Edit preset'), findsNothing);
  });
}
