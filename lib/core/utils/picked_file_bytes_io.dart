import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

Future<Uint8List?> loadPickedFileBytes(PlatformFile source) async {
  return source.readAsBytes();
}

Future<void> cleanupPickedFile(PlatformFile source) async {
  final path = source.path;
  if (path == null || path.isEmpty) {
    return;
  }

  try {
    final file = File(path);
    if (file.existsSync()) {
      file.deleteSync();
    }
  } catch (_) {
    // Best effort only.
  }
}
