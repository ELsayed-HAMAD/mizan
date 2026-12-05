import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/data/db.dart';
import 'package:mizan/data/models.dart';
import 'package:mizan/data/repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  test('sqlite repository round trip', () async {
    final db = await openAppDatabase(
      factoryOverride: databaseFactoryFfi,
      pathOverride: inMemoryDatabasePath,
    );
    addTearDown(db.close);
    final repo = SqliteLedgerRepository(db);
    await repo.seedDefaults();

    final seeded = await repo.categories();
    expect(seeded.length, 17);
    expect(
      seeded.where((c) => c.type == TxType.expense).length,
      12,
    );
    final food = seeded.firstWhere((c) => c.name == 'Food & Drinks');

    final saved = await repo.saveTransaction(
      TransactionRecord(
        id: 0,
        amountCents: 2450,
        type: TxType.expense,
        categoryId: food.id,
        note: 'Breakfast',
        occurredOn: DateTime(2026, 12, 3),
        createdAt: DateTime(2026, 12, 3, 9),
      ),
    );
    expect(saved.id, greaterThan(0));

    final december = await repo.transactionsBetween(
      DateTime(2026, 12, 1),
      DateTime(2027, 1, 1),
    );
    expect(december, hasLength(1));
    expect(december.single.note, 'Breakfast');
    expect(december.single.occurredOn, DateTime(2026, 12, 3));

    expect(
      await repo.transactionsBetween(
        DateTime(2026, 12, 4),
        DateTime(2027, 1, 1),
      ),
      isEmpty,
    );

    await repo.saveTransaction(
      saved.copyWith(note: 'Brunch', amountCents: 3000),
    );
    final updated = (
      await repo.transactionsBetween(
        DateTime(2026, 12, 1),
        DateTime(2027, 1, 1),
      )
    ).single;
    expect(updated.note, 'Brunch');
    expect(updated.amountCents, 3000);
    expect(await repo.transactionCountForCategory(food.id), 1);

    await repo.writeSetting(currencySettingKey, '€');
    expect(await repo.readSetting(currencySettingKey), '€');

    await repo.saveCategory(food.copyWith(monthlyBudgetCents: 50000));
    final withBudget =
        (await repo.categories()).firstWhere((c) => c.id == food.id);
    expect(withBudget.monthlyBudgetCents, 50000);

    // Category still referenced by a transaction cannot be deleted silently.
    expect(await repo.transactionCountForCategory(food.id), 1);
    await repo.deleteTransaction(saved.id);
    expect(await repo.allTransactions(), isEmpty);
  });

  test('seeding is idempotent', () async {
    final db = await openAppDatabase(
      factoryOverride: databaseFactoryFfi,
      pathOverride: inMemoryDatabasePath,
    );
    addTearDown(db.close);
    final repo = SqliteLedgerRepository(db);
    await repo.seedDefaults();
    await repo.seedDefaults();
    expect(await repo.categories(), hasLength(17));
    expect(await repo.readSetting(currencySettingKey), r'$');
  });

  test('recurring rules post due entries exactly once', () async {
    final db = await openAppDatabase(
      factoryOverride: databaseFactoryFfi,
      pathOverride: inMemoryDatabasePath,
    );
    addTearDown(db.close);
    final repo = SqliteLedgerRepository(db);
    await repo.seedDefaults();
    final food = (await repo.categories())
        .firstWhere((c) => c.name == 'Food & Drinks');

    final rule = await repo.saveRecurringRule(
      RecurringRule(
        id: 0,
        amountCents: 1500,
        type: TxType.expense,
        categoryId: food.id,
        note: 'Subscription',
        frequency: RecurrenceFrequency.monthly,
        startOn: DateTime(2026, 10, 1),
        nextDueOn: DateTime(2026, 10, 1),
        createdAt: DateTime(2026, 10, 1),
      ),
    );
    expect(rule.id, greaterThan(0));

    await repo.applyDueRecurring(DateTime(2026, 12, 5));
    final posted = await repo.transactionsBetween(
      DateTime(2026, 9, 1),
      DateTime(2027, 1, 1),
    );
    expect(posted, hasLength(3));
    expect(
      posted.map((tx) => tx.occurredOn),
      containsAll([
        DateTime(2026, 10, 1),
        DateTime(2026, 11, 1),
        DateTime(2026, 12, 1),
      ]),
    );
    expect(posted.first.note, 'Subscription');

    final refreshed = (await repo.recurringRules()).single;
    expect(refreshed.nextDueOn, DateTime(2027, 1, 1));

    // A second run on the same day must not duplicate entries.
    await repo.applyDueRecurring(DateTime(2026, 12, 5));
    expect(
      await repo.transactionsBetween(
        DateTime(2026, 9, 1),
        DateTime(2027, 1, 1),
      ),
      hasLength(3),
    );

    // Paused rules stop posting.
    await repo.saveRecurringRule(refreshed.copyWith(active: false));
    await repo.applyDueRecurring(DateTime(2027, 3, 1));
    expect(
      await repo.transactionsBetween(
        DateTime(2026, 9, 1),
        DateTime(2027, 4, 1),
      ),
      hasLength(3),
    );
    expect(await repo.recurringRuleCountForCategory(food.id), 1);
  });

  test('goals persist balances and progress', () async {
    final db = await openAppDatabase(
      factoryOverride: databaseFactoryFfi,
      pathOverride: inMemoryDatabasePath,
    );
    addTearDown(db.close);
    final repo = SqliteLedgerRepository(db);
    await repo.seedDefaults();

    final goal = await repo.saveGoal(
      Goal(
        id: 0,
        name: 'Laptop',
        targetCents: 120000,
        createdAt: DateTime(2026, 12, 5),
      ),
    );
    expect(goal.id, greaterThan(0));

    await repo.updateGoalSaved(goal.id, 30000);
    final loaded = (await repo.goals()).single;
    expect(loaded.savedCents, 30000);
    expect(loaded.progress, closeTo(0.25, 1e-9));
    expect(loaded.isComplete, isFalse);

    await repo.updateGoalSaved(goal.id, 120000);
    final completed = (await repo.goals()).single;
    expect(completed.isComplete, isTrue);

    await repo.saveGoal(
      completed.copyWith(targetDate: DateTime(2027, 6, 1)),
    );
    final dated = (await repo.goals()).single;
    expect(dated.targetDate, DateTime(2027, 6, 1));
    expect(dated.savedCents, 120000);

    await repo.deleteGoal(goal.id);
    expect(await repo.goals(), isEmpty);
  });
}
