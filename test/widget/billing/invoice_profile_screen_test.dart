import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/invoice_profile.dart';
import 'package:ac_techs/core/models/invoice_sequence.dart';
import 'package:ac_techs/features/invoices/data/invoice_profile_repository.dart';
import 'package:ac_techs/features/invoices/domain/invoice_numbering.dart';
import 'package:ac_techs/features/invoices/presentation/billing/invoice_profile_screen.dart';
import 'package:ac_techs/features/invoices/presentation/billing/setup_invoice_sequence_store.dart';
import 'package:ac_techs/features/invoices/presentation/billing/setup_profile_widgets.dart';
import 'package:ac_techs/features/invoices/providers/invoice_providers.dart';
import 'package:ac_techs/features/settings/providers/settings_providers.dart';

import '../../helpers/pump_app.dart';

class _FakeInvoiceProfileRepository extends Fake
    implements InvoiceProfileRepository {
  InvoiceProfile? saved;

  @override
  Future<InvoiceProfile> save(InvoiceProfile profile) async {
    if (profile.vatRegistered && !isValidSaudiVatNumber(profile.vatNumber)) {
      throw InvoiceException.invalidVatNumber();
    }
    saved = profile;
    return profile;
  }
}

class _FakeInvoiceSequenceStore extends Fake implements InvoiceSequenceStore {
  List<int>? saved;

  @override
  Future<void> saveNextNumbers({
    required int invoiceNext,
    required int receiptNext,
    required int creditNext,
    required int debitNext,
  }) async {
    saved = [invoiceNext, receiptNext, creditNext, debitNext];
  }
}

const _profile = InvoiceProfile(
  sellerNameEn: 'Arctic Cooling Services',
  sellerNameAr: 'خدمات التبريد القطبية',
  vatNumber: '310000000000003',
  vatRegistered: true,
  crNumber: '1010101010',
  cityEn: 'Riyadh',
  invoicePrefix: 'INV',
);

const _sequence = InvoiceSequence(
  invoiceNext: 7,
  receiptNext: 2,
  creditNext: 3,
  debitNext: 4,
);

Future<void> _flushSnackbars(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

void main() {
  late _FakeInvoiceProfileRepository repo;
  late _FakeInvoiceSequenceStore store;

  setUp(() {
    repo = _FakeInvoiceProfileRepository();
    store = _FakeInvoiceSequenceStore();
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    await pumpApp(
      tester,
      const InvoiceProfileScreen(),
      surfaceSize: const Size(900, 4200),
      overrides: [
        invoiceProfileProvider.overrideWith((ref) async => _profile),
        invoiceSequenceProvider.overrideWith((ref) async => _sequence),
        invoiceProfileRepositoryProvider.overrideWithValue(repo),
        invoiceSequenceStoreProvider.overrideWithValue(store),
        defaultPhoneCountryProvider.overrideWith((ref) async => 'SA'),
      ],
    );
    await tester.pump();
    await tester.pumpAndSettle();
  }

  testWidgets('loads the stored profile into the form and preview', (
    tester,
  ) async {
    await pumpScreen(tester);

    // Field value plus the preview header render the business name.
    expect(find.text('Arctic Cooling Services'), findsNWidgets(2));
    expect(find.text('310000000000003'), findsOneWidget);
    expect(find.text('VAT 310000000000003'), findsOneWidget);
    expect(find.text('CR 1010101010'), findsOneWidget);

    final expectedNumber = InvoiceNumbering.format(
      'INV',
      DateTime.now().year,
      7,
    );
    expect(find.text('Next invoice: $expectedNumber'), findsOneWidget);
  });

  testWidgets('rejects an invalid VAT number while VAT registered', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'VAT number'),
      '123',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(
      find.text('Enter 15 digits that start and end with 3'),
      findsOneWidget,
    );
    expect(repo.saved, isNull);
  });

  testWidgets('saves edits through the repository', (tester) async {
    await pumpScreen(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Business name (English)'),
      'Polar Cooling',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repo.saved, isNotNull);
    expect(repo.saved!.sellerNameEn, 'Polar Cooling');
    expect(repo.saved!.vatNumber, '310000000000003');
    expect(store.saved, isNull); // next numbers unchanged
    expect(find.text('Invoice profile saved'), findsOneWidget);
    await _flushSnackbars(tester);
  });

  testWidgets('invoice profile phone uses the owner default country', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '0551234567',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repo.saved!.phone, '+966551234567');
    await _flushSnackbars(tester);
  });

  testWidgets('saves changed next numbers through the sequence store', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Next number').first,
      '9',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repo.saved, isNotNull);
    expect(store.saved, [9, 2, 3, 4]);
    await _flushSnackbars(tester);
  });

  testWidgets(
    'full footer builder saves and previews both languages and bank details',
    (tester) async {
      await pumpScreen(tester);
      for (final entry in {
        'Bank name': 'Example Bank',
        'IBAN': 'SA0000000000000000000000',
        'Terms (English)': 'Payment within 14 days',
        'Terms (Arabic)': 'الدفع خلال 14 يوماً',
        'Footer (English)': 'Thank you',
        'Footer (Arabic)': 'شكراً لكم',
      }.entries) {
        final field = find.widgetWithText(TextFormField, entry.key);
        await tester.ensureVisible(field);
        await tester.enterText(field, entry.value);
        await tester.pump();
      }
      final preview = tester.widget<SetupProfilePreview>(
        find.byType(SetupProfilePreview),
      );
      expect(preview.profile.termsEn, 'Payment within 14 days');
      expect(preview.profile.termsAr, 'الدفع خلال 14 يوماً');
      expect(preview.profile.footerEn, 'Thank you');
      expect(preview.profile.footerAr, 'شكراً لكم');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(repo.saved!.bankName, 'Example Bank');
      expect(repo.saved!.iban, 'SA0000000000000000000000');
      expect(repo.saved!.footerAr, 'شكراً لكم');
      // Hidden legacy profiles/counters survive; no company prefix is involved.
      expect(repo.saved!.receiptPrefix, 'RCT');
      expect(repo.saved!.creditPrefix, 'CN');
      expect(repo.saved!.debitPrefix, 'DN');
      expect(find.text('Receipt prefix'), findsNothing);
      expect(find.text('Credit note prefix'), findsNothing);
      expect(find.text('Debit note prefix'), findsNothing);
      await _flushSnackbars(tester);
    },
  );
}
