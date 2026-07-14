import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

class StatusFilterWidget extends StatelessWidget {
  final List<String> filters;
  final int selectedIndex;
  final Function(int) onFilterChanged;
  final bool enabled;

  final Color? selectedColor;
  final Color? unselectedColor;
  final Color? selectedTextColor;
  final Color? unselectedTextColor;

  final double? borderRadius;
  final double? horizontalPadding;
  final double? verticalPadding;
  final double? itemHorizontalPadding;
  final double? itemVerticalPadding;
  final EdgeInsetsGeometry? itemMargin;

  final double? fontSize;
  final FontWeight? fontWeight;

  final bool? showShadow;
  final Color? shadowColor;
  final double? shadowBlurRadius;
  final Offset? shadowOffset;

  const StatusFilterWidget({
    super.key,
    required this.filters,
    required this.selectedIndex,
    required this.onFilterChanged,
    this.enabled = true,
    this.selectedColor,
    this.unselectedColor,
    this.selectedTextColor,
    this.unselectedTextColor,
    this.borderRadius,
    this.horizontalPadding,
    this.verticalPadding,
    this.itemHorizontalPadding,
    this.itemVerticalPadding,
    this.itemMargin,
    this.fontSize,
    this.fontWeight,
    this.showShadow,
    this.shadowColor,
    this.shadowBlurRadius,
    this.shadowOffset,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding ?? 15),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.hardEdge,
        padding: EdgeInsets.symmetric(vertical: verticalPadding ?? 15),
        child: Row(
          children: List.generate(filters.length, (index) {
            final isSelected = selectedIndex == index;
            return GestureDetector(
              onTap: enabled ? () => onFilterChanged(index) : null,
              child: Container(
                margin: itemMargin ?? const EdgeInsets.only(right: 5),
                padding: EdgeInsets.symmetric(
                  horizontal: itemHorizontalPadding ?? 24,
                  vertical: itemVerticalPadding ?? 12,
                ),
                decoration: BoxDecoration(
                  color: !enabled
                      ? Colors.grey.shade200
                      : isSelected
                          ? (selectedColor ?? AppColors.bottomNavColor)
                          : (unselectedColor ?? AppColors.white),
                  borderRadius: BorderRadius.circular(borderRadius ?? 12),
                  boxShadow: (showShadow ?? true)
                      ? [
                          BoxShadow(
                            color: !enabled
                                ? Colors.transparent
                                : shadowColor ?? AppColors.black.withValues(alpha: 0.08),
                            blurRadius: shadowBlurRadius ?? 10,
                            offset: shadowOffset ?? const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  filters[index],
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: !enabled
                        ? Colors.grey.shade400
                        : isSelected
                            ? (selectedTextColor ?? AppColors.white)
                            : (unselectedTextColor ?? AppColors.darkTextColor),
                    fontWeight: fontWeight ?? FontWeight.w600,
                    fontSize: fontSize ?? 15,
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
