import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const canvas = Color(0xFFF4F5F7);
  static const surface = Color(0xFFFFFFFF);
  static const group = Color(0xFFF0F1F4);
  static const ink = Color(0xFF17181A);
  static const inkSecondary = Color(0xFF4B5057);
  static const inkMuted = Color(0xFF7C828A);
  static const hairline = Color(0xFFE7E9ED);
  static const accent = Color(0xFF2E6BE6);
  static const accentSoft = Color(0xFFE8F0FE);
  static const danger = Color(0xFFE5484D);
  static const dangerSoft = Color(0xFFFDECEC);
  static const warning = Color(0xFFB26B00);
  static const warningSoft = Color(0xFFFFF4DF);
  static const positive = Color(0xFF1E9E6A);
  static const positiveSoft = Color(0xFFE6F7EF);
  static const cream = Color(0xFFF7F8FA);
  static const creamMuted = Color(0xFFA9AEB5);
  static const inkElevated = Color(0xFF232527);
}

/// Inter is bundled as a variable font; weights are applied through the `wght`
/// axis so the corporate type scale renders exactly as designed. Text defaults
/// to ink so no style can silently inherit a light color on a light surface.
TextStyle inter(
  double size, {
  double weight = 400,
  Color? color,
  double? letterSpacing,
  double height = 1.3,
  bool tabular = false,
}) {
  return TextStyle(
    fontFamily: 'Inter',
    fontFamilyFallback: const ['Roboto'],
    fontVariations: [FontVariation('wght', weight)],
    fontWeight: _closestWeight(weight),
    fontSize: size,
    color: color ?? AppColors.ink,
    letterSpacing: letterSpacing,
    height: height,
    fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
  );
}

FontWeight _closestWeight(double weight) {
  if (weight >= 700) return FontWeight.w700;
  if (weight >= 600) return FontWeight.w600;
  if (weight >= 500) return FontWeight.w500;
  return FontWeight.w400;
}

/// Small caps label used above grouped settings blocks.
TextStyle overlineStyle({Color color = AppColors.inkMuted}) =>
    inter(11.5, weight: 600, color: color, letterSpacing: 1.1, height: 1.2);

ThemeData buildAppTheme() {
  const scheme = ColorScheme.light(
    primary: AppColors.accent,
    onPrimary: Colors.white,
    primaryContainer: AppColors.accentSoft,
    onPrimaryContainer: AppColors.accent,
    secondary: AppColors.ink,
    onSecondary: Colors.white,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    error: AppColors.danger,
    onError: Colors.white,
    outline: AppColors.hairline,
    outlineVariant: AppColors.hairline,
    surfaceContainerHighest: AppColors.canvas,
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.canvas,
    splashFactory: InkSparkle.splashFactory,
  );

  TextStyle t(
    double size, {
    double weight = 400,
    Color? color,
    double? ls,
    double height = 1.35,
  }) =>
      inter(size, weight: weight, color: color, letterSpacing: ls, height: height);

  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      displaySmall: t(32, weight: 700, ls: -0.9, height: 1.15),
      headlineMedium: t(27, weight: 700, ls: -0.7, height: 1.18),
      headlineSmall: t(21, weight: 700, ls: -0.4),
      titleLarge: t(18, weight: 600, ls: -0.2),
      titleMedium: t(15, weight: 600),
      titleSmall: t(13, weight: 600, ls: 0.2),
      bodyLarge: t(15),
      bodyMedium: t(14),
      bodySmall: t(12.5, height: 1.4),
      labelLarge: t(14, weight: 600),
      labelMedium: t(12, weight: 600, ls: 0.2),
      labelSmall: t(11, weight: 600, ls: 0.3),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.canvas,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: t(20, weight: 700, ls: -0.4),
      iconTheme: const IconThemeData(color: AppColors.ink),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.hairline),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.hairline,
      thickness: 1,
      space: 1,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.group,
      hintStyle: inter(14, color: AppColors.inkMuted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.accent, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.danger, width: 1.6),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        minimumSize: const Size(64, 50),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: t(15, weight: 600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.accent,
        textStyle: t(14, weight: 600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        minimumSize: const Size(64, 48),
        side: const BorderSide(color: AppColors.hairline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: t(14, weight: 600),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: AppColors.ink),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: Colors.transparent,
      elevation: 0,
      height: 66,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 22,
          color: states.contains(WidgetState.selected)
              ? AppColors.accent
              : AppColors.inkMuted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => inter(
          11,
          weight: states.contains(WidgetState.selected) ? 600 : 500,
          color: states.contains(WidgetState.selected)
              ? AppColors.accent
              : AppColors.inkMuted,
        ),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.accent,
      foregroundColor: Colors.white,
      elevation: 0,
      highlightElevation: 0,
      shape: const CircleBorder(),
      extendedTextStyle: t(14, weight: 600),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.ink,
      contentTextStyle: inter(14, color: AppColors.cream),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titleTextStyle: t(18, weight: 600),
      contentTextStyle: t(14, height: 1.5),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: AppColors.surface,
      showDragHandle: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        textStyle: WidgetStatePropertyAll(t(13.5, weight: 600)),
        side: const WidgetStatePropertyAll(
          BorderSide(color: AppColors.hairline),
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.accent
              : AppColors.surface,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.white
              : AppColors.inkSecondary,
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.group,
      selectedColor: AppColors.accentSoft,
      side: BorderSide.none,
      labelStyle: inter(13, weight: 500, color: AppColors.ink),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: AppColors.inkSecondary,
      titleTextStyle: t(14.5, weight: 500),
      subtitleTextStyle: t(12.5, color: AppColors.inkMuted),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: t(14),
    ),
  );
}
