import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/companies/providers/company_providers.dart';
import 'package:ac_techs/features/invoices/presentation/invoices_screen.dart';
import 'package:ac_techs/features/jobs/data/job_repository.dart';
import 'package:ac_techs/features/technicians/providers/technician_providers.dart';
import 'package:ac_techs/l10n/app_localizations.dart';
import 'package:ac_techs/l10n/l10n.dart';

import '../../helpers/pump_app.dart';

class _FakeJobRepository implements JobRepository {
  JobModel? created;
  bool? recordsIntake;
  Object? error;
  int createCount = 0;

  @override
  Future<String> createJob(
    JobModel job, {
    String? dailyInvoiceId,
    bool recordIntake = false,
  }) async {
    if (error != null) throw error!;
    created = job;
    createCount++;
    recordsIntake = recordIntake;
    return 'job-1';
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  for (final historical in [false, true]) {
    testWidgets(
      'kept-alive Ingest permits next customer (history: $historical)',
      (tester) async {
        final repo = _FakeJobRepository();
        await tester.binding.setSurfaceSize(const Size(900, 1800));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final router = GoRouter(
          initialLocation: '/invoices',
          routes: [
            StatefulShellRoute.indexedStack(
              builder: (_, state, shell) => shell,
              branches: [
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: '/invoices',
                      builder: (_, state) => const InvoicesScreen(),
                    ),
                  ],
                ),
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: '/today',
                      builder: (_, state) =>
                          const Scaffold(body: Text('Today route')),
                    ),
                  ],
                ),
              ],
            ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              jobRepositoryProvider.overrideWithValue(repo),
              companiesProvider.overrideWith(
                (ref) => Stream.value(const <CompanyModel>[]),
              ),
              techniciansProvider.overrideWith(
                (ref) => Stream.value(const <TechnicianProfile>[]),
              ),
            ],
            child: MaterialApp.router(
              routerConfig: router,
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final today = DateTime.now();
        final historicalDate = DateTime(today.year, today.month - 1, 15);
        if (historical) {
          await tester.tap(find.text('Historical'));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('submit-job-date')));
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip('Previous month'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('15').last);
          await tester.tap(find.text('OK'));
          await tester.pumpAndSettle();
        }
        for (final invoice in ['INV-1', 'INV-2']) {
          await tester.enterText(
            find.byKey(const Key('submit-job-invoice')),
            invoice,
          );
          await tester.enterText(
            find.byKey(const Key('submit-job-client-name')),
            'Customer',
          );
          await tester.tap(find.byKey(const Key('submit-job-save')));
          await tester.pumpAndSettle();
          expect(find.text('Today route'), findsOneWidget);
          expect(
            repo.created!.date,
            historical
                ? historicalDate
                : DateTime(today.year, today.month, today.day),
          );
          router.go('/invoices');
          await tester.pumpAndSettle();
          expect(find.text(invoice), findsNothing);
          expect(
            tester
                .widget<FilledButton>(find.byKey(const Key('submit-job-save')))
                .onPressed,
            isNotNull,
          );
          await tester.pump(const Duration(seconds: 5));
          await tester.pumpAndSettle();
        }
        expect(repo.createCount, 2);
      },
    );
  }

  Future<void> pumpScreen(
    WidgetTester tester,
    _FakeJobRepository repo, {
    Size size = const Size(900, 1800),
  }) async {
    await pumpApp(
      tester,
      const InvoicesScreen(),
      surfaceSize: size,
      overrides: [
        jobRepositoryProvider.overrideWithValue(repo),
        companiesProvider.overrideWith(
          (ref) =>
              Stream.value(const [CompanyModel(id: 'c1', name: 'Cool Air Co')]),
        ),
        techniciansProvider.overrideWith(
          (ref) => Stream.value(const <TechnicianProfile>[]),
        ),
      ],
    );
    await tester.pumpAndSettle();
  }

  Future<void> fillIdentity(WidgetTester tester) async {
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cool Air Co').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('submit-job-invoice')),
      'INV-41',
    );
    await tester.enterText(
      find.byKey(const Key('submit-job-client-name')),
      'Imran',
    );
  }

  testWidgets('ingestion is a form, not a pending invoice/job list', (
    tester,
  ) async {
    await pumpScreen(tester, _FakeJobRepository(), size: const Size(360, 740));
    expect(find.text('Ingest Jobs'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
    final save = find.byKey(const Key('submit-job-save'));
    expect(save, findsOneWidget);
    expect(tester.getRect(save).bottom, lessThanOrEqualTo(740));
    await tester.tap(find.byKey(const Key('ingest-upload-excel')));
    await tester.pumpAndSettle();
    expect(
      find.text('route:/invoices/import?today=1&type=installation'),
      findsOneWidget,
    );
  });

  testWidgets('historical maintenance carries date mode and type into Excel', (
    tester,
  ) async {
    await pumpScreen(tester, _FakeJobRepository());
    await fillIdentity(tester);
    await tester.tap(find.text('Historical'));
    await tester.tap(find.text('Maintenance'));
    await tester.pumpAndSettle();
    expect(find.text('INV-41'), findsOneWidget);
    expect(find.text('Imran'), findsOneWidget);
    await tester.tap(find.byKey(const Key('ingest-upload-excel')));
    await tester.pumpAndSettle();
    expect(
      find.text('route:/invoices/import?today=0&type=maintenance'),
      findsOneWidget,
    );
  });

  testWidgets('maintenance saves customer details and records linked intake', (
    tester,
  ) async {
    final repo = _FakeJobRepository();
    await pumpScreen(tester, repo);
    await tester.tap(find.text('Maintenance'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('submit-job-shared-toggle')), findsNothing);
    expect(find.byKey(const Key('submit-job-unit-qty-0')), findsNothing);
    await fillIdentity(tester);
    await tester.enterText(
      find.byKey(const Key('ingest-customer-city')),
      'Lahore',
    );
    await tester.enterText(
      find.byKey(const Key('ingest-customer-area')),
      'DHA',
    );
    await tester.tap(find.byKey(const Key('submit-job-save')));
    await tester.pumpAndSettle();
    expect(repo.created!.jobType, JobType.maintenance);
    expect(repo.created!.acUnits, isEmpty);
    expect(repo.created!.customerCity, 'Lahore');
    expect(repo.created!.customerArea, 'DHA');
    expect(repo.recordsIntake, isTrue);
    expect(find.text('route:/today'), findsOneWidget);
  });

  testWidgets('failed ingestion stays editable and can be retried', (
    tester,
  ) async {
    final repo = _FakeJobRepository()..error = JobException.duplicateInvoice();
    await pumpScreen(tester, repo);
    await fillIdentity(tester);
    await tester.tap(find.byKey(const Key('submit-job-save')));
    await tester.pumpAndSettle();
    expect(repo.created, isNull);
    expect(find.byKey(const Key('submit-job-invoice')), findsOneWidget);
    expect(
      find.text('A job with this invoice number already exists.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    repo.error = null;
    await tester.tap(find.byKey(const Key('submit-job-save')));
    await tester.pumpAndSettle();
    expect(repo.created!.jobType, JobType.installation);
    expect(repo.recordsIntake, isTrue);
  });
}
