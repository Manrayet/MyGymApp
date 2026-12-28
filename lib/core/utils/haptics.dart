import 'package:flutter/services.dart';

/// Fire-and-forget haptics that never throw (e.g. in tests or on devices
/// without a vibration motor).
abstract final class Haptics {
  /// User preference for touch feedback (set by the app widget).
  static bool enabled = true;

  static void _touch(Future<void> Function() call) {
    if (enabled) _safe(call);
  }

  static void _safe(Future<void> Function() call) {
    call().catchError((Object _) {});
  }

  static void selection() => _touch(HapticFeedback.selectionClick);
  static void light() => _touch(HapticFeedback.lightImpact);
  static void medium() => _touch(HapticFeedback.mediumImpact);
  static void heavy() => _touch(HapticFeedback.heavyImpact);
  /// End of a timer: always on, regardless of [enabled].
  static void vibrate() => _safe(HapticFeedback.vibrate);
}
