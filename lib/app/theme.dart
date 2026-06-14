import 'package:flutter/material.dart';

/// Enforces the strict dark styling rules of Brillance Desktop.
class AppTheme {
  AppTheme._();

  // Theme Colors from AGENTS.md
  static const Color bgColor = Color(0xFF0A0A0F);
  static const Color surfaceColor = Color(0xFF111118);
  static const Color surface2 = Color(0xFF1A1A24);
  static const Color borderColor = Color(0xFF2A2A3A);
  static const Color accentColor = Color(0xFF7C6AF7);
  static const Color accent2 = Color(0xFFA78BFA);
  static const Color textColor = Color(0xFFF0F0FF);
  static const Color mutedColor = Color(0xFF8888AA);
  static const Color successColor = Color(0xFF4ADE80);
  static const Color errorColor = Color(0xFFF87171);

  /// Generates the MaterialApp Dark ThemeData.
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgColor,

      // Color Scheme Mapping
      colorScheme: const ColorScheme.dark(
        surface: surfaceColor,
        primary: accentColor,
        secondary: accent2,
        outline: borderColor,
        onSurface: textColor,
        error: errorColor,
      ),

      // Card Themes
      cardTheme: const CardThemeData(
        color: surfaceColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: borderColor, width: 1.0),
          borderRadius: BorderRadius.all(Radius.circular(8.0)),
        ),
      ),

      // Input Decoration Theme
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: surface2,
        hintStyle: TextStyle(color: mutedColor, fontSize: 14.0),
        labelStyle: TextStyle(color: textColor, fontSize: 14.0),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: borderColor, width: 1.0),
          borderRadius: BorderRadius.all(Radius.circular(6.0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: accentColor, width: 1.5),
          borderRadius: BorderRadius.all(Radius.circular(6.0)),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: errorColor, width: 1.0),
          borderRadius: BorderRadius.all(Radius.circular(6.0)),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
      ),

      // Button Themes
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accentColor,
          foregroundColor: textColor,
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(6.0)),
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textColor,
          side: const BorderSide(color: borderColor, width: 1.0),
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(6.0)),
          ),
        ),
      ),

      // Text Theme
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: textColor,
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
        titleLarge: TextStyle(
          color: textColor,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: TextStyle(
          color: textColor,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        bodyLarge: TextStyle(
          color: textColor,
          fontSize: 14,
          fontWeight: FontWeight.normal,
        ),
        bodyMedium: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.normal,
        ),
        labelLarge: TextStyle(
          color: mutedColor,
          fontSize: 12,
          fontWeight: FontWeight.normal,
        ),
      ),

      // Scrollbar Theme
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(borderColor),
        trackColor: WidgetStateProperty.all(surfaceColor),
      ),
    );
  }
}
