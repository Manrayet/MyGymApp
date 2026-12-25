import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/photo_store.dart';

final photoStoreProvider = Provider<PhotoStore>((ref) => PhotoStore());

/// Resolved once, so widgets can build `File`s synchronously.
final photoDirectoryProvider = FutureProvider<Directory>(
  (ref) => ref.watch(photoStoreProvider).directory(),
);
