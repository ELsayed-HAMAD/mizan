import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const canvas = Color(0xFFF5F3EE);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF17191B);
  static const inkSecondary = Color(0xFF4A4A46);
  static const inkMuted = Color(0xFF75716A);
  static const hairline = Color(0xFFE5E1D7);
  static const accent = Color(0xFF1D4B3B);
  static const accentSoft = Color(0xFFE4EDE8);
  static const danger = Color(0xFFB0432F);
  static const dangerSoft = Color(0xFFF7E7E2);
  static const warning = Color(0xFF9A6B1F);
  static const warningSoft = Color(0xFFF4EBDA);
  static const cream = Color(0xFFF3F0E8);
  static const creamMuted = Color(0xFFA8A79E);
  static const inkElevated = Color(0xFF232527);
}

/// Inter is bundled as a variable font; weights are applied through the `wght`
/// axis so the corporate type scale renders exactly as designed.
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
    color: color,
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

/// Small caps label used above every section.
TextStyle overlineStyle({Color color = AppColors.inkMuted}) =>
    inter(11, weight: 600, color: color, letterSpacing: 1.4, height: 1.2);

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
      displaySmall: t(34, weight: 600, ls: -0.8, height: 1.15),
      headlineMedium: t(28, weight: 600, ls: -0.6, height: 1.2),
      headlineSmall: t(22, weight: 600, ls: -0.3),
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
      titleTextStyle: t(18, weight: 600),
      iconTheme: const IconThemeData(color: AppColors.ink),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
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
      fillColor: AppColors.surface,
      hintStyle: inter(14, color: AppColors.inkMuted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.hairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
      indicatorColor: AppColors.accentSoft,
      elevation: 0,
      height: 68,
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
          11.5,
          weight: states.contains(WidgetState.selected) ? 600 : 500,
          color: states.contains(WidgetState.selected)
              ? AppColors.accent
              : AppColors.inkMuted,
        ),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.ink,
      foregroundColor: Colors.white,
      elevation: 2,
      highlightElevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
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
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.accentSoft,
      side: const BorderSide(color: AppColors.hairline),
      labelStyle: inter(13, weight: 500, color: AppColors.ink),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
