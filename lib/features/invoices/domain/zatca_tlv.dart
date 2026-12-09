import 'dart:convert';
import 'dart:typed_data';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/features/invoices/domain/invoice_math.dart';

/// ZATCA Phase 1 QR payload: a TLV (tag, length, value) byte string, Base64
/// encoded. Tags 1-5: seller name, VAT number, timestamp, total with VAT,
/// VAT amount. Tags 6-9 (Phase 2 hash/signature/key) are not produced.
class ZatcaTlv {
  ZatcaTlv._();

  /// A TLV length is one byte, so a value may hold at most 255 UTF-8 bytes.
  static const int maxValueBytes = 255;

  /// Encodes tag/value pairs in the iteration order of [fields]. A value longer
  /// than [maxValueBytes] UTF-8 bytes throws; values are never truncated.
  static Uint8List encode(Map<int, String> fields) {
    final out = BytesBuilder();
    fields.forEach((tag, value) {
      final bytes = utf8.encode(value);
      if (tag < 1 || tag > 255 || bytes.length > maxValueBytes) {
        throw InvoiceException.saveFailed();
      }
      out
        ..addByte(tag)
        ..addByte(bytes.length)
        ..add(bytes);
    });
    return out.toBytes();
  }

  /// Phase 1 QR (tags 1-5) as Base64. [timestampUtc] is formatted
  /// `yyyy-MM-ddTHH:mm:ssZ` in UTC; amounts use 2 dp with Western digits.
  static String buildQrBase64({
    required String sellerName,
    required String vatNumber,
    required DateTime timestampUtc,
    required double total,
    required double vatAmount,
  }) {
    return base64Encode(
      encode(<int, String>{
        1: sellerName,
        2: vatNumber,
        3: formatTimestamp(timestampUtc),
        4: formatAmount(total),
        5: formatAmount(vatAmount),
      }),
    );
  }

  /// Decodes a Base64 TLV payload into tag -> UTF-8 text. Throws
  /// [InvoiceException] for malformed input.
  static Map<int, String> decode(String base64Text) {
    try {
      final bytes = base64Decode(base64Text);
      final result = <int, String>{};
      var i = 0;
      while (i < bytes.length) {
        if (i + 2 > bytes.length) throw const FormatException('truncated');
        final tag = bytes[i];
        final length = bytes[i + 1];
        i += 2;
        if (i + length > bytes.length) {
          throw const FormatException('truncated');
        }
        result[tag] = utf8.decode(bytes.sublist(i, i + length));
        i += length;
      }
      return result;
    } on FormatException {
      throw InvoiceException.loadFailed();
    }
  }

  /// `yyyy-MM-ddTHH:mm:ssZ` for [value] converted to UTC.
  static String formatTimestamp(DateTime value) {
    final u = value.toUtc();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${u.year.toString().padLeft(4, '0')}-${two(u.month)}-${two(u.day)}'
        'T${two(u.hour)}:${two(u.minute)}:${two(u.second)}Z';
  }

  /// 2-dp amount with Western digits and no grouping.
  static String formatAmount(double value) =>
      InvoiceMath.round2(value).toStringAsFixed(2);
}
