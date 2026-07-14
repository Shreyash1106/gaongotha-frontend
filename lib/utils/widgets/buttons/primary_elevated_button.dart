import 'package:mw_clothing_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

class PrimaryElevatedButton extends StatelessWidget {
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
  final Color? iconColor;
  final double? iconSize;
  final bool isLoading;

  const PrimaryElevatedButton({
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
    this.iconColor,
    this.iconSize,
    this.isLoading = false,  isBorderButton,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = onPressed == null;

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: isDisabled
            ? AppColors.disabledBackgroundColor
            : (buttonColor ?? AppColors.primaryElevatedButtonBackgroundColor),
        foregroundColor: isDisabled
            ? AppColors.disabledForegroundColor
            : (textColor ?? Colors.white),
        padding:
            padding ?? const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        minimumSize: Size(width ?? 120, height ?? 50),
        elevation: 0,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 6),
        ),
      ),
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (prefixIcon != null) ...[prefixIcon!, 6.width],
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    softWrap: true,
                    overflow: TextOverflow.clip,
                    style: TextStyle(
                      color: isDisabled
                          ? AppColors.disabledForegroundColor
                          : (textColor ?? Colors.white),
                      fontSize: fontSize ?? 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (suffixIcon != null) ...[6.width, suffixIcon!],
              ],
            ),
    );
  }
}
