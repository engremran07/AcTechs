import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

// Read saved content streams and their ToUnicode maps so assertions also see
// text drawn using the embedded Arabic font, rather than only Latin literals.
String extractPdfReportText(Uint8List bytes) {
  final source = latin1.decode(bytes);
  final objects = <int, String>{
    for (final object in RegExp(
      r'(\d+) 0 obj\b(.*?)endobj',
      dotAll: true,
    ).allMatches(source))
      int.parse(object.group(1)!): object.group(2)!,
  };
  final streams = <int, String>{};
  for (final object in objects.entries) {
    final stream = RegExp(r'stream\r?\n').firstMatch(object.value);
    if (stream == null) continue;
    final dictionary = object.value.substring(0, stream.start);
    final length = RegExp(r'/Length\s+(\d+)').firstMatch(dictionary);
    if (length == null) continue;
    final data = latin1.encode(
      object.value.substring(
        stream.end,
        stream.end + int.parse(length.group(1)!),
      ),
    );
    streams[object.key] = latin1.decode(
      dictionary.contains('/FlateDecode') ? zlib.decode(data) : data,
    );
  }
  final fontMaps = <int, Map<int, int>>{};
  for (final object in objects.entries) {
    final unicode = RegExp(r'/ToUnicode\s+(\d+) 0 R').firstMatch(object.value);
    if (unicode == null) continue;
    final cmap = streams[int.parse(unicode.group(1)!)]!;
    final entries = cmap.split('beginbfchar').last.split('endbfchar').first;
    fontMaps[object.key] = {
      for (final entry in RegExp(
        r'<([0-9A-Fa-f]+)>\s*<([0-9A-Fa-f]+)>',
      ).allMatches(entries))
        int.parse(entry.group(1)!, radix: 16): int.parse(
          entry.group(2)!,
          radix: 16,
        ),
    };
  }
  final fonts = <String, Map<int, int>>{
    for (final font in RegExp(r'/(F\w+)\s+(\d+) 0 R').allMatches(source))
      font.group(1)!: fontMaps[int.parse(font.group(2)!)] ?? {},
  };
  final text = StringBuffer();
  for (final content in streams.values) {
    for (final block in RegExp(
      r'\bBT\b(.*?)\bET\b',
      dotAll: true,
    ).allMatches(content)) {
      Map<int, int> cmap = {};
      for (final token in RegExp(
        r'/(F\w+)\s+[\d.]+\s+Tf|<([0-9A-Fa-f]+)>|\(((?:\\.|[^\\)])*)\)',
      ).allMatches(block.group(1)!)) {
        if (token.group(1) != null) {
          cmap = fonts[token.group(1)] ?? {};
          continue;
        }
        final hex = token.group(2);
        if (hex != null) {
          for (var i = 0; i < hex.length; i += 4) {
            final cid = int.parse(hex.substring(i, i + 4), radix: 16);
            text.writeCharCode(cmap[cid] ?? cid);
          }
          text.write(' ');
          continue;
        }
        final value = token.group(3)!.replaceAllMapped(
          RegExp(r'\\([0-7]{1,3}|.)'),
          (escape) {
            final escaped = escape.group(1)!;
            return RegExp(r'^[0-7]+$').hasMatch(escaped)
                ? String.fromCharCode(int.parse(escaped, radix: 8))
                : switch (escaped) {
                    'n' => '\n',
                    'r' => '\r',
                    't' => '\t',
                    _ => escaped,
                  };
          },
        );
        text
          ..write(value)
          ..write(' ');
      }
    }
  }
  return text.toString().replaceAll(RegExp(r'\s+'), ' ');
}
