import 'dart:convert';

import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan/app.dart';
import 'package:mizan/data/models.dart';
import 'package:mizan/state/app_state.dart';

import '../test/support/fake_repository.dart';

/// Renders the real widget tree to PNG files with the bundled fonts and
/// icons loaded, so the design can be inspected without a device.
void main() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  DateTime daysAgo(int days) =>
      DateTime(now.year, now.month, (today.day - days).clamp(1, 28));

  Category category(
    int id,
    String name,
    TxType type, {
    int? budget,
    String icon = 'restaurant',
    int color = 0xFF2E6BE6,
  }) =>
      Category(
        id: id,
        name: name,
        type: type,
        icon: icon,
        color: color,
        sortOrder: id,
        monthlyBudgetCents: budget,
      );

  Future<void> loadFonts() async {
    final manifest =
        json.decode(await rootBundle.loadString('FontManifest.json'))
            as List<dynamic>;
    for (final family in manifest) {
      final loader = FontLoader(family['family'] as String);
      for (final font in family['fonts'] as List<dynamic>) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
  }

  Future<AppState> stateWithDemoData() async {
    final repo = FakeLedgerRepository(
      categories: [
        category(1, 'Food', TxType.expense,
            budget: 50000, icon: 'restaurant', color: 0xFFD9526E),
        category(2, 'Transport', TxType.expense,
            budget: 20000, icon: 'transport', color: 0xFF2E6BE6),
        category(3, 'Bills', TxType.expense,
            budget: 90000, icon: 'bills', color: 0xFF64748B),
        category(4, 'Salary', TxType.income,
            icon: 'salary', color: 0xFF1E9E6A),
      ],
      transactions: [
        TransactionRecord(
          id: 1,
          amountCents: 250000,
          type: TxType.income,
          categoryId: 4,
          note: 'Monthly salary',
          occurredOn: today,
          createdAt: today,
        ),
        TransactionRecord(
          id: 2,
          amountCents: 12550,
          type: TxType.expense,
          categoryId: 1,
          note: 'Groceries',
          occurredOn: today,
          createdAt: today,
        ),
        TransactionRecord(
          id: 3,
          amountCents: 4800,
          type: TxType.expense,
          categoryId: 2,
          note: 'Metro card',
          occurredOn: daysAgo(1),
          createdAt: today,
        ),
        TransactionRecord(
          id: 4,
          amountCents: 75000,
          type: TxType.expense,
          categoryId: 3,
          note: 'Internet and phone',
          occurredOn: daysAgo(3),
          createdAt: today,
        ),
        TransactionRecord(
          id: 5,
          amountCents: 3200,
          type: TxType.expense,
          categoryId: 1,
          note: 'Coffee with the team',
          occurredOn: daysAgo(4),
          createdAt: today,
        ),
      ],
      goals: [
        Goal(
          id: 1,
          name: 'New laptop',
          targetCents: 120000,
          savedCents: 45000,
          createdAt: today,
        ),
        Goal(
          id: 2,
          name: 'Emergency fund',
          targetCents: 600000,
          savedCents: 150000,
          createdAt: today,
        ),
      ],
    );
    final state = AppState(repo);
    await state.load();
    await state.setUserName('Ahmed');
    return state;
  }

  Future<void> pumpApp(WidgetTester tester, AppState state) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MizanApp(state: state));
    await tester.pumpAndSettle();
  }

  Future<void> shoot(WidgetTester tester, String name) async {
    await expectLater(
      find.byType(MizanApp),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  setUpAll(loadFonts);

  testWidgets('capture overview', (tester) async {
    final state = await stateWithDemoData();
    await pumpApp(tester, state);
    await shoot(tester, '01_overview');
  });

  testWidgets('capture activity', (tester) async {
    final state = await stateWithDemoData();
    await pumpApp(tester, state);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Activity'),
      ),
    );
    await tester.pumpAndSettle();
    await shoot(tester, '02_activity');
  });

  testWidgets('capture budgets', (tester) async {
    final state = await stateWithDemoData();
    await pumpApp(tester, state);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Budgets'),
      ),
    );
    await tester.pumpAndSettle();
    await shoot(tester, '03_budgets');
  });

  testWidgets('capture goals', (tester) async {
    final state = await stateWithDemoData();
    await pumpApp(tester, state);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Goals'),
      ),
    );
    await tester.pumpAndSettle();
    await shoot(tester, '04_goals');
  });

  testWidgets('capture settings', (tester) async {
    final state = await stateWithDemoData();
    await pumpApp(tester, state);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      ),
    );
    await tester.pumpAndSettle();
    await shoot(tester, '05_settings');
  });

  testWidgets('capture add transaction sheet', (tester) async {
    final state = await stateWithDemoData();
    await pumpApp(tester, state);
    await tester.tap(find.byTooltip('Add transaction'));
    await tester.pumpAndSettle();
    await shoot(tester, '06_add_transaction');
  });
}
