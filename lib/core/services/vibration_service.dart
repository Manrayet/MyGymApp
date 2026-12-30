import 'package:vibration/vibration.dart';

import '../../features/profile/domain/entities/user_profile.dart';

/// Android-style timings: [wait, on, off, on, ...] in milliseconds.
List<int> vibrationTimings(VibrationPattern pattern, int ms) {
  // Guards against hand-edited or imported values.
  ms = ms.clamp(50, 3000).toInt();
  return switch (pattern) {
    VibrationPattern.one => [0, ms],
    VibrationPattern.two => [0, ms, 200, ms],
    VibrationPattern.three => [0, ms, 200, ms, 200, ms],
    VibrationPattern.pulse => [
        0, ms ~/ 3, 90, ms ~/ 3, 400, ms ~/ 3, 90, ms ~/ 3, //
      ],
  };
}

int vibrationAmplitude(VibrationIntensity intensity) => switch (intensity) {
      VibrationIntensity.low => 70,
      VibrationIntensity.medium => 160,
      VibrationIntensity.high => 255,
    };

/// End-of-timer vibration while the app is open (full customisation).
Future<void> vibrateForProfile(UserProfile profile) async {
  if (!profile.vibrationEnabled) return;
  final timings = vibrationTimings(
    profile.vibrationPattern,
    profile.vibrationDurationMs,
  );
  final amplitude = vibrationAmplitude(profile.vibrationIntensity);
  try {
    await Vibration.vibrate(
      pattern: timings,
      // Odd positions are the "on" segments.
      intensities: [
        for (var i = 0; i < timings.length; i++) i.isOdd ? amplitude : 0,
      ],
    );
  } catch (_) {
    // No vibrator (tablet, simulator).
  }
}
