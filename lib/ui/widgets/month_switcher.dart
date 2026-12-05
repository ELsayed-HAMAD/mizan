import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';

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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _NavArrow(
          icon: Icons.chevron_left_rounded,
          tooltip: 'Previous month',
          onTap: () => onShift(-1),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            monthLabel(month),
            style: inter(15, weight: 600),
          ),
        ),
        _NavArrow(
          icon: Icons.chevron_right_rounded,
          tooltip: 'Next month',
          onTap: () => onShift(1),
        ),
      ],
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
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.hairline),
            borderRadius: BorderRadius.circular(10),
            color: AppColors.surface,
          ),
          child: Icon(icon, size: 18, color: AppColors.inkSecondary),
        ),
      ),
    );
  }
}
