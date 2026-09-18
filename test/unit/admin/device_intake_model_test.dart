import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/core/models/device_intake_model.dart';

void main() {
  group('DeviceIntakeModel location contract', () {
    test('legacy payload defaults location to empty', () {
      final model = DeviceIntakeModel.fromJson({});

      expect(model.location, isEmpty);
      expect(model.status, DeviceIntakeStatus.pending);
    });

    test('deserializes and serializes location', () {
      final date = DateTime(2026, 9, 18);
      final model = DeviceIntakeModel.fromJson({
        'companyId': 'company-1',
        'invoiceNumber': 'INV-100',
        'location': 'Building 4, Gate 2',
        'intakeDate': Timestamp.fromDate(date),
      });

      expect(model.location, 'Building 4, Gate 2');
      expect(model.toFirestore()['location'], 'Building 4, Gate 2');
      expect(model.toFirestore()['intakeDate'], Timestamp.fromDate(date));
    });

    test('copyWith preserves location unless overridden', () {
      const model = DeviceIntakeModel(location: 'Old address');

      expect(model.copyWith(status: DeviceIntakeStatus.unsuccessful).location,
          'Old address');
      expect(model.copyWith(location: 'New address').location, 'New address');
    });
  });
}
