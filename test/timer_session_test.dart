import 'package:flutter_test/flutter_test.dart';
import 'package:mygymapp/core/services/vibration_service.dart';
import 'package:mygymapp/features/profile/domain/entities/user_profile.dart';
import 'package:mygymapp/features/timer/domain/timer_session.dart';

void main() {
  final start = DateTime(2026, 12, 28, 10);
  DateTime after(int seconds) => start.add(Duration(seconds: seconds));

  test('countdown pauses and resumes from a notification button', () {
    final running = TimerSession(
      countdown: SessionStatus.running,
      endsAtMs: after(60).millisecondsSinceEpoch,
    );
    final paused = running.apply(TimerActions.countdownPause, after(20));
    expect(paused.countdown, SessionStatus.paused);
    expect(paused.remainingMs, 40000);

    final resumed = paused.apply(TimerActions.countdownResume, after(100));
    expect(resumed.remainingAt(after(110)), 30000);
  });

  test('stopwatch records laps and survives a JSON round trip', () {
    final running = TimerSession(
      watch: SessionStatus.running,
      startedAtMs: start.millisecondsSinceEpoch,
    );
    final lapped = running.apply(TimerActions.watchLap, after(5));
    final restored = TimerSession.fromJson(lapped.toJson());

    expect(restored.laps, [5000]);
    expect(restored.apply(TimerActions.watchStop, after(9)).laps, isEmpty);
  });

  test('vibration patterns', () {
    expect(vibrationTimings(VibrationPattern.one, 500), [0, 500]);
    expect(vibrationTimings(VibrationPattern.three, 200).length, 6);
    expect(vibrationTimings(VibrationPattern.one, -5), [0, 50]);
  });
}
