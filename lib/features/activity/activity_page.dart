import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/aggregates.dart';
import '../../core/category_visuals.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../features/editor/transaction_editor.dart';
import '../../state/app_state.dart';
import '../../ui/page_body.dart';
import '../../ui/widgets/empty_state.dart';
import '../../ui/widgets/month_switcher.dart';
import '../../ui/widgets/section_card.dart';
import '../../ui/widgets/transaction_tile.dart';

class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  final _searchController = TextEditingController();
  TxType? _typeFilter;
  int? _categoryFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasFilters =>
      _searchController.text.trim().isNotEmpty ||
      _typeFilter != null ||
      _categoryFilter != null;

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _typeFilter = null;
      _categoryFilter = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final filtered = filterTransactions(
      state.monthTransactions,
      state.categories,
      query: _searchController.text,
      type: _typeFilter,
      categoryId: _categoryFilter,
    );
    final groups = groupByDay(filtered);
    final spent = filtered
        .where((tx) => tx.isExpense)
        .fold(0, (sum, tx) => sum + tx.amountCents);
    final income = filtered
        .where((tx) => !tx.isExpense)
        .fold(0, (sum, tx) => sum + tx.amountCents);

    return PageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'PERSONAL LEDGER',
            style: overlineStyle().copyWith(letterSpacing: 2.2),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Activity',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              MonthSwitcher(month: state.month, onShift: state.shiftMonth),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search notes or categories',
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 20,
                color: AppColors.inkMuted,
              ),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _TypeChip(
                        label: 'All',
                        selected: _typeFilter == null,
                        onSelected: () => setState(() => _typeFilter = null),
                      ),
                      const SizedBox(width: 8),
                      _TypeChip(
                        label: 'Expenses',
                        selected: _typeFilter == TxType.expense,
                        onSelected: () =>
                            setState(() => _typeFilter = TxType.expense),
                      ),
                      const SizedBox(width: 8),
                      _TypeChip(
                        label: 'Income',
                        selected: _typeFilter == TxType.income,
                        onSelected: () =>
                            setState(() => _typeFilter = TxType.income),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<int?>(
                tooltip: 'Filter by category',
                onSelected: (value) =>
                    setState(() => _categoryFilter = value),
                itemBuilder: (context) => [
                  const PopupMenuItem<int?>(
                    value: null,
                    child: Text('All categories'),
                  ),
                  for (final category in state.categories)
                    PopupMenuItem<int?>(
                      value: category.id,
                      child: Row(
                        children: [
                          Icon(
                            categoryIcon(category.icon),
                            size: 16,
                            color: Color(category.color),
                          ),
                          const SizedBox(width: 10),
                          Text(category.name),
                        ],
                      ),
                    ),
                ],
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.hairline),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.filter_list_rounded,
                        size: 17,
                        color: AppColors.inkSecondary,
                      ),
                      const SizedBox(width: 6),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 110),
                        child: Text(
                          _categoryFilter == null
                              ? 'Category'
                              : state.categoryById(_categoryFilter!)?.name ??
                                  'Category',
                          style: inter(
                            12.5,
                            weight: 500,
                            color: _categoryFilter == null
                                ? AppColors.inkSecondary
                                : AppColors.ink,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: AppColors.inkMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                '${filtered.length} '
                '${filtered.length == 1 ? 'entry' : 'entries'}',
                style: inter(12, color: AppColors.inkMuted),
              ),
              const Spacer(),
              if (spent > 0)
                Text(
                  'Spent ${formatMoney(spent, symbol: state.currency)}',
                  style: inter(12, color: AppColors.inkMuted, tabular: true),
                ),
              if (spent > 0 && income > 0)
                const SizedBox(width: 12),
              if (income > 0)
                Text(
                  'Income ${formatMoney(income, symbol: state.currency)}',
                  style: inter(12, color: AppColors.accent, tabular: true),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (groups.isEmpty)
            SectionCard(
              child: EmptyState(
                icon: Icons.receipt_long_rounded,
                title: _hasFilters
                    ? 'No matching entries'
                    : 'No entries this month',
                message: _hasFilters
                    ? 'Try a different search or clear the filters.'
                    : 'Add an expense or income to start building history.',
                actionLabel: _hasFilters ? 'Clear filters' : 'Add transaction',
                onAction: _hasFilters
                    ? _clearFilters
                    : () => showTransactionEditor(context),
              ),
            )
          else
            for (final group in groups) ...[
              SectionCard(
                overline: dayLabel(group.day),
                trailing: _DayTotals(
                  group: group,
                  currency: state.currency,
                ),
                child: Column(
                  children: [
                    for (final tx in group.transactions)
                      TransactionTile(
                        transaction: tx,
                        category: state.categoryById(tx.categoryId),
                        currency: state.currency,
                        onTap: () =>
                            showTransactionEditor(context, initial: tx),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onSelected(),
      labelStyle: inter(
        12.5,
        weight: 500,
        color: selected ? AppColors.accent : AppColors.inkSecondary,
      ),
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.accentSoft,
      side: BorderSide(
        color: selected ? AppColors.accent : AppColors.hairline,
      ),
    );
  }
}

class _DayTotals extends StatelessWidget {
  const _DayTotals({required this.group, required this.currency});

  final DayGroup group;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (group.expenseCents > 0)
          Text(
            '-${formatMoney(group.expenseCents, symbol: currency)}',
            style: inter(12, weight: 500, color: AppColors.inkSecondary, tabular: true),
          ),
        if (group.expenseCents > 0 && group.incomeCents > 0)
          const SizedBox(width: 8),
        if (group.incomeCents > 0)
          Text(
            '+${formatMoney(group.incomeCents, symbol: currency)}',
            style: inter(12, weight: 500, color: AppColors.accent, tabular: true),
          ),
      ],
    );
  }
}
