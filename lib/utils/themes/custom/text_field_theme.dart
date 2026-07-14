import 'package:flutter/material.dart'; 
import '../../constants/app_colors.dart';

class V4TextFormFieldTheme {
  V4TextFormFieldTheme._();

  static InputDecorationTheme lightInputDecorationTheme = InputDecorationTheme(
    errorMaxLines: 3,
    prefixIconColor: AppColors.textGreyColor,
    suffixIconColor: AppColors.textGreyColor,
    labelStyle: const TextStyle(
      fontSize: 14,
      color: AppColors.black,
      fontFamily: 'Inter',
      fontWeight: FontWeight.w500,
    ),
    hintStyle: const TextStyle(
      fontSize: 14,
      color: AppColors.hintTextColor,
      fontFamily: 'Inter',
      fontWeight: FontWeight.w500,
    ),
    errorStyle: const TextStyle(
      fontStyle: FontStyle.normal,
      fontFamily: 'Inter',
    ),
    floatingLabelStyle: const TextStyle(
      color: AppColors.black,
      fontFamily: 'Inter',
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(width: 1, color: AppColors.textGreyColor),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(width: 1, color: AppColors.textGreyColor),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(width: 1.5, color: AppColors.primaryColor),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(width: 1, color: Colors.red),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(width: 1.5, color: Colors.red),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  );

  static InputDecorationTheme darkInputDecorationTheme = InputDecorationTheme(
    errorMaxLines: 3,
    prefixIconColor: AppColors.textGreyColor,
    suffixIconColor: AppColors.textGreyColor,
    labelStyle: const TextStyle(
      fontSize: 14,
      color: Colors.white,
      fontFamily: 'Inter',
      fontWeight: FontWeight.w500,
    ),
    hintStyle: const TextStyle(
      fontSize: 14,
      color: AppColors.hintTextColor,
      fontFamily: 'Inter',
      fontWeight: FontWeight.w500,
    ),
    errorStyle: const TextStyle(
      fontStyle: FontStyle.normal,
      fontFamily: 'Inter',
    ),
    floatingLabelStyle: const TextStyle(
      color: Colors.white,
      fontFamily: 'Inter',
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(width: 1, color: AppColors.textGreyColor),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(width: 1, color: AppColors.textGreyColor),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(width: 1.5, color: AppColors.primaryColor),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(width: 1, color: Colors.red),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(width: 1.5, color: Colors.red),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  );
}