import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/utils/job_share.dart';

void main() {
  JobModel buildJob({
    String clientContact = '',
    String expenseNote = '',
    String adminNote = '',
    InvoiceCharges? charges,
  }) {
    return JobModel(
      techId: 'tech-1',
      techName: 'Ahsan',
      invoiceNumber: 'INV-1',
      clientName: 'Client',
      clientContact: clientContact,
      expenseNote: expenseNote,
      adminNote: adminNote,
      charges: charges,
    );
  }

  group('JobShare.extractLocation', () {
    test('returns the delivery-note location tag when present', () {
      final job = buildJob(
        charges: const InvoiceCharges(deliveryNote: 'Building 4, Gate 2'),
        expenseNote: 'https://maps.app.goo.gl/abc123',
      );
      expect(JobShare.extractLocation(job), 'Building 4, Gate 2');
    });

    test('falls back to a maps link in the expense note', () {
      final job = buildJob(
        expenseNote: 'Drop at https://maps.app.goo.gl/abc123 please',
      );
      expect(JobShare.extractLocation(job), 'https://maps.app.goo.gl/abc123');
    });

    test('falls back to a maps link in the admin note', () {
      final job = buildJob(adminNote: 'see https://goo.gl/maps/xyz');
      expect(JobShare.extractLocation(job), 'https://goo.gl/maps/xyz');
    });

    test('returns empty string when no location is available', () {
      final job = buildJob(expenseNote: 'no link here', adminNote: 'none');
      expect(JobShare.extractLocation(job), '');
    });

    test('prefers the location tag over an embedded maps link', () {
      final job = buildJob(
        charges: const InvoiceCharges(deliveryNote: 'Villa 12'),
        adminNote: 'https://maps.google.com/?q=1,2',
      );
      expect(JobShare.extractLocation(job), 'Villa 12');
    });
  });

  group('JobShare.imageFileName', () {
    test('includes invoice and client name in the PNG filename', () {
      final job = buildJob();
      expect(JobShare.imageFileName(job), 'INV-1 - Client.png');
    });

    test('removes filesystem-unsafe characters and supplies fallbacks', () {
      final job = buildJob().copyWith(
        invoiceNumber: 'INV/2:*?',
        clientName: '  ',
      );
      expect(JobShare.imageFileName(job), 'INV2 - client.png');
    });
  });
}
