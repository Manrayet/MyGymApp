import 'package:flutter/services.dart';

/// Bridge to the native Android notifications (see TimerNotifications.kt).
/// The native side reads the session file, so no data is passed here.
abstract final class TimerNotifications {
  static const MethodChannel _channel = MethodChannel('mygymapp/timer');

  /// Called when a notification button changed the session.
  static void onChanged(void Function() callback) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'changed') callback();
    });
  }

  static Future<void> requestPermission() =>
      _channel.invokeMethod<void>('requestPermission');

  /// [part] is 'countdown', 'stopwatch' or 'all'.
  static Future<void> sync(String part) =>
      _channel.invokeMethod<void>('sync', {'part': part});
}
