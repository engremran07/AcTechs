import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/import_field.dart';
import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/features/import/mapping/row_parser.dart';
import 'package:ac_techs/features/import/mapping/mapping_validator.dart';
import 'package:ac_techs/features/import/staging/duplicate_detector.dart';
import 'package:ac_techs/features/import/staging/import_staging_service.dart';
import 'package:ac_techs/features/import/staging/technician_matcher.dart';
import 'package:ac_techs/features/import/staging/write_budget.dart';
import 'package:flutter_test/flutter_test.dart';

import 'staging_fixtures.dart';

StagedImport stageRows(
  List<ParsedImportRow> rows, {
  Set<String> existing = const <String>{},
}) {
  return ImportStagingService().stage(
    companyId: 'c1',
    companyName: 'Acme',
    rows: rows,
    roster: [techProfile('t1', 'Muhammad Ali', phone: '+923001234567')],
    existingInvoiceKeys: existing,
    fileName: 'march.xlsx',
  );
}

void main() {
  test('contact mapping is required while client name is optional', () {
    const contactMapping = {
      0: ImportField.invoiceNumber,
      1: ImportField.clientContact,
    };
    const nameOnlyMapping = {
      0: ImportField.invoiceNumber,
      1: ImportField.clientName,
    };
    const validator = MappingValidator();

    expect(
      validator
          .validate(contactMapping, requireUnits: false, requireDate: false)
          .canProceed,
      isTrue,
    );
    final missingContact = validator.validate(
      nameOnlyMapping,
      defaults: const {'clientContact': '03001234567'},
      requireUnits: false,
      requireDate: false,
    );
    expect(missingContact.canProceed, isFalse);
    expect(
      missingContact.errors.any(
        (issue) => issue.field == ImportField.clientContact,
      ),
      isTrue,
    );
  });

  group('ImportStagingService', () {
    test('matches source phones using the configured owner country', () {
      final staged = ImportStagingService().stage(
        companyId: 'c1',
        companyName: 'Acme',
        rows: [parsedRow(2, 'INV-9', techPhone: '0551234567')],
        roster: [techProfile('sa', 'Saudi Technician', phone: '+966551234567')],
        existingInvoiceKeys: const {},
        fileName: 'june.xlsx',
        defaultCountry: 'SA',
      );

      expect(staged.importableRows.single.job!.technicianId, 'sa');
    });

    test(
      'maintenance needs no units; daily ingestion explicitly dates today',
      () {
        const mapping = {
          0: ImportField.invoiceNumber,
          1: ImportField.clientContact,
        };
        expect(
          const MappingValidator()
              .validate(mapping, requireUnits: false, requireDate: false)
              .canProceed,
          isTrue,
        );
        final rows =
            RowParser(
              mapping: mapping,
              requireUnits: false,
              ingestionDate: DateTime(2026, 12, 8),
            ).parseAll(const [
              ['INV-30', '03001234567'],
            ]);
        final staged = ImportStagingService().stage(
          companyId: 'c1',
          companyName: 'Acme',
          rows: rows,
          roster: const [],
          existingInvoiceKeys: const {},
          fileName: 'calls.xlsx',
          jobType: JobType.maintenance,
        );
        expect(staged.counts.importable, 1);
        expect(staged.importableRows.single.job!.date, DateTime(2026, 12, 8));
        expect(staged.importableRows.single.job!.jobType, JobType.maintenance);
        expect(staged.importableRows.single.job!.totalUnits, 0);
        expect(const MappingValidator().validate(mapping).canProceed, isFalse);
      },
    );

    test('contact-only rows import; blank contacts are blocked', () {
      final staged = stageRows([
        parsedRow(2, 'INV-30', client: '', clientContact: '03001234567'),
        parsedRow(3, 'INV-31', clientContact: ''),
      ]);

      expect(staged.rows[0].status, StagedStatus.ready);
      expect(staged.rows[0].job!.clientName, 'Acme customer 4567');
      expect(staged.rows[0].job!.clientContact, '03001234567');
      expect(staged.rows[0].job!.importMeta['syntheticClientLabel'], isTrue);
      expect(staged.rows[1].status, StagedStatus.invalid);
      expect(staged.rows[1].job, isNull);
      expect(
        staged.rows[1].messages,
        contains(StagedMessages.missingClientContact),
      );
    });

    test('Excel preserves duct/cassette units and customer geography', () {
      final rows =
          RowParser(
            mapping: const {
              0: ImportField.invoiceNumber,
              1: ImportField.clientName,
              2: ImportField.date,
              3: ImportField.ductUnits,
              4: ImportField.cassetteUnits,
              5: ImportField.customerCity,
              6: ImportField.customerArea,
              7: ImportField.clientContact,
            },
          ).parseAll(const [
            [
              'INV-20',
              'Imran',
              '2026-12-08',
              '2',
              '3',
              'Lahore',
              'DHA',
              '03001234567',
            ],
          ]);
      final staged = stageRows(rows);
      final job = staged.importableRows.single.job!;
      expect(job.customerCity, 'Lahore');
      expect(job.customerArea, 'DHA');
      expect(job.unitsForType(AppConstants.unitTypeDuctAc), 2);
      expect(job.unitsForType(AppConstants.unitTypeCassetteAc), 3);
    });

    test('builds a job per row with company, units, meta and technician', () {
      final staged = stageRows([
        parsedRow(
          2,
          'INV-1001',
          units: 3,
          techName: 'muhammad ali',
          extra: {
            ImportField.paymentStatus: JobPaymentStatus.paid,
            ImportField.paidAt: DateTime(2026, 3, 7),
            ImportField.bracketCount: 2,
            ImportField.deliveryAmount: 50.0,
            ImportField.address: 'Block 5',
          },
        ),
      ]);
      final row = staged.rows.single;
      expect(row.status, StagedStatus.warning);
      final job = row.job!;
      expect(job.companyId, 'c1');
      expect(job.companyName, 'Acme');
      expect(job.invoiceNumber, '1001');
      expect(job.unitsForType(AppConstants.unitTypeSplitAc), 3);
      expect(job.technicianId, 't1');
      expect(job.technicianName, 'Muhammad Ali');
      expect(job.technicianPhone, '+923001234567');
      expect(job.paymentStatus, JobPaymentStatus.unpaid);
      expect(job.paidAt, isNull);
      expect(job.importMeta['sourcePaymentStatus'], 'paid');
      expect(job.importMeta['sourcePaidAt'], '2026-03-07T00:00:00.000');
      expect(row.messages, contains(StagedMessages.paymentSeparate));
      expect(job.charges!.bracketCount, 2);
      expect(job.charges!.deliveryAmount, 50);
      expect(job.importMeta['source'], 'import');
      expect(job.importMeta['rowNumber'], 2);
      expect(job.importMeta['fileName'], 'march.xlsx');
      expect(job.importMeta['address'], 'Block 5');
      expect(staged.resolutions, isEmpty);
    });

    test('rows with parser errors or no units are invalid without a job', () {
      final staged = stageRows([
        parsedRow(2, 'A1', issues: const [RowIssue(RowIssueType.invalidDate)]),
        parsedRow(3, 'A2', units: 0),
        parsedRow(4, '', client: 'X'),
      ]);
      expect(
        staged.rows.map((r) => r.status),
        everyElement(StagedStatus.invalid),
      );
      expect(staged.rows.map((r) => r.job), everyElement(isNull));
      expect(staged.counts.invalid, 3);
      expect(staged.rows[0].messages.single, 'rowIssue:invalidDate');
    });

    test('a row without a parsed date is invalid instead of using today', () {
      const row = ParsedImportRow(
        rowNumber: 5,
        values: {
          ImportField.invoiceNumber: 'A3',
          ImportField.clientContact: '03001234567',
        },
        issues: [],
        units: [AcUnit(type: AppConstants.unitTypeSplitAc, quantity: 1)],
      );

      final staged = stageRows([row]);

      expect(staged.rows.single.status, StagedStatus.invalid);
      expect(staged.rows.single.job, isNull);
      expect(staged.rows.single.messages, contains(StagedMessages.dateMissing));
    });

    test('parser warnings and unmatched technicians make a warning row', () {
      final staged = stageRows([
        parsedRow(
          2,
          'A1',
          issues: const [RowIssue(RowIssueType.invalidNumber)],
        ),
        parsedRow(3, 'A2', techName: 'Bilal Hussain'),
      ]);
      expect(staged.rows[0].status, StagedStatus.warning);
      expect(staged.rows[1].status, StagedStatus.warning);
      expect(
        staged.rows[1].messages,
        contains(StagedMessages.technicianUnmatched),
      );
      expect(staged.counts.importable, 2);
      expect(staged.resolutions.single.name, 'Bilal Hussain');
    });

    test(
      'existing invoices are duplicates (frozen normalization, per company)',
      () {
        final staged = stageRows(
          [parsedRow(2, 'INV-77'), parsedRow(3, '78')],
          existing: {DuplicateDetector.keyFor('c1', '77')},
        );
        expect(staged.rows[0].status, StagedStatus.duplicate);
        expect(
          staged.rows[0].messages,
          contains(StagedMessages.duplicateExisting),
        );
        expect(staged.rows[1].status, StagedStatus.ready);
        expect(
          DuplicateDetector.keyFor('c1', 'INV-77'),
          isNot(DuplicateDetector.keyFor('c2', 'INV-77')),
        );
      },
    );

    test('a repeat inside the file is a duplicate; the first row wins', () {
      final staged = stageRows([
        parsedRow(2, '500'),
        parsedRow(3, 'inv-500'),
        parsedRow(4, '500'),
      ]);
      expect(staged.rows[0].status, StagedStatus.ready);
      expect(staged.rows[1].status, StagedStatus.duplicate);
      expect(staged.rows[1].messages, ['duplicateInFile:2']);
      expect(staged.rows[2].status, StagedStatus.duplicate);
      expect(staged.importableRows, hasLength(1));
    });

    test('an invalid first row does not claim the invoice for later rows', () {
      final staged = stageRows([
        parsedRow(2, '500', units: 0),
        parsedRow(3, '500'),
      ]);
      expect(staged.rows[0].status, StagedStatus.invalid);
      expect(staged.rows[1].status, StagedStatus.ready);
    });

    test('owner can skip and re-include a row', () {
      var staged = stageRows([parsedRow(2, '1'), parsedRow(3, '2', units: 0)]);
      staged = staged.withRowSkipped(2, skipped: true);
      expect(staged.rows[0].status, StagedStatus.skipped);
      expect(staged.importableRows, isEmpty);
      staged = staged.withRowSkipped(2, skipped: false);
      expect(staged.rows[0].status, StagedStatus.ready);
      // Invalid rows cannot be skipped into or out of existence.
      expect(
        staged.withRowSkipped(3, skipped: true).rows[1].status,
        StagedStatus.invalid,
      );
    });
  });

  group('DuplicateDetector', () {
    test(
      'looks up distinct invoices in chunks and respects the read cap',
      () async {
        final calls = <String>[];
        var inFlight = 0;
        var peak = 0;
        final detector = DuplicateDetector(
          readCap: 7,
          chunkSize: 3,
          lookup: (invoice, {companyId}) async {
            calls.add(invoice);
            peak = peak < ++inFlight ? inFlight : peak;
            await Future<void>.delayed(Duration.zero);
            inFlight--;
            return invoice == '2'
                ? [
                    const JobModel(
                      invoiceNumber: '2',
                      clientName: 'x',
                      companyId: 'c1',
                    ),
                  ]
                : const <JobModel>[];
          },
        );
        final scan = await detector.scan(
          companyId: 'c1',
          invoiceNumbers: [
            for (var i = 1; i <= 10; i++) '$i',
            'INV-1', // same as 1 after normalization
            '',
          ],
        );
        expect(calls, hasLength(7));
        expect(peak, lessThanOrEqualTo(3));
        expect(scan.checked, 7);
        expect(scan.unchecked, 3);
        expect(scan.capped, isTrue);
        expect(scan.keys, {DuplicateDetector.keyFor('c1', '2')});
      },
    );

    test('stops between chunks when cancelled', () async {
      var cancel = false;
      final detector = DuplicateDetector(
        chunkSize: 2,
        lookup: (invoice, {companyId}) async {
          cancel = true;
          return const <JobModel>[];
        },
      );
      final scan = await detector.scan(
        companyId: 'c1',
        invoiceNumbers: ['1', '2', '3', '4'],
        isCancelled: () => cancel,
      );
      expect(scan.checked, 2);
      expect(scan.unchecked, 2);
    });
  });

  group('ImportWriteBudget', () {
    StagedImport importable(int n) => stageRows([
      for (var i = 0; i < n; i++) parsedRow(i + 2, 'B$i'),
      parsedRow(n + 2, 'bad', units: 0),
    ]);

    test('counts job, claim, intake and chunk checkpoint writes', () {
      final e = ImportWriteBudget.estimate(importable(150), newTechnicians: 2);
      expect(e.jobWrites, 150);
      expect(e.claimWrites, 150);
      expect(e.batchWrites, 1);
      expect(e.technicianWrites, 2);
      expect(e.intakeWrites, 150);
      expect(e.total, 453);
      expect(e.exceedsGuideline, isTrue);
      expect(e.messageKey, ImportWriteBudget.keyLarge);
    });

    test('historical mode omits the daily-invoice intake write', () {
      final e = ImportWriteBudget.estimate(
        importable(150),
        recordIntake: false,
      );
      expect(e.jobWrites, 150);
      expect(e.claimWrites, 150);
      expect(e.intakeWrites, 0);
      expect(e.total, 301);
      expect(e.exceedsGuideline, isFalse);
    });

    test('historical wave refuses estimates above 8000 writes', () {
      final e = ImportWriteBudget.estimate(
        importable(450),
        newTechnicians: 8000,
        recordIntake: false,
      );
      expect(e.exceedsHistoricalWaveCap, isTrue);
      expect(e.total, greaterThan(8000));
    });

    test('flags imports over 400 writes and chunks the checkpoints', () {
      final e = ImportWriteBudget.estimate(importable(450));
      expect(e.batchWrites, 3);
      expect(e.total, 1353);
      expect(e.exceedsGuideline, isTrue);
      expect(e.messageKey, ImportWriteBudget.keyLarge);
    });

    test(
      'large files cost three writes per job and cap at the batch limit',
      () {
        final e = ImportWriteBudget.estimate(
          importable(1500),
          newTechnicians: 0,
        );
        expect(e.total, 1500 * 3 + 8);
        final huge = ImportWriteBudget.estimate(importable(2500));
        expect(huge.jobWrites, AppConstants.maxImportBatchJobIds);
      },
    );

    test('nothing importable costs nothing', () {
      final e = ImportWriteBudget.estimate(
        stageRows([parsedRow(2, 'x', units: 0)]),
      );
      expect(e.total, 0);
      expect(e.exceedsGuideline, isFalse);
    });
  });

  test('unmatched technicians default to an unconfirmed new profile', () {
    final staged = stageRows([parsedRow(2, '1', techName: 'Nadeem')]);
    expect(
      staged.resolutions.single.action,
      TechnicianResolutionAction.createNew,
    );
  });
}
