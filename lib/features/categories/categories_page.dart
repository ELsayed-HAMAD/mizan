import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../state/app_state.dart';
import '../../ui/page_body.dart';
import '../../ui/widgets/section_card.dart';
import 'category_editor.dart';
import '../../core/category_visuals.dart';
import '../../core/format.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  TxType _type = TxType.expense;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final categories =
        _type == TxType.expense ? state.expenseCategories : state.incomeCategories;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(title: const Text('Categories')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showCategoryEditor(context, state, type: _type),
        icon: const Icon(Icons.add_rounded, size: 20),
        label: const Text('Add category'),
      ),
      body: PageBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<TxType>(
              segments: const [
                ButtonSegment(value: TxType.expense, label: Text('Expense')),
                ButtonSegment(value: TxType.income, label: Text('Income')),
              ],
              selected: {_type},
              showSelectedIcon: false,
              onSelectionChanged: (selection) =>
                  setState(() => _type = selection.first),
            ),
            const SizedBox(height: 16),
            SectionCard(
              overline: _type == TxType.expense
                  ? 'Expense categories'
                  : 'Income categories',
              child: Column(
                children: [
                  for (final category in categories) ...[
                    _CategoryRow(
                      category: category,
                      onTap: () => showCategoryEditor(
                        context,
                        state,
                        initial: category,
                      ),
                    ),
                    if (category != categories.last)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 6),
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

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.category, required this.onTap});

  final Category category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final color = Color(category.color);
    final budget = category.monthlyBudgetCents;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 2),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(categoryIcon(category.icon), size: 17, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(category.name, style: inter(14, weight: 500)),
                  if (budget != null && budget > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Text(
                        'Limit ${formatMoney(budget, symbol: state.currency)} per month',
                        style: inter(12, color: AppColors.inkMuted),
                      ),
                    ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.inkMuted,
            ),
          ],
        ),
      ),
    );
  }
}
