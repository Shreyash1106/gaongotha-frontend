import 'package:flutter/material.dart'; 
import '../../constants/app_colors.dart';

class V4ChipTheme {
  V4ChipTheme._();

  static ChipThemeData lightChipTheme = ChipThemeData(
    disabledColor: AppColors.textGreyColor.withValues(alpha: 0.4),
    labelStyle: const TextStyle(
      color: AppColors.black,
      fontFamily: 'Inter',
      fontSize: 14,
      fontWeight: FontWeight.w500,
    ),
    selectedColor: AppColors.primaryColor,
    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
    checkmarkColor: AppColors.white,
    backgroundColor: AppColors.white,
    side: const BorderSide(color: AppColors.textGreyColor, width: 1),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    ),
  );

  static ChipThemeData darkChipTheme = ChipThemeData(
    disabledColor: AppColors.textGreyColor.withValues(alpha: 0.4),
    labelStyle: const TextStyle(
      color: AppColors.white,
      fontFamily: 'Inter',
      fontSize: 14,
      fontWeight: FontWeight.w500,
    ),
    selectedColor: AppColors.primaryColor,
    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
    checkmarkColor: AppColors.white,
    backgroundColor: AppColors.black,
    side: const BorderSide(color: AppColors.textGreyColor, width: 1),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    ),
  );
}