import 'package:flutter/material.dart';
import '../../core/annotations/verified.dart';
import '../constants/app_colors.dart';
import 'custom/appbar_theme.dart';
import 'custom/bottom_sheet_theme.dart';
import 'custom/checkbox_theme.dart';
import 'custom/chip_theme.dart';
import 'custom/elevated_button_theme.dart';
import 'custom/outlined_button_theme.dart';
import 'custom/text_field_theme.dart';
import 'custom/text_theme.dart';

const Verified v4AppThemeVerified = Verified(
  responsibility: Developer.jalindarJagtap,
  veriefiedBy: Developer.jalindarJagtap,
  impediments: 'Need to validate dark mode secondary colors.',
  comments: 'Theming is consistent with Figma design system.',
  changeLogs: [
    ChangeLog(
      madeBy: Developer.jalindarJagtap,
      reason: 'Initial theme setup for V4 app',
      description:
          'Added light and dark themes based on Material 3 and Figma guidelines.',
    ),
  ],
);

class V4AppTheme {
  V4AppTheme._();

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    disabledColor: AppColors.textGreyColor,
    brightness: Brightness.light,
    primaryColor: AppColors.primaryColor,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.tealBlue,
      primary: AppColors.tealBlue,
    ),
    scaffoldBackgroundColor: AppColors.backgroundColor,
    textTheme: V4TextTheme.lightTextTheme,
    chipTheme: V4ChipTheme.lightChipTheme,
    appBarTheme: V4AppBarTheme.lightAppBarTheme,
    checkboxTheme: V4CheckboxTheme.lightCheckboxTheme,
    bottomSheetTheme: V4BottomSheetTheme.lightBottomSheetTheme,
    elevatedButtonTheme: V4ElevatedButtonTheme.lightElevatedButtonTheme,
    outlinedButtonTheme: V4OutlinedButtonTheme.lightOutlinedButtonTheme,
    inputDecorationTheme: V4TextFormFieldTheme.lightInputDecorationTheme,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColors.bottomNavColor,
      selectionHandleColor: AppColors.bottomNavColor,
      selectionColor: AppColors.bottomNavColor.withOpacity(0.3),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.bottomNavColor,
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    disabledColor: AppColors.textGreyColor,
    brightness: Brightness.dark,
    primaryColor: AppColors.primaryColor,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.bottomNavColor,
      primary: AppColors.bottomNavColor,
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: Colors.black,
    textTheme: V4TextTheme.darkTextTheme,
    chipTheme: V4ChipTheme.darkChipTheme,
    appBarTheme: V4AppBarTheme.darkAppBarTheme,
    checkboxTheme: V4CheckboxTheme.darkCheckboxTheme,
    bottomSheetTheme: V4BottomSheetTheme.darkBottomSheetTheme,
    elevatedButtonTheme: V4ElevatedButtonTheme.darkElevatedButtonTheme,
    outlinedButtonTheme: V4OutlinedButtonTheme.darkOutlinedButtonTheme,
    inputDecorationTheme: V4TextFormFieldTheme.darkInputDecorationTheme,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColors.bottomNavColor,
      selectionHandleColor: AppColors.bottomNavColor,
      selectionColor: AppColors.bottomNavColor.withOpacity(0.3),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.bottomNavColor,
    ),
  );
}



/// how to use theme 
 /*
Uses theme text styles
final textTheme = Theme.of(context).textTheme;
final inputTheme = Theme.of(context).inputDecorationTheme;

style: usertextStyle ?? textTheme.bodyMedium
hintStyle: inputTheme.hintStyle?.copyWith(...)

Instead of your old AppTextStyle, use theme text styles
Text(
  'Large Header',
  style: Theme.of(context).textTheme.titleLarge,
)

Text(
  'Medium Header',
  style: Theme.of(context).textTheme.titleMedium,
)

Text(
  'Normal Text',
  style: Theme.of(context).textTheme.bodyMedium,
)

Text(
  'Small Text',
  style: Theme.of(context).textTheme.bodySmall,
)

Text(
  'Custom Color',
  style: Theme.of(context).textTheme.titleLarge?.copyWith(
    color: Colors.red,
  ),
)
*/