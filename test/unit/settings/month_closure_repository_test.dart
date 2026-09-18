import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/settings/data/approval_config_repository.dart';
import 'package:ac_techs/features/settings/data/month_closure_repository.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late MonthClosureRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = MonthClosureRepository(
      firestore: firestore,
      approvalConfigRepository: ApprovalConfigRepository(firestore: firestore),
    );
  });

  test('watchMonthClosures sorts newest closure first', () async {
    await firestore
        .collection(AppConstants.appSettingsCollection)
        .doc(AppConstants.monthClosuresDocId)
        .set({
          'entries': [
            {
              'companyId': 'old',
              'companyName': 'Old Company',
              'month': Timestamp.fromDate(DateTime(2026, 1)),
              'closedBy': 'admin',
              'closedAt': Timestamp.fromDate(DateTime(2026, 1, 20)),
              'lockedBefore': Timestamp.fromDate(DateTime(2026, 2)),
            },
            {
              'companyId': 'new',
              'companyName': 'New Company',
              'month': Timestamp.fromDate(DateTime(2026, 2)),
              'closedBy': 'admin',
              'closedAt': Timestamp.fromDate(DateTime(2026, 2, 20)),
              'lockedBefore': Timestamp.fromDate(DateTime(2026, 3)),
            },
          ],
        });

    final closures = await repository.watchMonthClosures().first;

    expect(closures, hasLength(2));
    expect(closures.first.companyId, 'new');
    expect(closures.last.companyId, 'old');
  });

  test('closeCompanyMonth appends an event and advances the lock', () async {
    const company = CompanyModel(
      id: 'company-1',
      name: 'Company One',
      invoicePeriodStartDay: 1,
      invoicePeriodEndDay: 31,
    );

    await repository.closeCompanyMonth(
      company: company,
      month: DateTime(2026, 2, 18),
      adminUid: 'admin-1',
    );

    final closure = await firestore
        .collection(AppConstants.appSettingsCollection)
        .doc(AppConstants.monthClosuresDocId)
        .get();
    final config = await firestore
        .collection(AppConstants.appSettingsCollection)
        .doc(AppConstants.approvalConfigDocId)
        .get();
    final entries = closure.data()!['entries'] as List<dynamic>;

    expect(entries, hasLength(1));
    expect(entries.single['companyId'], 'company-1');
    expect(entries.single['month'], Timestamp.fromDate(DateTime(2026, 2)));
    expect(
      config.data()!['lockedBefore'],
      Timestamp.fromDate(DateTime(2026, 3, 1)),
    );
  });
}
