import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/features/companies/data/company_repository.dart';
import 'package:ac_techs/features/companies/presentation/companies_screen.dart';
import 'package:ac_techs/features/companies/providers/company_providers.dart';

import '../../helpers/pump_app.dart';

class FakeCompanyRepository implements CompanyRepository {
  final saved = <CompanyModel>[];
  final toggled = <(String, bool)>[];
  bool failSave = false;

  @override
  OwnerPaths get paths => throw UnimplementedError();

  @override
  Stream<List<CompanyModel>> watchAll() => Stream.value(const <CompanyModel>[]);

  @override
  Future<CompanyModel> save(CompanyModel company) async {
    if (failSave) throw NetworkException.syncFailed();
    saved.add(company);
    return company;
  }

  @override
  Future<void> setActive(String id, bool active) async {
    toggled.add((id, active));
  }
}

void main() {
  const surface = Size(600, 1200);

  testWidgets('renders companies with an inactive badge', (tester) async {
    final companies = [
      const CompanyModel(id: 'c1', name: 'Alpha AC'),
      const CompanyModel(id: 'c2', name: 'Beta Cooling', isActive: false),
    ];
    await pumpApp(
      tester,
      const CompaniesScreen(),
      surfaceSize: surface,
      overrides: [
        companiesProvider.overrideWith((ref) => Stream.value(companies)),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.text('Alpha AC'), findsOneWidget);
    expect(find.text('Beta Cooling'), findsOneWidget);
    expect(find.text('Inactive'), findsOneWidget);
  });

  testWidgets('shows the empty state when there are no companies', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const CompaniesScreen(),
      surfaceSize: surface,
      overrides: [
        companiesProvider.overrideWith(
          (ref) => Stream.value(const <CompanyModel>[]),
        ),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.text('No companies yet'), findsOneWidget);
  });

  testWidgets('shows an error card when the stream fails', (tester) async {
    await pumpApp(
      tester,
      const CompaniesScreen(),
      surfaceSize: surface,
      overrides: [
        companiesProvider.overrideWith(
          (ref) =>
              Stream<List<CompanyModel>>.error(NetworkException.syncFailed()),
        ),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.byType(ErrorCard), findsOneWidget);
  });

  testWidgets('adding a company saves it through the repository', (
    tester,
  ) async {
    final repo = FakeCompanyRepository();
    await pumpApp(
      tester,
      const CompaniesScreen(),
      surfaceSize: surface,
      overrides: [
        companiesProvider.overrideWith(
          (ref) => Stream.value(const <CompanyModel>[]),
        ),
        companyRepositoryProvider.overrideWithValue(repo),
      ],
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Invoice Prefix'), findsNothing);
    expect(find.byType(TextFormField), findsNWidgets(3));
    expect(find.widgetWithText(FilledButton, 'Save'), findsNothing);
    expect(find.widgetWithText(TextButton, 'Cancel'), findsNothing);
    await tester.enterText(find.byType(TextFormField).first, 'Gamma AC');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(repo.saved, hasLength(1));
    expect(repo.saved.single.name, 'Gamma AC');
    expect(repo.saved.single.isActive, isTrue);
    expect(repo.saved.single.invoicePeriodStartDay, 1);
    expect(repo.saved.single.invoicePeriodEndDay, 31);
    expect(find.text('Company created successfully!'), findsOneWidget);
  });

  for (final (size, keyboard) in [
    (const Size(360, 640), 280.0),
    (const Size(640, 360), 180.0),
  ]) {
    testWidgets('name field stays usable above keyboard at $size', (
      tester,
    ) async {
      final repo = FakeCompanyRepository();
      await pumpApp(
        tester,
        const CompaniesScreen(),
        surfaceSize: size,
        overrides: [
          companiesProvider.overrideWith(
            (ref) => Stream.value(const <CompanyModel>[]),
          ),
          companyRepositoryProvider.overrideWithValue(repo),
        ],
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'Compact AC');
      tester.view.viewInsets = FakeViewPadding(
        bottom: keyboard * tester.view.devicePixelRatio,
      );
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();

      final name = find.byType(TextFormField).first;
      expect(name.hitTestable(), findsOneWidget);
      expect(
        tester.getRect(name).bottom,
        lessThanOrEqualTo(size.height - keyboard),
      );
      expect(tester.takeException(), isNull);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(repo.saved.single.name, 'Compact AC');
    });
  }

  testWidgets('a blank company name prevents saving', (tester) async {
    final repo = FakeCompanyRepository();
    await pumpApp(
      tester,
      const CompaniesScreen(),
      surfaceSize: surface,
      overrides: [
        companiesProvider.overrideWith(
          (ref) => Stream.value(const <CompanyModel>[]),
        ),
        companyRepositoryProvider.overrideWithValue(repo),
      ],
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '   ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(repo.saved, isEmpty);
    expect(find.text('Enter a company name'), findsOneWidget);
    expect(find.byType(CompanyFormSheet), findsOneWidget);
  });

  testWidgets('editing retains the logo, active state and billing period', (
    tester,
  ) async {
    final repo = FakeCompanyRepository();
    const company = CompanyModel(
      id: 'c1',
      name: 'Old AC',
      logoBase64: 'existing-logo',
      isActive: false,
      invoicePeriodStartDay: 26,
      invoicePeriodEndDay: 25,
    );
    await pumpApp(
      tester,
      const CompaniesScreen(),
      surfaceSize: surface,
      overrides: [
        companiesProvider.overrideWith((ref) => Stream.value([company])),
        companyRepositoryProvider.overrideWithValue(repo),
      ],
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Old AC'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'New AC');
    // Dismissing the sheet (system back) saves the edit.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(repo.saved.single.name, 'New AC');
    expect(repo.saved.single.logoBase64, 'existing-logo');
    expect(repo.saved.single.isActive, isFalse);
    expect(repo.saved.single.invoicePeriodStartDay, 26);
    expect(repo.saved.single.invoicePeriodEndDay, 25);
  });

  testWidgets('save errors keep the form open and allow retry', (tester) async {
    final repo = FakeCompanyRepository()..failSave = true;
    await pumpApp(
      tester,
      const CompaniesScreen(),
      surfaceSize: surface,
      overrides: [
        companiesProvider.overrideWith(
          (ref) => Stream.value(const <CompanyModel>[]),
        ),
        companyRepositoryProvider.overrideWithValue(repo),
      ],
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Retry AC');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.byType(CompanyFormSheet), findsOneWidget);
    expect(
      find.text(NetworkException.syncFailed().message('en')),
      findsOneWidget,
    );
    expect(repo.saved, isEmpty);

    repo.failSave = false;
    await tester.showKeyboard(find.byType(TextFormField).first);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(repo.saved.single.name, 'Retry AC');
    expect(find.byType(CompanyFormSheet), findsNothing);
  });

  testWidgets('dismissing an untouched new form discards it', (tester) async {
    final repo = FakeCompanyRepository();
    await pumpApp(
      tester,
      const CompaniesScreen(),
      surfaceSize: surface,
      overrides: [
        companiesProvider.overrideWith(
          (ref) => Stream.value(const <CompanyModel>[]),
        ),
        companyRepositoryProvider.overrideWithValue(repo),
      ],
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(CompanyFormSheet), findsNothing);
    expect(repo.saved, isEmpty);
  });

  testWidgets('deactivating a company calls setActive', (tester) async {
    final repo = FakeCompanyRepository();
    final companies = [const CompanyModel(id: 'c1', name: 'Alpha AC')];
    await pumpApp(
      tester,
      const CompaniesScreen(),
      surfaceSize: surface,
      overrides: [
        companiesProvider.overrideWith((ref) => Stream.value(companies)),
        companyRepositoryProvider.overrideWithValue(repo),
      ],
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deactivate'));
    await tester.pumpAndSettle();

    expect(repo.toggled, hasLength(1));
    expect(repo.toggled.single.$1, 'c1');
    expect(repo.toggled.single.$2, isFalse);
    expect(find.text('Company deactivated'), findsOneWidget);
  });

  testWidgets('renders right-to-left in Urdu', (tester) async {
    await pumpApp(
      tester,
      const CompaniesScreen(),
      locale: const Locale('ur'),
      surfaceSize: surface,
      overrides: [
        companiesProvider.overrideWith(
          (ref) => Stream.value(const <CompanyModel>[]),
        ),
      ],
    );
    await tester.pumpAndSettle();

    final title = find.text('کمپنیاں');
    expect(title, findsOneWidget);
    expect(Directionality.of(tester.element(title)), TextDirection.rtl);
  });
}
