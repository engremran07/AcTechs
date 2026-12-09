import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/features/jobs/providers/job_providers.dart';
import 'package:ac_techs/features/money/data/ac_install_repository.dart';
import 'package:ac_techs/features/money/presentation/ac_installations_screen.dart';
import 'package:ac_techs/features/money/providers/ledger_providers.dart';
import 'package:ac_techs/l10n/app_localizations_en.dart';

import '../../helpers/pump_app.dart';

class _FakeAcInstallRepository implements AcInstallRepository {
  final added = <AcInstallModel>[];
  final updated = <AcInstallModel>[];
  final archived = <String>[];
  final restored = <String>[];

  @override
  Future<String> add(AcInstallModel install) async {
    added.add(install);
    return 'i-new';
  }

  @override
  Future<void> update(AcInstallModel install) async => updated.add(install);

  @override
  Future<void> archive(String id) async => archived.add(id);

  @override
  Future<void> restore(String id) async => restored.add(id);

  @override
  Future<void> deletePermanently(String id) async {}

  @override
  Future<List<AcInstallModel>> fetchMonth(DateTime month, {int limit = 500}) =>
      Future.value(const <AcInstallModel>[]);

  @override
  Stream<List<AcInstallModel>> watchDay(DateTime day) =>
      Stream.value(const <AcInstallModel>[]);
}

void main() {
  final en = AppLocalizationsEn();
  final today = DateTime(2026, 5, 10);

  final install = AcInstallModel(
    id: 'i1',
    splitTotal: 4,
    splitShare: 2,
    note: 'Villa job',
    date: DateTime(2026, 5, 10, 11),
  );

  List<Override> overrides({
    List<AcInstallModel> installs = const [],
    Object? installsError,
    _FakeAcInstallRepository? repo,
    List<JobModel> jobs = const [],
  }) {
    return [
      ledgerTodayProvider.overrideWith((ref) => today),
      dayInstallsProvider.overrideWith(
        (ref, day) => installsError != null
            ? Stream<List<AcInstallModel>>.error(installsError)
            : Stream.value(installs),
      ),
      monthInstallsProvider.overrideWith(
        (ref, month) => Future.value(installs),
      ),
      acInstallRepositoryProvider.overrideWith(
        (ref) => repo ?? _FakeAcInstallRepository(),
      ),
      dayJobsProvider.overrideWith((ref, day) => Stream.value(jobs)),
      jobRangeProvider.overrideWith((ref, query) => Future.value(jobs)),
    ];
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }

  testWidgets('renders the day install records with totals', (tester) async {
    await pumpApp(
      tester,
      const AcInstallationsScreen(),
      surfaceSize: const Size(600, 1600),
      overrides: overrides(installs: [install]),
    );
    await settle(tester);

    expect(find.text(en.installStatsTitle), findsOneWidget);
    // Record card row: personally installed / on invoice (Western digits).
    expect(find.text('2/4'), findsOneWidget);
    expect(find.text('${en.splitAcLabel}: 2/4'), findsOneWidget);
    expect(find.text('Villa job'), findsOneWidget);
    expect(find.text('${en.yourShare}: 2'), findsWidgets);
  });

  testWidgets('shows the empty state for a day without records', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const AcInstallationsScreen(),
      surfaceSize: const Size(600, 1600),
      overrides: overrides(),
    );
    await settle(tester);

    expect(find.text(en.noEntriesToday), findsOneWidget);
  });

  testWidgets('derives per-type unit totals from completed jobs', (
    tester,
  ) async {
    final jobs = [
      JobModel(
        id: 'j1',
        invoiceNumber: '101',
        clientName: 'Imran',
        status: JobStatus.completed,
        acUnits: const [
          AcUnit(type: 'Split AC', quantity: 2),
          AcUnit(type: 'Duct AC'),
        ],
        date: today,
      ),
      JobModel(
        id: 'j2',
        invoiceNumber: '102',
        clientName: 'Ali',
        status: JobStatus.completed,
        acUnits: const [AcUnit(type: 'Split AC')],
        date: today,
      ),
      // Open jobs are not counted.
      JobModel(
        id: 'j3',
        invoiceNumber: '103',
        clientName: 'Zaid',
        status: JobStatus.open,
        acUnits: const [AcUnit(type: 'Window AC', quantity: 5)],
        date: today,
      ),
    ];
    await pumpApp(
      tester,
      const AcInstallationsScreen(),
      surfaceSize: const Size(600, 1600),
      overrides: overrides(installs: [install], jobs: jobs),
    );
    await settle(tester);

    expect(find.text(en.installsFromJobsTitle), findsOneWidget);
    expect(find.text('${en.catSplitAc}: 3'), findsOneWidget);
    expect(find.text('${en.catDuctAc}: 1'), findsOneWidget);
    expect(find.text('${en.catWindowAc}: 5'), findsNothing);
    expect(find.text(en.installsFromJobsTotal(4)), findsOneWidget);
  });

  testWidgets('hides the derived card when no jobs are completed', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const AcInstallationsScreen(),
      surfaceSize: const Size(600, 1600),
      overrides: overrides(
        jobs: [
          JobModel(
            id: 'j1',
            invoiceNumber: '101',
            clientName: 'Imran',
            status: JobStatus.open,
            acUnits: const [AcUnit(type: 'Split AC')],
            date: today,
          ),
        ],
      ),
    );
    await settle(tester);

    expect(find.text(en.installsFromJobsTitle), findsNothing);
  });

  testWidgets('adding a record writes through the repository', (tester) async {
    final repo = _FakeAcInstallRepository();
    await pumpApp(
      tester,
      const AcInstallationsScreen(),
      surfaceSize: const Size(600, 1600),
      overrides: overrides(repo: repo),
    );
    await settle(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // Field order: split total, split share, window total, window share, ...
    await tester.enterText(find.byType(TextFormField).at(0), '3');
    await tester.enterText(find.byType(TextFormField).at(1), '1');
    await tester.tap(find.text(en.save));
    await tester.pumpAndSettle();

    expect(repo.added, hasLength(1));
    expect(repo.added.single.splitTotal, 3);
    expect(repo.added.single.splitShare, 1);
    expect(find.text(en.installationsLogged), findsOneWidget);

    // Let the snackbar expire.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('shows a localized error card when the stream fails', (
    tester,
  ) async {
    final failure = AcInstallException.saveFailed();
    await pumpApp(
      tester,
      const AcInstallationsScreen(),
      surfaceSize: const Size(600, 1600),
      overrides: overrides(installsError: failure),
    );
    await settle(tester);

    expect(find.byType(ErrorCard), findsOneWidget);
    expect(find.text(failure.message('en')), findsOneWidget);
  });
}
