import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/invoice_line.dart';
import 'package:ac_techs/core/models/invoice_model.dart';
import 'package:ac_techs/core/models/invoice_profile.dart';
import 'package:ac_techs/features/invoices/domain/zatca_tlv.dart';
import 'package:ac_techs/features/invoices/presentation/billing/invoice_view_screen.dart';
import 'package:ac_techs/features/invoices/providers/invoice_providers.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

import '../../helpers/pump_app.dart';

const _profile = InvoiceProfile(
  sellerNameEn: 'AC Techs',
  sellerNameAr: 'شركة التكييف',
  vatRegistered: true,
  vatNumber: '300000000000003',
  phone: '+966500000001',
);

InvoiceModel _issuedVatInvoice() => InvoiceModel(
  id: 'i1',
  number: 'INV-2026-000001',
  kind: InvoiceKind.taxInvoice,
  status: InvoiceStatus.issued,
  issueDate: DateTime(2026, 5, 10),
  customerName: 'Acme Trading',
  customerVat: '300000000000013',
  lines: const [
    InvoiceLine(description: 'AC install', quantity: 2, unitPrice: 100),
  ],
  subtotal: 200,
  taxableAmount: 200,
  vatAmount: 30,
  total: 230,
  amountPaid: 100,
  uuid: 'uuid-1',
  icv: 1,
  qrBase64: ZatcaTlv.buildQrBase64(
    sellerName: 'AC Techs',
    vatNumber: '300000000000003',
    timestampUtc: DateTime.utc(2026, 5, 10, 9),
    total: 230,
    vatAmount: 30,
  ),
);

void main() {
  late AppLocalizations l10n;

  Finder actionWithLabel(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is OutlinedButton ||
          widget is FilledButton ||
          widget is TextButton ||
          widget is ElevatedButton,
    ),
  );

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  Future<void> pumpView(
    WidgetTester tester, {
    InvoiceModel? invoice,
    Object? error,
  }) async {
    await pumpApp(
      tester,
      const InvoiceViewScreen(invoiceId: 'i1'),
      surfaceSize: const Size(900, 2400),
      overrides: [
        invoiceByIdProvider.overrideWith(
          (ref, id) => error != null
              ? Stream<InvoiceModel?>.error(error)
              : Stream.value(invoice),
        ),
        invoiceProfileProvider.overrideWith((ref) async => _profile),
      ],
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('renders the document with disclaimer, QR and share actions', (
    tester,
  ) async {
    await pumpView(tester, invoice: _issuedVatInvoice());

    expect(find.text('INV-2026-000001'), findsWidgets);
    expect(find.text('Acme Trading'), findsOneWidget);
    expect(find.text(l10n.billingDisclaimer), findsOneWidget);
    expect(find.text(l10n.billingQrTitle), findsOneWidget);
    expect(find.text(l10n.billingSharePdf), findsOneWidget);
    expect(find.text(l10n.billingShareImage), findsOneWidget);
    expect(find.text(l10n.billingPreviewInvoice), findsOneWidget);
    expect(find.text(l10n.customerInvoicePaymentPartial), findsOneWidget);
    expect(actionWithLabel('Duplicate'), findsNothing);
    expect(actionWithLabel(l10n.billingKindCreditNote), findsNothing);
    // Line total and document total are both 230.00 for the single line.
    expect(find.text('SAR 230.00'), findsNWidgets(2));
    // Phase 1 output never claims clearance or reporting.
    expect(find.textContaining('cleared'), findsNothing);
    expect(find.textContaining('reported'), findsNothing);
  });

  testWidgets('shows the not-found state', (tester) async {
    await pumpView(tester, invoice: null);

    expect(find.text(l10n.billingNotFound), findsOneWidget);
  });

  testWidgets('renders Arabic-only invoice names right-to-left', (
    tester,
  ) async {
    await pumpView(
      tester,
      invoice: _issuedVatInvoice().copyWith(
        customerName: '',
        customerNameAr: 'شركة العميل',
      ),
    );

    expect(
      tester.widget<Text>(find.text('شركة التكييف')).textDirection,
      TextDirection.rtl,
    );
    expect(
      tester.widget<Text>(find.text('شركة العميل')).textDirection,
      TextDirection.rtl,
    );
  });

  testWidgets('shows the error card', (tester) async {
    await pumpView(tester, error: InvoiceException.loadFailed());

    expect(
      find.text(InvoiceException.loadFailed().message('en')),
      findsOneWidget,
    );
  });

  testWidgets('image preview fits pages and supports zoom and paging', (
    tester,
  ) async {
    final png = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADUlEQVR4nGP4z8AAAAMBAQDJ/pLvAAAAAElFTkSuQmCC',
    );
    await pumpApp(
      tester,
      InvoiceImagePreviewDialog(pages: Future.value([png, png])),
      surfaceSize: const Size(360, 640),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.billingPreviewInvoice), findsOneWidget);
    final dialogRect = tester.getRect(find.byType(Dialog));
    expect(dialogRect.top, greaterThanOrEqualTo(0));
    expect(dialogRect.bottom, lessThanOrEqualTo(640));
    final zoom = tester.widget<InteractiveViewer>(
      find.byType(InteractiveViewer),
    );
    expect(zoom.minScale, 1);
    expect(zoom.maxScale, greaterThan(zoom.minScale));

    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('invoice-preview-page-1')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'historical credit notes remain readable without creation actions',
    (tester) async {
      await pumpView(
        tester,
        invoice: _issuedVatInvoice().copyWith(
          kind: InvoiceKind.creditNote,
          referenceReason: 'Returned bracket',
        ),
      );
      expect(find.text(l10n.billingKindCreditNote), findsOneWidget);
      expect(find.textContaining('Returned bracket'), findsOneWidget);
      // The creation label and historical kind label share the same localized
      // text. Forbid an action, not the retained document heading.
      expect(actionWithLabel(l10n.billingKindCreditNote), findsNothing);
      expect(actionWithLabel('Duplicate'), findsNothing);
      expect(find.text(l10n.billingSharePdf), findsOneWidget);
    },
  );
}
