import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract class AppTheme {
  // ── Brand colors ─────────────────────────────────────────────────────────
  static const Color _primaryLight    = Color(0xFF5B7FFF);
  static const Color _secondaryLight  = Color(0xFF8B5CF6);
  static const Color _tertiaryLight   = Color(0xFF10B981);
  static const Color _surfaceLight    = Color(0xFFF8F9FE);
  static const Color _errorLight      = Color(0xFFEF4444);

  static const Color _primaryDark     = Color(0xFF7C9FFF);
  static const Color _secondaryDark   = Color(0xFFA78BFA);
  static const Color _tertiaryDark    = Color(0xFF34D399);
  static const Color _surfaceDark     = Color(0xFF0F1117);

  // ── Feature accent colors (used across features) ──────────────────────────
  static const Color sleepColor   = Color(0xFF5B7FFF);  // blue
  static const Color stressColor  = Color(0xFFFF6B6B);  // red-ish
  static const Color focusColor   = Color(0xFF10B981);  // green
  static const Color journalColor = Color(0xFFF59E0B);  // amber
  static const Color analyticsColor = Color(0xFF8B5CF6); // purple

  // ── Light theme ───────────────────────────────────────────────────────────
  static ThemeData get light {
    final base = ColorScheme.fromSeed(
      seedColor: _primaryLight,
      secondary: _secondaryLight,
      tertiary: _tertiaryLight,
      surface: _surfaceLight,
      error: _errorLight,
      brightness: Brightness.light,
    );
    return _buildTheme(base);
  }

  // ── Dark theme ────────────────────────────────────────────────────────────
  static ThemeData get dark {
    final base = ColorScheme.fromSeed(
      seedColor: _primaryDark,
      secondary: _secondaryDark,
      tertiary: _tertiaryDark,
      surface: _surfaceDark,
      brightness: Brightness.dark,
    );
    return _buildTheme(base);
  }

  // ── Shared builder ────────────────────────────────────────────────────────
  static ThemeData _buildTheme(ColorScheme colorScheme) {
    final textTheme = GoogleFonts.interTextTheme(
      ThemeData(brightness: colorScheme.brightness).textTheme,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: colorScheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.5)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          minimumSize: const Size(double.infinity, 52),
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withOpacity(0.4),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurfaceVariant,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

// ── Typography shortcuts (use in widgets) ─────────────────────────────────────
extension AppTypography on TextTheme {
  TextStyle get displayHero => displayLarge!.copyWith(fontWeight: FontWeight.w800);
  TextStyle get cardTitle   => titleMedium!.copyWith(fontWeight: FontWeight.w700);
  TextStyle get metricValue => headlineMedium!.copyWith(fontWeight: FontWeight.w800);
  TextStyle get insightBody => bodyMedium!.copyWith(height: 1.5);
}