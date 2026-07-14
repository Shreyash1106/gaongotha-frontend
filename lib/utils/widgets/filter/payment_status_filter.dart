import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

class PaymentStatusFilter extends StatelessWidget {
  final List<String> filters;
  final int selectedIndex;
  final Function(int) onFilterChanged;
  final bool enabled;

  final Color? backgroundColor;
  final Color? selectedColor;
  final Color? unselectedColor;
  final Color? selectedTextColor;
  final Color? unselectedTextColor;

  final double? borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? itemPadding;

  final double? fontSize;
  final FontWeight? fontWeight;

  final bool isExpanded;

  const PaymentStatusFilter({
    super.key,
    required this.filters,
    required this.selectedIndex,
    required this.onFilterChanged,
    this.enabled = true,
    this.isExpanded = true,
    this.backgroundColor,
    this.selectedColor,
    this.unselectedColor,
    this.selectedTextColor,
    this.unselectedTextColor,
    this.borderRadius,
    this.padding,
    this.itemPadding,
    this.fontSize,
    this.fontWeight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(1.3),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.lightGreyBarColor,
        borderRadius: BorderRadius.circular(borderRadius ?? 15),
      ),
      child: Row(
        mainAxisAlignment: isExpanded ? MainAxisAlignment.start : MainAxisAlignment.spaceBetween,
        children: List.generate(filters.length, (index) {
          final isSelected = selectedIndex == index;
          Widget item = GestureDetector(
            onTap: enabled ? () => onFilterChanged(index) : null,
            child: Container(
              padding: itemPadding ?? const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              decoration: BoxDecoration(
                color: !enabled
                    ? Colors.grey.shade200
                    : isSelected
                    ? (selectedColor ?? AppColors.bottomNavColor)
                    : (unselectedColor ?? Colors.transparent),
                borderRadius: BorderRadius.circular(borderRadius ?? 15),
              ),
              child: Text(
                filters[index],
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: !enabled
                      ? Colors.grey.shade400
                      : isSelected
                      ? (selectedTextColor ?? AppColors.white)
                      : (unselectedTextColor ?? AppColors.textColor),
                  fontWeight: fontWeight ?? FontWeight.w600,
                  fontSize: fontSize ?? 15,
                ),
              ),
            ),
          );
          
          return isExpanded ? Expanded(child: item) : item;
        }),
      ),
    );
  }
}
