import 'package:flutter_test/flutter_test.dart';

import 'package:ac_techs/core/models/device_intake_model.dart';
import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/features/admin/data/device_intake_reconciler.dart';

void main() {
  DeviceIntakeModel intake(
    String invoice, {
    DeviceIntakeStatus status = DeviceIntakeStatus.pending,
    String company = 'acme',
  }) {
    return DeviceIntakeModel(
      id: '$company-${invoice.toLowerCase()}',
      companyId: company,
      companyName: 'Acme',
      invoiceNumber: invoice,
      status: status,
      intakeDate: DateTime(2026, 1, 1),
    );
  }

  JobModel job(
    String invoice, {
    String id = 'job',
    String company = 'acme',
    bool isDeleted = false,
  }) {
    return JobModel(
      id: id,
      techId: 'tech-1',
      techName: 'Ahsan',
      invoiceNumber: invoice,
      clientName: 'Client',
      companyId: company,
      status: JobStatus.approved,
      isDeleted: isDeleted,
    );
  }

  group('DeviceIntakeReconciler', () {
    test('marks a matched intake row as installed', () {
      final result = DeviceIntakeReconciler.reconcile(
        intake: [intake('2601011592')],
        jobs: [job('2601011592', id: 'j1')],
      );

      expect(result.total, 1);
      expect(result.installed, 1);
      expect(result.pending, 0);
      expect(result.unsuccessful, 0);
      expect(result.rows.single.isInstalled, isTrue);
      expect(result.rows.single.matchedJob?.id, 'j1');
      expect(result.extraJobs, isEmpty);
    });

    test('matches regardless of INV- prefix and casing', () {
      final result = DeviceIntakeReconciler.reconcile(
        intake: [intake('2601011592')],
        jobs: [job('INV-2601011592', id: 'j1')],
      );

      expect(result.installed, 1);
    });

    test('leaves an unmatched intake row as pending', () {
      final result = DeviceIntakeReconciler.reconcile(
        intake: [intake('111')],
        jobs: [job('999', id: 'j1')],
      );

      expect(result.installed, 0);
      expect(result.pending, 1);
      expect(result.rows.single.isInstalled, isFalse);
    });

    test('preserves an admin-set unsuccessful status when no job matches', () {
      final result = DeviceIntakeReconciler.reconcile(
        intake: [intake('111', status: DeviceIntakeStatus.unsuccessful)],
        jobs: const [],
      );

      expect(result.unsuccessful, 1);
      expect(result.pending, 0);
    });

    test('a real job overrides a stored unsuccessful status', () {
      final result = DeviceIntakeReconciler.reconcile(
        intake: [intake('111', status: DeviceIntakeStatus.unsuccessful)],
        jobs: [job('111', id: 'j1')],
      );

      expect(result.installed, 1);
      expect(result.unsuccessful, 0);
    });

    test('reports jobs with no intake row as extra', () {
      final result = DeviceIntakeReconciler.reconcile(
        intake: [intake('111')],
        jobs: [
          job('111', id: 'j1'),
          job('222', id: 'j2'),
        ],
      );

      expect(result.installed, 1);
      expect(result.extraJobs.length, 1);
      expect(result.extraJobs.single.id, 'j2');
    });

    test('ignores deleted jobs when matching', () {
      final result = DeviceIntakeReconciler.reconcile(
        intake: [intake('111')],
        jobs: [job('111', id: 'j1', isDeleted: true)],
      );

      expect(result.installed, 0);
      expect(result.pending, 1);
      expect(result.extraJobs, isEmpty);
    });

    test('handles empty inputs', () {
      final result = DeviceIntakeReconciler.reconcile(
        intake: const [],
        jobs: const [],
      );

      expect(result.total, 0);
      expect(result.installed, 0);
      expect(result.extraJobs, isEmpty);
    });
  });

  group('DeviceIntakeModel serialization', () {
    test('round-trips through json', () {
      const model = DeviceIntakeModel(
        id: 'acme-111',
        companyId: 'acme',
        companyName: 'Acme',
        invoiceNumber: '111',
        customerName: 'Khalid',
        customerPhone: '0557710111',
        deviceInfo: 'Split 1.5T',
        status: DeviceIntakeStatus.installed,
        remarks: 'done',
        matchedJobId: 'j1',
      );

      final restored = DeviceIntakeModel.fromJson(model.toJson());

      expect(restored.companyId, 'acme');
      expect(restored.invoiceNumber, '111');
      expect(restored.customerName, 'Khalid');
      expect(restored.customerPhone, '0557710111');
      expect(restored.status, DeviceIntakeStatus.installed);
      expect(restored.remarks, 'done');
      expect(restored.matchedJobId, 'j1');
    });

    test('toFirestore omits the id field', () {
      const model = DeviceIntakeModel(id: 'acme-111', invoiceNumber: '111');
      expect(model.toFirestore().containsKey('id'), isFalse);
    });

    test('status fromValue defaults to pending for unknown values', () {
      expect(DeviceIntakeStatus.fromValue(null), DeviceIntakeStatus.pending);
      expect(DeviceIntakeStatus.fromValue('weird'), DeviceIntakeStatus.pending);
      expect(
        DeviceIntakeStatus.fromValue('installed'),
        DeviceIntakeStatus.installed,
      );
    });
  });
}
