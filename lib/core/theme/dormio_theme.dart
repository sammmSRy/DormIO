import 'package:flutter/material.dart';

class DormioColors {
  DormioColors._();

  static const Color primaryBackground = Color(0xFFFAF3ED);
  static const Color secondaryBackground = Color(0xFFF2E7D9);
  static const Color beige = Color(0xFFD9D0B8);
  static const Color primaryAccent = Color(0xFF666849);
  static const Color darkOlive = Color(0xFF50523B);
  static const Color white = Color(0xFFFFFFFF);
  static const Color text = Color(0xFF39352E);
  static const Color mutedText = Color(0xFF6E685F);
  static const Color softSagePill = Color(0xFFE5EAD6);
  static const Color softPeachPill = Color(0xFFF6E6D8);
}

class DormioTheme {
  DormioTheme._();

  static ThemeData get lightTheme {
    final baseTextTheme = ThemeData.light().textTheme;

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: DormioColors.primaryBackground,
      colorScheme: const ColorScheme.light(
        primary: DormioColors.primaryAccent,
        onPrimary: DormioColors.white,
        secondary: DormioColors.darkOlive,
        onSecondary: DormioColors.white,
        surface: DormioColors.white,
        onSurface: DormioColors.text,
        outline: DormioColors.beige,
      ),
      textTheme: baseTextTheme.copyWith(
        headlineMedium: baseTextTheme.headlineMedium?.copyWith(
          color: DormioColors.text,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        titleLarge: baseTextTheme.titleLarge?.copyWith(
          color: DormioColors.text,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleMedium: baseTextTheme.titleMedium?.copyWith(
          color: DormioColors.text,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(
          color: DormioColors.text,
          height: 1.4,
        ),
        bodySmall: baseTextTheme.bodySmall?.copyWith(
          color: DormioColors.mutedText,
          height: 1.35,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: DormioColors.white,
        hintStyle: const TextStyle(color: DormioColors.mutedText, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: DormioColors.beige.withValues(alpha: 0.7)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: DormioColors.beige.withValues(alpha: 0.7)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: DormioColors.primaryAccent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
      ),
    );
  }
}