enum TxType {
  expense('expense', 'Expense'),
  income('income', 'Income');

  const TxType(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static TxType fromDbValue(String value) =>
      value == income.dbValue ? income : expense;
}

class Category {
  const Category({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
    required this.sortOrder,
    this.monthlyBudgetCents,
  });

  final int id;
  final String name;
  final TxType type;

  /// Icon key resolved through [categoryIcon] in category_visuals.dart.
  final String icon;

  /// ARGB color used for chart segments and icons.
  final int color;
  final int sortOrder;
  final int? monthlyBudgetCents;

  bool get isExpense => type == TxType.expense;

  Category copyWith({
    int? id,
    String? name,
    TxType? type,
    String? icon,
    int? color,
    int? sortOrder,
    int? monthlyBudgetCents,
    bool clearBudget = false,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      sortOrder: sortOrder ?? this.sortOrder,
      monthlyBudgetCents:
          clearBudget ? null : (monthlyBudgetCents ?? this.monthlyBudgetCents),
    );
  }

  Map<String, Object?> toRow() => {
        'id': id == 0 ? null : id,
        'name': name,
        'type': type.dbValue,
        'icon': icon,
        'color': color,
        'sort_order': sortOrder,
        'monthly_budget_cents': monthlyBudgetCents,
      };

  factory Category.fromRow(Map<String, Object?> row) => Category(
        id: row['id'] as int,
        name: row['name'] as String,
        type: TxType.fromDbValue(row['type'] as String),
        icon: row['icon'] as String,
        color: row['color'] as int,
        sortOrder: (row['sort_order'] as int?) ?? 0,
        monthlyBudgetCents: row['monthly_budget_cents'] as int?,
      );
}

class TransactionRecord {
  const TransactionRecord({
    required this.id,
    required this.amountCents,
    required this.type,
    required this.categoryId,
    this.note = '',
    required this.occurredOn,
    required this.createdAt,
  });

  final int id;
  final int amountCents;
  final TxType type;
  final int categoryId;
  final String note;

  /// Calendar day of the transaction, stored at local midnight.
  final DateTime occurredOn;
  final DateTime createdAt;

  bool get isExpense => type == TxType.expense;

  TransactionRecord copyWith({
    int? id,
    int? amountCents,
    TxType? type,
    int? categoryId,
    String? note,
    DateTime? occurredOn,
    DateTime? createdAt,
  }) {
    return TransactionRecord(
      id: id ?? this.id,
      amountCents: amountCents ?? this.amountCents,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      note: note ?? this.note,
      occurredOn: occurredOn ?? this.occurredOn,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toRow() => {
        'id': id == 0 ? null : id,
        'amount_cents': amountCents,
        'type': type.dbValue,
        'category_id': categoryId,
        'note': note,
        'occurred_on': occurredOn.millisecondsSinceEpoch,
        'created_at': createdAt.millisecondsSinceEpoch,
      };

  factory TransactionRecord.fromRow(Map<String, Object?> row) =>
      TransactionRecord(
        id: row['id'] as int,
        amountCents: row['amount_cents'] as int,
        type: TxType.fromDbValue(row['type'] as String),
        categoryId: row['category_id'] as int,
        note: (row['note'] as String?) ?? '',
        occurredOn: DateTime.fromMillisecondsSinceEpoch(
          row['occurred_on'] as int,
        ),
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          row['created_at'] as int,
        ),
      );
}

enum RecurrenceFrequency {
  daily('daily', 'Daily'),
  weekly('weekly', 'Weekly'),
  monthly('monthly', 'Monthly'),
  yearly('yearly', 'Yearly');

  const RecurrenceFrequency(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static RecurrenceFrequency fromDbValue(String value) => values.firstWhere(
        (frequency) => frequency.dbValue == value,
        orElse: () => RecurrenceFrequency.monthly,
      );
}

/// Template that posts a transaction automatically whenever it becomes due.
class RecurringRule {
  const RecurringRule({
    required this.id,
    required this.amountCents,
    required this.type,
    required this.categoryId,
    this.note = '',
    required this.frequency,
    required this.startOn,
    required this.nextDueOn,
    this.active = true,
    required this.createdAt,
  });

  final int id;
  final int amountCents;
  final TxType type;
  final int categoryId;
  final String note;
  final RecurrenceFrequency frequency;

  /// First occurrence and the day anchor for monthly and yearly rules.
  final DateTime startOn;
  final DateTime nextDueOn;
  final bool active;
  final DateTime createdAt;

  bool get isExpense => type == TxType.expense;

  RecurringRule copyWith({
    int? id,
    int? amountCents,
    TxType? type,
    int? categoryId,
    String? note,
    RecurrenceFrequency? frequency,
    DateTime? startOn,
    DateTime? nextDueOn,
    bool? active,
    DateTime? createdAt,
  }) {
    return RecurringRule(
      id: id ?? this.id,
      amountCents: amountCents ?? this.amountCents,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      note: note ?? this.note,
      frequency: frequency ?? this.frequency,
      startOn: startOn ?? this.startOn,
      nextDueOn: nextDueOn ?? this.nextDueOn,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toRow() => {
        'id': id == 0 ? null : id,
        'amount_cents': amountCents,
        'type': type.dbValue,
        'category_id': categoryId,
        'note': note,
        'frequency': frequency.dbValue,
        'start_on': startOn.millisecondsSinceEpoch,
        'next_due_on': nextDueOn.millisecondsSinceEpoch,
        'active': active ? 1 : 0,
        'created_at': createdAt.millisecondsSinceEpoch,
      };

  factory RecurringRule.fromRow(Map<String, Object?> row) => RecurringRule(
        id: row['id'] as int,
        amountCents: row['amount_cents'] as int,
        type: TxType.fromDbValue(row['type'] as String),
        categoryId: row['category_id'] as int,
        note: (row['note'] as String?) ?? '',
        frequency: RecurrenceFrequency.fromDbValue(row['frequency'] as String),
        startOn: DateTime.fromMillisecondsSinceEpoch(row['start_on'] as int),
        nextDueOn: DateTime.fromMillisecondsSinceEpoch(
          row['next_due_on'] as int,
        ),
        active: (row['active'] as int?) != 0,
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          row['created_at'] as int,
        ),
      );
}

/// Savings target with a manually maintained balance.
class Goal {
  const Goal({
    required this.id,
    required this.name,
    required this.targetCents,
    this.savedCents = 0,
    this.targetDate,
    required this.createdAt,
  });

  final int id;
  final String name;
  final int targetCents;
  final int savedCents;
  final DateTime? targetDate;
  final DateTime createdAt;

  double get progress => targetCents <= 0
      ? 0
      : (savedCents / targetCents).clamp(0.0, 1.0).toDouble();
  bool get isComplete => targetCents > 0 && savedCents >= targetCents;

  Goal copyWith({
    int? id,
    String? name,
    int? targetCents,
    int? savedCents,
    DateTime? targetDate,
    bool clearTargetDate = false,
    DateTime? createdAt,
  }) {
    return Goal(
      id: id ?? this.id,
      name: name ?? this.name,
      targetCents: targetCents ?? this.targetCents,
      savedCents: savedCents ?? this.savedCents,
      targetDate: clearTargetDate ? null : (targetDate ?? this.targetDate),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toRow() => {
        'id': id == 0 ? null : id,
        'name': name,
        'target_cents': targetCents,
        'saved_cents': savedCents,
        'target_date': targetDate?.millisecondsSinceEpoch,
        'created_at': createdAt.millisecondsSinceEpoch,
      };

  factory Goal.fromRow(Map<String, Object?> row) => Goal(
        id: row['id'] as int,
        name: row['name'] as String,
        targetCents: row['target_cents'] as int,
        savedCents: (row['saved_cents'] as int?) ?? 0,
        targetDate: row['target_date'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(row['target_date'] as int),
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          row['created_at'] as int,
        ),
      );
}
