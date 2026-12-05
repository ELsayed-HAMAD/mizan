import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';

/// Pill shaped month selector with the reference app's two line label.
class MonthSwitcher extends StatelessWidget {
  const MonthSwitcher({
    super.key,
    required this.month,
    required this.onShift,
  });

  final DateTime month;
  final ValueChanged<int> onShift;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isCurrent = month.year == now.year && month.month == now.month;
    return Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.group,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          _NavArrow(
            icon: Icons.chevron_left_rounded,
            tooltip: 'Previous month',
            onTap: () => onShift(-1),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  isCurrent ? 'This month' : 'Selected month',
                  style: inter(14.5, weight: 600, height: 1.15),
                ),
                const SizedBox(height: 2),
                Text(
                  monthLabel(month),
                  style: inter(11.5, color: AppColors.inkMuted),
                ),
              ],
            ),
          ),
          _NavArrow(
            icon: Icons.chevron_right_rounded,
            tooltip: 'Next month',
            onTap: () => onShift(1),
          ),
        ],
      ),
    );
  }
}

class _NavArrow extends StatelessWidget {
  const _NavArrow({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, size: 20, color: AppColors.inkSecondary),
        ),
      ),
    );
  }
}
