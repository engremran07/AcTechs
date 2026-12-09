import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/invoices/data/invoice_profile_repository.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late OwnerPaths paths;
  late InvoiceProfileRepository repo;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    paths = OwnerPaths(firestore, 'owner-1');
    repo = InvoiceProfileRepository(paths);
  });

  test('load returns defaults when nothing is stored', () async {
    final profile = await repo.load();
    expect(profile.vatRegistered, isFalse);
    expect(profile.invoicePrefix, 'INV');
    expect(profile.defaultVatRate, 15.0);
  });

  test('save persists and load round-trips with Western digits', () async {
    await repo.save(
      const InvoiceProfile(
        sellerNameEn: ' AC Techs ',
        vatRegistered: true,
        vatNumber: '٣١٠١٢٣٤٥٦٧٨٩٠١٣',
        postalCode: '١٢٣٤٥',
      ),
    );
    final loaded = await repo.load();
    expect(loaded.sellerNameEn, 'AC Techs');
    expect(loaded.vatNumber, '310123456789013');
    expect(loaded.postalCode, '12345');
    expect(loaded.vatRegistered, isTrue);
  });

  test('VAT-registered profile with an invalid number is rejected', () async {
    await expectLater(
      repo.save(
        const InvoiceProfile(vatRegistered: true, vatNumber: '123456789'),
      ),
      throwsA(
        isA<InvoiceException>().having(
          (e) => e.code,
          'code',
          InvoiceException.invalidVatNumber().code,
        ),
      ),
    );
    expect((await paths.invoiceProfileDoc.get()).exists, isFalse);
  });

  test('non-VAT profile may keep an empty VAT number', () async {
    await repo.save(const InvoiceProfile(sellerNameEn: 'Solo'));
    expect((await repo.load()).sellerNameEn, 'Solo');
  });

  test(
    'round-trips the full bilingual footer independently of companies',
    () async {
      await repo.save(
        const InvoiceProfile(
          sellerNameEn: 'Cooling Services',
          sellerNameAr: 'خدمات التبريد',
          invoicePrefix: 'OWN',
          bankName: ' Example Bank ',
          iban: ' SA١٢٣ ',
          termsEn: ' English terms ',
          termsAr: ' الشروط العربية ',
          footerEn: ' English footer ',
          footerAr: ' التذييل العربي ',
        ),
      );
      final loaded = await repo.load();
      expect(loaded.bankName, 'Example Bank');
      expect(loaded.iban, 'SA123');
      expect(loaded.termsEn, 'English terms');
      expect(loaded.termsAr, 'الشروط العربية');
      expect(loaded.footerEn, 'English footer');
      expect(loaded.footerAr, 'التذييل العربي');
      expect(loaded.invoicePrefix, 'OWN');
      expect((await paths.companies.get()).docs, isEmpty);
    },
  );

  test('rejects non-finite VAT rates before writing', () async {
    for (final rate in [double.nan, double.infinity, -1.0, 101.0]) {
      await expectLater(
        repo.save(InvoiceProfile(defaultVatRate: rate)),
        throwsA(isA<InvoiceException>()),
      );
    }
    expect((await paths.invoiceProfileDoc.get()).exists, isFalse);
  });
}
