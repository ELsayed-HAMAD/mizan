import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../core/aggregates.dart';
import '../core/format.dart';
import '../data/models.dart';
import '../data/repository.dart';

/// Single source of truth for the signed-in UI: categories, the selected
/// month's transactions, currency and derived aggregates.
class AppState extends ChangeNotifier {
  AppState(this._repo);

  final LedgerRepository _repo;

  bool _loading = true;
  String? _error;
  DateTime _month = firstOfMonth(DateTime.now());
  List<Category> _categories = const [];
  List<TransactionRecord> _monthTransactions = const [];
  List<RecurringRule> _recurringRules = const [];
  List<Goal> _goals = const [];
  String _currency = defaultCurrencySymbol;
  String _userName = '';
  bool _hideBalances = false;

  bool get loading => _loading;
  String? get error => _error;
  DateTime get month => _month;
  List<Category> get categories => _categories;
  List<TransactionRecord> get monthTransactions => _monthTransactions;
  List<RecurringRule> get recurringRules => _recurringRules;
  List<Goal> get goals => _goals;
  String get currency => _currency;
  String get userName => _userName;
  bool get hideBalances => _hideBalances;

  List<Category> get expenseCategories => [
        for (final category in _categories)
          if (category.isExpense) category,
      ];

  List<Category> get incomeCategories => [
        for (final category in _categories)
          if (!category.isExpense) category,
      ];

  MonthSummary get summary =>
      summarizeMonth(_monthTransactions, _categories, _month);

  List<BudgetRow> get budgetRows => budgetRowsFor(_categories, summary);

  Category? categoryById(int id) {
    for (final category in _categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      _categories = await _repo.categories();
      _currency =
          await _repo.readSetting(currencySettingKey) ?? defaultCurrencySymbol;
      _userName = await _repo.readSetting(userNameSettingKey) ?? '';
      _hideBalances =
          (await _repo.readSetting(hideBalancesSettingKey)) == '1';
      await _repo.applyDueRecurring(DateTime.now());
      _monthTransactions = await _loadMonth(_month);
      _recurringRules = await _repo.recurringRules();
      _goals = await _repo.goals();
      _error = null;
    } catch (error) {
      _error = error.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<List<TransactionRecord>> _loadMonth(DateTime month) =>
      _repo.transactionsBetween(month, addMonths(month, 1));

  Future<void> setMonth(DateTime month) async {
    _month = firstOfMonth(month);
    notifyListeners();
    _monthTransactions = await _loadMonth(_month);
    notifyListeners();
  }

  Future<void> shiftMonth(int delta) => setMonth(addMonths(_month, delta));

  Future<void> refresh() async {
    _categories = await _repo.categories();
    _monthTransactions = await _loadMonth(_month);
    _recurringRules = await _repo.recurringRules();
    _goals = await _repo.goals();
    notifyListeners();
  }

  Future<void> saveTransaction(TransactionRecord transaction) async {
    await _repo.saveTransaction(transaction);
    final txMonth = firstOfMonth(transaction.occurredOn);
    if (txMonth != _month) {
      _month = txMonth;
    }
    await refresh();
  }

  Future<void> deleteTransaction(int id) async {
    await _repo.deleteTransaction(id);
    await refresh();
  }

  Future<void> saveCategory(Category category) async {
    await _repo.saveCategory(category);
    _categories = await _repo.categories();
    notifyListeners();
  }

  Future<void> saveRecurringRule(RecurringRule rule) async {
    await _repo.saveRecurringRule(rule);
    await _repo.applyDueRecurring(DateTime.now());
    await refresh();
  }

  Future<void> deleteRecurringRule(int id) async {
    await _repo.deleteRecurringRule(id);
    await refresh();
  }

  Future<void> setRecurringActive(RecurringRule rule, bool active) async {
    await _repo.saveRecurringRule(rule.copyWith(active: active));
    await refresh();
  }

  Future<void> saveGoal(Goal goal) async {
    await _repo.saveGoal(goal);
    _goals = await _repo.goals();
    notifyListeners();
  }

  Future<void> deleteGoal(int id) async {
    await _repo.deleteGoal(id);
    _goals = await _repo.goals();
    notifyListeners();
  }

  /// Adds [deltaCents] to the goal balance, never dropping below zero.
  Future<void> adjustGoalSaved(Goal goal, int deltaCents) async {
    final target = goal.savedCents + deltaCents;
    final newSaved = target < 0 ? 0 : target;
    await _repo.updateGoalSaved(goal.id, newSaved);
    _goals = await _repo.goals();
    notifyListeners();
  }

  /// Returns null on success or a user-facing message explaining why the
  /// category cannot be removed.
  Future<String?> deleteCategory(Category category) async {
    final count = await _repo.transactionCountForCategory(category.id);
    if (count > 0) {
      return 'This category has $count transactions. Reassign or delete them '
          'before removing it.';
    }
    final ruleCount = await _repo.recurringRuleCountForCategory(category.id);
    if (ruleCount > 0) {
      return 'This category is used by $ruleCount recurring '
          '${ruleCount == 1 ? 'rule' : 'rules'}. Remove the rule first.';
    }
    final sameType = [
      for (final c in _categories)
        if (c.type == category.type) c,
    ];
    if (sameType.length <= 1) {
      return 'Keep at least one ${category.type.label.toLowerCase()} category.';
    }
    await _repo.deleteCategory(category.id);
    _categories = await _repo.categories();
    notifyListeners();
    return null;
  }

  Future<void> setCurrency(String symbol) async {
    _currency = symbol;
    await _repo.writeSetting(currencySettingKey, symbol);
    notifyListeners();
  }

  Future<void> setUserName(String name) async {
    final trimmed = name.trim();
    if (trimmed == _userName) return;
    _userName = trimmed;
    await _repo.writeSetting(userNameSettingKey, trimmed);
    notifyListeners();
  }

  Future<void> setHideBalances(bool value) async {
    if (_hideBalances == value) return;
    _hideBalances = value;
    await _repo.writeSetting(hideBalancesSettingKey, value ? '1' : '0');
    notifyListeners();
  }

  Future<List<TransactionRecord>> allTransactions() => _repo.allTransactions();
}
