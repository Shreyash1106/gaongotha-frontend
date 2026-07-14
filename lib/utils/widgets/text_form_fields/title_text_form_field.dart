import 'package:mw_clothing_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart'; 
import '../../constants/app_colors.dart';
import '../../constants/app_images.dart';
import '../../extension/string_extension.dart';

class TitleTextFormField extends StatelessWidget {
  final String? title;
  final bool? isStarTitleRequired;
  final bool? isOptional;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final EdgeInsetsGeometry? contentPadding;
  final Color? borderColor;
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
  final TextCapitalization? textCapitalization;

  const TitleTextFormField({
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
    this.border,
    this.obscureText,
    this.title,
    this.isStarTitleRequired = false,
    this.isOptional = false,
    this.usertextStyle,
    this.errorTextstyle,
    this.readOnly,
    this.maxLines,
    this.textCapitalization,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final inputTheme = theme.inputDecorationTheme;

    final customBorder =
        border ??
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(
            color: borderColor ?? AppColors.lightGreyColor,
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null && title!.isNotEmpty)
          Row(
            children: [
              Text(title!.capitalizeEachWord(), style: textTheme.bodyMedium),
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
          initialValue: controller?.text,
          builder: (FormFieldState<String> state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  readOnly: readOnly ?? false,
                  inputFormatters: [
                    FilteringTextInputFormatter.deny(RegExp(r'^\s+')),
                    if (inputFormatters != null) ...inputFormatters!,
                  ],
                  controller: controller,
                  obscureText: obscureText ?? false,
                  maxLines: maxLines ?? 1,
                    minLines: maxLines != null ? 4 : 1,
                  // minLines: maxLines != null && maxLines! > 1 ? maxLines : 1,
                  onChanged: (value) {
                    onChanged?.call(value);
                    state.didChange(value);
                  },
                  onTap: onTap,
                  keyboardType: keyboardType,
                  textCapitalization: textCapitalization ?? TextCapitalization.none,
                  style: usertextStyle ?? textTheme.bodyMedium,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.white,
                    contentPadding: contentPadding ?? inputTheme.contentPadding,
                    border: customBorder,
                    enabledBorder: customBorder,
                    disabledBorder: customBorder,
                    errorBorder: state.hasError
                        ? customBorder.copyWith(
                            borderSide: const BorderSide(color: Colors.red),
                          )
                        : customBorder,
                    focusedBorder: customBorder.copyWith(
                      borderSide: BorderSide(
                        color: borderColor ?? AppColors.bottomNavColor,
                        width: 1.5,
                      ),
                    ),
                    focusedErrorBorder: state.hasError
                        ? customBorder.copyWith(
                            borderSide: const BorderSide(
                              color: Colors.red,
                              width: 1.5,
                            ),
                          )
                        : customBorder,
                    suffixIcon: suffixIcon,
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
