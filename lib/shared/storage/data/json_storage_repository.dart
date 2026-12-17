import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../../core/constants/app_constants.dart';
import '../domain/app_data.dart';
import '../domain/storage_repository.dart';
import 'seed_data.dart';

class JsonStorageRepository implements StorageRepository {
  JsonStorageRepository({
    Future<Directory> Function()? directoryProvider,
    AppData Function()? seedBuilder,
  })  : _directoryProvider =
            directoryProvider ?? getApplicationDocumentsDirectory,
        _seedBuilder = seedBuilder ?? (() => SeedData.build());

  final Future<Directory> Function() _directoryProvider;
  final AppData Function() _seedBuilder;

  /// Serializes writes so concurrent saves can never interleave.
  Future<void> _writeQueue = Future<void>.value();

  @override
  Future<File> dataFile() async {
    final dir = await _directoryProvider();
    return File(
      '${dir.path}${Platform.pathSeparator}${AppConstants.dataFileName}',
    );
  }

  @override
  Future<AppData> load() async {
    final file = await dataFile();
    if (!await file.exists()) return _writeSeed();

    try {
      return _decode(await file.readAsString());
    } catch (e) {
      if (e is FormatException || e is TypeError) {
        return _recoverFromCorruption(file);
      }
      rethrow;
    }
  }

  @override
  Future<void> save(AppData data) {
    // Encode synchronously so we snapshot the state at call time.
    final json = const JsonEncoder.withIndent('  ').convert(data.toJson());
    final task = _writeQueue.then((_) => _writeAtomically(json));
    _writeQueue = task.catchError((Object _) {});
    return task;
  }

  @override
  Future<AppData> importFromJsonString(String raw) async {
    final data = _decode(raw); // throws FormatException/TypeError if invalid
    await save(data);
    return data;
  }

  @override
  Future<AppData> reset() => _writeSeed();

  // --- internals -----------------------------------------------------------

  AppData _decode(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Root JSON element must be an object.');
    }
    return AppData.fromJson(_migrate(decoded));
  }

  /// Hook for future schema migrations (compare `schemaVersion`).
  Map<String, dynamic> _migrate(Map<String, dynamic> json) => json;

  Future<AppData> _writeSeed() async {
    final seed = _seedBuilder();
    await save(seed);
    return seed;
  }

  Future<AppData> _recoverFromCorruption(File file) async {
    final stamp = DateTime.now().millisecondsSinceEpoch;
    try {
      await file.rename('${file.path}.corrupt-$stamp');
    } on FileSystemException {
      // Best effort: the seed write below will overwrite it anyway.
    }
    return _writeSeed();
  }

  Future<void> _writeAtomically(String json) async {
    final file = await dataFile();
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(json, flush: true);
    await tmp.rename(file.path);
  }
}
