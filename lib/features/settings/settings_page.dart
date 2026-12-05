import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../features/categories/categories_page.dart';
import '../../features/export/csv.dart';
import '../../features/export/platform_save.dart';
import '../../features/recurring/recurring_page.dart';
import '../../state/app_state.dart';
import '../../ui/page_body.dart';
import '../../ui/widgets/section_card.dart';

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
            'PERSONAL LEDGER',
            style: overlineStyle().copyWith(letterSpacing: 2.2),
          ),
          const SizedBox(height: 6),
          Text(
            'Settings',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 18),
          SectionCard(
            overline: 'Preferences',
            child: Column(
              children: [
                _ActionRow(
                  icon: Icons.payments_rounded,
                  title: 'Currency',
                  value: state.currency,
                  onTap: () => _showCurrencyDialog(context, state),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Divider(height: 1),
                ),
                _ActionRow(
                  icon: Icons.category_rounded,
                  title: 'Categories',
                  value: '${state.categories.length}',
                  subtitle: 'Add, rename or recolor the ledger categories',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CategoriesPage(),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Divider(height: 1),
                ),
                _ActionRow(
                  icon: Icons.autorenew_rounded,
                  title: 'Recurring',
                  value: '${state.recurringRules.length}',
                  subtitle: 'Bills and subscriptions that log themselves',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const RecurringPage(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            overline: 'Data',
            child: Column(
              children: [
                _ActionRow(
                  icon: Icons.file_download_outlined,
                  title: 'Export CSV',
                  subtitle: 'Every transaction as a spreadsheet, from day one',
                  onTap: () => _exportCsv(context, state),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Divider(height: 1),
                ),
                const _ActionRow(
                  icon: Icons.smartphone_rounded,
                  title: 'Storage',
                  value: 'On this device',
                  subtitle: 'The ledger is stored locally and works offline',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            overline: 'About',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mizan', style: inter(16, weight: 600)),
                const SizedBox(height: 3),
                Text(
                  'Version 1.0.0',
                  style: inter(12.5, color: AppColors.inkMuted),
                ),
                const SizedBox(height: 10),
                Text(
                  'A calm personal ledger for income, expenses and monthly '
                  'limits. No accounts, no tracking, no subscriptions.',
                  style: inter(13, color: AppColors.inkSecondary, height: 1.5),
                ),
              ],
            ),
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
    this.subtitle,
    this.value,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
        child: Row(
          children: [
            Icon(icon, size: 19, color: AppColors.inkSecondary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: inter(14, weight: 500)),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        subtitle!,
                        style: inter(12, color: AppColors.inkMuted),
                      ),
                    ),
                ],
              ),
            ),
            if (value != null) ...[
              const SizedBox(width: 10),
              Text(
                value!,
                style: inter(13, weight: 500, color: AppColors.inkMuted),
              ),
            ],
            if (onTap != null) ...[
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.inkMuted,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Future<void> _showCurrencyDialog(BuildContext context, AppState state) async {
  await showDialog<void>(
    context: context,
    builder: (context) => SimpleDialog(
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
                          style: inter(13.5, color: AppColors.inkSecondary),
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
                      if (context.mounted) Navigator.of(context).pop();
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
      builder: (context) => AlertDialog(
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
            onPressed: () => Navigator.of(context).pop(),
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
