import 'package:flutter/material.dart';

import 'app_colors.dart';

// Mantido por compatibilidade com referências antigas; a identidade atual é
// definida em `AppColors` (paleta "Aurora").
class FranceColors {
  static const Color blue = AppColors.brand;
  static const Color white = Color(0xFFFFFFFF);
  static const Color red = AppColors.expense;
}

// Light Theme
final ThemeData appLightTheme = _buildTheme(Brightness.light);

// Dark Theme
final ThemeData appDarkTheme = _buildTheme(Brightness.dark);

// Famílias de fonte empacotadas localmente (ver pubspec) — não dependem de rede.
const String _displayFont = 'Poppins';
const String _bodyFont = 'Inter';

// Função que monta os dois temas
ThemeData _buildTheme(Brightness brightness) {
  final bool isDark = brightness == Brightness.dark;

  final ColorScheme colorScheme = ColorScheme.fromSeed(
    seedColor: AppColors.brand,
    brightness: brightness,
    primary: AppColors.brand,
    secondary: AppColors.expense,
    tertiary: AppColors.income,
    surface: isDark ? AppColors.darkSurface : AppColors.lightSurface,
  );

  final Color scaffoldBg =
      isDark ? AppColors.darkBackground : AppColors.lightBackground;

  final base = ThemeData(useMaterial3: true, brightness: brightness);

  // Tipografia: Poppins nos títulos/displays, Inter no corpo.
  final TextTheme textTheme = base.textTheme
      .apply(fontFamily: _bodyFont)
      .copyWith(
        displayLarge: base.textTheme.displayLarge?.copyWith(
          fontFamily: _displayFont,
          fontWeight: FontWeight.w700,
        ),
        displayMedium: base.textTheme.displayMedium?.copyWith(
          fontFamily: _displayFont,
          fontWeight: FontWeight.w700,
        ),
        displaySmall: base.textTheme.displaySmall?.copyWith(
          fontFamily: _displayFont,
          fontWeight: FontWeight.w600,
        ),
        headlineLarge: base.textTheme.headlineLarge?.copyWith(
          fontFamily: _displayFont,
          fontWeight: FontWeight.w700,
        ),
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontFamily: _displayFont,
          fontWeight: FontWeight.w600,
        ),
        headlineSmall: base.textTheme.headlineSmall?.copyWith(
          fontFamily: _displayFont,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontFamily: _displayFont,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontFamily: _displayFont,
          fontWeight: FontWeight.w600,
        ),
      );

  return base.copyWith(
    colorScheme: colorScheme,
    scaffoldBackgroundColor: scaffoldBg,
    textTheme: textTheme,
    cardColor: colorScheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scaffoldBg,
      foregroundColor: colorScheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: _displayFont,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: colorScheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: colorScheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.brand,
      foregroundColor: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.brand,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(
          fontFamily: _displayFont,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor:
          isDark
              ? Colors.white.withValues(alpha: 0.04)
              : Colors.black.withValues(alpha: 0.035),
      hintStyle: TextStyle(color: colorScheme.outline),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.brand, width: 1.6),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      side: BorderSide(color: colorScheme.outlineVariant),
      selectedColor: AppColors.brand,
      backgroundColor: colorScheme.surface,
      labelStyle: TextStyle(color: colorScheme.onSurface),
      secondaryLabelStyle: const TextStyle(color: Colors.white),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dividerTheme: DividerThemeData(
      color: colorScheme.outlineVariant.withValues(alpha: 0.5),
    ),
  );
}
