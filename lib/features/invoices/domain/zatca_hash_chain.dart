import 'dart:convert';

import 'package:ac_techs/core/utils/sha256.dart';

/// Invoice counter (ICV) and previous-invoice-hash (PIH) chain helpers.
///
/// IMPORTANT: [hashInvoice] uses a SIMPLIFIED canonicalization. It is NOT the
/// W3C Canonical XML 1.1 (C14N11) transform required by ZATCA, so the value is
/// NOT valid for ZATCA clearance/reporting. It only provides a deterministic,
/// tamper-evident chain between the documents this app issues (Phase 1 level).
class ZatcaHashChain {
  ZatcaHashChain._();

  /// PIH of the very first invoice (Base64 of the hex SHA-256 of "0"), from
  /// SOLO_CONTRACT section 7.1.
  static const String firstInvoiceSeed =
      'NWZlY2ViNjZmZmM4NmYzOGQ5NTI3ODZjNmQ2OTZjNzljMmRiYzIzOWRkNGU5MWI0NjcyOWQ3M2EyN2ZiNTdlOQ==';

  static final RegExp _extensions = RegExp(
    r'<ext:UBLExtensions\b[\s\S]*?</ext:UBLExtensions>',
  );
  static final RegExp _signature = RegExp(
    r'<cac:Signature\b[\s\S]*?</cac:Signature>',
  );
  static final RegExp _qrReference = RegExp(
    r'<cac:AdditionalDocumentReference>(?:(?!</cac:AdditionalDocumentReference>)[\s\S])*?'
    r'<cbc:ID>QR</cbc:ID>[\s\S]*?</cac:AdditionalDocumentReference>',
  );

  /// The previous hash to embed in the next document: [lastHash] when present,
  /// otherwise [firstInvoiceSeed].
  static String previousHashFor(String lastHash) =>
      lastHash.isEmpty ? firstInvoiceSeed : lastHash;

  /// Reduces [xml] to the text that is hashed (simplified canonicalization):
  /// removes `ext:UBLExtensions`, the QR `cac:AdditionalDocumentReference` and
  /// `cac:Signature`, converts CRLF/CR to LF and trims the result.
  static String canonicalize(String xml) {
    return xml
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .replaceAll(_extensions, '')
        .replaceAll(_qrReference, '')
        .replaceAll(_signature, '')
        .trim();
  }

  /// Base64 SHA-256 of the UTF-8 bytes of [canonicalize]`(xml)`.
  static String hashInvoice(String xml) =>
      base64Encode(Sha256.convert(utf8.encode(canonicalize(xml))));

  /// The counter value after [current].
  static int nextIcv(int current) {
    if (current < 0) throw ArgumentError.value(current, 'current');
    return current + 1;
  }
}
