import 'package:mw_clothing_app/utils/constants/app_colors.dart';
import 'package:mw_clothing_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../utils/constants/app_images.dart';

class TitleTextFormField extends StatelessWidget {
  final String? title;
  final bool? isStarTitleRequired;
  final bool? isOptional;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final EdgeInsetsGeometry? contentPadding;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final String? hintText;
  final void Function()? onTap;
  final Function(String)? onChanged;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final InputBorder? border;
  final bool? obscureText;
  final TextStyle? usertextStyle;
  final TextStyle? errorTextstyle;
  final bool? readOnly;
  final int? maxLines;
  final VoidCallback? onToggleVisibility;
  final TextAlign? textAlign;

  const TitleTextFormField({
    super.key,
    this.inputFormatters,
    this.validator,
    this.contentPadding,
    this.borderColor,
    this.focusedBorderColor,
    this.hintText,
    this.onTap,
    this.onChanged,
    this.controller,
    this.keyboardType,
    this.prefixIcon,
    this.suffixIcon,
    this.border,
    this.obscureText,
    this.title,
    this.isStarTitleRequired = false,
    this.isOptional = false,
    this.usertextStyle,
    this.errorTextstyle,
    this.readOnly,
    this.maxLines,
    this.onToggleVisibility,
    this.textAlign,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final inputTheme = theme.inputDecorationTheme;
    final isObscured = obscureText ?? false;
    final baseFontSize =
        usertextStyle?.fontSize ?? textTheme.bodyMedium?.fontSize ?? 14;

    final customBorder =
        border ??
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: borderColor ?? AppColors.white),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null && title!.isNotEmpty)
          Row(
            children: [
              Text(
                title!,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (isStarTitleRequired ?? false)
                Text(
                  " *",
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.redColorDark,
                  ),
                ),
              if (isOptional ?? false)
                Text(
                  " (Optional)",
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.hintTextColor,
                  ),
                ),
            ],
          ),
        if (title != null && title!.isNotEmpty) 8.height,
        FormField<String>(
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: validator,
          builder: (FormFieldState<String> state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  textAlign: textAlign ?? TextAlign.start,
                  textAlignVertical: TextAlignVertical.center,
                  readOnly: readOnly ?? false,
                  inputFormatters:
                      inputFormatters ??
                      [FilteringTextInputFormatter.deny(RegExp(r'^\s+'))],
                  controller: controller,
                  obscureText: isObscured,
                  maxLines: isObscured ? 1 : (maxLines ?? 1),
                  minLines: isObscured ? 1 : (maxLines != null ? 4 : 1),
                  onChanged: (value) {
                    onChanged?.call(value);
                    state.didChange(value);
                  },
                  onTap: onTap,
                  keyboardType: keyboardType,
                  style: isObscured
                      ? TextStyle(
                          fontSize: baseFontSize,
                          height: 1.0,
                          fontFamily: 'Roboto',
                          color:
                              usertextStyle?.color ??
                              textTheme.bodyMedium?.color,
                          letterSpacing: 0.0,
                        )
                      : usertextStyle ?? textTheme.bodyMedium,
                  strutStyle: StrutStyle(
                    fontSize: baseFontSize,
                    height: 1.0,
                    leading: 0.0,
                    forceStrutHeight: true,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: AppColors.white,
                    contentPadding:
                        contentPadding ??
                        const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                    border: customBorder,
                    enabledBorder: customBorder,
                    disabledBorder: customBorder,
                    errorBorder: state.hasError
                        ? customBorder.copyWith(
                            borderSide: const BorderSide(
                              color: AppColors.validationRed,
                            ),
                          )
                        : customBorder,
                    focusedBorder: customBorder.copyWith(
                      borderSide: BorderSide(
                        color: focusedBorderColor ?? borderColor ?? AppColors.primaryBlue,
                        width: 1.5,
                      ),
                    ),
                    focusedErrorBorder: state.hasError
                        ? customBorder.copyWith(
                            borderSide: const BorderSide(
                              color: AppColors.validationRed,
                              width: 1.5,
                            ),
                          )
                        : customBorder,
                    suffixIcon: onToggleVisibility != null
                        ? IconButton(
                            icon: Icon(
                              isObscured
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: AppColors.textGreyColor,
                            ),
                            onPressed: onToggleVisibility,
                          )
                        : suffixIcon,
                    prefixIcon: prefixIcon,
                    hintText: hintText ?? "Write here...",
                    hintStyle: inputTheme.hintStyle?.copyWith(
                      fontWeight: FontWeight.w400,
                      color: AppColors.hintTextColor,
                    ),
                  ),
                ),
                if (state.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          AppImagesIconsActions.help,
                          width: 14,
                          height: 14,
                          colorFilter: const ColorFilter.mode(
                            AppColors.validationRed,
                            BlendMode.srcIn,
                          ),
                        ),
                        6.width,
                        Expanded(
                          child: Text(
                            state.errorText!,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.validationRed,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
