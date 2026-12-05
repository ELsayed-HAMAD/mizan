import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';

/// White rounded panel with a plain sentence-case title, used for every
/// dashboard section in the style of the reference app.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    this.overline,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.all(18),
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
        borderRadius: BorderRadius.circular(18),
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
                      : Text(
                          overline!,
                          style: inter(16.5, weight: 600, letterSpacing: -0.2),
                        ),
                ),
                ?trailing,
              ],
            ),
          if (overline != null || trailing != null) const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
