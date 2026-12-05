import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/aggregates.dart';
import '../../core/category_visuals.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../state/app_state.dart';
import '../../ui/page_body.dart';
import '../../ui/widgets/empty_state.dart';
import '../../ui/widgets/month_switcher.dart';
import '../../ui/widgets/progress_bar.dart';
import '../../ui/widgets/section_card.dart';

Future<void> showBudgetDialog(
  BuildContext context,
  AppState state,
  Category category,
) async {
  final controller = TextEditingController(
    text: category.monthlyBudgetCents == null
        ? ''
        : amountForInput(category.monthlyBudgetCents!),
  );
  String? error;
  final saved = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: Text('${category.name} budget'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              style: inter(18, weight: 600, tabular: true),
              decoration: InputDecoration(
                hintText: '0.00',
                prefixText: '${state.currency} ',
                errorText: error,
              ),
              onChanged: (_) {
                if (error != null) setDialogState(() => error = null);
              },
            ),
            const SizedBox(height: 10),
            Text(
              'This limit applies to every month.',
              style: inter(12, color: AppColors.inkMuted),
            ),
          ],
        ),
        actions: [
          if (category.monthlyBudgetCents != null)
            TextButton(
              onPressed: () async {
                await state.saveCategory(category.copyWith(clearBudget: true));
                if (context.mounted) Navigator.of(context).pop(true);
              },
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              child: const Text('Remove'),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final cents = parseAmountToCents(controller.text);
              if (cents == null) {
                setDialogState(
                  () => error = 'Enter an amount greater than zero.',
                );
                return;
              }
              await state.saveCategory(
                category.copyWith(monthlyBudgetCents: cents),
              );
              if (context.mounted) Navigator.of(context).pop(true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
  if (saved == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${category.name} budget updated.')),
    );
  }
}

class BudgetsPage extends StatelessWidget {
  const BudgetsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final rows = state.budgetRows;
    final withoutLimit = [
      for (final category in state.expenseCategories)
        if ((category.monthlyBudgetCents ?? 0) <= 0) category,
    ];
    final totalBudget = rows.fold(0, (sum, row) => sum + row.budgetCents);
    final totalSpent = rows.fold(0, (sum, row) => sum + row.spentCents);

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
                  'Budgets',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              MonthSwitcher(month: state.month, onShift: state.shiftMonth),
            ],
          ),
          const SizedBox(height: 18),
          if (state.expenseCategories.isEmpty)
            SectionCard(
              child: EmptyState(
                icon: Icons.savings_rounded,
                title: 'No expense categories',
                message: 'Create an expense category first, then give it a '
                    'monthly limit.',
              ),
            )
          else ...[
            if (rows.isNotEmpty) ...[
              _OverallCard(
                totalBudget: totalBudget,
                totalSpent: totalSpent,
                trackedCount: rows.length,
                currency: state.currency,
              ),
              const SizedBox(height: 14),
            ],
            SectionCard(
              overline: 'Monthly limits',
              child: rows.isEmpty
                  ? EmptyState(
                      icon: Icons.savings_rounded,
                      title: 'No limits yet',
                      message: 'Pick a category below and set a monthly '
                          'spending limit to track it here.',
                    )
                  : Column(
                      children: [
                        for (final row in rows) ...[
                          _BudgetRowTile(
                            row: row,
                            currency: state.currency,
                            onTap: () =>
                                showBudgetDialog(context, state, row.category),
                          ),
                          if (row != rows.last)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Divider(height: 1),
                            ),
                        ],
                      ],
                    ),
            ),
            const SizedBox(height: 14),
            SectionCard(
              overline: 'Without a limit',
              child: withoutLimit.isEmpty
                  ? Text(
                      'Every expense category has a limit. Nice work.',
                      style: inter(13, color: AppColors.inkMuted),
                    )
                  : Column(
                      children: [
                        for (final category in withoutLimit) ...[
                          _NoLimitRow(
                            category: category,
                            onSet: () =>
                                showBudgetDialog(context, state, category),
                          ),
                          if (category != withoutLimit.last)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: Divider(height: 1),
                            ),
                        ],
                      ],
                    ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OverallCard extends StatelessWidget {
  const _OverallCard({
    required this.totalBudget,
    required this.totalSpent,
    required this.trackedCount,
    required this.currency,
  });

  final int totalBudget;
  final int totalSpent;
  final int trackedCount;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final over = totalSpent > totalBudget && totalBudget > 0;
    final progress = totalBudget <= 0 ? 0.0 : totalSpent / totalBudget;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'TOTAL BUDGET',
                  style: overlineStyle(),
                ),
              ),
              Text(
                trackedCount == 1
                    ? '1 category tracked'
                    : '$trackedCount categories tracked',
                style: inter(12, color: AppColors.inkMuted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatMoney(totalBudget, symbol: currency),
                style: inter(
                  28,
                  weight: 600,
                  tabular: true,
                  height: 1.15,
                  letterSpacing: -0.5,
                ),
              ),
              const Spacer(),
              Text(
                over
                    ? 'Over by ${formatMoney(totalSpent - totalBudget, symbol: currency)}'
                    : '${formatMoney(totalBudget - totalSpent, symbol: currency)} left',
                style: inter(
                  13,
                  weight: 500,
                  color: over ? AppColors.danger : AppColors.accent,
                  tabular: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ProgressBar(
            value: progress,
            height: 10,
            color: over
                ? AppColors.danger
                : progress >= 0.85
                    ? AppColors.warning
                    : AppColors.accent,
          ),
          const SizedBox(height: 10),
          Text(
            'Spent ${formatMoney(totalSpent, symbol: currency)} this month',
            style: inter(12.5, color: AppColors.inkMuted, tabular: true),
          ),
        ],
      ),
    );
  }
}

class _BudgetRowTile extends StatelessWidget {
  const _BudgetRowTile({
    required this.row,
    required this.currency,
    required this.onTap,
  });

  final BudgetRow row;
  final String currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = row.isOver
        ? AppColors.danger
        : row.progress >= 0.85
            ? AppColors.warning
            : AppColors.accent;
    final percent = (row.progress * 100).round();
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  categoryIcon(row.category.icon),
                  size: 16,
                  color: Color(row.category.color),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    row.category.name,
                    style: inter(14, weight: 500),
                  ),
                ),
                Text(
                  '$percent%',
                  style: inter(
                    12.5,
                    weight: 600,
                    color: color,
                    tabular: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ProgressBar(value: row.progress, color: color),
            const SizedBox(height: 7),
            Row(
              children: [
                Text(
                  '${formatMoney(row.spentCents, symbol: currency)} spent',
                  style: inter(
                    12,
                    color: AppColors.inkMuted,
                    tabular: true,
                  ),
                ),
                const Spacer(),
                Text(
                  row.isOver
                      ? 'Over ${formatMoney(-row.remainingCents, symbol: currency)}'
                      : '${formatMoney(row.remainingCents, symbol: currency)} left',
                  style: inter(
                    12,
                    weight: 500,
                    color: row.isOver ? AppColors.danger : AppColors.inkMuted,
                    tabular: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NoLimitRow extends StatelessWidget {
  const _NoLimitRow({required this.category, required this.onSet});

  final Category category;
  final VoidCallback onSet;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: Color(category.color).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(
            categoryIcon(category.icon),
            size: 15,
            color: Color(category.color),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(category.name, style: inter(13.5, weight: 500)),
        ),
        TextButton(onPressed: onSet, child: const Text('Set limit')),
      ],
    );
  }
}
