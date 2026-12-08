import 'package:flutter/material.dart';

class KuinColors {
  // Light Palette
  static const Color lightBgGround = Color(0xFFF7F4EC);
  static const Color lightBgSurface = Color(0xFFFFFFFF);
  static const Color lightBgSurfaceAlt = Color(0xFFEFECE2);
  static const Color lightBrandPrimary = Color(0xFF0F5C46);
  static const Color lightBrandPrimarySoft = Color(0xFFE3F0EB);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightAccentBrass = Color(0xFF8F5C07);
  static const Color lightAccentBrassSoft = Color(0xFFFBF3E2);
  static const Color lightTextPrimary = Color(0xFF16201D);
  static const Color lightTextSecondary = Color(0xFF52615C);
  static const Color lightBorderSubtle = Color(0xFFDED8C8);
  static const Color lightStateCorrect = Color(0xFF16794F);
  static const Color lightStateCorrectBg = Color(0xFFE5F5EC);
  static const Color lightStateWrong = Color(0xFFC23B3B);
  static const Color lightStateWrongBg = Color(0xFFFCEAEA);

  // Dark Palette
  static const Color darkBgGround = Color(0xFF111916);
  static const Color darkBgSurface = Color(0xFF1A2521);
  static const Color darkBgSurfaceAlt = Color(0xFF22302B);
  static const Color darkBrandPrimary = Color(0xFF2CA580);
  static const Color darkBrandPrimarySoft = Color(0xFF18362D);
  static const Color darkOnPrimary = Color(0xFF0D1613);
  static const Color darkAccentBrass = Color(0xFFE5A93B);
  static const Color darkAccentBrassSoft = Color(0xFF2E2616);
  static const Color darkTextPrimary = Color(0xFFF1EFE8);
  static const Color darkTextSecondary = Color(0xFFA3B1AC);
  static const Color darkBorderSubtle = Color(0xFF2B3B35);
  static const Color darkStateCorrect = Color(0xFF38C186);
  static const Color darkStateCorrectBg = Color(0xFF153528);
  static const Color darkStateWrong = Color(0xFFEE6B6B);
  static const Color darkStateWrongBg = Color(0xFF3A1D1D);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: KuinColors.lightBgGround,
      colorScheme: const ColorScheme.light(
        primary: KuinColors.lightBrandPrimary,
        onPrimary: KuinColors.lightOnPrimary,
        secondary: KuinColors.lightAccentBrass,
        surface: KuinColors.lightBgSurface,
        onSurface: KuinColors.lightTextPrimary,
        onSurfaceVariant: KuinColors.lightTextSecondary,
        outline: KuinColors.lightBorderSubtle,
      ),
      fontFamily: 'serif',
      appBarTheme: const AppBarTheme(
        backgroundColor: KuinColors.lightBgGround,
        elevation: 0,
        scaffoldBackgroundColor: KuinColors.lightBgGround,
        iconTheme: IconThemeData(color: KuinColors.lightTextPrimary),
        titleTextStyle: TextStyle(
          color: KuinColors.lightTextPrimary,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          fontFamily: 'serif',
        ),
      ),
      cardTheme: CardTheme(
        color: KuinColors.lightBgSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: KuinColors.lightBorderSubtle, width: 1),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: KuinColors.darkBgGround,
      colorScheme: const ColorScheme.dark(
        primary: KuinColors.darkBrandPrimary,
        onPrimary: KuinColors.darkOnPrimary,
        secondary: KuinColors.darkAccentBrass,
        surface: KuinColors.darkBgSurface,
        onSurface: KuinColors.darkTextPrimary,
        onSurfaceVariant: KuinColors.darkTextSecondary,
        outline: KuinColors.darkBorderSubtle,
      ),
      fontFamily: 'serif',
      appBarTheme: const AppBarTheme(
        backgroundColor: KuinColors.darkBgGround,
        elevation: 0,
        scaffoldBackgroundColor: KuinColors.darkBgGround,
        iconTheme: IconThemeData(color: KuinColors.darkTextPrimary),
        titleTextStyle: TextStyle(
          color: KuinColors.darkTextPrimary,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          fontFamily: 'serif',
        ),
      ),
      cardTheme: CardTheme(
        color: KuinColors.darkBgSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: KuinColors.darkBorderSubtle, width: 1),
        ),
      ),
    );
  }
}
