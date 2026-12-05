import 'package:sqflite_common/sqlite_api.dart';

import '../core/category_visuals.dart';
import '../core/recurrence.dart';
import 'models.dart';

const String currencySettingKey = 'currency_symbol';
const String defaultCurrencySymbol = r'$';
const String userNameSettingKey = 'user_name';
const String hideBalancesSettingKey = 'hide_balances';

abstract class LedgerRepository {
  Future<List<Category>> categories();
  Future<Category> saveCategory(Category category);
  Future<void> deleteCategory(int id);
  Future<int> transactionCountForCategory(int id);

  Future<List<TransactionRecord>> transactionsBetween(
    DateTime from,
    DateTime to,
  );
  Future<List<TransactionRecord>> allTransactions();
  Future<TransactionRecord> saveTransaction(TransactionRecord transaction);
  Future<void> deleteTransaction(int id);

  Future<List<RecurringRule>> recurringRules();
  Future<RecurringRule> saveRecurringRule(RecurringRule rule);
  Future<void> deleteRecurringRule(int id);
  Future<int> recurringRuleCountForCategory(int categoryId);

  /// Posts every transaction that fell due up to and including [asOf] and
  /// advances each rule's next due date past it.
  Future<void> applyDueRecurring(DateTime asOf);

  Future<List<Goal>> goals();
  Future<Goal> saveGoal(Goal goal);
  Future<void> deleteGoal(int id);
  Future<void> updateGoalSaved(int id, int savedCents);

  Future<String?> readSetting(String key);
  Future<void> writeSetting(String key, String value);

  Future<void> seedDefaults();
}

class SqliteLedgerRepository implements LedgerRepository {
  SqliteLedgerRepository(this._db);

  final Database _db;

  @override
  Future<List<Category>> categories() async {
    final rows = await _db.query(
      'categories',
      orderBy: 'sort_order ASC, name ASC',
    );
    return rows.map(Category.fromRow).toList();
  }

  @override
  Future<Category> saveCategory(Category category) async {
    if (category.id == 0) {
      final id = await _db.insert('categories', category.toRow());
      return category.copyWith(id: id);
    }
    await _db.update(
      'categories',
      category.toRow(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
    return category;
  }

  @override
  Future<void> deleteCategory(int id) async {
    await _db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<int> transactionCountForCategory(int id) async {
    final rows = await _db.rawQuery(
      'SELECT COUNT(*) AS n FROM transactions WHERE category_id = ?',
      [id],
    );
    return (rows.first['n'] as int?) ?? 0;
  }

  @override
  Future<List<TransactionRecord>> transactionsBetween(
    DateTime from,
    DateTime to,
  ) async {
    final rows = await _db.query(
      'transactions',
      where: 'occurred_on >= ? AND occurred_on < ?',
      whereArgs: [from.millisecondsSinceEpoch, to.millisecondsSinceEpoch],
      orderBy: 'occurred_on DESC, created_at DESC, id DESC',
    );
    return rows.map(TransactionRecord.fromRow).toList();
  }

  @override
  Future<List<TransactionRecord>> allTransactions() async {
    final rows = await _db.query(
      'transactions',
      orderBy: 'occurred_on ASC, created_at ASC, id ASC',
    );
    return rows.map(TransactionRecord.fromRow).toList();
  }

  @override
  Future<TransactionRecord> saveTransaction(TransactionRecord transaction) async {
    if (transaction.id == 0) {
      final id = await _db.insert('transactions', transaction.toRow());
      return transaction.copyWith(id: id);
    }
    await _db.update(
      'transactions',
      transaction.toRow(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
    return transaction;
  }

  @override
  Future<void> deleteTransaction(int id) async {
    await _db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<RecurringRule>> recurringRules() async {
    final rows = await _db.query(
      'recurring_rules',
      orderBy: 'active DESC, next_due_on ASC, id ASC',
    );
    return rows.map(RecurringRule.fromRow).toList();
  }

  @override
  Future<RecurringRule> saveRecurringRule(RecurringRule rule) async {
    if (rule.id == 0) {
      final id = await _db.insert('recurring_rules', rule.toRow());
      return rule.copyWith(id: id);
    }
    await _db.update(
      'recurring_rules',
      rule.toRow(),
      where: 'id = ?',
      whereArgs: [rule.id],
    );
    return rule;
  }

  @override
  Future<void> deleteRecurringRule(int id) async {
    await _db.delete('recurring_rules', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<int> recurringRuleCountForCategory(int categoryId) async {
    final rows = await _db.rawQuery(
      'SELECT COUNT(*) AS n FROM recurring_rules WHERE category_id = ?',
      [categoryId],
    );
    return (rows.first['n'] as int?) ?? 0;
  }

  @override
  Future<void> applyDueRecurring(DateTime asOf) async {
    final rules = await recurringRules();
    for (final rule in rules) {
      if (!rule.active) continue;
      final dates = dueDatesUntil(
        nextDueOn: rule.nextDueOn,
        startOn: rule.startOn,
        frequency: rule.frequency,
        asOf: asOf,
      );
      if (dates.isEmpty) continue;
      final createdAt = DateTime.now();
      await _db.transaction((txn) async {
        for (final date in dates) {
          await txn.insert(
            'transactions',
            TransactionRecord(
              id: 0,
              amountCents: rule.amountCents,
              type: rule.type,
              categoryId: rule.categoryId,
              note: rule.note,
              occurredOn: dateOnly(date),
              createdAt: createdAt,
            ).toRow(),
          );
        }
        var next = rule.nextDueOn;
        for (var i = 0; i < dates.length; i++) {
          next = nextOccurrenceAfter(next, rule.startOn, rule.frequency);
        }
        await txn.update(
          'recurring_rules',
          {'next_due_on': dateOnly(next).millisecondsSinceEpoch},
          where: 'id = ?',
          whereArgs: [rule.id],
        );
      });
    }
  }

  @override
  Future<List<Goal>> goals() async {
    final rows = await _db.query('goals', orderBy: 'created_at ASC, id ASC');
    return rows.map(Goal.fromRow).toList();
  }

  @override
  Future<Goal> saveGoal(Goal goal) async {
    if (goal.id == 0) {
      final id = await _db.insert('goals', goal.toRow());
      return goal.copyWith(id: id);
    }
    await _db.update(
      'goals',
      goal.toRow(),
      where: 'id = ?',
      whereArgs: [goal.id],
    );
    return goal;
  }

  @override
  Future<void> deleteGoal(int id) async {
    await _db.delete('goals', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> updateGoalSaved(int id, int savedCents) async {
    await _db.update(
      'goals',
      {'saved_cents': savedCents},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<String?> readSetting(String key) async {
    final rows = await _db.query(
      'settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String?;
  }

  @override
  Future<void> writeSetting(String key, String value) async {
    await _db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> seedDefaults() async {
    final countRows = await _db.rawQuery(
      'SELECT COUNT(*) AS n FROM categories',
    );
    final count = (countRows.first['n'] as int?) ?? 0;
    if (count == 0) {
      final batch = _db.batch();
      var order = 0;
      for (final seed in defaultExpenseCategories) {
        batch.insert('categories', {
          'name': seed.name,
          'type': TxType.expense.dbValue,
          'icon': seed.icon,
          'color': seed.color,
          'sort_order': order++,
        });
      }
      order = 0;
      for (final seed in defaultIncomeCategories) {
        batch.insert('categories', {
          'name': seed.name,
          'type': TxType.income.dbValue,
          'icon': seed.icon,
          'color': seed.color,
          'sort_order': order++,
        });
      }
      await batch.commit(noResult: true);
    }
    final currency = await readSetting(currencySettingKey);
    if (currency == null) {
      await writeSetting(currencySettingKey, defaultCurrencySymbol);
    }
  }
}
