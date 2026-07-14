import 'package:flutter/material.dart';

import '../../constants/app_colors.dart'; 

class V4TextTheme {
  V4TextTheme._();

  static const String fontFamily = "Inter";

  static TextTheme lightTextTheme = TextTheme(
    // Display styles (largest)
    displayLarge: const TextStyle(
      fontSize: 57.0,
      fontWeight: FontWeight.w400,
      color: AppColors.black,
      fontFamily: fontFamily,
    ),
    displayMedium: const TextStyle(
      fontSize: 45.0,
      fontWeight: FontWeight.w400,
      color: AppColors.black,
      fontFamily: fontFamily,
    ),
    displaySmall: const TextStyle(
      fontSize: 36.0,
      fontWeight: FontWeight.w400,
      color: AppColors.black,
      fontFamily: fontFamily,
    ),

    // Headline styles
    headlineLarge: const TextStyle(
      fontSize: 32.0,
      fontWeight: FontWeight.w700,
      color: AppColors.black,
      fontFamily: fontFamily,
    ),
    headlineMedium: const TextStyle(
      fontSize: 28.0,
      fontWeight: FontWeight.w700,
      color: AppColors.black,
      fontFamily: fontFamily,
    ),
    headlineSmall: const TextStyle(
      fontSize: 24.0,
      fontWeight: FontWeight.w700,
      color: AppColors.black,
      fontFamily: fontFamily,
    ),

    // Title styles
    titleLarge: const TextStyle(
      fontSize: 18.0,
      fontWeight: FontWeight.w700,
      color: AppColors.black,
      fontFamily: fontFamily,
    ),
    titleMedium: const TextStyle(
      fontSize: 16.0,
      fontWeight: FontWeight.w600,
      color: AppColors.black,
      fontFamily: fontFamily,
    ),
    titleSmall: const TextStyle(
      fontSize: 14.0,
      fontWeight: FontWeight.w700,
      color: AppColors.black,
      fontFamily: fontFamily,
    ),

    // Body styles (most common text)
    bodyLarge: const TextStyle(
      fontSize: 16.0,
      fontWeight: FontWeight.w500,
      color: AppColors.black,
      fontFamily: fontFamily,
    ),
    bodyMedium: const TextStyle(
      fontSize: 14.0,
      fontWeight: FontWeight.w500,
      color: AppColors.black,
      fontFamily: fontFamily,
    ),
    bodySmall: const TextStyle(
      fontSize: 12.0,
      fontWeight: FontWeight.w500,
      color: AppColors.black,
      fontFamily: fontFamily,
    ),

    // Label styles (for buttons, chips, etc.)
    labelLarge: const TextStyle(
      fontSize: 14.0,
      fontWeight: FontWeight.w600,
      color: AppColors.black,
      fontFamily: fontFamily,
    ),
    labelMedium: const TextStyle(
      fontSize: 12.0,
      fontWeight: FontWeight.w600,
      color: AppColors.black,
      fontFamily: fontFamily,
    ),
    labelSmall: const TextStyle(
      fontSize: 11.0,
      fontWeight: FontWeight.w500,
      color: AppColors.black,
      fontFamily: fontFamily,
    ),
  );

  static TextTheme darkTextTheme = TextTheme(
    // Display styles
    displayLarge: const TextStyle(
      fontSize: 57.0,
      fontWeight: FontWeight.w400,
      color: Colors.white,
      fontFamily: fontFamily,
    ),
    displayMedium: const TextStyle(
      fontSize: 45.0,
      fontWeight: FontWeight.w400,
      color: Colors.white,
      fontFamily: fontFamily,
    ),
    displaySmall: const TextStyle(
      fontSize: 36.0,
      fontWeight: FontWeight.w400,
      color: Colors.white,
      fontFamily: fontFamily,
    ),

    // Headline styles
    headlineLarge: const TextStyle(
      fontSize: 32.0,
      fontWeight: FontWeight.w700,
      color: Colors.white,
      fontFamily: fontFamily,
    ),
    headlineMedium: const TextStyle(
      fontSize: 28.0,
      fontWeight: FontWeight.w700,
      color: Colors.white,
      fontFamily: fontFamily,
    ),
    headlineSmall: const TextStyle(
      fontSize: 24.0,
      fontWeight: FontWeight.w700,
      color: Colors.white,
      fontFamily: fontFamily,
    ),

    // Title styles
    titleLarge: const TextStyle(
      fontSize: 18.0,
      fontWeight: FontWeight.w700,
      color: Colors.white,
      fontFamily: fontFamily,
    ),
    titleMedium: const TextStyle(
      fontSize: 16.0,
      fontWeight: FontWeight.w600,
      color: Colors.white,
      fontFamily: fontFamily,
    ),
    titleSmall: const TextStyle(
      fontSize: 14.0,
      fontWeight: FontWeight.w700,
      color: Colors.white,
      fontFamily: fontFamily,
    ),

    // Body styles
    bodyLarge: const TextStyle(
      fontSize: 16.0,
      fontWeight: FontWeight.w500,
      color: Colors.white,
      fontFamily: fontFamily,
    ),
    bodyMedium: const TextStyle(
      fontSize: 14.0,
      fontWeight: FontWeight.w500,
      color: Colors.white,
      fontFamily: fontFamily,
    ),
    bodySmall: const TextStyle(
      fontSize: 12.0,
      fontWeight: FontWeight.w500,
      color: Colors.white,
      fontFamily: fontFamily,
    ),

    // Label styles
    labelLarge: const TextStyle(
      fontSize: 14.0,
      fontWeight: FontWeight.w600,
      color: Colors.white,
      fontFamily: fontFamily,
    ),
    labelMedium: const TextStyle(
      fontSize: 12.0,
      fontWeight: FontWeight.w600,
      color: Colors.white,
      fontFamily: fontFamily,
    ),
    labelSmall: const TextStyle(
      fontSize: 11.0,
      fontWeight: FontWeight.w500,
      color: Colors.white,
      fontFamily: fontFamily,
    ),
  );
}