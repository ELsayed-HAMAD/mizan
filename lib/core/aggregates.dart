import '../data/models.dart';

class CategoryTotal {
  const CategoryTotal({required this.category, required this.totalCents});

  final Category category;
  final int totalCents;
}

class MonthSummary {
  const MonthSummary({
    required this.expenseCents,
    required this.incomeCents,
    required this.expenseByCategory,
    required this.dailyExpenseCents,
    required this.daysInMonth,
  });

  final int expenseCents;
  final int incomeCents;

  /// Expense totals per category, largest first.
  final List<CategoryTotal> expenseByCategory;

  /// Expense total per calendar day; index 0 is the first of the month.
  final List<int> dailyExpenseCents;
  final int daysInMonth;

  int get balanceCents => incomeCents - expenseCents;
  bool get isEmpty => expenseCents == 0 && incomeCents == 0;
}

/// Aggregates one month of transactions into totals, category breakdown and
/// a per-day expense series used by the charts.
MonthSummary summarizeMonth(
  List<TransactionRecord> monthTransactions,
  List<Category> categories,
  DateTime month,
) {
  final byId = {for (final category in categories) category.id: category};
  final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
  final daily = List<int>.filled(daysInMonth, 0);
  final categoryTotals = <int, int>{};
  var expenseCents = 0;
  var incomeCents = 0;

  for (final tx in monthTransactions) {
    if (tx.isExpense) {
      expenseCents += tx.amountCents;
      categoryTotals.update(
        tx.categoryId,
        (value) => value + tx.amountCents,
        ifAbsent: () => tx.amountCents,
      );
      final day = tx.occurredOn.day;
      if (day >= 1 && day <= daysInMonth) {
        daily[day - 1] += tx.amountCents;
      }
    } else {
      incomeCents += tx.amountCents;
    }
  }

  final rows = [
    for (final entry in categoryTotals.entries)
      if (byId.containsKey(entry.key))
        CategoryTotal(category: byId[entry.key]!, totalCents: entry.value),
  ]..sort((a, b) => b.totalCents.compareTo(a.totalCents));

  return MonthSummary(
    expenseCents: expenseCents,
    incomeCents: incomeCents,
    expenseByCategory: rows,
    dailyExpenseCents: daily,
    daysInMonth: daysInMonth,
  );
}

class BudgetRow {
  const BudgetRow({
    required this.category,
    required this.spentCents,
    required this.budgetCents,
  });

  final Category category;
  final int spentCents;
  final int budgetCents;

  double get progress => budgetCents <= 0 ? 0 : spentCents / budgetCents;
  bool get isOver => spentCents > budgetCents;
  int get remainingCents => budgetCents - spentCents;
}

/// Expense categories that carry a monthly budget, most saturated first.
List<BudgetRow> budgetRowsFor(
  List<Category> categories,
  MonthSummary summary,
) {
  final spentByCategory = {
    for (final row in summary.expenseByCategory) row.category.id: row.totalCents,
  };
  return [
    for (final category in categories)
      if (category.isExpense && (category.monthlyBudgetCents ?? 0) > 0)
        BudgetRow(
          category: category,
          spentCents: spentByCategory[category.id] ?? 0,
          budgetCents: category.monthlyBudgetCents!,
        ),
  ]..sort((a, b) => b.progress.compareTo(a.progress));
}

class DayGroup {
  const DayGroup({
    required this.day,
    required this.transactions,
    required this.expenseCents,
    required this.incomeCents,
  });

  final DateTime day;
  final List<TransactionRecord> transactions;
  final int expenseCents;
  final int incomeCents;
}

/// Groups transactions by calendar day, newest day first and newest entry first
/// within each day.
List<DayGroup> groupByDay(List<TransactionRecord> transactions) {
  final byDay = <DateTime, List<TransactionRecord>>{};
  for (final tx in transactions) {
    final day = DateTime(
      tx.occurredOn.year,
      tx.occurredOn.month,
      tx.occurredOn.day,
    );
    byDay.putIfAbsent(day, () => []).add(tx);
  }
  final days = byDay.keys.toList()..sort((a, b) => b.compareTo(a));
  return [
    for (final day in days)
      DayGroup(
        day: day,
        transactions: byDay[day]!
          ..sort((a, b) {
            final byDate = b.occurredOn.compareTo(a.occurredOn);
            if (byDate != 0) return byDate;
            return b.createdAt.compareTo(a.createdAt);
          }),
        expenseCents: byDay[day]!
            .where((tx) => tx.isExpense)
            .fold(0, (sum, tx) => sum + tx.amountCents),
        incomeCents: byDay[day]!
            .where((tx) => !tx.isExpense)
            .fold(0, (sum, tx) => sum + tx.amountCents),
      ),
  ];
}

/// Applies the activity search box and filter chips to a month of transactions.
List<TransactionRecord> filterTransactions(
  List<TransactionRecord> transactions,
  List<Category> categories, {
  String query = '',
  TxType? type,
  int? categoryId,
}) {
  final names = {for (final category in categories) category.id: category.name};
  final needle = query.trim().toLowerCase();
  return [
    for (final tx in transactions)
      if ((type == null || tx.type == type) &&
          (categoryId == null || tx.categoryId == categoryId) &&
          (needle.isEmpty ||
              tx.note.toLowerCase().contains(needle) ||
              (names[tx.categoryId] ?? '').toLowerCase().contains(needle)))
        tx,
  ];
}
