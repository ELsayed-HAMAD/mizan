import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../state/app_state.dart';
import '../../ui/page_body.dart';
import '../../ui/widgets/empty_state.dart';
import '../../ui/widgets/progress_bar.dart';
import '../../ui/widgets/section_card.dart';

Future<void> showGoalEditor(
  BuildContext context,
  AppState state, {
  Goal? initial,
}) async {
  final wide = MediaQuery.sizeOf(context).width >= 700;
  final editor = GoalEditor(state: state, initial: initial);

  if (wide) {
    await showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460, maxHeight: 560),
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
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
          maxWidth: 560,
        ),
        child: editor,
      ),
    ),
  );
}

Future<void> showGoalAmountDialog(
  BuildContext context,
  AppState state,
  Goal goal, {
  required bool add,
}) async {
  final controller = TextEditingController();
  String? error;
  await showDialog<void>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: Text(add ? 'Add money' : 'Withdraw money'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(goal.name, style: inter(13, color: AppColors.inkMuted)),
            const SizedBox(height: 12),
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
            if (!add) ...[
              const SizedBox(height: 10),
              Text(
                'Available: ${formatMoney(goal.savedCents, symbol: state.currency)}',
                style: inter(12, color: AppColors.inkMuted, tabular: true),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final cents = parseAmountToCents(controller.text);
              if (cents == null) {
                setDialogState(() => error = 'Enter an amount above zero.');
                return;
              }
              if (!add && cents > goal.savedCents) {
                setDialogState(
                  () => error = 'You only have '
                      '${formatMoney(goal.savedCents, symbol: state.currency)} '
                      'saved.',
                );
                return;
              }
              await state.adjustGoalSaved(goal, add ? cents : -cents);
              if (context.mounted) Navigator.of(context).pop();
            },
            child: Text(add ? 'Add' : 'Withdraw'),
          ),
        ],
      ),
    ),
  );
}

class GoalEditor extends StatefulWidget {
  const GoalEditor({super.key, required this.state, this.initial});

  final AppState state;
  final Goal? initial;

  @override
  State<GoalEditor> createState() => _GoalEditorState();
}

class _GoalEditorState extends State<GoalEditor> {
  late final TextEditingController _nameController;
  late final TextEditingController _targetController;
  DateTime? _targetDate;
  String? _nameError;
  String? _targetError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _targetController = TextEditingController(
      text: initial == null ? '' : amountForInput(initial.targetCents),
    );
    _targetDate = initial?.targetDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _pickTargetDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? DateTime(now.year, now.month + 6),
      firstDate: DateTime(now.year, now.month),
      lastDate: DateTime(now.year + 30, 12, 31),
    );
    if (picked != null) {
      setState(() => _targetDate = DateTime(picked.year, picked.month, picked.day));
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final target = parseAmountToCents(_targetController.text);
    if (name.isEmpty || target == null) {
      setState(() {
        _nameError = name.isEmpty ? 'Give the goal a name.' : null;
        _targetError =
            target == null ? 'Enter a target above zero.' : null;
      });
      return;
    }
    setState(() {
      _saving = true;
      _nameError = null;
      _targetError = null;
    });
    final initial = widget.initial;
    await widget.state.saveGoal(
      Goal(
        id: initial?.id ?? 0,
        name: name,
        targetCents: target,
        savedCents: initial?.savedCents ?? 0,
        targetDate: _targetDate,
        createdAt: initial?.createdAt ?? DateTime.now(),
      ),
    );
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final initial = widget.initial;
    if (initial == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete goal?'),
        content: Text('"${initial.name}" will be removed. This cannot be undone.'),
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
    await widget.state.deleteGoal(initial.id);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 12, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.initial == null ? 'New goal' : 'Edit goal',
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
                TextField(
                  controller: _nameController,
                  autofocus: widget.initial == null,
                  textCapitalization: TextCapitalization.sentences,
                  style: inter(16, weight: 500),
                  decoration: InputDecoration(
                    hintText: 'What are you saving for?',
                    errorText: _nameError,
                  ),
                  onChanged: (_) {
                    if (_nameError != null) setState(() => _nameError = null);
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _targetController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  style: inter(22, weight: 600, tabular: true),
                  decoration: InputDecoration(
                    hintText: 'Target amount',
                    prefixText: '${widget.state.currency} ',
                    prefixStyle: inter(
                      18,
                      weight: 500,
                      color: AppColors.inkMuted,
                    ),
                    errorText: _targetError,
                  ),
                  onChanged: (_) {
                    if (_targetError != null) {
                      setState(() => _targetError = null);
                    }
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: _pickTargetDate,
                      icon: const Icon(Icons.flag_outlined, size: 16),
                      label: Text(
                        _targetDate == null
                            ? 'No target date'
                            : 'By ${DateFormat('MMM d, yyyy').format(_targetDate!)}',
                      ),
                    ),
                    if (_targetDate != null) ...[
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () => setState(() => _targetDate = null),
                        child: const Text('Clear'),
                      ),
                    ],
                  ],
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
                  child: Text(_saving ? 'Saving' : 'Save goal'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class GoalsPage extends StatelessWidget {
  const GoalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final goals = state.goals;
    final totalSaved = goals.fold(0, (sum, goal) => sum + goal.savedCents);
    final totalTarget = goals.fold(0, (sum, goal) => sum + goal.targetCents);
    final completed = goals.where((goal) => goal.isComplete).length;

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
                  'Goals',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              if (goals.isNotEmpty)
                TextButton.icon(
                  onPressed: () => showGoalEditor(context, state),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text('New goal'),
                ),
            ],
          ),
          const SizedBox(height: 18),
          if (goals.isEmpty)
            SectionCard(
              child: EmptyState(
                icon: Icons.flag_rounded,
                title: 'No goals yet',
                message:
                    'Set a savings target, put money aside as you go, and '
                    'watch the bar fill up.',
                actionLabel: 'Create goal',
                onAction: () => showGoalEditor(context, state),
              ),
            )
          else ...[
            _GoalsSummaryCard(
              totalSaved: totalSaved,
              totalTarget: totalTarget,
              completed: completed,
              goalCount: goals.length,
              currency: state.currency,
            ),
            const SizedBox(height: 14),
            for (final goal in goals) ...[
              _GoalCard(
                goal: goal,
                currency: state.currency,
                onAddMoney: () =>
                    showGoalAmountDialog(context, state, goal, add: true),
                onWithdraw: () =>
                    showGoalAmountDialog(context, state, goal, add: false),
                onEdit: () => showGoalEditor(context, state, initial: goal),
                onDelete: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete goal?'),
                      content: Text(
                        '"${goal.name}" will be removed. This cannot be '
                        'undone.',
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
                    await state.deleteGoal(goal.id);
                  }
                },
              ),
              const SizedBox(height: 12),
            ],
          ],
        ],
      ),
    );
  }
}

class _GoalsSummaryCard extends StatelessWidget {
  const _GoalsSummaryCard({
    required this.totalSaved,
    required this.totalTarget,
    required this.completed,
    required this.goalCount,
    required this.currency,
  });

  final int totalSaved;
  final int totalTarget;
  final int completed;
  final int goalCount;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final progress = totalTarget <= 0 ? 0.0 : totalSaved / totalTarget;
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
              Expanded(child: Text('TOTAL SAVED', style: overlineStyle())),
              Text(
                goalCount == 1 ? '1 goal' : '$goalCount goals',
                style: inter(12, color: AppColors.inkMuted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatMoney(totalSaved, symbol: currency),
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
                'of ${formatMoney(totalTarget, symbol: currency)}',
                style: inter(13, weight: 500, color: AppColors.inkMuted, tabular: true),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ProgressBar(value: progress, height: 10),
          const SizedBox(height: 10),
          Text(
            completed == 0
                ? '${(progress * 100).round()}% of the way there'
                : completed == goalCount
                    ? 'Every goal completed'
                    : '$completed of $goalCount goals completed',
            style: inter(12.5, color: AppColors.inkMuted, tabular: true),
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.goal,
    required this.currency,
    required this.onAddMoney,
    required this.onWithdraw,
    required this.onEdit,
    required this.onDelete,
  });

  final Goal goal;
  final String currency;
  final VoidCallback onAddMoney;
  final VoidCallback onWithdraw;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final percent = (goal.progress * 100).round();
    final caption = goal.isComplete
        ? 'Completed'
        : goal.targetDate == null
            ? 'No target date'
            : 'Target by ${DateFormat('MMM yyyy').format(goal.targetDate!)}';

    return SectionCard(
      trailing: PopupMenuButton<String>(
        tooltip: 'Goal actions',
        icon: const Icon(
          Icons.more_vert_rounded,
          size: 18,
          color: AppColors.inkMuted,
        ),
        onSelected: (value) {
          switch (value) {
            case 'add':
              onAddMoney();
            case 'withdraw':
              onWithdraw();
            case 'edit':
              onEdit();
            case 'delete':
              onDelete();
          }
        },
        itemBuilder: (context) => [
          const PopupMenuItem(value: 'add', child: Text('Add money')),
          const PopupMenuItem(value: 'withdraw', child: Text('Withdraw')),
          const PopupMenuItem(value: 'edit', child: Text('Edit')),
          const PopupMenuItem(value: 'delete', child: Text('Delete')),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  goal.isComplete
                      ? Icons.check_rounded
                      : Icons.flag_rounded,
                  size: 19,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.name,
                      style: inter(15, weight: 600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Text(
                        caption,
                        style: inter(
                          12,
                          color: goal.isComplete
                              ? AppColors.accent
                              : AppColors.inkMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$percent%',
                style: inter(
                  13,
                  weight: 600,
                  tabular: true,
                  color: goal.isComplete
                      ? AppColors.accent
                      : AppColors.inkSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ProgressBar(value: goal.progress, height: 8),
          const SizedBox(height: 9),
          Row(
            children: [
              Text(
                '${formatMoney(goal.savedCents, symbol: currency)} of '
                '${formatMoney(goal.targetCents, symbol: currency)}',
                style: inter(12, color: AppColors.inkMuted, tabular: true),
              ),
              const Spacer(),
              TextButton(
                onPressed: onAddMoney,
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Add money'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
