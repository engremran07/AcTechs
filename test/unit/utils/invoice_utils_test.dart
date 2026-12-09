import 'package:ac_techs/core/utils/invoice_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InvoiceUtils.normalize', () {
    test('trims input and removes supported INV prefixes', () {
      expect(InvoiceUtils.normalize('  INV- 001  '), '001');
      expect(InvoiceUtils.normalize('INV 002'), '002');
      expect(InvoiceUtils.normalize(' inv-003 '), '003');
    });

    test('preserves unprefixed invoice spelling and handles empty input', () {
      expect(InvoiceUtils.normalize(' AbC-004 '), 'AbC-004');
      expect(InvoiceUtils.normalize('  '), '');
    });
  });

  group('InvoiceUtils.normalizeWithCompanyPrefix', () {
    test('removes delimited company prefixes without changing the invoice', () {
      expect(
        InvoiceUtils.normalizeWithCompanyPrefix(
          'INV-COMP-001',
          companyPrefix: ' comp ',
        ),
        '001',
      );
      expect(
        InvoiceUtils.normalizeWithCompanyPrefix(
          'COMP/002',
          companyPrefix: 'COMP',
        ),
        '002',
      );
      expect(
        InvoiceUtils.normalizeWithCompanyPrefix(
          'COMP 003',
          companyPrefix: 'COMP',
        ),
        '003',
      );
    });

    test('handles an undelimited numeric suffix and empty prefix', () {
      expect(
        InvoiceUtils.normalizeWithCompanyPrefix(
          'COMP004',
          companyPrefix: 'comp',
        ),
        '004',
      );
      expect(
        InvoiceUtils.normalizeWithCompanyPrefix('COMPX', companyPrefix: 'COMP'),
        'COMPX',
      );
      expect(
        InvoiceUtils.normalizeWithCompanyPrefix('INV-005', companyPrefix: ' '),
        '005',
      );
    });
  });

  group('invoice identifiers', () {
    test('normalizes company and invoice in shared-install group keys', () {
      expect(
        InvoiceUtils.sharedInstallGroupKey(
          companyId: ' Company-A ',
          invoiceNumber: 'INV- ABC-1 ',
        ),
        'company-a-abc-1',
      );
      expect(
        InvoiceUtils.sharedInstallGroupKey(companyId: ' ', invoiceNumber: ''),
        'no-company',
      );
      expect(
        InvoiceUtils.sharedInstallGroupKey(
          companyId: 'company-a',
          invoiceNumber: '',
        ),
        'company-a',
      );
    });

    test('creates normalized claim IDs and handles empty invoices', () {
      expect(InvoiceUtils.invoiceClaimDocumentId(' INV- ABC-1 '), 'abc-1');
      expect(InvoiceUtils.invoiceClaimDocumentId('  '), 'unknown_invoice');
    });
  });
}
