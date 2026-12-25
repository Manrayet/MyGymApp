import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygymapp/features/timer/presentation/providers/timer_providers.dart';
import 'package:mygymapp/shared/storage/presentation/providers/storage_providers.dart';

import 'helpers/fake_storage_repository.dart';

ProviderContainer _container() {
  final container = ProviderContainer(
    overrides: [
      storageRepositoryProvider.overrideWithValue(FakeStorageRepository()),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  testWidgets('countdown pauses, resumes and finishes', (tester) async {
    final c = _container();
    final timer = c.read(countdownProvider.notifier);
    CountdownState state() => c.read(countdownProvider);

    timer.setDuration(10);
    timer.start();
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    expect(state().remainingMs, 6000);

    timer.pause();
    await tester.pump(const Duration(seconds: 5));
    expect(state().remainingMs, 6000);

    timer.resume();
    await tester.pump();
    await tester.pump(const Duration(seconds: 7));
    expect(state().status, TimerStatus.finished);
  });

  testWidgets('stopwatch counts up, pauses and resets', (tester) async {
    final c = _container();
    final watch = c.read(stopwatchProvider.notifier);

    watch.start();
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    watch.pause();
    await tester.pump(const Duration(seconds: 3));
    expect(c.read(stopwatchProvider).elapsedMs, 2000);

    watch.reset();
    expect(c.read(stopwatchProvider).elapsedMs, 0);
  });

  testWidgets('rep timer counts completed reps', (tester) async {
    final c = _container();
    final reps = c.read(repTimerProvider.notifier);

    reps.start(); // 3 s down + 1 s up
    await tester.pump();
    await tester.pump(const Duration(seconds: 9));

    expect(c.read(repTimerProvider).reps, 2);
    expect(c.read(repTimerProvider).phase, RepPhase.eccentric);
    reps.quit();
  });
}
