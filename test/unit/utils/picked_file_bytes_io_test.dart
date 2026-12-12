import 'dart:io';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/core/utils/picked_file_bytes.dart';

final class _IoPlatformFile extends PlatformFile {
  _IoPlatformFile({required this.filePath, required this.bytes});

  final String? filePath;
  final Uint8List bytes;

  @override
  String get name => 'sample.bin';

  @override
  String? get path => filePath;

  @override
  Uri get uri =>
      filePath == null ? Uri.dataFromBytes(bytes) : Uri.file(filePath!);

  @override
  XFile get xFile => XFile.fromData(bytes, name: name);

  @override
  int? lengthSync() => bytes.length;

  @override
  Future<int?> length() async => bytes.length;

  @override
  Future<Uint8List> readAsBytes() async => bytes;

  @override
  Stream<Uint8List> readAsByteStream() => Stream.value(bytes);
}

final class _PickerPlatform extends FilePickerPlatform {
  int cleanupCalls = 0;

  @override
  Future<void> clearTemporaryFiles() async {
    cleanupCalls++;
  }
}

void main() {
  test('loads selected file bytes on IO platforms', () async {
    final expected = Uint8List.fromList([7, 8, 9]);
    final source = _IoPlatformFile(filePath: null, bytes: expected);

    expect(await loadPickedFileBytes(source), expected);
  });

  test('clears picker cache without deleting an unrelated temp file', () async {
    final priorPlatform = FilePickerPlatform.instance;
    final pickerPlatform = _PickerPlatform();
    FilePickerPlatform.instance = pickerPlatform;
    addTearDown(() => FilePickerPlatform.instance = priorPlatform);

    final directory = await Directory.systemTemp.createTemp('ac-techs-picker-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}${Platform.pathSeparator}picked.bin');
    await file.writeAsBytes([1, 2, 3]);

    await cleanupPickerTemporaryFiles();

    expect(file.existsSync(), isTrue);
    expect(pickerPlatform.cleanupCalls, 1);
  });
}
