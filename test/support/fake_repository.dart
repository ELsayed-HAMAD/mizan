import 'package:mizan/data/models.dart';
import 'package:mizan/data/repository.dart';

/// In-memory ledger used by widget tests so flows run without SQLite.
class FakeLedgerRepository implements LedgerRepository {
  FakeLedgerRepository({
    List<Category> categories = const [],
    List<TransactionRecord> transactions = const [],
    List<RecurringRule> recurringRules = const [],
    List<Goal> goals = const [],
    String currency = r'$',
  })  : _categories = [...categories],
        _transactions = [...transactions],
        _recurringRules = [...recurringRules],
        _goals = [...goals],
        _settings = {currencySettingKey: currency};

  final List<Category> _categories;
  final List<TransactionRecord> _transactions;
  final List<RecurringRule> _recurringRules;
  final List<Goal> _goals;
  final Map<String, String> _settings;
  int _nextCategoryId = 1000;
  int _nextTransactionId = 1000;
  int _nextRuleId = 2000;
  int _nextGoalId = 3000;

  @override
  Future<List<Category>> categories() async => [..._categories];

  @override
  Future<Category> saveCategory(Category category) async {
    if (category.id == 0) {
      final saved = category.copyWith(id: _nextCategoryId++);
      _categories.add(saved);
      return saved;
    }
    final index =
        _categories.indexWhere((candidate) => candidate.id == category.id);
    if (index >= 0) _categories[index] = category;
    return category;
  }

  @override
  Future<void> deleteCategory(int id) async {
    _categories.removeWhere((category) => category.id == id);
  }

  @override
  Future<int> transactionCountForCategory(int id) async =>
      _transactions.where((tx) => tx.categoryId == id).length;

  @override
  Future<List<TransactionRecord>> transactionsBetween(
    DateTime from,
    DateTime to,
  ) async {
    final result = [
      for (final tx in _transactions)
        if (!tx.occurredOn.isBefore(from) && tx.occurredOn.isBefore(to)) tx,
    ]..sort((a, b) {
        final byDate = b.occurredOn.compareTo(a.occurredOn);
        if (byDate != 0) return byDate;
        return b.createdAt.compareTo(a.createdAt);
      });
    return result;
  }

  @override
  Future<List<TransactionRecord>> allTransactions() async {
    final result = [..._transactions]
      ..sort((a, b) => a.occurredOn.compareTo(b.occurredOn));
    return result;
  }

  @override
  Future<TransactionRecord> saveTransaction(TransactionRecord transaction) async {
    if (transaction.id == 0) {
      final saved = transaction.copyWith(id: _nextTransactionId++);
      _transactions.add(saved);
      return saved;
    }
    final index =
        _transactions.indexWhere((candidate) => candidate.id == transaction.id);
    if (index >= 0) _transactions[index] = transaction;
    return transaction;
  }

  @override
  Future<void> deleteTransaction(int id) async {
    _transactions.removeWhere((tx) => tx.id == id);
  }

  @override
  Future<List<RecurringRule>> recurringRules() async => [..._recurringRules];

  @override
  Future<RecurringRule> saveRecurringRule(RecurringRule rule) async {
    if (rule.id == 0) {
      final saved = rule.copyWith(id: _nextRuleId++);
      _recurringRules.add(saved);
      return saved;
    }
    final index =
        _recurringRules.indexWhere((candidate) => candidate.id == rule.id);
    if (index >= 0) _recurringRules[index] = rule;
    return rule;
  }

  @override
  Future<void> deleteRecurringRule(int id) async {
    _recurringRules.removeWhere((rule) => rule.id == id);
  }

  @override
  Future<int> recurringRuleCountForCategory(int categoryId) async =>
      _recurringRules.where((rule) => rule.categoryId == categoryId).length;

  @override
  Future<void> applyDueRecurring(DateTime asOf) async {
    // Materialising transactions is covered against real SQLite in
    // database_test.dart; the fake keeps rule interactions observable.
  }

  @override
  Future<List<Goal>> goals() async => [..._goals];

  @override
  Future<Goal> saveGoal(Goal goal) async {
    if (goal.id == 0) {
      final saved = goal.copyWith(id: _nextGoalId++);
      _goals.add(saved);
      return saved;
    }
    final index = _goals.indexWhere((candidate) => candidate.id == goal.id);
    if (index >= 0) _goals[index] = goal;
    return goal;
  }

  @override
  Future<void> deleteGoal(int id) async {
    _goals.removeWhere((goal) => goal.id == id);
  }

  @override
  Future<void> updateGoalSaved(int id, int savedCents) async {
    final index = _goals.indexWhere((goal) => goal.id == id);
    if (index >= 0) {
      _goals[index] = _goals[index].copyWith(savedCents: savedCents);
    }
  }

  @override
  Future<String?> readSetting(String key) async => _settings[key];

  @override
  Future<void> writeSetting(String key, String value) async {
    _settings[key] = value;
  }

  @override
  Future<void> seedDefaults() async {}
}
