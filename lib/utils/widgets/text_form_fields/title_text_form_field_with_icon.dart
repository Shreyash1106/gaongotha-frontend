import 'package:mw_clothing_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart'; 
import '../../constants/app_colors.dart';
import '../../constants/app_images.dart';
import '../text_widget.dart';

class TitleTextFormFieldWithIcon extends StatelessWidget {
  final String? title;
  final bool? isTitleRequired;
  final bool? isOptional;
  final bool? hasInfoIcon;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final EdgeInsetsGeometry? contentPadding;
  final Color? borderColor;
  final String? hintText;
  final void Function()? onTap;
  final Function(String)? onChanged;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final String? prefixSvgAsset;
  final double? prefixSvgSize;
  final Color? prefixSvgColor;
  final Color? prefixIconColor;
  final InputBorder? border;
  final bool? obscureText;
  final TextStyle? usertextStyle;
  final TextStyle? errorTextstyle;
  final bool? readOnly;
  final int? maxLines;
  final AutovalidateMode? autovalidateMode;
  final double? borderRadius;
  final List<BoxShadow>? boxShadow;
  final bool isPrefixIconEmbedded;

  const TitleTextFormFieldWithIcon({
    super.key,
    this.inputFormatters,
    this.validator,
    this.contentPadding,
    this.borderColor,
    this.hintText,
    this.onTap,
    this.onChanged,
    this.controller,
    this.keyboardType,
    this.prefixIcon,
    this.suffixIcon,
    this.prefixSvgAsset,
    this.prefixSvgSize,
    this.prefixSvgColor,
    this.prefixIconColor,
    this.border,
    this.obscureText,
    this.title,
    this.isTitleRequired = false,
    this.isOptional = false,
    this.hasInfoIcon = false,
    this.usertextStyle,
    this.errorTextstyle,
    this.readOnly,
    this.maxLines,
    this.autovalidateMode,
    this.borderRadius,
    this.boxShadow,
    this.isPrefixIconEmbedded = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null && title!.isNotEmpty)
          Row(
            children: [
              Text(title!, style: textTheme.bodyMedium),
              if (isTitleRequired ?? false)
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
              if (hasInfoIcon ?? false) ...[
                4.width,
                Container(
                  height: 15,
                  width: 15,
                  decoration: const BoxDecoration(
                    color: AppColors.textGreyColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: TextWidget(text: "?", color: AppColors.white),
                  ),
                ),
              ],
            ],
          ),
        if (title != null && title!.isNotEmpty) 8.height,
        FormField<String>(
          autovalidateMode:
              autovalidateMode ?? AutovalidateMode.onUserInteraction,
          validator: validator,
          builder: (FormFieldState<String> state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    boxShadow: boxShadow,
                    border: Border.all(
                      color: state.hasError
                          ? Colors.red
                          : (borderColor ?? AppColors.lightGreyColor),
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(borderRadius ?? 6),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Row(
                    children: [
                      if (!isPrefixIconEmbedded && (prefixIcon != null || prefixSvgAsset != null))
                        Container(
                          width: 56,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            border: Border(
                              right: BorderSide(
                                color: borderColor ?? AppColors.lightGreyColor,
                                width: 1,
                              ),
                            ),
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(borderRadius != null ? borderRadius! - 1 : 5),
                              bottomLeft: Radius.circular(borderRadius != null ? borderRadius! - 1 : 5),
                            ),
                          ),
                          child: prefixSvgAsset != null
                              ? SvgPicture.asset(
                                  prefixSvgAsset!,
                                  width: prefixSvgSize ?? 20,
                                  height: prefixSvgSize ?? 20,
                                  colorFilter: prefixSvgColor != null
                                      ? ColorFilter.mode(
                                          prefixSvgColor!, BlendMode.srcIn)
                                      : null,
                                )
                              : Icon(
                                  prefixIcon,
                                  color: prefixIconColor ?? AppColors.textGreyColor,
                                  size: 22,
                                ),
                        ),
                      Expanded(
                        child: TextField(
                          readOnly: readOnly ?? false,
                          cursorColor: AppColors.bottomNavColor,
                          inputFormatters: inputFormatters ??
                              [FilteringTextInputFormatter.deny(RegExp(r'^\s+'))],
                          controller: controller,
                          obscureText: obscureText ?? false,
                          maxLines: maxLines ?? 1,
                          minLines:
                              maxLines != null && maxLines! > 1 ? maxLines : 1,
                          onChanged: (value) {
                            onChanged?.call(value);
                            state.didChange(value);
                          },
                          onTap: onTap,
                          keyboardType: keyboardType,
                          style: usertextStyle ?? textTheme.bodyMedium,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: AppColors.white,
                            suffixIcon: suffixIcon,
                            prefixIcon: isPrefixIconEmbedded
                                ? (prefixSvgAsset != null
                                    ? Padding(
                                        padding: const EdgeInsets.all(12.0),
                                        child: SvgPicture.asset(
                                          prefixSvgAsset!,
                                          width: prefixSvgSize ?? 20,
                                          height: prefixSvgSize ?? 20,
                                          colorFilter: prefixSvgColor != null
                                              ? ColorFilter.mode(
                                                  prefixSvgColor!,
                                                  BlendMode.srcIn)
                                              : null,
                                        ),
                                      )
                                    : (prefixIcon != null
                                        ? Icon(
                                            prefixIcon,
                                            color: prefixIconColor ??
                                                AppColors.textGreyColor,
                                            size: 22,
                                          )
                                        : null))
                                : null,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            errorBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            focusedErrorBorder: InputBorder.none,
                            hintText: hintText ?? "Write here...",
                            hintStyle: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w400,
                              fontSize: 14,
                              color: AppColors.hintTextColor,
                            ),
                          ),
                        ),
                      ),
                    ],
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
                            Colors.red,
                            BlendMode.srcIn,
                          ),
                        ),
                        6.width,
                        Expanded(
                          child: Text(
                             state.errorText!,
                            // state.errorText ?? "Error",
                            style: textTheme.bodySmall?.copyWith(
                              color: Colors.red,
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
