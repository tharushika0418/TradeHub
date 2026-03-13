// lib/utils/theme.dart
// Defines the app's visual theme - colors, typography, and component styles
// TradeHub uses an orange-based brand color scheme similar to Alibaba
// Uses system fonts to avoid runtime font download issues

import 'package:flutter/material.dart';

/// Main app theme class that provides the ThemeData for MaterialApp
class AppTheme {
  // ── Brand Colors ──────────────────────────────────────────────
  /// Primary orange color used for buttons, links, and accents
  static const Color primaryColor = Color(0xFFEA580C);

  /// Darker shade of primary for pressed/hover states
  static const Color primaryDark = Color(0xFFC2410C);

  /// Lighter shade for backgrounds and highlights
  static const Color primaryLight = Color(0xFFFFF7ED);

  /// Secondary color for less prominent UI elements
  static const Color secondaryColor = Color(0xFF1E293B);

  /// Surface/card background color
  static const Color surfaceColor = Color(0xFFF8FAFC);

  /// Success state color (green)
  static const Color successColor = Color(0xFF16A34A);

  /// Warning state color (amber)
  static const Color warningColor = Color(0xFFD97706);

  /// Error/danger state color (red)
  static const Color errorColor = Color(0xFFDC2626);

  /// Info state color (blue)
  static const Color infoColor = Color(0xFF2563EB);

  /// Light grey for borders and dividers
  static const Color borderColor = Color(0xFFE2E8F0);

  /// Text colors for different emphasis levels
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);

  // ── Helper: consistent text style without google_fonts ────────
  static TextStyle _textStyle({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = textPrimary,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      fontFamily: 'Roboto', // Default Android font, always available
    );
  }

  // ── Theme Data ────────────────────────────────────────────────
  /// Returns the complete ThemeData for the app with all component styles
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,

      // Color scheme based on our brand orange
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: secondaryColor,
        surface: surfaceColor,
        error: errorColor,
        brightness: Brightness.light,
      ),

      // Typography using system font (Roboto on Android)
      textTheme: TextTheme(
        headlineLarge: _textStyle(fontSize: 32, fontWeight: FontWeight.w800),
        headlineMedium: _textStyle(fontSize: 24, fontWeight: FontWeight.w700),
        headlineSmall: _textStyle(fontSize: 20, fontWeight: FontWeight.w600),
        titleLarge: _textStyle(fontSize: 18, fontWeight: FontWeight.w600),
        titleMedium: _textStyle(fontSize: 16, fontWeight: FontWeight.w500),
        bodyLarge: _textStyle(fontSize: 16),
        bodyMedium: _textStyle(fontSize: 14, color: textSecondary),
        bodySmall: _textStyle(fontSize: 12, color: textMuted),
      ),

      // App bar style - white with subtle shadow
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: Colors.white,
        foregroundColor: textPrimary,
        centerTitle: true,
        titleTextStyle: _textStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),

      // Elevated button style (primary action buttons)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: _textStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),

      // Outlined button style (secondary action buttons)
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          side: const BorderSide(color: primaryColor),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: _textStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),

      // Text field / input decoration style
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: errorColor),
        ),
        hintStyle: _textStyle(color: textMuted),
        labelStyle: _textStyle(color: textSecondary),
      ),

      // Card style with rounded corners and subtle shadow
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderColor, width: 1),
        ),
        margin: const EdgeInsets.symmetric(vertical: 4),
      ),

      // Chip style for category filters
      chipTheme: ChipThemeData(
        backgroundColor: surfaceColor,
        selectedColor: primaryLight,
        labelStyle: _textStyle(fontSize: 13),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        side: const BorderSide(color: borderColor),
      ),

      // Bottom navigation bar style
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: primaryColor,
        unselectedItemColor: textMuted,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: _textStyle(fontSize: 12, fontWeight: FontWeight.w600),
        unselectedLabelStyle: _textStyle(fontSize: 12),
      ),

      // Floating action button style
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      // Scaffold background
      scaffoldBackgroundColor: surfaceColor,

      // Divider style
      dividerTheme: const DividerThemeData(
        color: borderColor,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
