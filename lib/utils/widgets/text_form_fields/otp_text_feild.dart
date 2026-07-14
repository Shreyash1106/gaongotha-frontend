import 'package:mw_clothing_app/utils/constants/app_colors.dart';
import 'package:mw_clothing_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OtpInputField extends StatefulWidget {
  final int length;
  final ValueChanged<String>? onCompleted;
  final ValueChanged<String>? onChanged;
  final double boxSize;
  final double spacing;
  final double borderRadius;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final Color? filledColor;
  final Color? boxColor;
  final TextStyle? textStyle;
  final bool obscureText;
  final TextInputType keyboardType;
  final String? label;
  final TextStyle? labelStyle;
  const OtpInputField({
    super.key,
    this.length = 6,
    this.onCompleted,
    this.onChanged,
    this.boxSize = 52,
    this.spacing = 10,
    this.borderRadius = 12,
    this.borderColor,
    this.focusedBorderColor,
    this.filledColor,
    this.boxColor,
    this.textStyle,
    this.obscureText = false,
    this.keyboardType = TextInputType.number,
    this.label,
    this.labelStyle,
  }) : assert(length > 0, 'Length must be greater than 0');

  @override
  State<OtpInputField> createState() => _OtpInputFieldState();
}

class _OtpInputFieldState extends State<OtpInputField> {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _focusNodes = List.generate(widget.length, (_) => FocusNode());

    for (int i = 0; i < widget.length; i++) {
      _focusNodes[i].addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _currentOtp => _controllers.map((c) => c.text).join();

  void _onChanged(String value, int index) {
    // Handle paste: if the pasted value fills multiple boxes
    if (value.length > 1) {
      final chars = value.split('');
      for (int i = 0; i < widget.length && i < chars.length; i++) {
        _controllers[i].text = chars[i];
      }
      final nextIndex = (chars.length < widget.length)
          ? chars.length
          : widget.length - 1;
      _focusNodes[nextIndex].requestFocus();
      _controllers[nextIndex].selection = TextSelection.fromPosition(
        TextPosition(offset: _controllers[nextIndex].text.length),
      );
      widget.onChanged?.call(_currentOtp);
      if (_currentOtp.length == widget.length) {
        widget.onCompleted?.call(_currentOtp);
      }
      setState(() {});
      return;
    }

    if (value.isNotEmpty && index < widget.length - 1) {
      _focusNodes[index + 1].requestFocus();
      _controllers[index + 1].selection = TextSelection.fromPosition(
        TextPosition(offset: _controllers[index + 1].text.length),
      );
    }

    widget.onChanged?.call(_currentOtp);

    if (_currentOtp.length == widget.length) {
      widget.onCompleted?.call(_currentOtp);
    }

    setState(() {});
  }

  void _onKeyEvent(KeyEvent event, int index) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace) {
      if (_controllers[index].text.isEmpty && index > 0) {
        _focusNodes[index - 1].requestFocus();
        _controllers[index - 1].clear();
        widget.onChanged?.call(_currentOtp);
        setState(() {});
      }
    }
  }

  /// Clears all fields and focuses the first box
  void clear() {
    for (final c in _controllers) {
      c.clear();
    }
    _focusNodes[0].requestFocus();
    widget.onChanged?.call('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final resolvedBorderColor = widget.borderColor ?? Colors.grey.shade300;
    final resolvedFocusedColor =
        widget.focusedBorderColor ?? theme.primaryColor;
    final resolvedBoxColor = widget.boxColor ?? AppColors.white;
    final resolvedFilledColor = widget.filledColor ?? AppColors.white;

    final resolvedTextStyle =
        widget.textStyle ??
        Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        );

    final resolvedLabelStyle =
        widget.labelStyle ??
        Theme.of(context).textTheme.bodySmall?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Colors.grey.shade600,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(widget.label!, style: resolvedLabelStyle),
          12.height,
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(widget.length, (index) {
            final isFocused = _focusNodes[index].hasFocus;
            final isFilled = _controllers[index].text.isNotEmpty;

            return Flexible(
              child: Padding(
                padding: EdgeInsets.only(
                  right: index < widget.length - 1 ? 4 : 0,
                ),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeInOut,
                    decoration: BoxDecoration(
                      color: isFilled ? resolvedFilledColor : resolvedBoxColor,
                      borderRadius: BorderRadius.circular(widget.borderRadius),
                      border: Border.all(
                        color: isFocused
                            ? resolvedFocusedColor
                            : resolvedBorderColor,
                        width: isFocused ? 2 : 1.5,
                      ),
                      boxShadow: isFocused
                          ? [
                              BoxShadow(
                                color: resolvedFocusedColor.withValues(alpha: 0.15),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: KeyboardListener(
                      focusNode: FocusNode(),
                      onKeyEvent: (event) => _onKeyEvent(event, index),
                      child: TextField(
                        controller: _controllers[index],
                        focusNode: _focusNodes[index],
                        keyboardType: widget.keyboardType,
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        obscureText: widget.obscureText,
                        style: resolvedTextStyle,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(1),
                        ],
                        decoration: const InputDecoration(
                          counterText: '',
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: (value) => _onChanged(value, index),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
