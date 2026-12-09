import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/features/jobs/presentation/share_unit_allocation.dart';
import 'package:ac_techs/features/jobs/presentation/submit_job_shares_editor.dart';
import 'package:ac_techs/l10n/app_localizations_en.dart';

import '../../helpers/pump_app.dart';

const _totals = {
  AppConstants.unitTypeSplitAc: 10,
  AppConstants.unitTypeWindowAc: 4,
  AppConstants.unitTypeFreestandingAc: 5,
  AppConstants.unitTypeCassetteAc: 2,
};

void main() {
  test('save is blocked until every indivisible remainder is assigned', () {
    final even = wholeUnitsPerTechnician(_totals, 3);
    final rows = [
      for (var i = 0; i < 3; i++)
        SubmitJobShareRowData(technicianId: 'tech-$i', unitsByType: even),
    ];
    final l = AppLocalizationsEn();
    expect(
      sharesValidationHint(l, rows: rows, unitsByType: _totals),
      isNotNull,
    );
    rows[2].unitsByType[AppConstants.unitTypeSplitAc] = 4;
    rows[1].unitsByType[AppConstants.unitTypeWindowAc] = 2;
    rows[0].unitsByType[AppConstants.unitTypeFreestandingAc] = 2;
    rows[1].unitsByType[AppConstants.unitTypeFreestandingAc] = 2;
    rows[0].unitsByType[AppConstants.unitTypeCassetteAc] = 1;
    rows[2].unitsByType[AppConstants.unitTypeCassetteAc] = 1;
    expect(sharesValidationHint(l, rows: rows, unitsByType: _totals), isNull);
    rows[0].unitsByType[AppConstants.unitTypeDuctAc] = 1;
    expect(
      sharesValidationHint(l, rows: rows, unitsByType: _totals),
      isNotNull,
    );
  });

  test(
    'two technicians get equal whole units and one freestanding remains',
    () {
      final share = wholeUnitsPerTechnician(_totals, 2);
      expect(share, {
        AppConstants.unitTypeSplitAc: 5,
        AppConstants.unitTypeWindowAc: 2,
        AppConstants.unitTypeFreestandingAc: 2,
        AppConstants.unitTypeCassetteAc: 1,
      });
      expect(
        _totals[AppConstants.unitTypeFreestandingAc]! -
            share[AppConstants.unitTypeFreestandingAc]! * 2,
        1,
      );
    },
  );

  test('three technicians leave indivisible units for owner allocation', () {
    expect(wholeUnitsPerTechnician(_totals, 3), {
      AppConstants.unitTypeSplitAc: 3,
      AppConstants.unitTypeWindowAc: 1,
      AppConstants.unitTypeFreestandingAc: 1,
      AppConstants.unitTypeCassetteAc: 0,
    });
    expect(
      wholeUnitsPerTechnician({
        AppConstants.unitTypeDuctAc: 7,
        AppConstants.unitTypeUninstallWindow: 3,
        AppConstants.unitTypeUninstallCassette: 5,
      }, 3),
      {
        AppConstants.unitTypeDuctAc: 2,
        AppConstants.unitTypeUninstallWindow: 1,
        AppConstants.unitTypeUninstallCassette: 1,
      },
    );
  });

  testWidgets('dropdown exposes all types and preserves separate allocations', (
    tester,
  ) async {
    final units = <String, int>{AppConstants.unitTypeSplitAc: 5};
    await pumpApp(
      tester,
      StatefulBuilder(
        builder: (context, setState) => Scaffold(
          body: ShareUnitAllocation(
            id: 'test',
            totals: {
              ..._totals,
              AppConstants.unitTypeDuctAc: 2,
              AppConstants.unitTypeUninstallWindow: 3,
            },
            allocated: units,
            units: units,
            enabled: true,
            onChanged: (type, quantity) =>
                setState(() => units[type] = quantity),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<DropdownMenuItem<String>>(
            find.byType(DropdownMenuItem<String>, skipOffstage: false),
          )
          .map((item) => item.value)
          .toSet(),
      containsAll(AppConstants.acUnitTypes),
    );
    expect(find.text('Window AC'), findsWidgets);
    await tester.tap(find.text('Window AC').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('test-quantity-Window AC')),
      '2',
    );
    await tester.pump();
    expect(units, {
      AppConstants.unitTypeSplitAc: 5,
      AppConstants.unitTypeWindowAc: 2,
    });
    await tester.enterText(
      find.byKey(const ValueKey('test-quantity-Window AC')),
      '5',
    );
    await tester.pump();
    expect(units[AppConstants.unitTypeWindowAc], 2);
    await tester.enterText(
      find.byKey(const ValueKey('test-quantity-Window AC')),
      '1.5',
    );
    await tester.pump();
    expect(units[AppConstants.unitTypeWindowAc], 2);
  });
}
