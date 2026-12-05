import 'package:material_ui/material_ui.dart';

import '../../core/category_visuals.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models.dart';

/// One ledger row: category icon, title, optional note/day subtitle and the
/// signed amount.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    required this.category,
    required this.currency,
    this.onTap,
    this.showDay = false,
  });

  final TransactionRecord transaction;
  final Category? category;
  final String currency;
  final VoidCallback? onTap;
  final bool showDay;

  @override
  Widget build(BuildContext context) {
    final color = Color(category?.color ?? AppColors.inkMuted.toARGB32());
    final subtitleParts = <String>[
      if (showDay) dayLabel(transaction.occurredOn),
      if (transaction.note.isNotEmpty) transaction.note,
    ];
    final amountColor =
        transaction.isExpense ? AppColors.ink : AppColors.accent;
    final cents =
        transaction.isExpense ? -transaction.amountCents : transaction.amountCents;

    return InkWell(
      onTap: onTap,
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
                    category?.name ?? 'Uncategorized',
                    style: inter(14, weight: 500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitleParts.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Text(
                        subtitleParts.join(' · '),
                        style: inter(12, color: AppColors.inkMuted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              formatMoney(cents, symbol: currency, signed: true),
              style: inter(14, weight: 600, tabular: true, color: amountColor),
            ),
          ],
        ),
      ),
    );
  }
}
