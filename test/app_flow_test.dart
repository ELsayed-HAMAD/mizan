import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan/app.dart';
import 'package:mizan/data/models.dart';
import 'package:mizan/state/app_state.dart';

import 'support/fake_repository.dart';

void main() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  setUpAll(() async {
    final loader = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter-Variable.ttf'));
    await loader.load();
  });

  Category category(int id, String name, TxType type, {int? budget}) => Category(
        id: id,
        name: name,
        type: type,
        icon: type == TxType.expense ? 'restaurant' : 'salary',
        color: 0xFF1D4B3B,
        sortOrder: 0,
        monthlyBudgetCents: budget,
      );

  Future<AppState> buildState() async {
    final repo = FakeLedgerRepository(
      categories: [
        category(1, 'Food', TxType.expense),
        category(2, 'Salary', TxType.income),
      ],
      transactions: [
        TransactionRecord(
          id: 1,
          amountCents: 4250,
          type: TxType.expense,
          categoryId: 1,
          note: 'Lunch',
          occurredOn: today,
          createdAt: today,
        ),
        TransactionRecord(
          id: 2,
          amountCents: 100000,
          type: TxType.income,
          categoryId: 2,
          note: 'Payday',
          occurredOn: today,
          createdAt: today,
        ),
      ],
    );
    final state = AppState(repo);
    await state.load();
    return state;
  }

  testWidgets('overview shows totals and records a new expense', (tester) async {
    final state = await buildState();
    await tester.pumpWidget(MizanApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('Hello there'), findsOneWidget);
    expect(find.text('Overview'), findsWidgets);
    // Balance 1000.00 - 42.50
    expect(find.text(r'$957.50'), findsOneWidget);

    await tester.tap(find.byTooltip('Add transaction'));
    await tester.pumpAndSettle();
    expect(find.text('New expense'), findsOneWidget);

    final dialog = find.byType(Dialog);
    await tester.enterText(
      find.descendant(of: dialog, matching: find.byType(TextField)).first,
      '12.50',
    );
    await tester.pump();
    await tester.tap(
      find.descendant(of: dialog, matching: find.text('Food')),
    );
    await tester.pump();
    await tester.tap(find.text('Save transaction'));
    await tester.pumpAndSettle();

    expect(find.text('New expense'), findsNothing);
    expect(find.text(r'$945.00'), findsOneWidget);
    expect(state.monthTransactions.length, 3);
  });

  testWidgets('settings saves the name and the eye hides balances',
      (tester) async {
    final state = await buildState();
    await tester.pumpWidget(MizanApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Your name'));
    await tester.pumpAndSettle();

    final dialog = find.byType(Dialog);
    await tester.enterText(
      find.descendant(of: dialog, matching: find.byType(TextField)),
      'Sara',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(state.userName, 'Sara');

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Overview'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hello Sara'), findsOneWidget);
    expect(find.text(r'$957.50'), findsOneWidget);

    await tester.tap(find.byTooltip('Hide balances'));
    await tester.pumpAndSettle();

    expect(find.text(r'$957.50'), findsNothing);
    expect(find.text('••••'), findsWidgets);
    expect(state.hideBalances, isTrue);

    await tester.tap(find.byTooltip('Show balances'));
    await tester.pumpAndSettle();
    expect(find.text(r'$957.50'), findsOneWidget);
  });

  testWidgets('activity search filters entries and clears', (tester) async {
    final state = await buildState();
    await tester.pumpWidget(MizanApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Activity'),
      ),
    );
    await tester.pumpAndSettle();

    final search = find.byType(TextField).hitTestable().first;
    await tester.enterText(search, 'pay');
    await tester.pumpAndSettle();

    expect(find.text('Payday').hitTestable(), findsOneWidget);
    expect(find.text('Lunch').hitTestable(), findsNothing);

    await tester.enterText(search, 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No matching entries').hitTestable(), findsOneWidget);

    await tester.tap(find.text('Clear filters').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Lunch').hitTestable(), findsOneWidget);
  });

  testWidgets('budgets accept a limit and flag overspending', (tester) async {
    final state = await buildState();
    await tester.pumpWidget(MizanApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Budgets'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No limits yet').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Set limit').hitTestable().first);
    await tester.pumpAndSettle();

    expect(find.text('Food budget'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField).hitTestable().first,
      '30',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // 42.50 spent against a 30.00 limit is 142%.
    expect(find.text('142%').hitTestable(), findsOneWidget);
    expect(find.textContaining('Over').hitTestable(), findsWidgets);
    final row = state.budgetRows.single;
    expect(row.budgetCents, 3000);
    expect(row.isOver, isTrue);

    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('currency switch and month navigation update the ledger',
      (tester) async {
    final state = await buildState();
    await tester.pumpWidget(MizanApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Currency').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Euro'));
    await tester.pumpAndSettle();
    expect(state.currency, '€');
    expect(find.text('€').hitTestable(), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Overview'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('€957.50'), findsOneWidget);

    await tester.tap(find.byTooltip('Previous month').hitTestable().first);
    await tester.pumpAndSettle();
    expect(find.text('Nothing recorded yet').hitTestable(), findsOneWidget);
    expect(state.month, DateTime(now.year, now.month - 1));
  });

  testWidgets('goals accept contributions and show progress', (tester) async {
    final state = await buildState();
    await tester.pumpWidget(MizanApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Goals'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No goals yet').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Create goal').hitTestable());
    await tester.pumpAndSettle();

    final dialog = find.byType(Dialog);
    expect(find.text('New goal'), findsOneWidget);
    final fields = find.descendant(of: dialog, matching: find.byType(TextField));
    await tester.enterText(fields.at(0), 'Laptop');
    await tester.enterText(fields.at(1), '1200');
    await tester.tap(find.text('Save goal'));
    await tester.pumpAndSettle();

    expect(find.text('Laptop').hitTestable(), findsOneWidget);
    expect(
      find.textContaining(r'$0.00 of $1,200.00').hitTestable(),
      findsOneWidget,
    );

    await tester.tap(find.text('Add money').hitTestable().first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextField),
          )
          .first,
      '300',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();

    expect(state.goals.single.savedCents, 30000);
    expect(find.text('25%').hitTestable(), findsOneWidget);
    expect(
      find.textContaining(r'$300.00 of $1,200.00').hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('recurring rules can be created from settings', (tester) async {
    final state = await buildState();
    await tester.pumpWidget(MizanApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Recurring').hitTestable());
    await tester.pumpAndSettle();

    expect(find.text('No recurring rules yet').hitTestable(), findsOneWidget);
    await tester.tap(find.text('New rule').hitTestable().first);
    await tester.pumpAndSettle();

    final dialog = find.byType(Dialog);
    expect(find.text('New recurring rule'), findsOneWidget);
    await tester.enterText(
      find.descendant(of: dialog, matching: find.byType(TextField)).first,
      '15',
    );
    await tester.tap(find.descendant(of: dialog, matching: find.text('Food')));
    await tester.pump();
    await tester.tap(find.text('Save rule'));
    await tester.pumpAndSettle();

    expect(state.recurringRules.single.amountCents, 1500);
    expect(state.recurringRules.single.frequency.label, 'Monthly');
    expect(find.textContaining('Monthly on the').hitTestable(), findsOneWidget);
    expect(find.text(r'-$15.00').hitTestable(), findsOneWidget);
  });

  testWidgets('narrow phone layout renders every tab without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = await buildState();
    await tester.pumpWidget(MizanApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('Hello there'), findsOneWidget);

    for (final tab in ['Activity', 'Budgets', 'Goals', 'Settings']) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(tab),
        ),
      );
      await tester.pumpAndSettle();
    }
    expect(find.text('Your name'), findsOneWidget);
  });
}
