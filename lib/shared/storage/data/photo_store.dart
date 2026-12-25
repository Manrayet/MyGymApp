import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/utils/id_generator.dart';

typedef PickedPhoto = ({Uint8List bytes, String extension});

/// Opens the system image picker. Returns null if cancelled.
/// Written for file_picker >= 12 (static `pickFile`, `readAsBytes`).
Future<PickedPhoto?> pickPhoto() async {
  final file = await FilePicker.pickFile(type: FileType.image);
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  final dot = file.name.lastIndexOf('.');
  final extension =
      dot == -1 ? 'jpg' : file.name.substring(dot + 1).toLowerCase();
  return (bytes: bytes, extension: extension);
}

/// Photos live next to the JSON file, in `<documents>/photos`.
class PhotoStore {
  PhotoStore({Future<Directory> Function()? directoryProvider})
      : _documents = directoryProvider ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _documents;

  Future<Directory> directory() async {
    final root = await _documents();
    final dir = Directory('${root.path}${Platform.pathSeparator}photos');
    return dir.create(recursive: true);
  }

  /// Saves the picture and returns its file name.
  Future<String> save(PickedPhoto photo) async {
    final name = '${generateId()}.${photo.extension}';
    final dir = await directory();
    await File('${dir.path}${Platform.pathSeparator}$name')
        .writeAsBytes(photo.bytes, flush: true);
    return name;
  }

  Future<void> delete(String name) async {
    final dir = await directory();
    final file = File('${dir.path}${Platform.pathSeparator}$name');
    if (await file.exists()) await file.delete();
  }
}
