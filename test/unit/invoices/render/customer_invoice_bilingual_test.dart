import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:ac_techs/core/models/invoice_model.dart';
import 'package:ac_techs/features/invoices/services/invoice_labels.dart';
import 'package:ac_techs/features/invoices/services/invoice_layout_model.dart';
import 'package:ac_techs/features/invoices/services/invoice_pdf_builder.dart';

import 'render_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'all print labels include English and Arabic in every legacy preference',
    () {
      for (final language in InvoiceLanguage.values) {
        for (final key in InvoiceLabel.values) {
          final lines = InvoiceLabels.lines(key, language);
          expect(lines.first, InvoiceLabels.english(key));
          expect(lines.first, isNotEmpty);
          expect(lines.last, contains(InvoiceLabels.arabic(key)));
          expect(InvoiceLabels.arabic(key), isNotEmpty);
        }
      }
    },
  );

  test(
    'bilingual builder paragraphs and Western digits survive PDF layout',
    () {
      final model = InvoiceLayoutModel.from(
        testInvoice(),
        testSeller.copyWith(
          termsEn: 'Pay within ١٤ days\nKeep this invoice',
          termsAr: 'الدفع خلال ١٤ يوماً\nاحتفظ بهذه الفاتورة',
          footerEn: 'Thank you\nContact ۱۲۳',
          footerAr: 'شكراً لكم\nاتصل ١٢٣',
        ),
      );
      expect(model.termsEn, 'Pay within 14 days\nKeep this invoice');
      expect(model.termsAr, 'الدفع خلال 14 يوماً\nاحتفظ بهذه الفاتورة');
      expect(model.footerEn, 'Thank you\nContact 123');
      expect(model.footerAr, 'شكراً لكم\nاتصل 123');
    },
  );

  for (final vat in [true, false]) {
    test(
      'same ${vat ? "VAT" : "non-VAT"} layout carries both header/footer languages',
      () {
        final invoice = testInvoice(
          kind: vat ? InvoiceKind.simplifiedInvoice : InvoiceKind.nonVatInvoice,
          vatMode: vat ? 'vat' : 'nonVat',
        );
        final layout = InvoiceLayoutModel.from(invoice, testSeller);
        expect(layout.sellerNameEn, testSeller.sellerNameEn);
        expect(layout.sellerNameAr, testSeller.sellerNameAr);
        expect(layout.sellerAddressEn, contains(testSeller.streetEn));
        expect(layout.sellerAddressAr, contains(testSeller.streetAr));
        expect(layout.termsEn, testSeller.termsEn);
        expect(layout.termsAr, testSeller.termsAr);
        expect(layout.footerEn, testSeller.footerEn);
        expect(layout.footerAr, testSeller.footerAr);
        expect(layout.bankName, testSeller.bankName);
        expect(layout.iban, testSeller.iban);
        expect(layout.lines.first.description, isNotEmpty);
        expect(layout.lines.first.descriptionAr, isNotEmpty);
        expect(layout.hasVatSection, vat);
        expect(layout.hasVatColumn, vat);
        expect(layout.showSellerVat, vat);
        if (!vat) {
          expect(layout.hasQr, isFalse);
          expect(layout.sellerVat, isEmpty);
          expect(layout.vatRows, isEmpty);
        }
      },
    );

    test(
      'one PDF builds with bilingual profile without choosing a language (${vat ? "VAT" : "non-VAT"})',
      () async {
        final bytes = await InvoicePdfBuilder.build(
          invoice: testInvoice(
            kind: vat
                ? InvoiceKind.simplifiedInvoice
                : InvoiceKind.nonVatInvoice,
            vatMode: vat ? 'vat' : 'nonVat',
          ),
          seller: testSeller.copyWith(
            footerEn: 'Thank you\nKeep this invoice',
            footerAr: 'شكراً لكم\nاحتفظ بهذه الفاتورة',
            termsEn: 'Payment within 14 days\nContact us for assistance',
            termsAr: 'الدفع خلال 14 يوماً\nتواصل معنا للمساعدة',
          ),
          branding: testBranding,
          fontBytes: File('assets/fonts/NotoNaskhArabic.ttf').readAsBytesSync(),
        );
        expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
        expect(bytes.length, greaterThan(2000));
      },
    );
  }
}
