import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/aggregates.dart';
import '../../core/format.dart';
import '../../core/theme.dart';

class SpendingDonut extends StatelessWidget {
  const SpendingDonut({
    super.key,
    required this.summary,
    required this.currency,
    this.maxSlices = 6,
  });

  final MonthSummary summary;
  final String currency;
  final int maxSlices;

  @override
  Widget build(BuildContext context) {
    if (summary.expenseByCategory.isEmpty) {
      return Text(
        'No expenses recorded this month.',
        style: inter(13, color: AppColors.inkMuted),
      );
    }

    final rows = summary.expenseByCategory;
    final slices = <({String name, int color, int cents})>[];
    if (rows.length <= maxSlices) {
      for (final row in rows) {
        slices.add((
          name: row.category.name,
          color: row.category.color,
          cents: row.totalCents,
        ));
      }
    } else {
      for (final row in rows.take(maxSlices - 1)) {
        slices.add((
          name: row.category.name,
          color: row.category.color,
          cents: row.totalCents,
        ));
      }
      final rest = rows
          .skip(maxSlices - 1)
          .fold(0, (sum, row) => sum + row.totalCents);
      slices.add((
        name: 'Other categories',
        color: AppColors.inkMuted.toARGB32(),
        cents: rest,
      ));
    }

    final chart = SizedBox(
      width: 168,
      height: 168,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 56,
              startDegreeOffset: -90,
              pieTouchData: PieTouchData(enabled: false),
              sections: [
                for (final slice in slices)
                  PieChartSectionData(
                    value: slice.cents.toDouble(),
                    color: Color(slice.color),
                    radius: 17,
                    showTitle: false,
                  ),
              ],
            ),
            duration: const Duration(milliseconds: 250),
          ),
          IgnorePointer(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  formatMoneyCompact(summary.expenseCents, symbol: currency),
                  style: inter(19, weight: 600, tabular: true, height: 1.1),
                ),
                const SizedBox(height: 2),
                Text(
                  'SPENT',
                  style: inter(
                    9.5,
                    weight: 600,
                    color: AppColors.inkMuted,
                    letterSpacing: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final legend = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final slice in slices)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: Color(slice.color),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    slice.name,
                    style: inter(13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  formatMoney(slice.cents, symbol: currency),
                  style: inter(13, weight: 600, tabular: true),
                ),
                SizedBox(
                  width: 44,
                  child: Text(
                    summary.expenseCents == 0
                        ? ''
                        : '${(slice.cents * 100 / summary.expenseCents).round()}%',
                    textAlign: TextAlign.right,
                    style: inter(12, color: AppColors.inkMuted, tabular: true),
                  ),
                ),
              ],
            ),
          ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 480) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              chart,
              const SizedBox(width: 24),
              Expanded(child: legend),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: chart),
            const SizedBox(height: 16),
            legend,
          ],
        );
      },
    );
  }
}
