import 'package:mw_clothing_app/utils/constants/app_colors.dart';
import 'package:mw_clothing_app/utils/constants/country_codes.dart';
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

  String _getFlagFromIso2(String? isoCode) {
    if (isoCode == null || isoCode.length != 2) return '🏳️';
    final int firstLetter = isoCode.toUpperCase().codeUnitAt(0) - 0x41 + 0x1F1E6;
    final int secondLetter = isoCode.toUpperCase().codeUnitAt(1) - 0x41 + 0x1F1E6;
    return String.fromCharCode(firstLetter) + String.fromCharCode(secondLetter);
  }

  String _getCountryFlag(String code) {
    final codeDigits = code.replaceAll('+', '').trim();
    final match = countryCodes.firstWhere(
      (element) => element['e164_cc']?.toString() == codeDigits,
      orElse: () => {'iso2_cc': 'IN'},
    );
    return _getFlagFromIso2(match['iso2_cc']?.toString());
  }

  void _showCountryPickerBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return _CountryPickerSheet(
          onSelect: (selectedDialCode) {
            countryCodeNotifier.value = selectedDialCode;
            widget.onCountryCodeChanged?.call(selectedDialCode);
            Navigator.of(ctx).pop();
          },
        );
      },
    );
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
                border: Border.all(color: AppColors.lightGreyColor, width: 1),
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: widget.readOnly ? null : () => _showCountryPickerBottomSheet(context),
                    borderRadius: const BorderRadius.horizontal(left: Radius.circular(10)),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
                              const SizedBox(width: 6),
                              Text(
                                selectedCountryCode,
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF111827)),
                              ),
                              const SizedBox(width: 4),
                              if (!widget.readOnly)
                                const Icon(
                                  Icons.keyboard_arrow_down,
                                  color: Color(0xFF6B7280),
                                  size: 18,
                                ),
                            ],
                          );
                        },
                      ),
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
                        LengthLimitingTextInputFormatter(10),
                      ],
                      onChanged: (value) {
                        widget.onChanged?.call(value);
                        state.didChange(value);
                      },
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF111827),
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        hintText: widget.hintText ?? '9876543210',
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

class _CountryPickerSheet extends StatefulWidget {
  final ValueChanged<String> onSelect;
  const _CountryPickerSheet({required this.onSelect});

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  String _searchQuery = '';
  late List<Map<String, dynamic>> _filteredList;

  @override
  void initState() {
    super.initState();
    _filteredList = List.from(countryCodes);
  }

  void _filter(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();
      if (_searchQuery.isEmpty) {
        _filteredList = List.from(countryCodes);
      } else {
        _filteredList = countryCodes.where((country) {
          final name = (country['name'] ?? '').toString().toLowerCase();
          final cc = (country['e164_cc'] ?? '').toString();
          final iso = (country['iso2_cc'] ?? '').toString().toLowerCase();
          return name.contains(_searchQuery) || cc.contains(_searchQuery) || iso.contains(_searchQuery);
        }).toList();
      }
    });
  }

  String _getFlagFromIso2(String? isoCode) {
    if (isoCode == null || isoCode.length != 2) return '🏳️';
    final int firstLetter = isoCode.toUpperCase().codeUnitAt(0) - 0x41 + 0x1F1E6;
    final int secondLetter = isoCode.toUpperCase().codeUnitAt(1) - 0x41 + 0x1F1E6;
    return String.fromCharCode(firstLetter) + String.fromCharCode(secondLetter);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      padding: const EdgeInsets.only(top: 16, left: 16, right: 16),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Select Country Code',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF111827)),
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: _filter,
            decoration: InputDecoration(
              hintText: 'Search country or code (+91, India)...',
              prefixIcon: const Icon(Icons.search, color: Color(0xFF6B7280)),
              filled: true,
              fillColor: const Color(0xFFF3F4F6),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredList.length,
              itemBuilder: (context, index) {
                final country = _filteredList[index];
                final flag = _getFlagFromIso2(country['iso2_cc']?.toString());
                final dialCode = "+${country['e164_cc']}";
                final name = country['name'] ?? '';

                return ListTile(
                  leading: Text(flag, style: const TextStyle(fontSize: 24)),
                  title: Text(
                    name.toString(),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Color(0xFF111827)),
                  ),
                  trailing: Text(
                    dialCode,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)),
                  ),
                  onTap: () => widget.onSelect(dialCode),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
