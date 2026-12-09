import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/payments/presentation/payments_screen.dart';
import 'package:ac_techs/features/payments/providers/payment_providers.dart';
import 'package:ac_techs/features/payments/data/receipt_matcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

class _Payments extends PaymentRepository {
  _Payments() : super(OwnerPaths(FakeFirebaseFirestore(), 'owner'));
  final payouts = <(String, String, bool)>[];
  final receipts = <Map<String, String>>[];
  List<JobModel> referenceJobs = [];
  final lookups = <List<String>>[];
  final payoutHistoryReads =
      <(String, DocumentSnapshot<Map<String, dynamic>>?)>[];
  var payoutHistoryPage = 0;

  @override
  Future<List<ReceiptMatch>> fetchReceiptMatches(
    String companyId,
    List<String> invoices, {
    int offset = 0,
  }) async {
    lookups.add(invoices);
    return ReceiptMatcher.preview(
      companyId,
      invoices,
      referenceJobs,
    ).skip(offset).take(PaymentRepository.receiptLookupBatchSize).toList();
  }

  @override
  Future<void> setTechnicianPaid(
    String jobId,
    String technicianId, {
    required bool paid,
  }) async {
    payouts.add((jobId, technicianId, paid));
  }

  @override
  Future<int> confirmReceipts(
    String companyId,
    Map<String, String> expectedInvoices, {
    required String reference,
  }) async {
    receipts.add(expectedInvoices);
    return expectedInvoices.length;
  }

  @override
  Future<PayoutHistoryPage> fetchPayoutHistory(
    String jobId, {
    DocumentSnapshot<Map<String, dynamic>>? after,
  }) async {
    payoutHistoryReads.add((jobId, after));
    payoutHistoryPage++;
    return PayoutHistoryPage(
      [
        TechnicianPayoutHistory(
          jobId: jobId,
          technicianId: payoutHistoryPage == 1 ? 'b' : 'a',
          paidAt: DateTime(2026, 1, payoutHistoryPage),
        ),
      ],
      null,
      payoutHistoryPage == 1,
    );
  }
}

void main() {
  const company = CompanyModel(id: 'co', name: 'Acme');
  const job = JobModel(
    id: '1',
    invoiceNumber: '1001',
    clientName: 'Client',
    companyId: 'co',
    status: JobStatus.completed,
    technicianId: 'a',
    technicianName: 'A',
    technicianShares: [
      TechnicianShare(technicianId: 'a', technicianName: 'Technician A'),
      TechnicianShare(technicianId: 'b', technicianName: 'Technician B'),
    ],
  );

  List<Override> overrides(_Payments repo, {List<JobModel>? jobs}) => [
    companyPaymentCompaniesProvider.overrideWith(
      (ref, afterId) async => [company],
    ),
    companyPaymentPageProvider.overrideWith(
      (ref, key) async => PaymentJobPage(jobs ?? [job], null, false),
    ),
    paymentRepositoryProvider.overrideWithValue(repo),
  ];

  Future<void> selectCompany(WidgetTester tester) async {
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Acme').last);
    await tester.pumpAndSettle();
  }

  testWidgets('separate technician switches; no month-wide payout action', (
    tester,
  ) async {
    final repo = _Payments();
    await pumpApp(
      tester,
      const PaymentsScreen(),
      overrides: overrides(
        repo,
        jobs: [job.copyWith(companyReceivedAt: DateTime(2026, 1))],
      ),
      surfaceSize: const Size(900, 2000),
    );
    await tester.pumpAndSettle();
    await selectCompany(tester);
    expect(find.text('Company Payments'), findsOneWidget);
    expect(find.byType(SwitchListTile), findsNWidgets(2));
    expect(find.text('Mark month paid'), findsNothing);
    await tester.tap(find.byType(SwitchListTile).first);
    await tester.pumpAndSettle();
    expect(repo.payouts, [('1', 'a', true)]);
    expect(repo.receipts, isEmpty);
  });

  testWidgets('payout switches are disabled before company receipt', (
    tester,
  ) async {
    final repo = _Payments();
    await pumpApp(
      tester,
      const PaymentsScreen(),
      overrides: overrides(repo),
      surfaceSize: const Size(900, 2000),
    );
    await tester.pumpAndSettle();
    await selectCompany(tester);
    for (final tile in tester.widgetList<SwitchListTile>(
      find.byType(SwitchListTile),
    )) {
      expect(tile.onChanged, isNull);
    }
    expect(repo.payouts, isEmpty);
  });

  testWidgets('archived payout history loads only on expansion and pages', (
    tester,
  ) async {
    final repo = _Payments();
    await pumpApp(
      tester,
      const PaymentsScreen(),
      overrides: overrides(
        repo,
        jobs: [
          job.copyWith(
            companyReceivedAt: DateTime(2026, 1),
            technicianId: '',
            technicianName: '',
            technicianShares: const [
              TechnicianShare(
                technicianId: 'a',
                technicianName: 'Technician A',
              ),
              TechnicianShare(
                technicianId: 'b',
                technicianName: 'Technician B',
              ),
            ],
          ),
        ],
      ),
      surfaceSize: const Size(900, 2400),
    );
    await tester.pumpAndSettle();
    await selectCompany(tester);
    expect(repo.payoutHistoryReads, isEmpty);

    await tester.tap(find.text('Archived payout records'));
    await tester.pumpAndSettle();
    expect(repo.payoutHistoryReads, [('1', null)]);
    expect(find.text('Technician B'), findsNWidgets(2));

    await tester.tap(find.text('Load more payout history'));
    await tester.pumpAndSettle();
    expect(repo.payoutHistoryReads, [('1', null), ('1', null)]);
    expect(find.text('Technician A'), findsNWidgets(2));
  });

  testWidgets('manual receipt previews and requires explicit confirmation', (
    tester,
  ) async {
    final repo = _Payments()..referenceJobs = [job];
    await pumpApp(
      tester,
      const PaymentsScreen(),
      overrides: overrides(repo),
      surfaceSize: const Size(900, 2400),
    );
    await tester.pumpAndSettle();
    await selectCompany(tester);
    await tester.tap(find.text('Preview this receipt'));
    await tester.pumpAndSettle();
    expect(find.text('Matched — ready to confirm'), findsOneWidget);
    expect(repo.receipts, isEmpty);
    await tester.tap(find.text('Confirm company receipts'));
    await tester.pumpAndSettle();
    expect(repo.receipts, isEmpty);
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(repo.receipts, [
      {'1': '1001'},
    ]);
    expect(repo.payouts, isEmpty);
    expect(repo.lookups, [
      ['1001'],
    ]);
  });

  testWidgets('manual reference matches an older job absent from browsing', (
    tester,
  ) async {
    final repo = _Payments()
      ..referenceJobs = [job.copyWith(date: DateTime(2024, 1))];
    await pumpApp(
      tester,
      const PaymentsScreen(),
      overrides: overrides(repo, jobs: []),
      surfaceSize: const Size(900, 2400),
    );
    await tester.pumpAndSettle();
    await selectCompany(tester);
    await tester.enterText(find.byType(TextField).last, '1001');
    await tester.tap(find.text('Preview matches'));
    await tester.pumpAndSettle();
    expect(repo.lookups, [
      ['1001'],
    ]);
    expect(find.text('Matched — ready to confirm'), findsOneWidget);
    expect(find.text('No jobs on this page.'), findsOneWidget);
    expect(find.textContaining('1–1 / 1'), findsOneWidget);
  });

  testWidgets('empty company page and read failure are explicit', (
    tester,
  ) async {
    final repo = _Payments();
    await pumpApp(
      tester,
      const PaymentsScreen(),
      overrides: overrides(repo, jobs: []),
      surfaceSize: const Size(900, 1800),
    );
    await tester.pumpAndSettle();
    await selectCompany(tester);
    expect(find.text('No jobs on this page.'), findsOneWidget);
  });

  testWidgets('company fetch failure exposes retry instead of empty results', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const PaymentsScreen(),
      overrides: [
        companyPaymentCompaniesProvider.overrideWith(
          (ref, afterId) => throw JobException.loadFailed(),
        ),
      ],
    );
    await tester.pumpAndSettle();
    expect(find.text('Try again'), findsOneWidget);
    expect(
      find.text('Add a company before reconciling receipts.'),
      findsNothing,
    );
  });
}
