import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void toggle(Brightness currentBrightness) {
    final isDark = state == ThemeMode.dark ||
        (state == ThemeMode.system && currentBrightness == Brightness.dark);
    state = isDark ? ThemeMode.light : ThemeMode.dark;
  }
}

final themeModeProvider =
    NotifierProvider<ThemeModeController, ThemeMode>(ThemeModeController.new);

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}

abstract final class AppTheme {
  static const Color primary = Color(0xFF0891B2);
  static const Color accent = Color(0xFFE6F6FA);
  static const Color mainText = Color(0xFF0F2530);
  static const Color error = Color(0xFFE5484D);
  static const Color accessibleCyan = Color(0xFF0E7490);

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: primary,
      onPrimary: Colors.white,
      secondary: accessibleCyan,
      onSecondary: Colors.white,
      primaryContainer: accent,
      onPrimaryContainer: accessibleCyan,
      secondaryContainer: accent,
      onSecondaryContainer: accessibleCyan,
      surface: Colors.white,
      onSurface: mainText,
      error: error,
      onError: Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF8FCFD),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF8FCFD),
        foregroundColor: mainText,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFDDE8EC)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: accessibleCyan),
      ),
      chipTheme: ChipThemeData(
        side: const BorderSide(color: Color(0xFFB8C8CE)),
        shape: const StadiumBorder(),
        selectedColor: accent,
        labelStyle: const TextStyle(color: accessibleCyan),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: mainText,
        contentTextStyle: const TextStyle(color: Colors.white),
        actionTextColor: const Color(0xFFFFC66D),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerColor: const Color(0xFFE2EAED),
    );
  }

  static ThemeData dark() {
    const darkSurface = Color(0xFF142B35);
    const scheme = ColorScheme.dark(
      primary: Color(0xFF22B8D6),
      onPrimary: Color(0xFF06232D),
      secondary: Color(0xFF67D3E6),
      onSecondary: Color(0xFF06232D),
      primaryContainer: Color(0xFF194A59),
      onPrimaryContainer: Color(0xFFB9EEF6),
      secondaryContainer: Color(0xFF194A59),
      onSecondaryContainer: Color(0xFFB9EEF6),
      surface: darkSurface,
      onSurface: Color(0xFFE6F1F4),
      error: Color(0xFFFF777A),
      onError: Color(0xFF321014),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF0F2530),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0F2530),
        foregroundColor: Color(0xFFE6F1F4),
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF31505C)),
        ),
      ),
      chipTheme: const ChipThemeData(
        side: BorderSide(color: Color(0xFF49636D)),
        shape: StadiumBorder(),
        selectedColor: Color(0xFF194A59),
        labelStyle: TextStyle(color: Color(0xFFB9EEF6)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF223D48),
        contentTextStyle: const TextStyle(color: Color(0xFFE6F1F4)),
        actionTextColor: const Color(0xFFFFD28B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerColor: const Color(0xFF31505C),
    );
  }
}
