import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/invoice_sequence.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/invoices/presentation/billing/setup_invoice_sequence_store.dart';

void main() {
  late OwnerPaths paths;
  late ProviderContainer container;
  late InvoiceSequenceStore store;

  setUp(() async {
    paths = OwnerPaths(FakeFirebaseFirestore(), 'owner-1');
    container = ProviderContainer(
      overrides: [ownerPathsProvider.overrideWithValue(paths)],
    );
    addTearDown(container.dispose);
    store = container.read(invoiceSequenceStoreProvider);
    await paths.invoiceSequenceDoc.set(
      const InvoiceSequence(
        invoiceNext: 7,
        receiptNext: 2,
        creditNext: 3,
        debitNext: 4,
        icv: 9,
        lastHash: 'stored-chain-hash',
        year: 2026,
      ).toFirestore(),
    );
  });

  test('advances invoice numbering without touching the legal chain', () async {
    final before = (await paths.invoiceSequenceDoc.get()).data()!;
    await store.saveNextNumbers(
      invoiceNext: 10,
      receiptNext: 2,
      creditNext: 3,
      debitNext: 4,
    );
    final result = await store.load();
    expect(result.invoiceNext, 10);
    expect(result.icv, 9);
    expect(result.lastHash, 'stored-chain-hash');
    expect(result.year, 2026);
    final after = (await paths.invoiceSequenceDoc.get()).data()!;
    for (final field in ['icv', 'lastHash', 'year']) {
      expect(after.containsKey(field), isTrue);
      expect(after[field], before[field]);
    }
  });

  test('initializes counters when no sequence document exists', () async {
    final freshPaths = OwnerPaths(paths.firestore, 'fresh-owner');
    final freshContainer = ProviderContainer(
      overrides: [ownerPathsProvider.overrideWithValue(freshPaths)],
    );
    addTearDown(freshContainer.dispose);
    final freshStore = freshContainer.read(invoiceSequenceStoreProvider);
    await freshStore.saveNextNumbers(
      invoiceNext: 5,
      receiptNext: 1,
      creditNext: 1,
      debitNext: 1,
    );
    expect((await freshPaths.invoiceSequenceDoc.get()).exists, isTrue);
    final result = await freshStore.load();
    expect(result.invoiceNext, 5);
    expect(result.receiptNext, 1);
    expect(result.creditNext, 1);
    expect(result.debitNext, 1);
    expect(result.icv, 0);
    expect(result.lastHash, isEmpty);
    expect(result.year, 0);
  });

  test(
    'cannot rewind a counter or overwrite an issue from a stale setup form',
    () async {
      await paths.invoiceSequenceDoc.update({'invoiceNext': 8});
      await expectLater(
        store.saveNextNumbers(
          invoiceNext: 7,
          receiptNext: 2,
          creditNext: 3,
          debitNext: 4,
        ),
        throwsA(isA<InvoiceException>()),
      );
      expect((await store.load()).invoiceNext, 8);
      await expectLater(
        store.saveNextNumbers(
          invoiceNext: 9,
          receiptNext: 1,
          creditNext: 3,
          debitNext: 4,
        ),
        throwsA(isA<InvoiceException>()),
      );
      expect((await store.load()).invoiceNext, 8);
    },
  );
}
