import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/core/aggregates.dart';
import 'package:mizan/core/format.dart';
import 'package:mizan/data/models.dart';

Category category(int id, String name, TxType type, {int? budget}) => Category(
      id: id,
      name: name,
      type: type,
      icon: 'other',
      color: 0xFF1D4B3B,
      sortOrder: 0,
      monthlyBudgetCents: budget,
    );

TransactionRecord tx(
  int id,
  int cents,
  TxType type,
  int categoryId,
  DateTime on,
) =>
    TransactionRecord(
      id: id,
      amountCents: cents,
      type: type,
      categoryId: categoryId,
      occurredOn: on,
      createdAt: on,
    );

void main() {
  final food = category(1, 'Food', TxType.expense, budget: 10000);
  final rent = category(2, 'Rent', TxType.expense, budget: 50000);
  final salary = category(3, 'Salary', TxType.income);
  final categories = [food, rent, salary];
  final month = DateTime(2026, 12);

  group('summarizeMonth', () {
    test('totals, category order and daily series', () {
      final transactions = [
        tx(1, 4250, TxType.expense, 1, DateTime(2026, 12, 2)),
        tx(2, 1500, TxType.expense, 1, DateTime(2026, 12, 2)),
        tx(3, 120000, TxType.income, 3, DateTime(2026, 12, 1)),
        tx(4, 50000, TxType.expense, 2, DateTime(2026, 12, 31)),
      ];
      final summary = summarizeMonth(transactions, categories, month);

      expect(summary.expenseCents, 55750);
      expect(summary.incomeCents, 120000);
      expect(summary.balanceCents, 64250);
      expect(summary.daysInMonth, 31);
      expect(summary.dailyExpenseCents.length, 31);
      expect(summary.dailyExpenseCents[1], 5750);
      expect(summary.dailyExpenseCents[30], 50000);
      expect(summary.expenseByCategory.first.category.id, 2);
      expect(summary.expenseByCategory.last.category.id, 1);
      expect(summary.isEmpty, isFalse);
    });

    test('empty month reports zero totals', () {
      final summary = summarizeMonth(const [], categories, month);
      expect(summary.isEmpty, isTrue);
      expect(summary.dailyExpenseCents.length, 31);
      expect(summary.expenseByCategory, isEmpty);
    });

    test('transactions from unknown categories are excluded from breakdown', () {
      final summary = summarizeMonth(
        [tx(9, 1000, TxType.expense, 99, DateTime(2026, 12, 5))],
        categories,
        month,
      );
      expect(summary.expenseCents, 1000);
      expect(summary.expenseByCategory, isEmpty);
    });
  });

  group('budgetRowsFor', () {
    test('keeps only budgeted expense categories, most saturated first', () {
      final summary = summarizeMonth(
        [
          tx(1, 9500, TxType.expense, 1, DateTime(2026, 12, 3)),
          tx(2, 20000, TxType.expense, 2, DateTime(2026, 12, 4)),
        ],
        categories,
        month,
      );
      final rows = budgetRowsFor(categories, summary);
      expect(rows.length, 2);
      expect(rows.first.category.id, 1);
      expect(rows.first.progress, closeTo(0.95, 1e-9));
      expect(rows.first.isOver, isFalse);
      expect(rows.last.category.id, 2);
      expect(rows.last.remainingCents, 30000);
    });

    test('flags over-budget rows', () {
      final summary = summarizeMonth(
        [tx(1, 12000, TxType.expense, 1, DateTime(2026, 12, 3))],
        categories,
        month,
      );
      final row = budgetRowsFor(categories, summary).first;
      expect(row.isOver, isTrue);
      expect(row.remainingCents, -2000);
    });
  });

  group('groupByDay', () {
    test('groups newest first with per-day totals', () {
      final groups = groupByDay([
        tx(1, 1000, TxType.expense, 1, DateTime(2026, 12, 2)),
        tx(2, 2500, TxType.income, 3, DateTime(2026, 12, 2)),
        tx(3, 700, TxType.expense, 2, DateTime(2026, 12, 5)),
      ]);
      expect(groups.length, 2);
      expect(groups.first.day, DateTime(2026, 12, 5));
      expect(groups.first.expenseCents, 700);
      expect(groups.last.transactions.length, 2);
      expect(groups.last.expenseCents, 1000);
      expect(groups.last.incomeCents, 2500);
    });
  });

  group('filterTransactions', () {
    final transactions = [
      TransactionRecord(
        id: 1,
        amountCents: 1200,
        type: TxType.expense,
        categoryId: 1,
        note: 'Team lunch',
        occurredOn: DateTime(2026, 12, 2),
        createdAt: DateTime(2026, 12, 2),
      ),
      TransactionRecord(
        id: 2,
        amountCents: 90000,
        type: TxType.income,
        categoryId: 3,
        note: 'December',
        occurredOn: DateTime(2026, 12, 1),
        createdAt: DateTime(2026, 12, 1),
      ),
    ];

    test('matches notes and category names case-insensitively', () {
      expect(
        filterTransactions(transactions, categories, query: 'LUNCH').single.id,
        1,
      );
      expect(
        filterTransactions(transactions, categories, query: 'sal')
            .single
            .id,
        2,
      );
    });

    test('applies type and category filters together', () {
      expect(
        filterTransactions(transactions, categories, type: TxType.expense)
            .single
            .id,
        1,
      );
      expect(
        filterTransactions(transactions, categories, categoryId: 3).single.id,
        2,
      );
      expect(
        filterTransactions(
          transactions,
          categories,
          type: TxType.expense,
          categoryId: 3,
        ),
        isEmpty,
      );
    });
  });

  group('format helpers', () {
    test('parseAmountToCents handles separators and rejects junk', () {
      expect(parseAmountToCents('12.50'), 1250);
      expect(parseAmountToCents('1,250.75'), 125075);
      expect(parseAmountToCents(' 0.99 '), 99);
      expect(parseAmountToCents('0'), isNull);
      expect(parseAmountToCents('-5'), isNull);
      expect(parseAmountToCents('abc'), isNull);
      expect(parseAmountToCents(''), isNull);
    });

    test('formatMoney signs and symbols', () {
      expect(formatMoney(125075, symbol: r'$'), r'$1,250.75');
      expect(formatMoney(1250, symbol: '€', signed: true), '+€12.50');
      expect(formatMoney(-1250, symbol: r'$', signed: true), r'-$12.50');
      expect(formatMoney(0, symbol: r'$'), r'$0.00');
    });

    test('amountForInput trims integers', () {
      expect(amountForInput(2500), '25');
      expect(amountForInput(2550), '25.50');
    });

    test('month math rolls across years', () {
      expect(firstOfMonth(DateTime(2026, 12, 18)), DateTime(2026, 12));
      expect(addMonths(DateTime(2026, 12), 1), DateTime(2027, 1));
      expect(addMonths(DateTime(2026, 1), -1), DateTime(2025, 12));
    });
  });
}
