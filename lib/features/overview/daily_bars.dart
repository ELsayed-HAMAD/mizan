import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';

class DailySpendChart extends StatelessWidget {
  const DailySpendChart({
    super.key,
    required this.dailyCents,
    required this.currency,
    required this.month,
  });

  final List<int> dailyCents;
  final String currency;
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final maxCents = dailyCents.fold<int>(0, math.max);
    final hasData = maxCents > 0;
    final maxY = hasData ? maxCents / 100 : 100.0;

    return SizedBox(
      height: 132,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final barWidth =
              (constraints.maxWidth / dailyCents.length * 0.55).clamp(2.0, 9.0);
          return BarChart(
            BarChartData(
              maxY: maxY * 1.15,
              minY: 0,
              alignment: BarChartAlignment.spaceBetween,
              barTouchData: BarTouchData(
                enabled: hasData,
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => AppColors.ink,
                  tooltipPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final day = DateTime(month.year, month.month, group.x);
                    return BarTooltipItem(
                      '${shortDate(day)}\n'
                      '${formatMoney(rod.toY.round() * 100, symbol: currency)}',
                      inter(11.5, weight: 500, color: AppColors.cream),
                    );
                  },
                ),
              ),
              gridData: FlGridData(
                show: hasData,
                drawVerticalLine: false,
                horizontalInterval: maxY * 1.15 / 3,
                getDrawingHorizontalLine: (_) => const FlLine(
                  color: AppColors.hairline,
                  strokeWidth: 1,
                  dashArray: null,
                ),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: const AxisTitles(),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 22,
                    interval: 7,
                    getTitlesWidget: (value, meta) {
                      final day = value.toInt();
                      if (day < 1 || day > dailyCents.length) {
                        return const SizedBox.shrink();
                      }
                      if (day != 1 && day != 8 && day != 15 && day != 22) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          '$day',
                          style: inter(10, color: AppColors.inkMuted),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: [
                for (var i = 0; i < dailyCents.length; i++)
                  BarChartGroupData(
                    x: i + 1,
                    barRods: [
                      BarChartRodData(
                        toY: dailyCents[i] / 100,
                        width: barWidth,
                        color: AppColors.accent,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(3),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            duration: const Duration(milliseconds: 250),
          );
        },
      ),
    );
  }
}
