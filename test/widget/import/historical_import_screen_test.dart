import 'dart:typed_data';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/companies/providers/company_providers.dart';
import 'package:ac_techs/features/import/data/import_preset_repository.dart';
import 'package:ac_techs/features/import/mapping/header_scanner.dart';
import 'package:ac_techs/features/import/presentation/historical_import_screen.dart';
import 'package:ac_techs/features/import/presentation/import_file_providers.dart';
import 'package:ac_techs/features/import/providers/import_mapping_providers.dart';
import 'package:ac_techs/features/import/providers/import_staging_providers.dart';
import 'package:ac_techs/features/import/staging/duplicate_detector.dart';
import 'package:ac_techs/features/import/staging/import_commit_service.dart';
import 'package:ac_techs/features/import/staging/import_rollback_service.dart';
import 'package:ac_techs/features/technicians/providers/technician_providers.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

import '../../helpers/pump_app.dart';

const _company = CompanyModel(id: 'c1', name: 'Cool Air');

const _roster = [
  TechnicianProfile(
    id: 't1',
    name: 'Imran',
    phones: [
      TechnicianPhone(e164: '+923001234567', country: 'PK', isPrimary: true),
    ],
  ),
];

const _oldBatch = ImportBatch(
  id: 'b-old',
  companyId: 'c1',
  companyName: 'Cool Air',
  fileName: 'old.xlsx',
  importedCount: 3,
  jobIds: ['x1', 'x2', 'x3'],
);

const _goodRows = [
  ['Date', 'Invoice No', 'Client Contact', 'Split', 'Technician'],
  ['12/01/2024', 'INV-1', '03001234567', '2', 'Imran'],
  ['13/01/2024', 'INV-2', '03007654321', '1', 'Imran'],
];

const _unknownRows = [
  ['AAA', 'BBB', 'CCC'],
  ['red', 'blue', 'green'],
  ['rose', 'cyan', 'lime'],
];

void main() {
  testWidgets('wizard walks from source to mapping with detected columns', (
    tester,
  ) async {
    final created = <JobModel>[];
    await pumpApp(
      tester,
      const HistoricalImportScreen(),
      surfaceSize: const Size(900, 1800),
      overrides: _overrides(rows: _goodRows, created: created),
    );
    await tester.pumpAndSettle();
    final l = _l10n(tester);

    expect(find.text(l.importSourceHint), findsOneWidget);
    expect(_nextButton(tester, l.importNext).onPressed, isNull);

    await _selectCompanyAndFile(tester, l);
    expect(find.text('jobs.xlsx'), findsOneWidget);

    await _tapNext(tester, l.importNext);

    expect(find.text(l.importMappingHint), findsOneWidget);
    // The header scan + column matcher pre-filled the dropdowns.
    expect(find.text(l.importFieldInvoiceNumber), findsOneWidget);
    expect(find.text(l.importFieldSplitUnits), findsOneWidget);
    expect(_mappingButton(tester).onPressed, isNotNull);
  });

  testWidgets('mapping action stays visible and tappable on a compact phone', (
    tester,
  ) async {
    final created = <JobModel>[];
    await pumpApp(
      tester,
      const HistoricalImportScreen(),
      surfaceSize: const Size(360, 640),
      bottomInset: 120,
      overrides: _overrides(rows: _goodRows, created: created),
    );
    await tester.pumpAndSettle();
    final l = _l10n(tester);

    await _selectCompanyAndFile(tester, l);
    await _tapNext(tester, l.importNext);

    final button = _mappingButton(tester);
    expect(find.text(l.importMappingContinue), findsOneWidget);
    expect(button.onPressed, isNotNull);
    expect(find.text(l.importColumnExamples), findsWidgets);
    final buttonFinder = find.byKey(const ValueKey('import-continue-mapping'));
    final rect = tester.getRect(buttonFinder);
    expect(rect.bottom, lessThanOrEqualTo(640 - 120));
    expect(rect.top, greaterThan(0));
    await tester.drag(
      find.byKey(const ValueKey('import-mapping-scroll')),
      const Offset(0, -1600),
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(buttonFinder).bottom, lessThanOrEqualTo(640 - 120));
    await tester.tap(buttonFinder);
    await tester.pumpAndSettle();
    expect(find.text(l.importRowsWillImport(2)), findsOneWidget);
    expect(find.text(l.importControlTotalsTitle), findsOneWidget);
    expect(created, isEmpty);
  });

  testWidgets('large phone mapping keeps the bottom bar pinned and visible', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const HistoricalImportScreen(),
      surfaceSize: const Size(1080, 2340),
      bottomInset: 120,
      overrides: _overrides(rows: _goodRows, created: <JobModel>[]),
    );
    await tester.pumpAndSettle();
    final l = _l10n(tester);

    await _selectCompanyAndFile(tester, l);
    await _tapNext(tester, l.importNext);

    final buttonRect = tester.getRect(
      find.byKey(const ValueKey('import-continue-mapping')),
    );
    expect(buttonRect.bottom, lessThanOrEqualTo(2340 - 120));
    expect(buttonRect.height, greaterThan(40));

    final listRect = tester.getRect(
      find.byKey(const ValueKey('import-mapping-scroll')),
    );
    expect(listRect.bottom, lessThanOrEqualTo(buttonRect.top));
  });

  testWidgets('invalid mapping keeps disabled continue action visible', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const HistoricalImportScreen(),
      surfaceSize: const Size(360, 640),
      overrides: _overrides(rows: _unknownRows, created: <JobModel>[]),
    );
    await tester.pumpAndSettle();
    final l = _l10n(tester);

    await _selectCompanyAndFile(tester, l);
    await _tapNext(tester, l.importNext);

    final button = _mappingButton(tester);
    expect(find.text(l.importMappingContinue), findsOneWidget);
    expect(button.onPressed, isNull);
    final rect = tester.getRect(
      find.byKey(const ValueKey('import-continue-mapping')),
    );
    expect(rect.bottom, lessThanOrEqualTo(640));
    expect(rect.top, greaterThan(0));
  });

  testWidgets('shows workbook structure and formula warnings before mapping', (
    tester,
  ) async {
    const rows = [
      ['Date', 'Invoice No', 'Client Contact', 'Split'],
      ['12/01/2024', '=CONCAT("INV-",1)', '03001234567', '1'],
      ['Date', 'Invoice No', 'Client Contact', 'Split'],
    ];
    final sheet = _scan(
      rows,
      formulaCells: const [SourceCellPosition(rowIndex: 1, columnIndex: 1)],
    );
    final created = <JobModel>[];
    await pumpApp(
      tester,
      const HistoricalImportScreen(),
      surfaceSize: const Size(900, 1800),
      overrides: _overrides(
        rows: rows,
        created: created,
        scanResult: WorkbookScanResult(
          sheets: [sheet],
          emptySheetNames: const ['Empty'],
          sheetsWithoutHeaders: const ['Notes'],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final l = _l10n(tester);

    await _selectCompanyAndFile(tester, l);

    expect(find.text(l.importScanVisibilityUnavailable), findsOneWidget);
    expect(find.text(l.importScanEmptySheets(1)), findsOneWidget);
    expect(find.text(l.importScanEmptySheetNames('Empty')), findsOneWidget);
    expect(find.text(l.importScanNoHeaderSheets(1)), findsOneWidget);
    expect(find.text(l.importScanNoHeaderSheetNames('Notes')), findsOneWidget);
    expect(find.text(l.importScanFormulaCells(1)), findsOneWidget);
    expect(find.text(l.importScanRepeatedHeaders(1)), findsOneWidget);
    expect(created, isEmpty);
  });

  testWidgets('mapping step blocks on missing required fields', (tester) async {
    final created = <JobModel>[];
    await pumpApp(
      tester,
      const HistoricalImportScreen(),
      surfaceSize: const Size(900, 1800),
      overrides: _overrides(rows: _unknownRows, created: created),
    );
    await tester.pumpAndSettle();
    final l = _l10n(tester);

    await _selectCompanyAndFile(tester, l);
    await _tapNext(tester, l.importNext);

    expect(
      find.text(l.importMapIssueMissingRequired(l.importFieldInvoiceNumber)),
      findsOneWidget,
    );
    expect(
      find.text(l.importMapIssueMissingRequired(l.importFieldDate)),
      findsOneWidget,
    );
    expect(
      find.text(l.importMapIssueMissingRequired(l.importFieldClientContact)),
      findsOneWidget,
    );
    expect(find.text(l.importMapIssueMissingUnits), findsOneWidget);
    expect(_mappingButton(tester).onPressed, isNull);
    expect(created, isEmpty);
  });

  testWidgets('preview stages rows and commit writes jobs with a batch id', (
    tester,
  ) async {
    final created = <JobModel>[];
    await pumpApp(
      tester,
      const HistoricalImportScreen(),
      surfaceSize: const Size(900, 1800),
      overrides: _overrides(
        rows: _goodRows,
        created: created,
        recent: const [_oldBatch],
      ),
    );
    await tester.pumpAndSettle();
    final l = _l10n(tester);

    await _selectCompanyAndFile(tester, l);
    await _tapNext(tester, l.importNext);
    await _tapNext(tester, l.importNext);

    expect(find.text(l.importRowsWillImport(2)), findsOneWidget);
    expect(find.text(l.importBudgetOk(5)), findsOneWidget);

    await _tapNext(tester, l.importStartCommit(2));

    expect(created.length, 2);
    // createJob stores the InvoiceUtils-normalized number (frozen contract).
    expect(created.first.invoiceNumber, '1');
    expect(created.first.clientName, 'Cool Air customer 4567');
    expect(created.first.clientContact, '+923001234567');
    expect(created.first.technicianId, 't1');
    expect(created.first.technicianName, 'Imran');
    expect(created.first.date, DateTime(2024, 1, 12));
    expect(created.first.importMeta['sheetName'], 'Sheet1');
    expect(created.first.importMeta['rowNumber'], 2);
    expect(created.last.date, DateTime(2024, 1, 13));
    expect(find.text(l.importCommitDone(2)), findsOneWidget);
    expect(find.text(l.importBatchLabel('batch-1')), findsOneWidget);
    // Recent batches are listed with a rollback action.
    expect(find.text('old.xlsx'), findsOneWidget);
    expect(find.text(l.importRollbackAction), findsWidgets);
  });

  testWidgets('rows need contact, but do not need a client name', (
    tester,
  ) async {
    final created = <JobModel>[];
    await pumpApp(
      tester,
      const HistoricalImportScreen(),
      surfaceSize: const Size(900, 1800),
      overrides: _overrides(
        rows: const [
          ['Date', 'Invoice No', 'Client Contact', 'Split'],
          ['12/01/2024', 'INV-10', '03001234567', '1'],
          ['13/01/2024', 'INV-11', '', '1'],
        ],
        created: created,
      ),
    );
    await tester.pumpAndSettle();
    final l = _l10n(tester);

    await _selectCompanyAndFile(tester, l);
    await _tapNext(tester, l.importNext);
    await _tapNext(tester, l.importNext);

    expect(find.text(l.importRowsWillImport(1)), findsOneWidget);
    expect(find.text(l.importStagedMissingClientContact), findsOneWidget);
    await _tapNext(tester, l.importStartCommit(1));

    expect(created, hasLength(1));
    expect(created.single.clientName, 'Cool Air customer 4567');
    expect(created.single.clientContact, '+923001234567');
  });

  testWidgets('new technician needs confirmation and can omit phone details', (
    tester,
  ) async {
    final created = <JobModel>[];
    final savedTechnicians = <TechnicianProfile>[];
    await pumpApp(
      tester,
      const HistoricalImportScreen(),
      surfaceSize: const Size(900, 1800),
      overrides: _overrides(
        rows: const [
          [
            'Date',
            'Invoice No',
            'Client Name',
            'Client Contact',
            'Split',
            'Technician',
          ],
          ['12/01/2024', 'INV-3', 'Ali Khan', '03001234567', '2', 'Zabe'],
        ],
        created: created,
        savedTechnicians: savedTechnicians,
      ),
    );
    await tester.pumpAndSettle();
    final l = _l10n(tester);

    await _selectCompanyAndFile(tester, l);
    await _tapNext(tester, l.importNext);
    await _tapNext(tester, l.importNext);

    expect(find.text(l.importResolutionContactLaterHint), findsOneWidget);
    expect(savedTechnicians, isEmpty);

    await tester.tap(find.byKey(const ValueKey('import-resolution-n:zabe')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.importResolutionConfirmCreate).last);
    await tester.pumpAndSettle();
    await _tapNext(tester, l.importStartCommit(1));

    expect(savedTechnicians, hasLength(1));
    expect(savedTechnicians.single.name, 'Zabe');
    expect(savedTechnicians.single.phones, isEmpty);
    expect(created.single.technicianId, 'new-tech-1');
  });

  for (final todayOnly in [true, false]) {
    testWidgets('maintenance import keeps selected period ($todayOnly)', (
      tester,
    ) async {
      final created = <JobModel>[];
      await pumpApp(
        tester,
        HistoricalImportScreen(
          todayOnly: todayOnly,
          initialJobType: JobType.maintenance,
        ),
        surfaceSize: const Size(900, 1800),
        overrides: _overrides(
          rows: const [
            ['Date', 'Invoice No', 'Client Contact', 'Technician'],
            ['12/01/2024', 'INV-1', '03001234567', 'Imran'],
          ],
          created: created,
        ),
      );
      await tester.pumpAndSettle();
      final l = _l10n(tester);
      await _selectCompanyAndFile(tester, l);
      await _tapNext(tester, l.importNext);
      await _tapNext(tester, l.importNext);
      expect(find.text(l.importRowsWillImport(1)), findsOneWidget);
      await _tapNext(tester, l.importStartCommit(1));
      expect(created, hasLength(1));
      expect(created.single.jobType, JobType.maintenance);
      expect(created.single.acUnits, isEmpty);
      final now = DateTime.now();
      expect(
        created.single.date,
        todayOnly
            ? DateTime(now.year, now.month, now.day)
            : DateTime(2024, 1, 12),
      );
    });
  }

  testWidgets('mirrors to RTL for Urdu', (tester) async {
    await pumpApp(
      tester,
      const HistoricalImportScreen(),
      locale: const Locale('ur'),
      overrides: _overrides(rows: _goodRows, created: <JobModel>[]),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(HistoricalImportScreen));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(find.text(_l10n(tester).importSourceHint), findsOneWidget);
  });
}

AppLocalizations _l10n(WidgetTester tester) {
  return AppLocalizations.of(
    tester.element(find.byType(HistoricalImportScreen)),
  )!;
}

FilledButton _nextButton(WidgetTester tester, String label) {
  return tester.widget<FilledButton>(find.widgetWithText(FilledButton, label));
}

FilledButton _mappingButton(WidgetTester tester) {
  return tester.widget<FilledButton>(
    find.byKey(const ValueKey('import-continue-mapping')),
  );
}

Future<void> _tapNext(WidgetTester tester, String label) async {
  final mappingContinue = find.byKey(const ValueKey('import-continue-mapping'));
  await tester.tap(
    mappingContinue.evaluate().isNotEmpty
        ? mappingContinue
        : find.widgetWithText(FilledButton, label),
  );
  await tester.pumpAndSettle();
}

Future<void> _selectCompanyAndFile(
  WidgetTester tester,
  AppLocalizations l,
) async {
  await tester.tap(find.byType(DropdownButtonFormField<String>).first);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Cool Air').last);
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    find.text(l.uploadExcel),
    250,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text(l.uploadExcel));
  await tester.pumpAndSettle();
  await tester.tap(find.text(l.uploadExcel));
  await tester.pumpAndSettle();
}

ScannedSheet _scan(
  List<List<String>> rows, {
  List<SourceCellPosition> formulaCells = const [],
}) {
  final sheet = const HeaderScanner().scan(
    'Sheet1',
    rows,
    formulaCells: formulaCells,
  );
  if (sheet == null) {
    throw StateError('Test sheet has no detectable header row');
  }
  return sheet;
}

List<Override> _overrides({
  required List<List<String>> rows,
  required List<JobModel> created,
  WorkbookScanResult? scanResult,
  List<TechnicianProfile>? savedTechnicians,
  List<ImportBatch> recent = const [],
}) {
  final sheet = _scan(rows);
  final result =
      scanResult ??
      WorkbookScanResult(
        sheets: [sheet],
        emptySheetNames: const [],
        sheetsWithoutHeaders: const [],
      );
  return [
    companiesProvider.overrideWith(
      (ref) => Stream.value(const <CompanyModel>[_company]),
    ),
    techniciansProvider.overrideWith((ref) => Stream.value(_roster)),
    importPresetsForCompanyProvider.overrideWith(
      (ref, companyId) => Stream.value(const <ImportPreset>[]),
    ),
    recentImportBatchesProvider.overrideWith((ref) => Stream.value(recent)),
    importPresetRepositoryProvider.overrideWithValue(_FakePresetRepository()),
    excelFilePickerProvider.overrideWithValue(
      () async => PickedExcelFile(name: 'jobs.xlsx', bytes: Uint8List(0)),
    ),
    workbookScannerProvider.overrideWithValue((bytes) async => result),
    duplicateDetectorProvider.overrideWithValue(
      DuplicateDetector(
        lookup: (invoiceNumber, {companyId}) async => const <JobModel>[],
      ),
    ),
    importCommitServiceProvider.overrideWithValue(
      ImportCommitService(
        createJob: (job, {bool recordIntake = true}) async {
          created.add(job);
          return 'job-${created.length}';
        },
        saveTechnician: (profile) async {
          final saved = profile.copyWith(
            id: 'new-tech-${(savedTechnicians?.length ?? 0) + 1}',
          );
          savedTechnicians?.add(saved);
          return saved;
        },
        saveBatch: (batch) async =>
            batch.id.isEmpty ? batch.copyWith(id: 'batch-1') : batch,
      ),
    ),
    importRollbackServiceProvider.overrideWithValue(
      ImportRollbackService(
        deleteJob: (_) async {},
        markRolledBack: (_) async {},
      ),
    ),
  ];
}

class _FakePresetRepository implements ImportPresetRepository {
  final List<ImportPreset> saved = [];

  @override
  OwnerPaths get paths => throw UnimplementedError();

  @override
  Stream<List<ImportPreset>> watchForCompany(String companyId) =>
      Stream.value(const <ImportPreset>[]);

  @override
  Future<ImportPreset> save(ImportPreset preset) async {
    final stored = preset.id.isEmpty ? preset.copyWith(id: 'p1') : preset;
    saved.add(stored);
    return stored;
  }

  @override
  Future<void> delete(String id) async {}

  @override
  Future<void> markUsed(String id) async {}
}
