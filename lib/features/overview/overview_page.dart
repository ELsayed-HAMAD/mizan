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
    required this.onOpenActivity,
  });

  final VoidCallback onOpenBudgets;
  final VoidCallback onOpenGoals;
  final VoidCallback onOpenActivity;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final summary = state.summary;
    final budgets = state.budgetRows;
    final recent = state.monthTransactions.take(5).toList();
    final hasName = state.userName.isNotEmpty;
    final initial = hasName
        ? state.userName.substring(0, 1).toUpperCase()
        : 'M';

    return PageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasName ? 'Hello ${state.userName}' : 'Hello there',
                      style: inter(
                        26,
                        weight: 700,
                        letterSpacing: -0.7,
                        height: 1.15,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Welcome back',
                      style: inter(13, color: AppColors.inkMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: AppColors.accentSoft,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    initial,
                    style: inter(16, weight: 700, color: AppColors.accent),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          MonthSwitcher(month: state.month, onShift: state.shiftMonth),
          const SizedBox(height: 14),
          _BalanceCard(
            summary: summary,
            currency: state.currency,
            hidden: state.hideBalances,
            onToggle: () => state.setHideBalances(!state.hideBalances),
          ),
          const SizedBox(height: 14),
          SectionCard(
            overline: 'Spending',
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
              child: const Text('See all'),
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
              child: const Text('See all'),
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
            overline: 'Transactions',
            trailing: TextButton(
              onPressed: onOpenActivity,
              child: const Text('See all'),
            ),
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

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.summary,
    required this.currency,
    required this.hidden,
    required this.onToggle,
  });

  final MonthSummary summary;
  final String currency;
  final bool hidden;
  final VoidCallback onToggle;

  String _money(int cents) =>
      hidden ? '••••' : formatMoney(cents, symbol: currency);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 12, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.group,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 22,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total balance',
                      style: inter(12.5, color: AppColors.inkMuted),
                    ),
                    const SizedBox(height: 5),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _money(summary.balanceCents),
                        style: inter(
                          30,
                          weight: 700,
                          tabular: true,
                          height: 1.05,
                          letterSpacing: -0.9,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onToggle,
                tooltip: hidden ? 'Show balances' : 'Hide balances',
                icon: Icon(
                  hidden
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 21,
                  color: AppColors.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 6, right: 6),
            child: Row(
              children: [
                Expanded(
                  child: _HeroStat(
                    label: 'Spent',
                    value: _money(summary.expenseCents),
                  ),
                ),
                Container(width: 1, height: 30, color: AppColors.hairline),
                const SizedBox(width: 18),
                Expanded(
                  child: _HeroStat(
                    label: 'Income',
                    value: _money(summary.incomeCents),
                    valueColor: AppColors.positive,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.label,
    required this.value,
    this.valueColor = AppColors.ink,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: inter(11.5, color: AppColors.inkMuted)),
        const SizedBox(height: 4),
        Text(
          value,
          style: inter(
            15,
            weight: 600,
            color: valueColor,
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
