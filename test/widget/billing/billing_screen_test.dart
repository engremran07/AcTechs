import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/invoice_line.dart';
import 'package:ac_techs/core/models/invoice_model.dart';
import 'package:ac_techs/features/invoices/data/invoice_repository.dart';
import 'package:ac_techs/features/invoices/presentation/billing/billing_screen.dart';
import 'package:ac_techs/features/invoices/providers/invoice_providers.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

import '../../helpers/pump_app.dart';

InvoiceModel _issuedInvoice() => InvoiceModel(
  id: 'i1',
  number: 'INV-2026-000001',
  kind: InvoiceKind.taxInvoice,
  status: InvoiceStatus.issued,
  linkedJobId: 'job-1',
  linkedCompanyInvoiceNumber: 'SOURCE-1',
  customerName: 'Acme Trading',
  lines: const [
    InvoiceLine(
      description: 'Extra pipes',
      descriptionAr: 'أنابيب إضافية',
      unitPrice: 200,
    ),
  ],
  subtotal: 200,
  taxableAmount: 200,
  vatAmount: 30,
  total: 230,
  issueDate: DateTime(2026, 5, 10),
  createdAt: DateTime(2026, 5, 10),
);

InvoiceModel _draftReceipt() => InvoiceModel(
  id: 'i2',
  kind: InvoiceKind.cashReceipt,
  vatMode: 'nonVat',
  lines: const [InvoiceLine(description: 'Payment', unitPrice: 50)],
  subtotal: 50,
  taxableAmount: 50,
  total: 50,
  createdAt: DateTime(2026, 5, 11),
);

InvoiceModel _customerDraft() => _issuedInvoice().copyWith(
  status: InvoiceStatus.draft,
  number: '',
  amountPaid: 0,
);

class _ActionInvoiceRepository extends InvoiceRepository {
  _ActionInvoiceRepository(this.invoice)
    : super(OwnerPaths(FakeFirebaseFirestore(), 'owner-1'));

  final InvoiceModel invoice;
  double? amountPaid;

  @override
  Future<InvoiceModel> setPaymentAmount(String id, double amount) async {
    amountPaid = amount;
    return invoice.copyWith(amountPaid: amount);
  }
}

void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  testWidgets('renders recent documents with status and totals', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const BillingScreen(),
      overrides: [
        recentInvoicesProvider.overrideWith(
          (ref) => Stream.value([_issuedInvoice(), _draftReceipt()]),
        ),
      ],
    );
    await tester.pump();

    expect(find.text('INV-2026-000001'), findsOneWidget);
    expect(find.text('SAR 230.00'), findsOneWidget);
    expect(find.text('SAR 50.00'), findsOneWidget);
    expect(find.text(l10n.billingStatusIssued), findsWidgets);
    // The draft tile shows the walk-in buyer inside its "customer • date" line.
    expect(find.textContaining(l10n.billingWalkInCustomer), findsOneWidget);
  });

  testWidgets('shows the empty state', (tester) async {
    await pumpApp(
      tester,
      const BillingScreen(),
      overrides: [
        recentInvoicesProvider.overrideWith(
          (ref) => Stream.value(const <InvoiceModel>[]),
        ),
      ],
    );
    await tester.pump();

    expect(find.text(l10n.billingEmptyTitle), findsOneWidget);
    expect(find.text(l10n.customerInvoiceExtraServicesHint), findsOneWidget);
    expect(find.text(l10n.customerInvoiceCreate), findsOneWidget);
    expect(find.text(l10n.customerInvoiceDesign), findsNothing);
  });

  testWidgets('create action stays above the floating shell bar', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const BillingScreen(),
      surfaceSize: const Size(390, 844),
      bottomInset: 120,
      overrides: [
        recentInvoicesProvider.overrideWith(
          (ref) => Stream.value(const <InvoiceModel>[]),
        ),
      ],
    );
    await tester.pumpAndSettle();

    final action = find.text(l10n.customerInvoiceCreate);
    final rect = tester.getRect(action);
    expect(rect.bottom, lessThanOrEqualTo(844 - 120));
    expect(action.hitTestable(), findsOneWidget);

    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(find.text('route:/billing/new'), findsOneWidget);
  });

  testWidgets('shows the error card with retry', (tester) async {
    await pumpApp(
      tester,
      const BillingScreen(),
      overrides: [
        recentInvoicesProvider.overrideWith(
          (ref) =>
              Stream<List<InvoiceModel>>.error(InvoiceException.loadFailed()),
        ),
      ],
    );
    await tester.pump();

    expect(
      find.text(InvoiceException.loadFailed().message('en')),
      findsOneWidget,
    );
    expect(find.text(l10n.tryAgain), findsOneWidget);
  });

  testWidgets('filters by kind', (tester) async {
    await pumpApp(
      tester,
      const BillingScreen(),
      overrides: [
        recentInvoicesProvider.overrideWith(
          (ref) => Stream.value([_issuedInvoice(), _draftReceipt()]),
        ),
      ],
    );
    await tester.pump();

    await tester.ensureVisible(
      find.widgetWithText(ChoiceChip, l10n.billingKindCashReceipt),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(ChoiceChip, l10n.billingKindCashReceipt),
    );
    await tester.pump();

    expect(find.text('INV-2026-000001'), findsNothing);
    expect(find.text('SAR 50.00'), findsOneWidget);
  });

  testWidgets(
    'create invoice opens the job-linked VAT/non-VAT editor directly',
    (tester) async {
      await pumpApp(
        tester,
        const BillingScreen(),
        overrides: [
          recentInvoicesProvider.overrideWith(
            (ref) => Stream.value(const <InvoiceModel>[]),
          ),
        ],
      );
      await tester.pump();

      expect(find.byType(FloatingActionButton), findsNothing);
      expect(
        find.widgetWithText(ListTile, l10n.billingKindCashReceipt),
        findsNothing,
      );
      expect(
        find.widgetWithText(ListTile, l10n.billingKindCreditNote),
        findsNothing,
      );
      expect(
        find.widgetWithText(ListTile, l10n.billingKindDebitNote),
        findsNothing,
      );
      await tester.tap(find.text(l10n.customerInvoiceCreate));
      await tester.pumpAndSettle();

      // Job selection and VAT/non-VAT choice belong to the editor, not an
      // unlinked document-kind popup on the billing landing screen.
      expect(find.text('route:/billing/new'), findsOneWidget);
    },
  );

  testWidgets('tapping a document opens its detail route', (tester) async {
    await pumpApp(
      tester,
      const BillingScreen(),
      overrides: [
        recentInvoicesProvider.overrideWith(
          (ref) => Stream.value([_issuedInvoice()]),
        ),
      ],
    );
    await tester.pump();

    await tester.tap(find.text('INV-2026-000001'));
    await tester.pumpAndSettle();

    expect(find.text('route:/billing/i1'), findsOneWidget);
  });

  testWidgets('long-press exposes payment actions and saves partial amount', (
    tester,
  ) async {
    final invoice = _issuedInvoice();
    final repository = _ActionInvoiceRepository(invoice);
    await pumpApp(
      tester,
      const BillingScreen(),
      overrides: [
        recentInvoicesProvider.overrideWith((ref) => Stream.value([invoice])),
        invoiceRepositoryProvider.overrideWithValue(repository),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip(l10n.customerInvoiceActions), findsOneWidget);
    await tester.longPress(find.text('INV-2026-000001'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.customerInvoiceMarkPaid), findsOneWidget);
    expect(find.text(l10n.customerInvoiceMarkUnpaid), findsOneWidget);
    expect(find.text(l10n.customerInvoiceSetPartial), findsOneWidget);
    expect(find.text(l10n.customerInvoiceBadDebt), findsOneWidget);
    expect(find.text(l10n.customerInvoicePaymentNoHistory), findsOneWidget);

    await tester.tap(find.text(l10n.customerInvoiceSetPartial));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '100');
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();
    expect(repository.amountPaid, 100);
  });

  testWidgets('draft actions open the editor directly into job selection', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const BillingScreen(),
      overrides: [
        recentInvoicesProvider.overrideWith(
          (ref) => Stream.value([_customerDraft()]),
        ),
      ],
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(l10n.customerInvoiceActions));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.customerInvoiceLinkJob));
    await tester.pumpAndSettle();

    expect(find.textContaining('route:/billing/new?'), findsOneWidget);
    expect(find.textContaining('linkJob=true'), findsOneWidget);
    expect(find.textContaining('draft=i1'), findsOneWidget);
  });
}
