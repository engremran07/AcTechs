import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/core/utils/picked_file_bytes_stub.dart';

final class _TestPlatformFile extends PlatformFile {
  _TestPlatformFile(this.bytes);

  final Uint8List bytes;

  @override
  String get name => 'sample.bin';

  @override
  Uri get uri => Uri.dataFromBytes(bytes);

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

void main() {
  test('loads bytes supplied by a picked file', () async {
    final expected = Uint8List.fromList([1, 2, 3]);
    final file = _TestPlatformFile(expected);

    expect(await loadPickedFileBytes(file), expected);
  });

  test(
    'cleanup is a no-op on platforms without temporary-file paths',
    () async {
      final file = _TestPlatformFile(Uint8List(0));

      await expectLater(cleanupPickedFile(file), completes);
    },
  );
}
