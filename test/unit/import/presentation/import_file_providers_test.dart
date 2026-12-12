import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/features/import/presentation/import_file_providers.dart';

final class _MemoryPlatformFile extends PlatformFile {
  _MemoryPlatformFile(this.bytes, {this.readError});

  final Uint8List bytes;
  final Object? readError;

  @override
  String get name => 'workbook.xlsx';

  @override
  Uri get uri => Uri.dataFromBytes(bytes);

  @override
  XFile get xFile => XFile.fromData(bytes, name: name);

  @override
  int? lengthSync() => bytes.length;

  @override
  Future<int?> length() async => bytes.length;

  @override
  Future<Uint8List> readAsBytes() async {
    if (readError case final error?) throw error;
    return bytes;
  }

  @override
  Stream<Uint8List> readAsByteStream() => Stream.value(bytes);
}

final class _PickerPlatform extends FilePickerPlatform {
  _PickerPlatform(this.file);

  final PlatformFile file;
  List<String>? allowedExtensions;
  int cleanupCalls = 0;

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    void Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    this.allowedExtensions = allowedExtensions;
    return file;
  }

  @override
  Future<void> clearTemporaryFiles() async {
    cleanupCalls++;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('picker accepts only XLSX and returns the selected bytes', () async {
    final previousPlatform = FilePickerPlatform.instance;
    final bytes = Uint8List.fromList([1, 2, 3]);
    final pickerPlatform = _PickerPlatform(_MemoryPlatformFile(bytes));
    FilePickerPlatform.instance = pickerPlatform;
    addTearDown(() => FilePickerPlatform.instance = previousPlatform);

    final container = ProviderContainer();
    addTearDown(container.dispose);

    final picked = await container.read(excelFilePickerProvider)();

    expect(pickerPlatform.allowedExtensions, ['xlsx']);
    expect(pickerPlatform.cleanupCalls, 1);
    expect(picked?.bytes, bytes);
  });

  test('clears picker cache when reading the selected file throws', () async {
    final previousPlatform = FilePickerPlatform.instance;
    final pickerPlatform = _PickerPlatform(
      _MemoryPlatformFile(Uint8List(0), readError: StateError('read failed')),
    );
    FilePickerPlatform.instance = pickerPlatform;
    addTearDown(() => FilePickerPlatform.instance = previousPlatform);

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await expectLater(
      container.read(excelFilePickerProvider)(),
      throwsA(isA<StateError>()),
    );
    expect(pickerPlatform.cleanupCalls, 1);
  });
}
