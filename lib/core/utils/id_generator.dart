import 'dart:math';

final Random _random = Random();

/// Lightweight unique id (no external dependency).
String generateId() {
  final time = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  final rand = _random.nextInt(1 << 32).toRadixString(36);
  return '$time$rand';
}
