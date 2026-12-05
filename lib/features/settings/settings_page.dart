import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../features/categories/categories_page.dart';
import '../../features/export/csv.dart';
import '../../features/export/platform_save.dart';
import '../../features/recurring/recurring_page.dart';
import '../../state/app_state.dart';
import '../../ui/page_body.dart';

const List<({String symbol, String name})> currencyOptions = [
  (symbol: r'$', name: 'US dollar'),
  (symbol: '€', name: 'Euro'),
  (symbol: '£', name: 'British pound'),
  (symbol: '¥', name: 'Japanese yen'),
  (symbol: 'ج.م', name: 'Egyptian pound'),
  (symbol: 'ر.س', name: 'Saudi riyal'),
  (symbol: 'د.إ', name: 'UAE dirham'),
  (symbol: 'د.ك', name: 'Kuwaiti dinar'),
  (symbol: 'ر.ق', name: 'Qatari riyal'),
  (symbol: 'د.أ', name: 'Jordanian dinar'),
  (symbol: 'د.م', name: 'Moroccan dirham'),
  (symbol: 'د.ج', name: 'Algerian dinar'),
  (symbol: 'د.ت', name: 'Tunisian dinar'),
];

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return PageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Settings',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 20),
          _SettingsGroup(
            label: 'Profile',
            children: [
              _ActionRow(
                icon: Icons.person_outline_rounded,
                title: 'Your name',
                value: state.userName.isEmpty ? 'Add your name' : state.userName,
                onTap: () => _showNameDialog(context, state),
              ),
            ],
          ),
          _SettingsGroup(
            label: 'Preferences',
            children: [
              _ActionRow(
                icon: Icons.payments_outlined,
                title: 'Currency',
                value: state.currency,
                onTap: () => _showCurrencyDialog(context, state),
              ),
              _ActionRow(
                icon: Icons.category_outlined,
                title: 'Categories',
                value: '${state.categories.length}',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CategoriesPage(),
                  ),
                ),
              ),
              _ActionRow(
                icon: Icons.autorenew_rounded,
                title: 'Recurring',
                value: '${state.recurringRules.length}',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const RecurringPage(),
                  ),
                ),
              ),
            ],
          ),
          _SettingsGroup(
            label: 'Data',
            children: [
              _ActionRow(
                icon: Icons.file_download_outlined,
                title: 'Export CSV',
                onTap: () => _exportCsv(context, state),
              ),
              const _ActionRow(
                icon: Icons.smartphone_rounded,
                title: 'Storage',
                value: 'On this device',
              ),
            ],
          ),
          _SettingsGroup(
            label: 'About',
            children: [
              _ActionRow(
                icon: Icons.info_outline_rounded,
                title: 'About Mizan',
                value: 'Version 1.0.0',
                onTap: () => _showAboutDialog(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Text(label.toUpperCase(), style: overlineStyle()),
          ),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.group,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.title,
    this.value,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Icon(icon, size: 21, color: AppColors.inkSecondary),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: inter(14.5, weight: 500),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (value != null) ...[
              const SizedBox(width: 10),
              Text(
                value!,
                style: inter(13, color: AppColors.inkMuted),
              ),
            ],
            if (onTap != null) ...[
              const SizedBox(width: 2),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.creamMuted,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Future<void> _showNameDialog(BuildContext context, AppState state) async {
  await showDialog<void>(
    context: context,
    builder: (_) => _NameDialog(initialName: state.userName),
  );
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initialName});

  final String initialName;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await context.read<AppState>().setUserName(_controller.text);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Your name'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Used as the greeting on the overview.',
            style: inter(13, color: AppColors.inkMuted, height: 1.5),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLength: 24,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              hintText: 'e.g. Ahmed',
              counterText: '',
            ),
            onSubmitted: (_) => _save(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}

Future<void> _showAboutDialog(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Mizan'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Version 1.0.0',
            style: inter(12.5, color: AppColors.inkMuted),
          ),
          const SizedBox(height: 12),
          Text(
            'A calm personal ledger for income, expenses, budgets, recurring '
            'bills and savings goals. No accounts, no tracking and no '
            'subscriptions.',
            style: inter(13.5, height: 1.5),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: 16,
                color: AppColors.inkMuted,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'All data stays on this device.',
                  style: inter(12.5, color: AppColors.inkMuted),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

Future<void> _showCurrencyDialog(BuildContext context, AppState state) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => SimpleDialog(
      title: const Text('Currency'),
      backgroundColor: AppColors.surface,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 420, maxWidth: 380),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final option in currencyOptions)
                  ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 0,
                    ),
                    title: Row(
                      children: [
                        SizedBox(
                          width: 44,
                          child: Text(
                            option.symbol,
                            style: inter(15, weight: 600),
                          ),
                        ),
                        Text(
                          option.name,
                          style: inter(
                            13.5,
                            color: AppColors.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                    trailing: state.currency == option.symbol
                        ? const Icon(
                            Icons.check_rounded,
                            size: 18,
                            color: AppColors.accent,
                          )
                        : null,
                    onTap: () async {
                      await state.setCurrency(option.symbol);
                      if (dialogContext.mounted) {
                        Navigator.of(dialogContext).pop();
                      }
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

Future<void> _exportCsv(BuildContext context, AppState state) async {
  final transactions = await state.allTransactions();
  if (!context.mounted) return;
  if (transactions.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No transactions to export yet.')),
    );
    return;
  }
  final csv = buildTransactionsCsv(
    transactions,
    {for (final category in state.categories) category.id: category},
    state.currency,
  );
  final fileName = exportFileName(DateTime.now());
  try {
    final destination = await saveCsvFileImpl(fileName, csv);
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Export ready'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              transactions.length == 1
                  ? '1 transaction exported to $destination.'
                  : '${transactions.length} transactions exported to '
                      '$destination.',
              style: inter(13.5, height: 1.5),
            ),
            const SizedBox(height: 10),
            Text(
              fileName,
              style: inter(12, color: AppColors.inkMuted),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  } catch (error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Export failed. $error')),
    );
  }
}
