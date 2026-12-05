import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';

/// Bordered white panel with an optional small caps label, used for every
/// dashboard section.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    this.overline,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  final String? overline;
  final Widget? trailing;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (overline != null || trailing != null)
            Row(
              children: [
                Expanded(
                  child: overline == null
                      ? const SizedBox.shrink()
                      : Text(overline!.toUpperCase(), style: overlineStyle()),
                ),
                ?trailing,
              ],
            ),
          if (overline != null || trailing != null) const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
