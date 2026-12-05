import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/aggregates.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../features/editor/transaction_editor.dart';
import '../../state/app_state.dart';
import '../../ui/page_body.dart';
import '../../ui/widgets/empty_state.dart';
import '../../ui/widgets/month_switcher.dart';
import '../../ui/widgets/progress_bar.dart';
import '../../ui/widgets/section_card.dart';
import '../../ui/widgets/transaction_tile.dart';
import 'daily_bars.dart';
import 'spending_donut.dart';

class OverviewPage extends StatelessWidget {
  const OverviewPage({
    super.key,
    required this.onOpenBudgets,
    required this.onOpenGoals,
  });

  final VoidCallback onOpenBudgets;
  final VoidCallback onOpenGoals;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final summary = state.summary;
    final budgets = state.budgetRows;
    final recent = state.monthTransactions.take(5).toList();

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
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'Overview',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              MonthSwitcher(
                month: state.month,
                onShift: state.shiftMonth,
              ),
            ],
          ),
          const SizedBox(height: 18),
          _BalanceHero(summary: summary, currency: state.currency),
          const SizedBox(height: 14),
          SectionCard(
            overline: 'Spending by category',
            child: summary.isEmpty
                ? EmptyState(
                    icon: Icons.donut_large_rounded,
                    title: 'Nothing recorded yet',
                    message:
                        'Add your first expense or income and the breakdown '
                        'will appear here.',
                    actionLabel: 'Add transaction',
                    onAction: () => showTransactionEditor(context),
                  )
                : SpendingDonut(
                    summary: summary,
                    currency: state.currency,
                  ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            overline: 'Daily spend',
            child: summary.expenseCents == 0
                ? Text(
                    'No expenses this month yet.',
                    style: inter(13, color: AppColors.inkMuted),
                  )
                : DailySpendChart(
                    dailyCents: summary.dailyExpenseCents,
                    currency: state.currency,
                    month: state.month,
                  ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            overline: 'Budgets',
            trailing: TextButton(
              onPressed: onOpenBudgets,
              child: const Text('Manage'),
            ),
            child: budgets.isEmpty
                ? _BudgetHint(onOpenBudgets: onOpenBudgets)
                : Column(
                    children: [
                      for (final row in budgets.take(3)) ...[
                        _BudgetPreviewRow(
                          row: row,
                          currency: state.currency,
                        ),
                        if (row != budgets.take(3).last)
                          const SizedBox(height: 14),
                      ],
                    ],
                  ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            overline: 'Savings goals',
            trailing: TextButton(
              onPressed: onOpenGoals,
              child: const Text('Manage'),
            ),
            child: state.goals.isEmpty
                ? _GoalsHint(onOpenGoals: onOpenGoals)
                : Column(
                    children: [
                      for (final goal in state.goals.take(2)) ...[
                        _GoalPreviewRow(
                          goal: goal,
                          currency: state.currency,
                        ),
                        if (goal != state.goals.take(2).last)
                          const SizedBox(height: 14),
                      ],
                    ],
                  ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            overline: 'Recent activity',
            child: recent.isEmpty
                ? Text(
                    'Your latest entries will show up here.',
                    style: inter(13, color: AppColors.inkMuted),
                  )
                : Column(
                    children: [
                      for (final tx in recent)
                        TransactionTile(
                          transaction: tx,
                          category: state.categoryById(tx.categoryId),
                          currency: state.currency,
                          showDay: true,
                          onTap: () =>
                              showTransactionEditor(context, initial: tx),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _BalanceHero extends StatelessWidget {
  const _BalanceHero({required this.summary, required this.currency});

  final MonthSummary summary;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'BALANCE',
            style: overlineStyle(color: AppColors.creamMuted),
          ),
          const SizedBox(height: 10),
          Text(
            formatMoney(summary.balanceCents, symbol: currency),
            style: inter(
              36,
              weight: 600,
              color: AppColors.cream,
              tabular: true,
              height: 1.1,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: _HeroStat(
                  label: 'SPENT',
                  value: formatMoney(summary.expenseCents, symbol: currency),
                ),
              ),
              Container(
                width: 1,
                height: 38,
                color: Colors.white.withValues(alpha: 0.14),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _HeroStat(
                  label: 'INCOME',
                  value: formatMoney(summary.incomeCents, symbol: currency),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: overlineStyle(color: AppColors.creamMuted),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: inter(
            16,
            weight: 600,
            color: AppColors.cream,
            tabular: true,
          ),
        ),
      ],
    );
  }
}

class _BudgetPreviewRow extends StatelessWidget {
  const _BudgetPreviewRow({required this.row, required this.currency});

  final BudgetRow row;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final color = row.isOver ? AppColors.danger : AppColors.accent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                row.category.name,
                style: inter(13.5, weight: 500),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              '${formatMoney(row.spentCents, symbol: currency)} '
              'of ${formatMoney(row.budgetCents, symbol: currency)}',
              style: inter(12, color: AppColors.inkMuted, tabular: true),
            ),
          ],
        ),
        const SizedBox(height: 7),
        ProgressBar(value: row.progress, color: color),
      ],
    );
  }
}

class _BudgetHint extends StatelessWidget {
  const _BudgetHint({required this.onOpenBudgets});

  final VoidCallback onOpenBudgets;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Set a monthly limit for the categories you care about and track '
          'them here.',
          style: inter(13, color: AppColors.inkMuted, height: 1.45),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: onOpenBudgets,
          child: const Text('Set a budget'),
        ),
      ],
    );
  }
}

class _GoalPreviewRow extends StatelessWidget {
  const _GoalPreviewRow({required this.goal, required this.currency});

  final Goal goal;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                goal.name,
                style: inter(13.5, weight: 500),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              goal.isComplete ? 'Completed' : '${(goal.progress * 100).round()}%',
              style: inter(
                12,
                weight: 500,
                color: goal.isComplete ? AppColors.accent : AppColors.inkMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        ProgressBar(value: goal.progress),
        const SizedBox(height: 6),
        Text(
          '${formatMoney(goal.savedCents, symbol: currency)} of '
          '${formatMoney(goal.targetCents, symbol: currency)}',
          style: inter(12, color: AppColors.inkMuted, tabular: true),
        ),
      ],
    );
  }
}

class _GoalsHint extends StatelessWidget {
  const _GoalsHint({required this.onOpenGoals});

  final VoidCallback onOpenGoals;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Create a savings target, put money aside and watch the bar fill '
          'up.',
          style: inter(13, color: AppColors.inkMuted, height: 1.45),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: onOpenGoals,
          child: const Text('Create a goal'),
        ),
      ],
    );
  }
}
