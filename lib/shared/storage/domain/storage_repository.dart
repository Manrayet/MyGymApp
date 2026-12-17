import 'dart:io';

import 'app_data.dart';

abstract interface class StorageRepository {
  /// Loads data. If the file does not exist (or is corrupted) it is
  /// (re)created from the seed dataset.
  Future<AppData> load();

  Future<void> save(AppData data);

  /// Validates [raw] as an [AppData] JSON document, persists it and returns it.
  /// Throws [FormatException] if the content is invalid.
  Future<AppData> importFromJsonString(String raw);

  /// Wipes everything and restores the seed dataset.
  Future<AppData> reset();

  /// The backing file (useful for `share_plus` exports).
  Future<File> dataFile();
}
