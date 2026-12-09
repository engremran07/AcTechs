import 'package:ac_techs/core/models/models.dart';

/// Totals for a set of owner ledger entries. Archived entries are ignored.
///
/// "In" is earnings, "out" is expenses; expenses split into work vs home.
class LedgerSummary {
  const LedgerSummary({
    required this.totalIn,
    required this.workOut,
    required this.homeOut,
    required this.inByCategory,
    required this.outByCategory,
    required this.inCount,
    required this.outCount,
  });

  static const LedgerSummary empty = LedgerSummary(
    totalIn: 0,
    workOut: 0,
    homeOut: 0,
    inByCategory: <String, double>{},
    outByCategory: <String, double>{},
    inCount: 0,
    outCount: 0,
  );

  final double totalIn;
  final double workOut;
  final double homeOut;

  /// Category → amount, largest first.
  final Map<String, double> inByCategory;
  final Map<String, double> outByCategory;
  final int inCount;
  final int outCount;

  double get totalOut => workOut + homeOut;
  double get net => totalIn - totalOut;

  factory LedgerSummary.from(
    Iterable<ExpenseModel> expenses,
    Iterable<EarningModel> earnings,
  ) {
    final acc = _Accumulator();
    for (final earning in earnings) {
      if (earning.isDeleted) continue;
      acc.addIn(earning.category, earning.amount);
    }
    for (final expense in expenses) {
      if (expense.isDeleted) continue;
      acc.addOut(expense.category, expense.amount, home: expense.isHome);
    }
    return acc.build();
  }

  /// One summary per calendar day (entries without a date are skipped),
  /// newest day first.
  static Map<DateTime, LedgerSummary> byDay(
    Iterable<ExpenseModel> expenses,
    Iterable<EarningModel> earnings,
  ) {
    final expensesByDay = <DateTime, List<ExpenseModel>>{};
    final earningsByDay = <DateTime, List<EarningModel>>{};
    DateTime? dayOf(DateTime? date) =>
        date == null ? null : DateTime(date.year, date.month, date.day);

    for (final expense in expenses) {
      final day = dayOf(expense.date);
      if (day != null) (expensesByDay[day] ??= []).add(expense);
    }
    for (final earning in earnings) {
      final day = dayOf(earning.date);
      if (day != null) (earningsByDay[day] ??= []).add(earning);
    }
    final days = {...expensesByDay.keys, ...earningsByDay.keys}.toList()
      ..sort((a, b) => b.compareTo(a));
    return {
      for (final day in days)
        day: LedgerSummary.from(
          expensesByDay[day] ?? const <ExpenseModel>[],
          earningsByDay[day] ?? const <EarningModel>[],
        ),
    };
  }
}

class _Accumulator {
  double totalIn = 0;
  double workOut = 0;
  double homeOut = 0;
  int inCount = 0;
  int outCount = 0;
  final Map<String, double> inByCategory = {};
  final Map<String, double> outByCategory = {};

  void addIn(String category, double amount) {
    totalIn += amount;
    inCount++;
    inByCategory.update(category, (v) => v + amount, ifAbsent: () => amount);
  }

  void addOut(String category, double amount, {required bool home}) {
    if (home) {
      homeOut += amount;
    } else {
      workOut += amount;
    }
    outCount++;
    outByCategory.update(category, (v) => v + amount, ifAbsent: () => amount);
  }

  LedgerSummary build() => LedgerSummary(
    totalIn: totalIn,
    workOut: workOut,
    homeOut: homeOut,
    inByCategory: _sorted(inByCategory),
    outByCategory: _sorted(outByCategory),
    inCount: inCount,
    outCount: outCount,
  );

  static Map<String, double> _sorted(Map<String, double> source) {
    final entries = source.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map<String, double>.unmodifiable({
      for (final e in entries) e.key: e.value,
    });
  }
}
