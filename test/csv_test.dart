import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/data/models.dart';
import 'package:mizan/features/export/csv.dart';

void main() {
  final categories = {
    1: const Category(
      id: 1,
      name: 'Food, Drinks',
      type: TxType.expense,
      icon: 'restaurant',
      color: 0xFF8A3E3E,
      sortOrder: 0,
    ),
    2: const Category(
      id: 2,
      name: 'Salary',
      type: TxType.income,
      icon: 'salary',
      color: 0xFF1D4B3B,
      sortOrder: 0,
    ),
  };

  test('renders header, rows and escaped fields', () {
    final csv = buildTransactionsCsv(
      [
        TransactionRecord(
          id: 1,
          amountCents: 1250,
          type: TxType.expense,
          categoryId: 1,
          note: 'Lunch "with" team,\nlong note',
          occurredOn: DateTime(2026, 12, 2),
          createdAt: DateTime(2026, 12, 2),
        ),
        TransactionRecord(
          id: 2,
          amountCents: 900000,
          type: TxType.income,
          categoryId: 2,
          occurredOn: DateTime(2026, 12, 1),
          createdAt: DateTime(2026, 12, 1),
        ),
      ],
      categories,
      r'$',
    );

    final lines = csv.split('\r\n');
    expect(lines.first, 'Date,Type,Category,Amount,Currency,Note');
    expect(
      lines[1],
      '2026-12-02,Expense,"Food, Drinks",12.50,\$,'
      '"Lunch ""with"" team,\nlong note"',
    );
    expect(lines[2], r'2026-12-01,Income,Salary,9000.00,$,');
    expect(csv.endsWith('\r\n'), isTrue);
  });

  test('falls back for unknown categories and empty ledger', () {
    final csv = buildTransactionsCsv(
      [
        TransactionRecord(
          id: 5,
          amountCents: 500,
          type: TxType.expense,
          categoryId: 99,
          occurredOn: DateTime(2026, 1, 9),
          createdAt: DateTime(2026, 1, 9),
        ),
      ],
      categories,
      '€',
    );
    expect(csv, contains(',Uncategorized,'));
    expect(csv, contains('€'));

    final empty =
        buildTransactionsCsv(const [], categories, r'$');
    expect(empty, 'Date,Type,Category,Amount,Currency,Note\r\n');
  });

  test('file name carries a timestamp', () {
    expect(
      exportFileName(DateTime(2026, 12, 5, 14, 30)),
      'mizan-export-20261205-1430.csv',
    );
  });
}
