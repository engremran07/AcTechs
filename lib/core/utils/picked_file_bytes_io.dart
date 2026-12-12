import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

Future<Uint8List?> loadPickedFileBytes(PlatformFile source) async {
  return source.readAsBytes();
}

Future<void> cleanupPickerTemporaryFiles() async {
  await FilePicker.clearTemporaryFiles();
}
