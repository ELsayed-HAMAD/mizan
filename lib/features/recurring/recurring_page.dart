import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/category_visuals.dart';
import '../../core/format.dart';
import '../../core/recurrence.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../state/app_state.dart';
import '../../ui/page_body.dart';
import '../../ui/widgets/category_choice_chip.dart';
import '../../ui/widgets/empty_state.dart';
import '../../ui/widgets/section_card.dart';

Future<void> showRecurringEditor(
  BuildContext context,
  AppState state, {
  RecurringRule? initial,
}) async {
  final wide = MediaQuery.sizeOf(context).width >= 700;
  final editor = RecurringEditor(state: state, initial: initial);

  if (wide) {
    await showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480, maxHeight: 700),
          child: editor,
        ),
      ),
    );
    return;
  }

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.92,
          maxWidth: 560,
        ),
        child: editor,
      ),
    ),
  );
}

class RecurringEditor extends StatefulWidget {
  const RecurringEditor({super.key, required this.state, this.initial});

  final AppState state;
  final RecurringRule? initial;

  @override
  State<RecurringEditor> createState() => _RecurringEditorState();
}

class _RecurringEditorState extends State<RecurringEditor> {
  late TxType _type;
  late RecurrenceFrequency _frequency;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late DateTime _date;
  int? _categoryId;
  String? _amountError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _type = initial?.type ?? TxType.expense;
    _frequency = initial?.frequency ?? RecurrenceFrequency.monthly;
    _amountController = TextEditingController(
      text: initial == null ? '' : amountForInput(initial.amountCents),
    );
    _noteController = TextEditingController(text: initial?.note ?? '');
    final now = DateTime.now();
    _date = dateOnly(initial?.startOn ?? now);
    _categoryId = initial?.categoryId;
    _ensureCategoryValid();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  List<Category> get _categoriesForType => _type == TxType.expense
      ? widget.state.expenseCategories
      : widget.state.incomeCategories;

  void _ensureCategoryValid() {
    final categories = _categoriesForType;
    if (categories.isEmpty) {
      _categoryId = null;
      return;
    }
    final stillValid = categories.any((c) => c.id == _categoryId);
    if (!stillValid) {
      _categoryId = categories.first.id;
    }
  }

  void _setType(TxType type) {
    if (type == _type) return;
    setState(() {
      _type = type;
      _categoryId = null;
      _ensureCategoryValid();
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(DateTime.now().year + 5, 12, 31),
    );
    if (picked != null) {
      setState(() => _date = dateOnly(picked));
    }
  }

  Future<void> _save() async {
    final cents = parseAmountToCents(_amountController.text);
    if (cents == null) {
      setState(() => _amountError = 'Enter an amount greater than zero.');
      return;
    }
    if (_categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pick a category first.')),
      );
      return;
    }
    setState(() {
      _saving = true;
      _amountError = null;
    });
    final initial = widget.initial;
    final startChanged =
        initial == null || dateOnly(initial.startOn) != dateOnly(_date);
    final rule = RecurringRule(
      id: initial?.id ?? 0,
      amountCents: cents,
      type: _type,
      categoryId: _categoryId!,
      note: _noteController.text.trim(),
      frequency: _frequency,
      startOn: dateOnly(_date),
      nextDueOn: startChanged ? dateOnly(_date) : initial.nextDueOn,
      active: initial?.active ?? true,
      createdAt: initial?.createdAt ?? DateTime.now(),
    );
    await widget.state.saveRecurringRule(rule);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final initial = widget.initial;
    if (initial == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete recurring rule?'),
        content: const Text(
          'Future entries will stop being added. Entries already in your '
          'ledger stay untouched.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await widget.state.deleteRecurringRule(initial.id);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final categories = _categoriesForType;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 12, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.initial == null
                      ? 'New recurring rule'
                      : 'Edit recurring rule',
                  style: inter(20, weight: 600, letterSpacing: -0.3),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, size: 22),
                tooltip: 'Close',
              ),
            ],
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              24,
              12,
              24,
              20 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SegmentedButton<TxType>(
                  segments: const [
                    ButtonSegment(value: TxType.expense, label: Text('Expense')),
                    ButtonSegment(value: TxType.income, label: Text('Income')),
                  ],
                  selected: {_type},
                  showSelectedIcon: false,
                  onSelectionChanged: (selection) => _setType(selection.first),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _amountController,
                  autofocus: widget.initial == null,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  style: inter(30, weight: 600, tabular: true, height: 1.2),
                  decoration: InputDecoration(
                    hintText: '0.00',
                    prefixText: '${widget.state.currency} ',
                    prefixStyle: inter(
                      22,
                      weight: 500,
                      color: AppColors.inkMuted,
                    ),
                    errorText: _amountError,
                  ),
                  onChanged: (_) {
                    if (_amountError != null) {
                      setState(() => _amountError = null);
                    }
                  },
                ),
                const SizedBox(height: 22),
                Text('CATEGORY', style: overlineStyle()),
                const SizedBox(height: 10),
                if (categories.isEmpty)
                  Text(
                    'Create a ${_type.label.toLowerCase()} category in '
                    'Settings first.',
                    style: inter(13, color: AppColors.inkMuted),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final category in categories)
                        CategoryChoiceChip(
                          category: category,
                          selected: category.id == _categoryId,
                          onTap: () =>
                              setState(() => _categoryId = category.id),
                        ),
                    ],
                  ),
                const SizedBox(height: 22),
                Text('REPEATS', style: overlineStyle()),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final frequency in RecurrenceFrequency.values)
                      ChoiceChip(
                        label: Text(frequency.label),
                        selected: _frequency == frequency,
                        showCheckmark: false,
                        onSelected: (_) =>
                            setState(() => _frequency = frequency),
                        labelStyle: inter(
                          12.5,
                          weight: 500,
                          color: _frequency == frequency
                              ? AppColors.accent
                              : AppColors.inkSecondary,
                        ),
                        backgroundColor: AppColors.surface,
                        selectedColor: AppColors.accentSoft,
                        side: BorderSide(
                          color: _frequency == frequency
                              ? AppColors.accent
                              : AppColors.hairline,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                Text('FIRST OCCURRENCE', style: overlineStyle()),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_rounded, size: 16),
                    label: Text(isoDay(_date)),
                  ),
                ),
                const SizedBox(height: 22),
                Text('NOTE', style: overlineStyle()),
                const SizedBox(height: 10),
                TextField(
                  controller: _noteController,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    hintText: 'Optional, e.g. rent or internet bill',
                  ),
                  onSubmitted: (_) => _save(),
                ),
                const SizedBox(height: 14),
                Text(
                  'Entries are added automatically once they fall due, '
                  'including any you missed while the app was closed.',
                  style: inter(12, color: AppColors.inkMuted, height: 1.5),
                ),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.hairline)),
          ),
          child: Row(
            children: [
              if (widget.initial != null) ...[
                TextButton(
                  onPressed: _saving ? null : _delete,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.danger,
                  ),
                  child: const Text('Delete'),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Saving' : 'Save rule'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class RecurringPage extends StatelessWidget {
  const RecurringPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final rules = state.recurringRules;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(title: const Text('Recurring')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showRecurringEditor(context, state),
        icon: const Icon(Icons.add_rounded, size: 20),
        label: const Text('New rule'),
      ),
      body: PageBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Bills, subscriptions and anything else that repeats. Mizan '
              'posts the entry to your ledger every cycle, automatically.',
              style: inter(13, color: AppColors.inkMuted, height: 1.5),
            ),
            const SizedBox(height: 16),
            SectionCard(
              overline: 'Scheduled transactions',
              child: rules.isEmpty
                  ? EmptyState(
                      icon: Icons.autorenew_rounded,
                      title: 'No recurring rules yet',
                      message:
                          'Create a rule for rent, a subscription or a salary '
                          'and it will log itself.',
                      actionLabel: 'New rule',
                      onAction: () => showRecurringEditor(context, state),
                    )
                  : Column(
                      children: [
                        for (final rule in rules) ...[
                          _RuleRow(
                            rule: rule,
                            category: state.categoryById(rule.categoryId),
                            currency: state.currency,
                            onEdit: () => showRecurringEditor(
                              context,
                              state,
                              initial: rule,
                            ),
                          ),
                          if (rule != rules.last)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Divider(height: 1),
                            ),
                        ],
                      ],
                    ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({
    required this.rule,
    required this.category,
    required this.currency,
    required this.onEdit,
  });

  final RecurringRule rule;
  final Category? category;
  final String currency;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final color = Color(category?.color ?? AppColors.inkMuted.toARGB32());
    final title = rule.note.isNotEmpty
        ? rule.note
        : (category?.name ?? 'Uncategorized');
    final schedule = scheduleLabel(rule.startOn, rule.frequency);
    final amountCents = rule.isExpense ? -rule.amountCents : rule.amountCents;

    return InkWell(
      onTap: onEdit,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                categoryIcon(category?.icon ?? 'other'),
                size: 18,
                color: color,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: inter(14, weight: 500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Text(
                      rule.active
                          ? '$schedule · Next ${shortDate(rule.nextDueOn)}'
                          : '$schedule · Paused',
                      style: inter(12, color: AppColors.inkMuted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              formatMoney(amountCents, symbol: currency, signed: true),
              style: inter(
                13.5,
                weight: 600,
                tabular: true,
                color: rule.isExpense ? AppColors.ink : AppColors.accent,
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Rule actions',
              icon: const Icon(
                Icons.more_vert_rounded,
                size: 18,
                color: AppColors.inkMuted,
              ),
              onSelected: (value) async {
                if (value == 'toggle') {
                  await state.setRecurringActive(rule, !rule.active);
                } else if (value == 'delete') {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete recurring rule?'),
                      content: const Text(
                        'Future entries will stop being added. Entries '
                        'already in your ledger stay untouched.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.danger,
                          ),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true) {
                    await state.deleteRecurringRule(rule.id);
                  }
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'toggle',
                  child: Text(rule.active ? 'Pause' : 'Resume'),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
