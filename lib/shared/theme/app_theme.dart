import 'package:flutter/material.dart';
import 'app_colors.dart';

class GoangotaTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme.light(
      primary: GoangotaColors.primary,
      secondary: GoangotaColors.primaryDark,
      surface: GoangotaColors.white,
      error: GoangotaColors.redSoftText,
    ),
    fontFamily: 'Figtree',
    scaffoldBackgroundColor: GoangotaColors.background,
    appBarTheme: const AppBarTheme(
      elevation: 0,
      centerTitle: true,
      backgroundColor: GoangotaColors.white,
      foregroundColor: GoangotaColors.text,
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: GoangotaColors.text,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: GoangotaColors.primary,
        foregroundColor: GoangotaColors.white,
        elevation: 0,
        side: BorderSide.none,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 52),
        side: const BorderSide(color: GoangotaColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: GoangotaColors.text,
        ),
      ),
    ),
    textTheme: const TextTheme(
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: GoangotaColors.text,
      ),
      bodyMedium: TextStyle(
        fontSize: 13.5,
        color: GoangotaColors.textSecondary,
      ),
      bodySmall: TextStyle(
        fontSize: 11,
        color: GoangotaColors.textTertiary,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: GoangotaColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: GoangotaColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: GoangotaColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: GoangotaColors.redSoftText),
      ),
      filled: true,
      fillColor: GoangotaColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      labelStyle: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
        color: GoangotaColors.textSecondary,
      ),
      hintStyle: const TextStyle(
        fontSize: 13.5,
        color: GoangotaColors.textTertiary,
      ),
    ),
  );
}
