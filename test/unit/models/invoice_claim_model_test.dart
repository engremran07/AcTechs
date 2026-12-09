import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/core/models/invoice_claim_model.dart';

void main() {
  group('InvoiceClaimModel.fromJson', () {
    test('defaults fields and count when the stored map is incomplete', () {
      final model = InvoiceClaimModel.fromJson(const {});

      expect(model.id, '');
      expect(model.invoiceNumber, '');
      expect(model.companyId, '');
      expect(model.companyName, '');
      expect(model.reuseMode, 'solo');
      expect(model.activeJobCount, 0);
      expect(model.createdBy, '');
      expect(model.createdAt, isNull);
      expect(model.updatedAt, isNull);
      expect(model.isActive, isFalse);
    });

    test('parses numeric counts and ISO date strings', () {
      final createdAt = DateTime.utc(2026, 11, 10);
      final updatedAt = DateTime.utc(2026, 11, 11);
      final model = InvoiceClaimModel.fromJson({
        'id': 42,
        'invoiceNumber': 123,
        'companyId': 'company-1',
        'companyName': 'Company',
        'reuseMode': 'shared',
        'activeJobCount': 2.8,
        'createdBy': 'admin-1',
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      });

      expect(model.id, '42');
      expect(model.invoiceNumber, '123');
      expect(model.companyId, 'company-1');
      expect(model.companyName, 'Company');
      expect(model.reuseMode, 'shared');
      expect(model.activeJobCount, 2);
      expect(model.createdBy, 'admin-1');
      expect(model.createdAt, createdAt);
      expect(model.updatedAt, updatedAt);
      expect(model.isActive, isTrue);
    });

    test('accepts Firestore timestamps and ignores invalid date values', () {
      final timestamp = Timestamp.fromDate(DateTime.utc(2026, 11, 11));
      final parsed = InvoiceClaimModel.fromJson({
        'createdAt': timestamp,
        'updatedAt': 'not-a-date',
        'activeJobCount': 'invalid',
      });

      expect(parsed.createdAt, timestamp.toDate());
      expect(parsed.updatedAt, isNull);
      expect(parsed.activeJobCount, 0);
    });
  });

  test(
    'round-trips Firestore fields without serializing the document id',
    () async {
      final firestore = FakeFirebaseFirestore();
      final createdAt = DateTime.utc(2026, 11, 10);
      final updatedAt = DateTime.utc(2026, 11, 11);
      final original = InvoiceClaimModel(
        id: 'claim-1',
        invoiceNumber: 'INV-1',
        companyId: 'company-1',
        companyName: 'Company',
        reuseMode: 'shared',
        activeJobCount: 2,
        createdBy: 'admin-1',
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      final payload = original.toFirestore();
      expect(payload, isNot(contains('id')));
      expect(payload['createdAt'], Timestamp.fromDate(createdAt));
      expect(payload['updatedAt'], Timestamp.fromDate(updatedAt));

      await firestore
          .collection('invoice_claims')
          .doc(original.id)
          .set(payload);
      final snapshot = await firestore
          .collection('invoice_claims')
          .doc(original.id)
          .get();
      final restored = InvoiceClaimModel.fromFirestore(snapshot);

      expect(restored.id, 'claim-1');
      expect(restored.invoiceNumber, 'INV-1');
      expect(restored.activeJobCount, 2);
      expect(restored.createdAt?.isAtSameMomentAs(createdAt), isTrue);
      expect(restored.updatedAt?.isAtSameMomentAs(updatedAt), isTrue);
    },
  );
}
