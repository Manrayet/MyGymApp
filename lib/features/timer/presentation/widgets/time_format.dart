import 'dart:ui' show FontFeature;

/// Digits with a fixed width, so running times do not jitter.
const List<FontFeature> tabularFigures = [FontFeature.tabularFigures()];

String _two(int v) => v.toString().padLeft(2, '0');

/// "00:32" (rounds up, so "00:00" only shows when really done).
String formatCountdown(int ms) {
  final seconds = (ms / 1000).ceil();
  return '${_two(seconds ~/ 60)}:${_two(seconds % 60)}';
}

/// "00 : 01,13"
String formatStopwatch(int ms) =>
    '${_two(ms ~/ 60000)} : ${_two((ms ~/ 1000) % 60)},${_two((ms ~/ 10) % 100)}';
