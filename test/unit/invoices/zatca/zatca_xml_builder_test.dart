import 'package:ac_techs/core/models/invoice_line.dart';
import 'package:ac_techs/core/models/invoice_model.dart';
import 'package:ac_techs/core/models/invoice_profile.dart';
import 'package:ac_techs/features/invoices/domain/invoice_math.dart';
import 'package:ac_techs/features/invoices/domain/zatca_hash_chain.dart';
import 'package:ac_techs/features/invoices/domain/zatca_phase2_adapter.dart';
import 'package:ac_techs/features/invoices/domain/zatca_xml_builder.dart';
import 'package:flutter_test/flutter_test.dart';

const _seller = InvoiceProfile(
  sellerNameEn: 'Cool & Co <AC>',
  sellerNameAr: 'شركة التبريد',
  vatNumber: '300000000000003',
  vatRegistered: true,
  crNumber: '1010101010',
  streetAr: 'شارع الملك',
  streetEn: 'King St',
  buildingNumber: '1234',
  districtEn: 'Olaya',
  cityEn: 'Riyadh',
  postalCode: '12211',
);

InvoiceXmlInput _input({
  InvoiceKind kind = InvoiceKind.taxInvoice,
  List<InvoiceLine>? lines,
  String vatMode = 'vat',
  String customerVat = '399999999900003',
  String referenceInvoiceNumber = '',
  String referenceReason = '',
}) {
  final l =
      lines ??
      const [
        InvoiceLine(
          description: 'Split AC "install" & test',
          quantity: 2,
          unitPrice: 100,
          discount: 20,
        ),
        InvoiceLine(
          description: 'Export',
          quantity: 1,
          unitPrice: 50,
          vatCategory: 'Z',
          vatRate: 0,
          exemptionReason: 'Export of goods',
        ),
      ];
  final totals = InvoiceMath.compute(l, vat: true);
  return InvoiceXmlInput(
    invoice: InvoiceModel(
      number: 'INV-2026-000007',
      kind: kind,
      vatMode: vatMode,
      lines: l,
      paymentMethod: 'bank',
      referenceInvoiceId: 'orig-id',
      referenceReason: referenceReason,
    ),
    seller: _seller,
    totals: totals,
    uuid: '8e6000cf-1a98-4174-b3e7-b5d5954bc10d',
    icv: 7,
    previousHash: ZatcaHashChain.firstInvoiceSeed,
    qrBase64: 'QVJBQg==',
    issueDateTime: DateTime(2026, 12, 8, 3, 4, 5),
    customerName: 'Client',
    customerNameAr: 'عميل ٣',
    customerVat: customerVat,
    customerAddress: 'Jeddah',
    referenceInvoiceNumber: referenceInvoiceNumber,
  );
}

/// Minimal well-formedness check: one root, balanced and properly nested tags,
/// no stray `&`/`<` in text.
void expectWellFormed(String xml) {
  final tag = RegExp(
    r'<(/?)([A-Za-z_][\w:.-]*)((?:\s+[\w:.-]+="[^"<]*")*)\s*(/?)>',
  );
  final stack = <String>[];
  var cursor = xml.indexOf('?>') + 2;
  var roots = 0;
  for (final m in tag.allMatches(xml, cursor)) {
    final between = xml.substring(cursor, m.start);
    expect(between.contains('<'), isFalse, reason: 'stray < near $between');
    expect(
      RegExp(r'&(?!(amp|lt|gt|quot|apos);)').hasMatch(between),
      isFalse,
      reason: 'unescaped & in $between',
    );
    cursor = m.end;
    if (m.group(1) == '/') {
      expect(stack, isNotEmpty);
      expect(stack.removeLast(), m.group(2));
    } else if (m.group(4) != '/') {
      if (stack.isEmpty) roots++;
      stack.add(m.group(2)!);
    }
  }
  expect(stack, isEmpty);
  expect(roots, 1);
}

void main() {
  group('ZatcaXmlBuilder', () {
    test('builds a well-formed standard tax invoice', () {
      final xml = ZatcaXmlBuilder.buildOrNull(_input())!;
      expectWellFormed(xml);
      expect(xml, startsWith('<?xml version="1.0" encoding="UTF-8"?>'));
      expect(xml, contains('<cbc:ProfileID>reporting:1.0</cbc:ProfileID>'));
      expect(xml, contains('<cbc:ID>INV-2026-000007</cbc:ID>'));
      expect(
        xml,
        contains('<cbc:UUID>8e6000cf-1a98-4174-b3e7-b5d5954bc10d</cbc:UUID>'),
      );
      expect(xml, contains('<cbc:IssueDate>2026-12-08</cbc:IssueDate>'));
      expect(xml, contains('<cbc:IssueTime>03:04:05</cbc:IssueTime>'));
      expect(
        xml,
        contains(
          '<cbc:InvoiceTypeCode name="0100000">388</cbc:InvoiceTypeCode>',
        ),
      );
      expect(
        xml,
        contains('<cbc:DocumentCurrencyCode>SAR</cbc:DocumentCurrencyCode>'),
      );
      expect(xml, contains('<cbc:UUID>7</cbc:UUID>'));
      expect(xml, contains(ZatcaHashChain.firstInvoiceSeed));
      expect(xml, contains('<cbc:ID>QR</cbc:ID>'));
      expect(xml, contains('<cbc:ID schemeID="CRN">1010101010</cbc:ID>'));
      expect(xml, contains('<cbc:CompanyID>300000000000003</cbc:CompanyID>'));
      expect(
        xml,
        contains('<cbc:RegistrationName>شركة التبريد</cbc:RegistrationName>'),
      );
      expect(xml, contains('<cbc:PaymentMeansCode>42</cbc:PaymentMeansCode>'));
      expect(xml, isNot(contains('BillingReference')));
    });

    test('escapes text and uses Western digits', () {
      final xml = ZatcaXmlBuilder.buildOrNull(_input())!;
      expect(xml, contains('Split AC &quot;install&quot; &amp; test'));
      expect(
        xml,
        contains('<cbc:RegistrationName>عميل 3</cbc:RegistrationName>'),
      );
      expect(RegExp('[\u0660-\u0669\u06F0-\u06F9]').hasMatch(xml), isFalse);
    });

    test('drops characters illegal in XML 1.0', () {
      final xml = ZatcaXmlBuilder.buildOrNull(
        _input(
          lines: const [InvoiceLine(description: 'a\u0001b', unitPrice: 1)],
        ),
      )!;
      expect(xml, contains('<cbc:Name>ab</cbc:Name>'));
      expectWellFormed(xml);
    });

    test('writes totals, tax subtotals and document allowances', () {
      final xml = ZatcaXmlBuilder.buildOrNull(_input())!;
      // 200 - 20 + 50 = 230 taxable, VAT 27
      expect(
        xml,
        contains(
          '<cbc:LineExtensionAmount currencyID="SAR">250.00</cbc:LineExtensionAmount>',
        ),
      );
      expect(
        xml,
        contains(
          '<cbc:AllowanceTotalAmount currencyID="SAR">20.00</cbc:AllowanceTotalAmount>',
        ),
      );
      expect(
        xml,
        contains(
          '<cbc:TaxExclusiveAmount currencyID="SAR">230.00</cbc:TaxExclusiveAmount>',
        ),
      );
      expect(
        xml,
        contains(
          '<cbc:TaxInclusiveAmount currencyID="SAR">257.00</cbc:TaxInclusiveAmount>',
        ),
      );
      expect(
        xml,
        contains(
          '<cbc:PayableAmount currencyID="SAR">257.00</cbc:PayableAmount>',
        ),
      );
      expect(
        xml,
        contains(
          '<cbc:TaxableAmount currencyID="SAR">180.00</cbc:TaxableAmount>',
        ),
      );
      expect(
        xml,
        contains(
          '<cbc:TaxableAmount currencyID="SAR">50.00</cbc:TaxableAmount>',
        ),
      );
      expect(xml, contains('<cbc:Percent>15.00</cbc:Percent>'));
      expect(
        xml,
        contains(
          '<cbc:TaxExemptionReason>Export of goods</cbc:TaxExemptionReason>',
        ),
      );
      expect(RegExp('<cac:AllowanceCharge>').allMatches(xml), hasLength(1));
      expect(RegExp('<cac:InvoiceLine>').allMatches(xml), hasLength(2));
    });

    test('omits document allowance when there are no discounts', () {
      final xml = ZatcaXmlBuilder.buildOrNull(
        _input(lines: const [InvoiceLine(description: 'a', unitPrice: 10)]),
      )!;
      expect(xml, isNot(contains('AllowanceCharge>')));
    });

    test('simplified invoice uses subtype 0200000', () {
      final xml = ZatcaXmlBuilder.buildOrNull(
        _input(kind: InvoiceKind.simplifiedInvoice, customerVat: ''),
      )!;
      expect(xml, contains('name="0200000">388<'));
      expect(xml, isNot(contains('399999999900003')));
    });

    test('credit note carries BillingReference and type 381', () {
      final xml = ZatcaXmlBuilder.buildOrNull(
        _input(
          kind: InvoiceKind.creditNote,
          referenceInvoiceNumber: 'INV-2026-000003',
          referenceReason: 'Returned unit',
        ),
      )!;
      expectWellFormed(xml);
      expect(xml, contains('>381</cbc:InvoiceTypeCode>'));
      expect(
        xml,
        contains(
          '<cac:BillingReference>\n    <cac:InvoiceDocumentReference>\n'
          '      <cbc:ID>INV-2026-000003</cbc:ID>',
        ),
      );
      expect(
        xml,
        contains('<cbc:InstructionNote>Returned unit</cbc:InstructionNote>'),
      );
    });

    test('debit note is 383 and falls back to the reference id', () {
      final xml = ZatcaXmlBuilder.buildOrNull(
        _input(kind: InvoiceKind.debitNote),
      )!;
      expect(xml, contains('>383</cbc:InvoiceTypeCode>'));
      expect(xml, contains('<cbc:ID>orig-id</cbc:ID>'));
    });

    test('returns null for non-VAT documents', () {
      expect(
        ZatcaXmlBuilder.buildOrNull(_input(kind: InvoiceKind.nonVatInvoice)),
        isNull,
      );
      expect(
        ZatcaXmlBuilder.buildOrNull(_input(kind: InvoiceKind.cashReceipt)),
        isNull,
      );
      expect(ZatcaXmlBuilder.buildOrNull(_input(vatMode: 'nonVat')), isNull);
    });

    test('output is deterministic and hashable', () {
      final a = ZatcaXmlBuilder.buildOrNull(_input())!;
      final b = ZatcaXmlBuilder.buildOrNull(_input())!;
      expect(a, b);
      final hash = ZatcaHashChain.hashInvoice(a);
      expect(hash, ZatcaHashChain.hashInvoice(b));
      expect(ZatcaHashChain.canonicalize(a), isNot(contains('QVJBQg==')));
    });
  });

  group('DisabledZatcaPhase2Adapter', () {
    test('is disabled and never reports success', () async {
      const adapter = DisabledZatcaPhase2Adapter();
      expect(adapter.isEnabled, isFalse);
      final result = await adapter.submit(_input());
      expect(result.outcome, ZatcaSubmitOutcome.notEnabled);
      expect(result.isSuccess, isFalse);
      expect(result.message, contains('not'));
    });
  });
}
