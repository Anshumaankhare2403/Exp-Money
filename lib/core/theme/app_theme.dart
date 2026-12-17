import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';
import 'package:flutter/material.dart';

/// Brand palette tokens derived from the EXP Money visual mark (#8BBBC9 / #E6EEE5).
abstract final class AppPalette {
  static const Color brandBlue = Color(0xFF8BBBC9);
  static const Color brandBlueSoft = Color(0xFFDCEBF0);
  static const Color brandBlueDeep = Color(0xFF3A7082);
  static const Color brandInk = Color(0xFF17333D);
  static const Color brandCream = Color(0xFFE6EEE5);

  static const Color canvasLight = Color(0xFFF3F7F6);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFD6E3E6);

  static const Color canvasDark = Colors.black;
  static const Color cardDark = Color(0xFF101315);
  static const Color borderDark = Color(0xFF232B2F);

  static const Color warningAccent = Color(0xFFB8791E);
  static const Color warningSurfaceLight = Color(0xFFFAF0DA);
  static const Color warningSurfaceDark = Color(0xFF3A2D15);

  static const Color dangerAccent = Color(0xFFB54444);
  static const Color dangerSurfaceLight = Color(0xFFF9E4E4);
  static const Color dangerSurfaceDark = Color(0xFF3D1D1D);
}

/// Theme extension providing semantic category and brand surfaces across themes.
class AppBrandColors extends ThemeExtension<AppBrandColors> {
  const AppBrandColors({
    required this.isDark,
    required this.heroBackground,
    required this.heroForeground,
    required this.heroChipBackground,
    required this.cardBorder,
    required this.incomeAccent,
    required this.incomeContainer,
    required this.warningAccent,
    required this.warningContainer,
    required this.dangerAccent,
    required this.dangerContainer,
    required this.fixedAccent,
    required this.fixedContainer,
    required this.funAccent,
    required this.funContainer,
    required this.unexpectedAccent,
    required this.unexpectedContainer,
  });

  final bool isDark;
  final Color heroBackground;
  final Color heroForeground;
  final Color heroChipBackground;
  final Color cardBorder;
  final Color incomeAccent;
  final Color incomeContainer;
  final Color warningAccent;
  final Color warningContainer;
  final Color dangerAccent;
  final Color dangerContainer;
  final Color fixedAccent;
  final Color fixedContainer;
  final Color funAccent;
  final Color funContainer;
  final Color unexpectedAccent;
  final Color unexpectedContainer;

  static const AppBrandColors light = AppBrandColors(
    isDark: false,
    heroBackground: AppPalette.brandBlue,
    heroForeground: AppPalette.brandInk,
    heroChipBackground: AppPalette.brandCream,
    cardBorder: AppPalette.borderLight,
    incomeAccent: Color(0xFF1F8A5B),
    incomeContainer: Color(0xFFE0F4EA),
    warningAccent: AppPalette.warningAccent,
    warningContainer: AppPalette.warningSurfaceLight,
    dangerAccent: AppPalette.dangerAccent,
    dangerContainer: AppPalette.dangerSurfaceLight,
    fixedAccent: AppPalette.brandBlueDeep,
    fixedContainer: Color(0xFFDFEEF2),
    funAccent: Color(0xFFC26A52),
    funContainer: Color(0xFFF9EAE5),
    unexpectedAccent: Color(0xFFB8791E),
    unexpectedContainer: Color(0xFFFAF0DA),
  );

  static const AppBrandColors dark = AppBrandColors(
    isDark: true,
    heroBackground: Color(0xFF234C5A),
    heroForeground: AppPalette.brandCream,
    heroChipBackground: Color(0xFF17333D),
    cardBorder: AppPalette.borderDark,
    incomeAccent: Color(0xFF5CE0A8),
    incomeContainer: Color(0xFF143527),
    warningAccent: Color(0xFFE8B054),
    warningContainer: AppPalette.warningSurfaceDark,
    dangerAccent: Color(0xFFE87A7A),
    dangerContainer: AppPalette.dangerSurfaceDark,
    fixedAccent: AppPalette.brandBlue,
    fixedContainer: Color(0xFF1E3E49),
    funAccent: Color(0xFFE69A83),
    funContainer: Color(0xFF3E2620),
    unexpectedAccent: Color(0xFFE8B054),
    unexpectedContainer: AppPalette.warningSurfaceDark,
  );

  (Color accent, Color container) colorsForCategory(ExpenseCategory category) {
    return switch (category) {
      ExpenseCategory.fixed => (fixedAccent, fixedContainer),
      ExpenseCategory.fun => (funAccent, funContainer),
      ExpenseCategory.unexpected => (unexpectedAccent, unexpectedContainer),
      ExpenseCategory.food =>
        isDark
            ? (const Color(0xFF7FD1AE), const Color(0xFF18362B))
            : (const Color(0xFF247A59), const Color(0xFFE2F3EC)),
      ExpenseCategory.travel =>
        isDark
            ? (const Color(0xFF78B7F0), const Color(0xFF172D45))
            : (const Color(0xFF2366A8), const Color(0xFFE3EEF9)),
      ExpenseCategory.shopping =>
        isDark
            ? (const Color(0xFFC39BF0), const Color(0xFF301F45))
            : (const Color(0xFF6E43A6), const Color(0xFFF0E8FA)),
      ExpenseCategory.bills =>
        isDark
            ? (const Color(0xFFE68D9E), const Color(0xFF3C1C24))
            : (const Color(0xFF9F364C), const Color(0xFFF9E5EA)),
      ExpenseCategory.education =>
        isDark
            ? (const Color(0xFF6FD3DF), const Color(0xFF16353B))
            : (const Color(0xFF1F6E7A), const Color(0xFFE0F1F4)),
      ExpenseCategory.other =>
        isDark
            ? (const Color(0xFFA7B3BA), const Color(0xFF22282C))
            : (const Color(0xFF52626B), const Color(0xFFE9EEF0)),
    };
  }

  @override
  AppBrandColors copyWith({
    bool? isDark,
    Color? heroBackground,
    Color? heroForeground,
    Color? heroChipBackground,
    Color? cardBorder,
    Color? incomeAccent,
    Color? incomeContainer,
    Color? warningAccent,
    Color? warningContainer,
    Color? dangerAccent,
    Color? dangerContainer,
    Color? fixedAccent,
    Color? fixedContainer,
    Color? funAccent,
    Color? funContainer,
    Color? unexpectedAccent,
    Color? unexpectedContainer,
  }) {
    return AppBrandColors(
      isDark: isDark ?? this.isDark,
      heroBackground: heroBackground ?? this.heroBackground,
      heroForeground: heroForeground ?? this.heroForeground,
      heroChipBackground: heroChipBackground ?? this.heroChipBackground,
      cardBorder: cardBorder ?? this.cardBorder,
      incomeAccent: incomeAccent ?? this.incomeAccent,
      incomeContainer: incomeContainer ?? this.incomeContainer,
      warningAccent: warningAccent ?? this.warningAccent,
      warningContainer: warningContainer ?? this.warningContainer,
      dangerAccent: dangerAccent ?? this.dangerAccent,
      dangerContainer: dangerContainer ?? this.dangerContainer,
      fixedAccent: fixedAccent ?? this.fixedAccent,
      fixedContainer: fixedContainer ?? this.fixedContainer,
      funAccent: funAccent ?? this.funAccent,
      funContainer: funContainer ?? this.funContainer,
      unexpectedAccent: unexpectedAccent ?? this.unexpectedAccent,
      unexpectedContainer: unexpectedContainer ?? this.unexpectedContainer,
    );
  }

  @override
  AppBrandColors lerp(covariant AppBrandColors? other, double t) {
    if (other is! AppBrandColors) return this;
    return AppBrandColors(
      isDark: t < 0.5 ? isDark : other.isDark,
      heroBackground: Color.lerp(heroBackground, other.heroBackground, t)!,
      heroForeground: Color.lerp(heroForeground, other.heroForeground, t)!,
      heroChipBackground: Color.lerp(
        heroChipBackground,
        other.heroChipBackground,
        t,
      )!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      incomeAccent: Color.lerp(incomeAccent, other.incomeAccent, t)!,
      incomeContainer: Color.lerp(incomeContainer, other.incomeContainer, t)!,
      warningAccent: Color.lerp(warningAccent, other.warningAccent, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      dangerAccent: Color.lerp(dangerAccent, other.dangerAccent, t)!,
      dangerContainer: Color.lerp(dangerContainer, other.dangerContainer, t)!,
      fixedAccent: Color.lerp(fixedAccent, other.fixedAccent, t)!,
      fixedContainer: Color.lerp(fixedContainer, other.fixedContainer, t)!,
      funAccent: Color.lerp(funAccent, other.funAccent, t)!,
      funContainer: Color.lerp(funContainer, other.funContainer, t)!,
      unexpectedAccent: Color.lerp(
        unexpectedAccent,
        other.unexpectedAccent,
        t,
      )!,
      unexpectedContainer: Color.lerp(
        unexpectedContainer,
        other.unexpectedContainer,
        t,
      )!,
    );
  }
}

extension AppBrandColorsContext on BuildContext {
  AppBrandColors get brandColors =>
      Theme.of(this).extension<AppBrandColors>() ?? AppBrandColors.light;
}

/// Material 3 light & dark themes tailored to the EXP Money coastal palette.
abstract final class AppTheme {
  static ThemeData light() {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: AppPalette.brandBlueDeep,
    );
    final colorScheme = baseScheme.copyWith(
      primary: AppPalette.brandBlueDeep,
      onPrimary: Colors.white,
      primaryContainer: AppPalette.brandBlue,
      onPrimaryContainer: AppPalette.brandInk,
      secondary: const Color(0xFF4F7573),
      secondaryContainer: AppPalette.brandCream,
      onSecondaryContainer: AppPalette.brandInk,
      surface: AppPalette.canvasLight,
      surfaceContainerLowest: AppPalette.cardLight,
      surfaceContainerLow: const Color(0xFFEDF3F2),
      surfaceContainer: AppPalette.brandCream,
      outlineVariant: AppPalette.borderLight,
      error: AppPalette.dangerAccent,
      errorContainer: AppPalette.dangerSurfaceLight,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      brandColors: AppBrandColors.light,
      scaffoldColor: AppPalette.canvasLight,
      cardColor: AppPalette.cardLight,
      borderColor: AppPalette.borderLight,
      navBgColor: AppPalette.cardLight,
      navIndicatorColor: AppPalette.brandBlue.withValues(alpha: 0.35),
    );
  }

  static ThemeData dark() {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: AppPalette.brandBlue,
      brightness: Brightness.dark,
    );
    final colorScheme = baseScheme.copyWith(
      primary: AppPalette.brandBlue,
      onPrimary: AppPalette.brandInk,
      primaryContainer: const Color(0xFF234C5A),
      onPrimaryContainer: AppPalette.brandCream,
      secondaryContainer: const Color(0xFF1F383F),
      onSecondaryContainer: AppPalette.brandCream,
      surface: AppPalette.canvasDark,
      surfaceContainerLowest: AppPalette.cardDark,
      surfaceContainerLow: const Color(0xFF161A1D),
      surfaceContainer: const Color(0xFF1A2024),
      outlineVariant: AppPalette.borderDark,
      error: const Color(0xFFE87A7A),
      errorContainer: AppPalette.dangerSurfaceDark,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      brandColors: AppBrandColors.dark,
      scaffoldColor: AppPalette.canvasDark,
      cardColor: AppPalette.cardDark,
      borderColor: AppPalette.borderDark,
      navBgColor: AppPalette.canvasDark,
      navIndicatorColor: AppPalette.brandBlue.withValues(alpha: 0.25),
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required AppBrandColors brandColors,
    required Color scaffoldColor,
    required Color cardColor,
    required Color borderColor,
    required Color navBgColor,
    required Color navIndicatorColor,
  }) {
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: borderColor),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldColor,
      extensions: <ThemeExtension<dynamic>>[brandColors],
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldColor,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: borderColor),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 52),
          shape: const StadiumBorder(),
          side: BorderSide(color: borderColor, width: 1.4),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        shape: const StadiumBorder(),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cardColor,
        shape: const StadiumBorder(),
        side: BorderSide(color: borderColor),
        selectedColor: AppPalette.brandBlue.withValues(alpha: 0.28),
        checkmarkColor: colorScheme.onSurface,
        labelStyle: TextStyle(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: navBgColor,
        elevation: 0,
        indicatorColor: navIndicatorColor,
        indicatorShape: const StadiumBorder(),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? colorScheme.onSurface
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
