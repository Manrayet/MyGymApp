import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygymapp/core/services/vibration_service.dart';
import 'package:mygymapp/features/profile/domain/entities/user_profile.dart';
import 'package:mygymapp/features/timer/domain/timer_session.dart';
import 'package:mygymapp/features/timer/presentation/providers/timer_providers.dart';
import 'package:mygymapp/shared/storage/presentation/providers/storage_providers.dart';

import 'helpers/fake_storage_repository.dart';

void main() {
  test('session survives a JSON round trip', () {
    const session = TimerSession(
      watch: SessionStatus.paused,
      elapsedMs: 5000,
      laps: [2000],
      labels: {'lap': 'Parziale'},
    );
    final restored = TimerSession.fromJson(session.toJson());
    expect(restored.laps, [2000]);
    expect(restored.labels['lap'], 'Parziale');
  });

  test('vibration patterns', () {
    expect(vibrationTimings(VibrationPattern.one, 500), [0, 500]);
    expect(vibrationTimings(VibrationPattern.three, 200).length, 6);
    expect(vibrationTimings(VibrationPattern.one, -5), [0, 50]);
  });

  test('the last countdown duration is saved and restored', () async {
    final repository = FakeStorageRepository();
    ProviderContainer open() {
      final container = ProviderContainer(
        overrides: [
          storageRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    final first = open();
    await first.read(appDataProvider.future);
    first.read(countdownProvider.notifier).setDuration(45);

    final second = open();
    await second.read(appDataProvider.future);
    expect(second.read(countdownProvider).durationSeconds, 45);
  });
}
