import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/invoice_line.dart';
import 'package:ac_techs/core/models/invoice_model.dart';
import 'package:ac_techs/core/models/invoice_profile.dart';
import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/core/widgets/technician_picker.dart';
import 'package:ac_techs/features/invoices/data/invoice_repository.dart';
import 'package:ac_techs/features/invoices/presentation/billing/invoice_editor_screen.dart';
import 'package:ac_techs/features/invoices/providers/invoice_providers.dart';
import 'package:ac_techs/features/jobs/providers/job_providers.dart';
import 'package:ac_techs/features/settings/providers/settings_providers.dart';
import 'package:ac_techs/features/technicians/providers/technician_providers.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

import '../../helpers/pump_app.dart';

class _FakeInvoiceRepository extends InvoiceRepository {
  _FakeInvoiceRepository() : super(OwnerPaths(FakeFirebaseFirestore(), 'o1'));

  final List<InvoiceModel> drafts = [];
  int issueCalls = 0;
  bool failIssueOnce = false;

  @override
  Future<InvoiceModel> saveCustomerDraft(InvoiceModel draft) async {
    drafts.add(draft);
    return draft.copyWith(id: draft.id.isEmpty ? 'd1' : draft.id);
  }

  @override
  Future<InvoiceModel> issue(String invoiceId, {DateTime? now}) async {
    issueCalls++;
    if (failIssueOnce && issueCalls == 1) throw InvoiceException.saveFailed();
    return InvoiceModel(
      id: invoiceId,
      number: 'INV-2026-000001',
      status: InvoiceStatus.issued,
    );
  }
}

class _FakeJobQueryRepository extends JobQueryRepository {
  _FakeJobQueryRepository() : super(OwnerPaths(FakeFirebaseFirestore(), 'o1'));

  @override
  Future<JobPage> fetchPage(
    JobQuery q, {
    Object? cursor,
    int pageSize = 30,
  }) async => JobPage(jobs: [_job]);
}

const _profile = InvoiceProfile(
  sellerNameEn: 'Cooling Services',
  vatRegistered: true,
  vatNumber: '300000000000003',
);

final _job = JobModel(
  id: 'j1',
  invoiceNumber: 'ALF-123',
  clientName: 'Bilal Ahmed',
  clientContact: '+923001234567',
  customerCity: 'Rawalpindi',
  customerArea: 'Satellite Town',
  technicianName: 'Test technician',
  technicianPhone: '+923001111111',
  sourceDailyInvoiceId: 'ingested-1',
  date: DateTime(2026, 12, 10),
);
const _technician = TechnicianProfile(id: 'tech-1', name: 'Test issuer');

void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  Future<_FakeInvoiceRepository> pumpEditor(
    WidgetTester tester, {
    bool linked = true,
    InvoiceKind? kind,
    InvoiceProfile profile = _profile,
    InvoiceModel? original,
    bool selectJobOnOpen = false,
  }) async {
    final repository = _FakeInvoiceRepository();
    await pumpApp(
      tester,
      InvoiceEditorScreen(
        kind: kind,
        jobId: linked ? 'j1' : null,
        selectJobOnOpen: selectJobOnOpen,
        draftId: original?.id,
      ),
      surfaceSize: const Size(1000, 3600),
      overrides: [
        invoiceRepositoryProvider.overrideWithValue(repository),
        invoiceProfileProvider.overrideWith((ref) async => profile),
        jobDetailProvider.overrideWith((ref, id) => Stream.value(_job)),
        jobQueryRepositoryProvider.overrideWithValue(_FakeJobQueryRepository()),
        invoiceByIdProvider.overrideWith((ref, id) => Stream.value(original)),
        defaultPhoneCountryProvider.overrideWith((ref) async => 'PK'),
        techniciansProvider.overrideWith(
          (ref) => Stream.value(const [_technician]),
        ),
      ],
    );
    await tester.pumpAndSettle();
    return repository;
  }

  Future<void> fillLine(WidgetTester tester) async {
    await tester.enterText(
      find.widgetWithText(TextField, l10n.billingItemDescription),
      'Extra pipe',
    );
    await tester.enterText(
      find.widgetWithText(TextField, l10n.customerInvoiceDescriptionArabic),
      'أنبوب إضافي',
    );
    await tester.enterText(
      find.widgetWithText(TextField, l10n.billingItemQuantity),
      '2',
    );
    await tester.enterText(
      find.widgetWithText(TextField, l10n.billingItemUnitPrice),
      '100',
    );
    await tester.pump();
  }

  Future<void> selectIssuer(WidgetTester tester) async {
    await tester.tap(find.byType(TechnicianPicker));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_technician.displayName).last);
    await tester.pumpAndSettle();
  }

  testWidgets('creates a standalone invoice from manual customer details', (
    tester,
  ) async {
    final repository = await pumpEditor(tester, linked: false);
    expect(find.text(l10n.customerInvoiceJobOptionalHint), findsOneWidget);
    expect(find.text(l10n.billingItemDescription), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, l10n.billingCustomerNameLabel),
      'Walk-in customer',
    );
    await tester.enterText(
      find.widgetWithText(TextField, l10n.clientContact),
      '3001234567',
    );
    await tester.enterText(
      find.widgetWithText(TextField, l10n.customerInvoiceAddress),
      'Rawalpindi',
    );
    await fillLine(tester);
    await tester.tap(find.text(l10n.billingSaveDraft));
    await tester.pumpAndSettle();

    final draft = repository.drafts.single;
    expect(draft.linkedJobId, isEmpty);
    expect(draft.linkedCompanyInvoiceNumber, isEmpty);
    expect(draft.customerName, 'Walk-in customer');
    expect(draft.customerPhone, '+923001234567');
    expect(draft.customerAddress, 'Rawalpindi');
    expect(find.text('route:/billing/d1'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('rejects an invalid optional customer phone before saving', (
    tester,
  ) async {
    final repository = await pumpEditor(tester, linked: false);
    await tester.enterText(
      find.widgetWithText(TextField, l10n.billingCustomerNameLabel),
      'Walk-in customer',
    );
    await tester.enterText(
      find.widgetWithText(TextField, l10n.clientContact),
      '123',
    );
    await fillLine(tester);
    await tester.tap(find.text(l10n.billingSaveDraft));
    await tester.pumpAndSettle();

    expect(repository.drafts, isEmpty);
    expect(find.text(l10n.technicianPhoneInvalidPk), findsOneWidget);
  });

  testWidgets('selects an existing ingested job and prefills its customer', (
    tester,
  ) async {
    final repository = await pumpEditor(tester, linked: false);
    await tester.tap(find.text(l10n.customerInvoiceSelectJob));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Bilal Ahmed'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Job ref j1'), findsOneWidget);
    expect(find.textContaining('10/12/2026'), findsOneWidget);
    expect(find.textContaining('ALF-123'), findsOneWidget);
    expect(find.text('+923001234567'), findsOneWidget);
    expect(find.text('Satellite Town, Rawalpindi'), findsNWidgets(2));
    expect(find.textContaining('Test technician'), findsOneWidget);
    await fillLine(tester);
    await tester.tap(find.text(l10n.billingSaveDraft));
    await tester.pumpAndSettle();
    final draft = repository.drafts.single;
    expect(draft.linkedJobId, 'j1');
    expect(draft.linkedCompanyInvoiceNumber, 'ALF-123');
    expect(draft.customerName, 'Bilal Ahmed');
    expect(draft.customerPhone, '+923001234567');
    expect(draft.customerAddress, 'Satellite Town, Rawalpindi');
    expect(draft.lines.single.descriptionAr, 'أنبوب إضافي');
    expect(draft.language, 'ar');
    expect(find.text('route:/billing/d1'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('VAT consumer invoice uses existing exact VAT math', (
    tester,
  ) async {
    final repository = await pumpEditor(tester);
    await fillLine(tester);
    expect(find.text('SAR 30.00'), findsOneWidget);
    expect(find.text('SAR 230.00'), findsOneWidget);
    await selectIssuer(tester);
    await tester.tap(find.text(l10n.billingIssue));
    await tester.pumpAndSettle();
    expect(repository.drafts.single.kind, InvoiceKind.simplifiedInvoice);
    expect(repository.drafts.single.issuerTechnicianId, _technician.id);
    expect(repository.drafts.single.issuerTechnicianName, _technician.name);
    expect(repository.issueCalls, 1);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('non-VAT hides tax and persists zero line VAT', (tester) async {
    final repository = await pumpEditor(
      tester,
      kind: InvoiceKind.nonVatInvoice,
    );
    await fillLine(tester);
    expect(find.text(l10n.billingItemVatRate), findsNothing);
    expect(find.text('SAR 30.00'), findsNothing);
    await tester.tap(find.text(l10n.billingSaveDraft));
    await tester.pumpAndSettle();
    expect(repository.drafts.single.kind, InvoiceKind.nonVatInvoice);
    expect(repository.drafts.single.vatMode, 'nonVat');
    expect(repository.drafts.single.lines.single.vatRate, 0);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('bilingual extra-service presets stay bilingual in saved lines', (
    tester,
  ) async {
    final repository = await pumpEditor(tester);
    await tester.tap(find.text(l10n.brackets));
    await tester.enterText(
      find.widgetWithText(TextField, l10n.billingItemUnitPrice),
      '50',
    );
    await tester.tap(find.text(l10n.billingSaveDraft));
    await tester.pumpAndSettle();
    expect(repository.drafts.single.lines.single.description, 'AC brackets');
    expect(repository.drafts.single.lines.single.descriptionAr, 'حوامل المكيف');
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('VAT profile safeguard does not block saving a draft', (
    tester,
  ) async {
    await pumpEditor(
      tester,
      profile: const InvoiceProfile(),
      kind: InvoiceKind.simplifiedInvoice,
    );
    await fillLine(tester);
    expect(find.text(l10n.billingVatProfileBody), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, l10n.billingIssue),
          )
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, l10n.billingSaveDraft),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('failed issue retries the saved draft, not a second document', (
    tester,
  ) async {
    final repository = await pumpEditor(tester);
    repository.failIssueOnce = true;
    await fillLine(tester);
    await selectIssuer(tester);
    await tester.tap(find.text(l10n.billingIssue));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.billingIssue));
    await tester.pumpAndSettle();
    expect(repository.drafts.map((draft) => draft.id), ['', 'd1']);
    expect(repository.issueCalls, 2);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('requires manual technician attribution before issue', (
    tester,
  ) async {
    final repository = await pumpEditor(tester, linked: false);
    await tester.enterText(
      find.widgetWithText(TextField, l10n.billingCustomerNameLabel),
      'Walk-in customer',
    );
    await fillLine(tester);
    await tester.tap(find.text(l10n.billingIssue));
    await tester.pumpAndSettle();

    expect(repository.drafts, isEmpty);
    expect(repository.issueCalls, 0);
    expect(find.text(l10n.customerInvoiceIssuerRequired), findsOneWidget);

    await selectIssuer(tester);
    await tester.tap(find.text(l10n.billingIssue));
    await tester.pumpAndSettle();
    expect(repository.drafts.single.issuerTechnicianId, _technician.id);
    expect(repository.drafts.single.issuerTechnicianName, _technician.name);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets(
    'resumes a draft without dropping Arabic or legal line metadata',
    (tester) async {
      final repository = await pumpEditor(
        tester,
        original: const InvoiceModel(
          id: 'existing',
          kind: InvoiceKind.simplifiedInvoice,
          linkedJobId: 'j1',
          customerName: 'Customer correction',
          customerNameAr: 'العميل',
          lines: [
            InvoiceLine(
              description: 'Exempt service',
              descriptionAr: 'خدمة معفاة',
              unit: 'metre',
              quantity: 2,
              unitPrice: 100,
              vatCategory: 'E',
              vatRate: 0,
              exemptionReason: 'Test exemption',
            ),
          ],
        ),
      );
      await tester.tap(find.text(l10n.billingSaveDraft));
      await tester.pumpAndSettle();
      final saved = repository.drafts.single;
      expect(saved.id, 'existing');
      expect(saved.customerNameAr, 'العميل');
      expect(saved.lines.single.descriptionAr, 'خدمة معفاة');
      expect(saved.lines.single.unit, 'metre');
      expect(saved.lines.single.vatCategory, 'E');
      expect(saved.lines.single.exemptionReason, 'Test exemption');
      await tester.pump(const Duration(seconds: 5));
    },
  );

  testWidgets('draft link action opens directly into the job picker', (
    tester,
  ) async {
    await pumpEditor(
      tester,
      selectJobOnOpen: true,
      original: const InvoiceModel(
        id: 'existing',
        customerName: 'Bilal Ahmed',
        lines: [InvoiceLine(description: 'Extra pipe', unitPrice: 100)],
      ),
    );

    expect(find.text(l10n.customerInvoiceSelectJob), findsWidgets);
    expect(find.widgetWithText(ListTile, 'Bilal Ahmed'), findsOneWidget);
  });
}
