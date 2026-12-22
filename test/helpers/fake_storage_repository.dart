import 'dart:io';

import 'package:mygymapp/shared/storage/data/seed_data.dart';
import 'package:mygymapp/shared/storage/domain/app_data.dart';
import 'package:mygymapp/shared/storage/domain/storage_repository.dart';

/// In-memory repository: tests never touch the file system.
class FakeStorageRepository implements StorageRepository {
  FakeStorageRepository({AppData? initial}) : _data = initial ?? SeedData.build();

  AppData _data;

  @override
  Future<AppData> load() async => _data;

  @override
  Future<void> save(AppData data) async => _data = data;

  @override
  Future<AppData> importFromJsonString(String raw) async => _data;

  @override
  Future<AppData> reset() async => _data = SeedData.build();

  @override
  Future<File> dataFile() => throw UnimplementedError();
}
