import 'package:mw_clothing_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart'; 

import '../../constants/app_colors.dart';

class PrimaryOutlinedButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color? buttonColor;
  final Color? textColor;
  final double? borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? height;
  final double? width;
  final double? fontSize;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Color? borderColor;
  final double? borderWidth;
  final bool isLoading;

  const PrimaryOutlinedButton({
    super.key,
    required this.label,
    this.onPressed,
    this.buttonColor,
    this.textColor,
    this.borderRadius,
    this.padding,
    this.height,
    this.width,
    this.fontSize,
    this.prefixIcon,
    this.suffixIcon,
    this.borderColor,
    this.borderWidth,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = onPressed == null || isLoading;

    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: isDisabled
            ? AppColors.disabledBackgroundColor
            : (buttonColor ?? AppColors.primaryOutlineButtonBackgroundColor),
        foregroundColor: isDisabled
            ? AppColors.disabledForegroundColor
            : (textColor ?? AppColors.primaryElevatedButtonBackgroundColor),
        padding:
            padding ?? const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        minimumSize: Size(width ?? 120, height ?? 50),
        elevation: 0,
        side: borderColor != null
            ? BorderSide(
                color: borderColor!,
                width: borderWidth ?? 1,
              )
            : BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 6),
        ),
      ),
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: textColor ?? AppColors.tealBlue,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (prefixIcon != null) ...[prefixIcon!, 8.width],
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isDisabled
                        ? AppColors.disabledForegroundColor
                        : (textColor ??
                            AppColors.primaryElevatedButtonBackgroundColor),
                    fontSize: fontSize ?? 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (suffixIcon != null) ...[8.width, suffixIcon!],
              ],
            ),
    );
  }
}
