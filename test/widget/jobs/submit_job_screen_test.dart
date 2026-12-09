// Widget tests for the solo-pivot SubmitJobScreen (task w3-submit-job).
// Intended path: test/widget/jobs/submit_job_screen_test.dart — kept here
// because the tooling could not create the jobs/ directory; move at
// integration.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/companies/providers/company_providers.dart';
import 'package:ac_techs/features/jobs/data/job_repository.dart';
import 'package:ac_techs/features/jobs/presentation/submit_job_screen.dart';
import 'package:ac_techs/features/technicians/providers/technician_providers.dart';

import '../../helpers/pump_app.dart';

class _FakeJobRepository implements JobRepository {
  JobModel? created;
  String? createdDailyInvoiceId;

  @override
  Future<String> createJob(
    JobModel job, {
    String? dailyInvoiceId,
    bool recordIntake = false,
  }) async {
    created = job;
    createdDailyInvoiceId = dailyInvoiceId;
    return 'job-1';
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const technician = TechnicianProfile(
    id: 'tech-1',
    name: 'Ali Raza',
    phones: [
      TechnicianPhone(e164: '+923001234567', country: 'PK', isPrimary: true),
    ],
  );
  const technician2 = TechnicianProfile(
    id: 'tech-2',
    name: 'Sara Khan',
    phones: [
      TechnicianPhone(e164: '+966501112233', country: 'SA', isPrimary: true),
    ],
  );

  Future<void> pumpScreen(
    WidgetTester tester,
    _FakeJobRepository repository, {
    List<TechnicianProfile>? technicians,
    Size surfaceSize = const Size(900, 1600),
  }) async {
    await pumpApp(
      tester,
      const SubmitJobScreen(),
      surfaceSize: surfaceSize,
      overrides: [
        techniciansProvider.overrideWith(
          (ref) => Stream.value(technicians ?? const [technician]),
        ),
        companiesProvider.overrideWith(
          (ref) => Stream.value(const <CompanyModel>[]),
        ),
        jobRepositoryProvider.overrideWithValue(repository),
      ],
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders the new job form', (tester) async {
    await pumpScreen(tester, _FakeJobRepository());

    expect(find.text('Ingest Jobs'), findsOneWidget);
    expect(find.byKey(const Key('submit-job-invoice')), findsOneWidget);
    expect(find.byKey(const Key('submit-job-client-name')), findsOneWidget);
    expect(find.byKey(const Key('submit-job-client-contact')), findsOneWidget);
    expect(find.byKey(const Key('submit-job-technician')), findsOneWidget);
    expect(find.byKey(const Key('submit-job-date')), findsOneWidget);
    expect(find.byKey(const Key('submit-job-unit-qty-0')), findsOneWidget);
    expect(find.byKey(const Key('submit-job-shared-toggle')), findsOneWidget);
    expect(find.byKey(const Key('submit-job-amount')), findsOneWidget);
    expect(find.byKey(const Key('submit-job-notes')), findsOneWidget);
    expect(find.byKey(const Key('submit-job-save')), findsOneWidget);
  });

  testWidgets('blocks submit while required fields are empty', (tester) async {
    final repository = _FakeJobRepository();
    await pumpScreen(tester, repository);

    await tester.tap(find.byKey(const Key('submit-job-save')));
    await tester.pumpAndSettle();

    expect(repository.created, isNull);
    expect(find.text('Required'), findsNWidgets(2));
  });

  testWidgets('saves through the repository and leaves the screen', (
    tester,
  ) async {
    final repository = _FakeJobRepository();
    await pumpScreen(tester, repository);

    await tester.enterText(
      find.byKey(const Key('submit-job-invoice')),
      'INV-123',
    );
    await tester.enterText(
      find.byKey(const Key('submit-job-client-name')),
      'Bilal Ahmed',
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('submit-job-client-contact')),
        matching: find.byType(TextFormField),
      ),
      '03001234567',
    );

    // Pick the technician from the roster sheet.
    await tester.tap(find.byKey(const Key('submit-job-technician')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ali Raza'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('submit-job-save')));
    await tester.pumpAndSettle();

    final created = repository.created;
    expect(created, isNotNull);
    expect(created!.invoiceNumber, 'INV-123');
    expect(created.clientName, 'Bilal Ahmed');
    expect(created.clientContact, '+923001234567');
    expect(created.technicianId, 'tech-1');
    expect(created.acUnits, const [
      AcUnit(type: AppConstants.unitTypeSplitAc, quantity: 1),
    ]);
    // Shared install left OFF → the payload carries no technician shares.
    expect(created.technicianShares, isEmpty);
    expect(repository.createdDailyInvoiceId, isNull);
    expect(find.text('route:/today'), findsOneWidget);
  });

  /// Fills the base form: invoice, client, lead technician (Ali), and 3
  /// Split AC units; then turns the shared-install toggle on, which seeds
  /// row 0 with the lead, and picks Sara for row 1.
  Future<void> setUpSharedForm(WidgetTester tester) async {
    await tester.enterText(
      find.byKey(const Key('submit-job-invoice')),
      'INV-77',
    );
    await tester.enterText(
      find.byKey(const Key('submit-job-client-name')),
      'Shared Client',
    );

    await tester.tap(find.byKey(const Key('submit-job-technician')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ali Raza'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('submit-job-unit-qty-0')), '3');
    await tester.pump();

    await tester.tap(find.byKey(const Key('submit-job-shared-toggle')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('submit-job-share-tech-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sara Khan'));
    await tester.pumpAndSettle();
  }

  testWidgets('shared install splits 2+1 Split AC into matching shares', (
    tester,
  ) async {
    final repository = _FakeJobRepository();
    await pumpScreen(
      tester,
      repository,
      technicians: const [technician, technician2],
      surfaceSize: const Size(900, 3200),
    );
    await setUpSharedForm(tester);

    // Lead takes 2 units and 1 bracket; Sara takes the remaining unit.
    const splitType = AppConstants.unitTypeSplitAc;
    const leadInc = Key('submit-job-share-0-inc-$splitType');
    await tester.tap(find.byKey(leadInc));
    await tester.pump();
    await tester.tap(find.byKey(leadInc));
    await tester.pump();
    await tester.tap(find.byKey(const Key('submit-job-share-0-inc-bracket')));
    await tester.pump();
    await tester.tap(
      find.byKey(const Key('submit-job-share-1-inc-$splitType')),
    );
    await tester.pump();

    expect(find.byKey(const Key('submit-job-share-hint')), findsNothing);

    await tester.tap(find.byKey(const Key('submit-job-save')));
    await tester.pumpAndSettle();

    final created = repository.created;
    expect(created, isNotNull);
    expect(created!.technicianShares, const [
      TechnicianShare(
        technicianId: 'tech-1',
        technicianName: 'Ali Raza',
        technicianPhone: '+923001234567',
        units: [AcUnit(type: splitType, quantity: 2)],
        bracketCount: 1,
      ),
      TechnicianShare(
        technicianId: 'tech-2',
        technicianName: 'Sara Khan',
        technicianPhone: '+966501112233',
        units: [AcUnit(type: splitType, quantity: 1)],
      ),
    ]);
    expect(created.sharesMatchUnits, isTrue);
  });

  testWidgets('partial share allocation blocks save and shows the hint', (
    tester,
  ) async {
    final repository = _FakeJobRepository();
    await pumpScreen(
      tester,
      repository,
      technicians: const [technician, technician2],
      surfaceSize: const Size(900, 3200),
    );
    await setUpSharedForm(tester);

    // Only 2 of the 3 units allocated → per-type remaining is still 1.
    const splitType = AppConstants.unitTypeSplitAc;
    await tester.tap(
      find.byKey(const Key('submit-job-share-0-inc-$splitType')),
    );
    await tester.pump();
    await tester.tap(
      find.byKey(const Key('submit-job-share-1-inc-$splitType')),
    );
    await tester.pump();

    expect(find.byKey(const Key('submit-job-share-hint')), findsOneWidget);

    await tester.tap(find.byKey(const Key('submit-job-save')));
    await tester.pumpAndSettle();

    expect(repository.created, isNull);
    expect(find.byKey(const Key('submit-job-share-hint')), findsOneWidget);
    expect(
      find.text(
        "Allocate all invoice units: each type's shares must add up to "
        'the entered units.',
      ),
      findsWidgets,
    );

    // Let the error snackbar's dismiss timer fire before the test ends.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
