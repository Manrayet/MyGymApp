import 'package:flutter/services.dart';

/// Fire-and-forget haptics that never throw (e.g. in tests or on devices
/// without a vibration motor).
abstract final class Haptics {
  static void _safe(Future<void> Function() call) {
    call().catchError((Object _) {});
  }

  static void selection() => _safe(HapticFeedback.selectionClick);
  static void light() => _safe(HapticFeedback.lightImpact);
  static void medium() => _safe(HapticFeedback.mediumImpact);
  static void heavy() => _safe(HapticFeedback.heavyImpact);
  static void vibrate() => _safe(HapticFeedback.vibrate);
}
