import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/features/jobs/providers/job_providers.dart';
import 'package:ac_techs/features/technicians/presentation/technician_detail_screen.dart';
import 'package:ac_techs/features/technicians/providers/technician_providers.dart';

import '../../helpers/pump_app.dart';
import 'technician_roster_fakes.dart';

const _tech = TechnicianProfile(
  id: 't1',
  name: 'Ali Raza',
  note: 'Senior installer',
  phones: [
    TechnicianPhone(e164: '+923001234567', country: 'PK', isPrimary: true),
    TechnicianPhone(e164: '+966501234567', country: 'SA'),
  ],
);

final _jobs = [
  JobModel(
    id: 'j1',
    invoiceNumber: 'INV-001',
    clientName: 'Client A',
    technicianId: 't1',
    date: DateTime(2026, 12, 1),
  ),
  JobModel(
    id: 'j2',
    invoiceNumber: 'INV-002',
    clientName: 'Client B',
    technicianId: 't1',
    date: DateTime(2026, 12, 2),
    paymentStatus: JobPaymentStatus.paid,
    paidAt: DateTime(2026, 12, 3),
  ),
];

void main() {
  group('TechnicianDetailScreen', () {
    testWidgets('renders profile, phones, note and the job summary', (
      tester,
    ) async {
      JobQuery? captured;
      await pumpApp(
        tester,
        const TechnicianDetailScreen(technicianId: 't1'),
        surfaceSize: const Size(800, 1600),
        overrides: [
          techniciansProvider.overrideWith(
            (ref) => Stream.value(const [_tech]),
          ),
          jobRangeProvider.overrideWith((ref, query) {
            captured = query;
            return Future.value(_jobs);
          }),
        ],
      );
      await tester.pump();
      await tester.pump();

      expect(find.text('Ali Raza'), findsWidgets);
      expect(find.text('+92 300 1234567'), findsOneWidget);
      expect(find.text('+966 50 123 4567'), findsOneWidget);
      expect(find.text('Senior installer'), findsOneWidget);
      expect(find.text('Job History'), findsOneWidget);
      expect(find.text('Client A'), findsOneWidget);
      expect(find.text('Total Jobs'), findsOneWidget);
      expect(captured?.technicianId, 't1');
      await tester.pumpAndSettle();
    });

    testWidgets('unknown id shows the not-found message', (tester) async {
      await pumpApp(
        tester,
        const TechnicianDetailScreen(technicianId: 'missing'),
        overrides: [
          techniciansProvider.overrideWith(
            (ref) => Stream.value(const <TechnicianProfile>[]),
          ),
        ],
      );
      await tester.pump();

      expect(find.text('Technician not found'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('editing saves the updated profile through the repository', (
      tester,
    ) async {
      final fake = FakeTechnicianRepository();
      await pumpApp(
        tester,
        const TechnicianDetailScreen(technicianId: 't1'),
        surfaceSize: const Size(800, 1600),
        overrides: [
          techniciansProvider.overrideWith(
            (ref) => Stream.value(const [_tech]),
          ),
          technicianRepositoryProvider.overrideWithValue(fake),
          jobRangeProvider.overrideWith(
            (ref, query) async => const <JobModel>[],
          ),
        ],
      );
      await tester.pump();
      await tester.pump();

      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Edit Technician'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'Ali Updated');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(fake.saved, hasLength(1));
      expect(fake.saved.single.id, 't1');
      expect(fake.saved.single.name, 'Ali Updated');
      expect(fake.saved.single.phones, hasLength(2));

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });

    testWidgets('archive asks for confirmation and soft-deactivates', (
      tester,
    ) async {
      final fake = FakeTechnicianRepository();
      await pumpApp(
        tester,
        const TechnicianDetailScreen(technicianId: 't1'),
        surfaceSize: const Size(800, 1600),
        overrides: [
          techniciansProvider.overrideWith(
            (ref) => Stream.value(const [_tech]),
          ),
          technicianRepositoryProvider.overrideWithValue(fake),
          jobRangeProvider.overrideWith(
            (ref, query) async => const <JobModel>[],
          ),
        ],
      );
      await tester.pump();
      await tester.pump();

      await tester.ensureVisible(find.text('Archive'));
      await tester.tap(find.text('Archive'));
      await tester.pumpAndSettle();
      expect(find.text('Archive Ali Raza?'), findsOneWidget);

      await tester.tap(find.text('Archive').last);
      await tester.pumpAndSettle();
      expect(fake.archivedCalls, [('t1', true)]);

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });

    testWidgets('view jobs opens the jobs tab filtered to the technician', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const TechnicianDetailScreen(technicianId: 't1'),
        surfaceSize: const Size(800, 1600),
        overrides: [
          techniciansProvider.overrideWith(
            (ref) => Stream.value(const [_tech]),
          ),
          jobRangeProvider.overrideWith((ref, query) async => _jobs),
        ],
      );
      await tester.pump();
      await tester.pump();

      await tester.ensureVisible(find.text('View jobs'));
      await tester.tap(find.text('View jobs'));
      await tester.pumpAndSettle();
      expect(find.text('route:/jobs?tech=t1'), findsOneWidget);
    });
  });
}
