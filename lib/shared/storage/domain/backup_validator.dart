import 'dart:convert';

import 'app_data.dart';

/// Strict checks before a file is allowed to replace the user's data.
abstract final class BackupValidator {
  static const int maxLength = 10 * 1024 * 1024;

  /// Throws [FormatException] if [raw] is not a MyGymApp backup.
  static AppData parse(String raw) {
    if (raw.length > maxLength) throw const FormatException('File too large');
    final json = jsonDecode(raw);
    if (json is! Map<String, dynamic> ||
        json['profile'] is! Map<String, dynamic> ||
        json['schedules'] is! List ||
        json['records'] is! List) {
      throw const FormatException('Not a MyGymApp backup');
    }
    final version = json['schemaVersion'];
    if (version is! int || version > AppData.currentSchemaVersion) {
      throw const FormatException('Unsupported version');
    }

    final AppData data;
    try {
      data = AppData.fromJson(json);
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('Damaged content');
    }

    // Photo names become file paths: reject anything that could escape.
    final names = [
      data.profile.avatar,
      ...data.weightEntries.map((e) => e.photo),
    ];
    final safe = RegExp(r'^[A-Za-z0-9_-]+\.[A-Za-z0-9]+$');
    if (names.whereType<String>().any((n) => !safe.hasMatch(n))) {
      throw const FormatException('Unsafe file name');
    }
    return data;
  }
}
