import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../state/app_state.dart';
import '../../ui/widgets/category_choice_chip.dart';

Future<void> showTransactionEditor(
  BuildContext context, {
  TransactionRecord? initial,
}) async {
  final state = context.read<AppState>();
  final wide = MediaQuery.sizeOf(context).width >= 700;
  final editor = TransactionEditor(state: state, initial: initial);

  if (wide) {
    await showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480, maxHeight: 680),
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

class TransactionEditor extends StatefulWidget {
  const TransactionEditor({super.key, required this.state, this.initial});

  final AppState state;
  final TransactionRecord? initial;

  @override
  State<TransactionEditor> createState() => _TransactionEditorState();
}

class _TransactionEditorState extends State<TransactionEditor> {
  late TxType _type;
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
    _amountController = TextEditingController(
      text: initial == null ? '' : amountForInput(initial.amountCents),
    );
    _noteController = TextEditingController(text: initial?.note ?? '');
    final now = DateTime.now();
    _date = initial?.occurredOn ?? DateTime(now.year, now.month, now.day);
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
      lastDate: DateTime(DateTime.now().year + 2, 12, 31),
    );
    if (picked != null) {
      setState(() => _date = DateTime(picked.year, picked.month, picked.day));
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
    final record = TransactionRecord(
      id: initial?.id ?? 0,
      amountCents: cents,
      type: _type,
      categoryId: _categoryId!,
      note: _noteController.text.trim(),
      occurredOn: _date,
      createdAt: initial?.createdAt ?? DateTime.now(),
    );
    await widget.state.saveTransaction(record);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final initial = widget.initial;
    if (initial == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete transaction?'),
        content: const Text(
          'This entry will be removed from your ledger permanently.',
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
    await widget.state.deleteTransaction(initial.id);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  String get _title {
    if (widget.initial != null) return 'Edit transaction';
    return _type == TxType.expense ? 'New expense' : 'New income';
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
                  _title,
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
                  onSelectionChanged: (selection) =>
                      _setType(selection.first),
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
                Text('DATE', style: overlineStyle()),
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
                    hintText: 'Optional, e.g. weekly groceries',
                  ),
                  onSubmitted: (_) => _save(),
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
                  child: Text(_saving ? 'Saving' : 'Save transaction'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

