import 'package:mw_clothing_app/utils/constants/app_colors.dart';
import 'package:mw_clothing_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DatePickerTextField extends StatelessWidget {
  final String? label;
  final String? hintText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final VoidCallback? onTap;
  final bool readOnly;

  const DatePickerTextField({
    super.key,
    this.label,
    this.hintText,
    this.controller,
    this.validator,
    this.onTap,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return FormField<String>(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: validator,
      builder: (FormFieldState<String> state) {
        return ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller ?? TextEditingController(),
          builder: (context, value, child) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (label != null) ...[
                  Text(
                    label!,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  8.height,
                ],
                GestureDetector(
                  onTap: readOnly
                      ? null
                      : () async {
                          if (onTap != null) {
                            onTap!();
                          } else {
                            await _selectDate(context, state);
                          }
                        },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.white, width: 0),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            controller?.text.isEmpty ?? true
                                ? hintText ?? 'DD/MM/YYYY'
                                : controller!.text,
                            style: textTheme.bodyMedium?.copyWith(
                              color: controller?.text.isEmpty ?? true
                                  ? AppColors.hintTextColor
                                  : AppColors.textColor,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                        if (!readOnly)
                          const Icon(
                            Icons.calendar_today_outlined,
                            color: AppColors.textGreyColor,
                            size: 20,
                          ),
                      ],
                    ),
                  ),
                ),
                if (state.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 5, left: 16),
                    child: Text(
                      state.errorText!,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.validationRed,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _selectDate(
    BuildContext context,
    FormFieldState<String> state,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryBlue,
              onPrimary: AppColors.white,
              onSurface: AppColors.textColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && controller != null) {
      final formattedDate =
          '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      controller!.text = formattedDate;
      state.didChange(formattedDate);
    }
  }
}

class PhoneNumberTextField extends StatefulWidget {
  final String? hintText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final Function(String)? onChanged;
  final String initialCountryCode;
  final ValueChanged<String>? onCountryCodeChanged;
  final bool readOnly;

  const PhoneNumberTextField({
    super.key,
    this.hintText,
    this.controller,
    this.validator,
    this.onChanged,
    this.initialCountryCode = '+91',
    this.onCountryCodeChanged,
    this.readOnly = false,
  });

  @override
  State<PhoneNumberTextField> createState() => _PhoneNumberTextFieldState();
}

class _PhoneNumberTextFieldState extends State<PhoneNumberTextField> {
  late final ValueNotifier<String> countryCodeNotifier;
  final GlobalKey<FormFieldState<String>> _formFieldKey = GlobalKey<FormFieldState<String>>();

  @override
  void initState() {
    super.initState();
    countryCodeNotifier = ValueNotifier<String>(widget.initialCountryCode);
    widget.controller?.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(covariant PhoneNumberTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_handleControllerChanged);
      widget.controller?.addListener(_handleControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_handleControllerChanged);
    countryCodeNotifier.dispose();
    super.dispose();
  }

  void _handleControllerChanged() {
    if (_formFieldKey.currentState != null && widget.controller != null) {
      if (_formFieldKey.currentState!.value != widget.controller!.text) {
        _formFieldKey.currentState!.didChange(widget.controller!.text);
      }
    }
  }

  String _getCountryFlag(String code) {
    switch (code) {
      case '+1':
        return '🇺🇸';
      case '+44':
        return '🇬🇧';
      case '+91':
        return '🇮🇳';
      case '+86':
        return '🇨🇳';
      case '+81':
        return '🇯🇵';
      default:
        return '🏳️';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return FormField<String>(
      key: _formFieldKey,
      initialValue: widget.controller?.text,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: widget.validator,
      builder: (FormFieldState<String> state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.white, width: 0),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: ValueListenableBuilder<String>(
                      valueListenable: countryCodeNotifier,
                      builder: (context, selectedCountryCode, child) {
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _getCountryFlag(selectedCountryCode),
                              style: const TextStyle(fontSize: 20),
                            ),
                            4.width,
                            PopupMenuButton<String>(
                              enabled: !widget.readOnly,
                              initialValue: selectedCountryCode,
                              onSelected: (String value) {
                                countryCodeNotifier.value = value;
                                widget.onCountryCodeChanged?.call(value);
                              },
                              icon: Icon(
                                Icons.keyboard_arrow_down,
                                color: AppColors.textColor,
                                size: 20,
                              ),
                              itemBuilder: (BuildContext context) => [
                                const PopupMenuItem(
                                  value: '+1',
                                  child: Text('🇺🇸 +1'),
                                ),
                                const PopupMenuItem(
                                  value: '+44',
                                  child: Text('🇬🇧 +44'),
                                ),
                                const PopupMenuItem(
                                  value: '+91',
                                  child: Text('🇮🇳 +91'),
                                ),
                                const PopupMenuItem(
                                  value: '+86',
                                  child: Text('🇨🇳 +86'),
                                ),
                                const PopupMenuItem(
                                  value: '+81',
                                  child: Text('🇯🇵 +81'),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Container(
                    height: 24,
                    width: 1,
                    color: AppColors.lightGreyColor,
                  ),
                  Expanded(
                    child: TextField(
                      readOnly: widget.readOnly,
                      controller: widget.controller,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(15),
                      ],
                      onChanged: (value) {
                        widget.onChanged?.call(value);
                        state.didChange(value);
                      },
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w400,
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        hintText: widget.hintText ?? '7894561230',
                        hintStyle: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w400,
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
                padding: const EdgeInsets.only(top: 5, left: 16),
                child: Text(
                  state.errorText!,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.validationRed,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
