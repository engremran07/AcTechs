import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/money/utils/ledger_summary.dart';

void main() {
  group('LedgerSummary.from', () {
    test('is empty for no entries', () {
      final summary = LedgerSummary.from(const [], const []);
      expect(summary.totalIn, 0);
      expect(summary.totalOut, 0);
      expect(summary.net, 0);
      expect(summary.inByCategory, isEmpty);
    });

    test('totals in, out, net and splits work vs home', () {
      final summary = LedgerSummary.from(
        const [
          ExpenseModel(category: 'Petrol', amount: 100),
          ExpenseModel(category: 'Food', amount: 40.5),
          ExpenseModel(category: 'Groceries', amount: 60, expenseType: 'home'),
        ],
        const [
          EarningModel(category: 'Scrap Sale', amount: 300),
          EarningModel(category: 'Bracket', amount: 50),
        ],
      );

      expect(summary.totalIn, 350);
      expect(summary.workOut, 140.5);
      expect(summary.homeOut, 60);
      expect(summary.totalOut, 200.5);
      expect(summary.net, 149.5);
      expect(summary.inCount, 2);
      expect(summary.outCount, 3);
    });

    test('groups by category, largest first', () {
      final summary = LedgerSummary.from(
        const [
          ExpenseModel(category: 'Food', amount: 10),
          ExpenseModel(category: 'Petrol', amount: 30),
          ExpenseModel(category: 'Food', amount: 15),
        ],
        const [
          EarningModel(category: 'Bracket', amount: 5),
          EarningModel(category: 'Scrap Sale', amount: 20),
          EarningModel(category: 'Bracket', amount: 5),
        ],
      );

      expect(summary.outByCategory.keys.toList(), ['Petrol', 'Food']);
      expect(summary.outByCategory['Food'], 25);
      expect(summary.inByCategory.keys.toList(), ['Scrap Sale', 'Bracket']);
      expect(summary.inByCategory['Bracket'], 10);
    });

    test('ignores archived entries and a negative net is preserved', () {
      final summary = LedgerSummary.from(
        const [
          ExpenseModel(category: 'Rent', amount: 500),
          ExpenseModel(category: 'Rent', amount: 999, isDeleted: true),
        ],
        const [
          EarningModel(category: 'Bracket', amount: 100),
          EarningModel(category: 'Bracket', amount: 999, isDeleted: true),
        ],
      );

      expect(summary.totalIn, 100);
      expect(summary.totalOut, 500);
      expect(summary.net, -400);
      expect(summary.outCount, 1);
    });
  });

  group('LedgerSummary.byDay', () {
    test('groups entries per calendar day, newest first, skipping undated', () {
      final days = LedgerSummary.byDay(
        [
          ExpenseModel(
            category: 'Petrol',
            amount: 20,
            date: DateTime(2026, 3, 1, 8),
          ),
          const ExpenseModel(category: 'Undated', amount: 999),
        ],
        [
          EarningModel(
            category: 'Bracket',
            amount: 70,
            date: DateTime(2026, 3, 1, 20),
          ),
          EarningModel(
            category: 'Scrap Sale',
            amount: 10,
            date: DateTime(2026, 3, 3, 9),
          ),
        ],
      );

      expect(days.keys.toList(), [DateTime(2026, 3, 3), DateTime(2026, 3, 1)]);
      expect(days[DateTime(2026, 3, 1)]!.net, 50);
      expect(days[DateTime(2026, 3, 3)]!.totalOut, 0);
      expect(days[DateTime(2026, 3, 3)]!.totalIn, 10);
    });
  });
}
