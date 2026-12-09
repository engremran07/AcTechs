import 'dart:convert';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/utils/sha256.dart';
import 'package:ac_techs/features/invoices/domain/vat_number_validator.dart';
import 'package:ac_techs/features/invoices/domain/zatca_hash_chain.dart';
import 'package:ac_techs/features/invoices/domain/zatca_tlv.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ZatcaTlv', () {
    final ts = DateTime.utc(2026, 12, 8, 3, 4, 5);

    test('round trips tags 1-5 with an Arabic seller', () {
      final qr = ZatcaTlv.buildQrBase64(
        sellerName: 'شركة التبريد المحدودة',
        vatNumber: '300000000000003',
        timestampUtc: ts,
        total: 115,
        vatAmount: 15,
      );
      final decoded = ZatcaTlv.decode(qr);
      expect(decoded, {
        1: 'شركة التبريد المحدودة',
        2: '300000000000003',
        3: '2026-12-08T03:04:05Z',
        4: '115.00',
        5: '15.00',
      });
    });

    test('converts timestamps to UTC and rounds amounts half-up', () {
      final qr = ZatcaTlv.buildQrBase64(
        sellerName: 'A',
        vatNumber: '300000000000003',
        timestampUtc: DateTime.parse('2026-12-08T03:04:05+03:00'),
        total: 1.005,
        vatAmount: 0.145,
      );
      final d = ZatcaTlv.decode(qr);
      expect(d[3], '2026-12-08T00:04:05Z');
      expect(d[4], '1.01');
      expect(d[5], '0.15');
    });

    test('encodes known bytes', () {
      expect(ZatcaTlv.encode({1: 'ab', 2: 'c'}), [1, 2, 97, 98, 2, 1, 99]);
    });

    test('guards 255 UTF-8 bytes, counting bytes not characters', () {
      expect(ZatcaTlv.encode({1: 'a' * 255}), hasLength(257));
      expect(
        () => ZatcaTlv.encode({1: 'a' * 256}),
        throwsA(isA<InvoiceException>()),
      );
      // 128 Arabic letters = 256 bytes.
      expect(
        () => ZatcaTlv.buildQrBase64(
          sellerName: 'ب' * 128,
          vatNumber: '300000000000003',
          timestampUtc: ts,
          total: 1,
          vatAmount: 0,
        ),
        throwsA(isA<InvoiceException>()),
      );
      expect(ZatcaTlv.encode({1: 'ب' * 127}), hasLength(256));
    });

    test('decode rejects malformed payloads', () {
      expect(
        () => ZatcaTlv.decode(base64Encode([1, 5, 97])),
        throwsA(isA<InvoiceException>()),
      );
      expect(() => ZatcaTlv.decode('###'), throwsA(isA<InvoiceException>()));
    });
  });

  group('VatNumberValidator', () {
    test('accepts 15 digits starting and ending with 3', () {
      expect(VatNumberValidator.isValid('300000000000003'), isTrue);
      expect(VatNumberValidator.isValid('310122393500003'), isTrue);
    });

    test('rejects wrong shape', () {
      expect(VatNumberValidator.isValid(''), isFalse);
      expect(VatNumberValidator.isValid('400000000000003'), isFalse);
      expect(VatNumberValidator.isValid('300000000000004'), isFalse);
      expect(VatNumberValidator.isValid('30000000000003'), isFalse);
      expect(VatNumberValidator.isValid('3000000000000003'), isFalse);
      expect(VatNumberValidator.isValid('3000000000000a3'), isFalse);
    });

    test('normalizes spaces, dashes and Eastern digits', () {
      expect(
        VatNumberValidator.normalize('٣٠٠ ٠٠٠-۰۰۰۰۰۰۰۰۳'),
        '300000000000003',
      );
      expect(VatNumberValidator.isValid('٣٠٠٠٠٠٠٠٠٠٠٠٠٠٣'), isTrue);
      expect(
        () => VatNumberValidator.requireValid('123'),
        throwsA(isA<InvoiceException>()),
      );
      expect(
        VatNumberValidator.requireValid(' 300000000000003 '),
        '300000000000003',
      );
    });
  });

  group('Sha256', () {
    test('matches FIPS vectors', () {
      expect(
        Sha256.hexOfString('abc'),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
      expect(
        Sha256.hexOfString(''),
        'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      );
      expect(
        Sha256.hexOfString(
          'abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq',
        ),
        '248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1',
      );
    });
  });

  group('ZatcaHashChain', () {
    test('seed is base64 of the hex SHA-256 of "0"', () {
      expect(
        ZatcaHashChain.firstInvoiceSeed,
        'NWZlY2ViNjZmZmM4NmYzOGQ5NTI3ODZjNmQ2OTZjNzljMmRiYzIzOWRkNGU5MWI0NjcyOWQ3M2EyN2ZiNTdlOQ==',
      );
      expect(
        utf8.decode(base64Decode(ZatcaHashChain.firstInvoiceSeed)),
        Sha256.hexOfString('0'),
      );
      expect(
        ZatcaHashChain.previousHashFor(''),
        ZatcaHashChain.firstInvoiceSeed,
      );
      expect(ZatcaHashChain.previousHashFor('abc'), 'abc');
    });

    const xml =
        '<Invoice>\r\n'
        '<ext:UBLExtensions><x>sig</x></ext:UBLExtensions>\r\n'
        '<cbc:ID>INV-1</cbc:ID>\r\n'
        '<cac:AdditionalDocumentReference><cbc:ID>ICV</cbc:ID>'
        '<cbc:UUID>1</cbc:UUID></cac:AdditionalDocumentReference>\r\n'
        '<cac:AdditionalDocumentReference><cbc:ID>QR</cbc:ID>'
        '<cac:Attachment>AAA</cac:Attachment></cac:AdditionalDocumentReference>\r\n'
        '<cac:Signature><cbc:ID>s</cbc:ID></cac:Signature>\r\n'
        '</Invoice>\r\n';

    test('is deterministic and base64 of 32 bytes', () {
      final a = ZatcaHashChain.hashInvoice(xml);
      expect(a, ZatcaHashChain.hashInvoice(xml));
      expect(base64Decode(a), hasLength(32));
    });

    test(
      'canonicalization strips signature/QR parts and normalizes newlines',
      () {
        final c = ZatcaHashChain.canonicalize(xml);
        expect(c.contains('UBLExtensions'), isFalse);
        expect(c.contains('<cbc:ID>QR</cbc:ID>'), isFalse);
        expect(c.contains('cac:Signature'), isFalse);
        expect(c.contains('\r'), isFalse);
        expect(c.contains('<cbc:ID>ICV</cbc:ID>'), isTrue);
      },
    );

    test('hash ignores QR and extensions but not content', () {
      final other = xml
          .replaceAll('AAA', 'BBB')
          .replaceAll('<x>sig</x>', '<x>other</x>')
          .replaceAll('\r\n', '\n');
      expect(
        ZatcaHashChain.hashInvoice(other),
        ZatcaHashChain.hashInvoice(xml),
      );
      expect(
        ZatcaHashChain.hashInvoice(xml.replaceAll('INV-1', 'INV-2')),
        isNot(ZatcaHashChain.hashInvoice(xml)),
      );
    });

    test('nextIcv increments', () {
      expect(ZatcaHashChain.nextIcv(0), 1);
      expect(ZatcaHashChain.nextIcv(41), 42);
      expect(() => ZatcaHashChain.nextIcv(-1), throwsArgumentError);
    });
  });
}
