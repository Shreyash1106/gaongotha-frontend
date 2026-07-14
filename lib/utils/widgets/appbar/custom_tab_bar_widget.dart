import 'package:mw_clothing_app/utils/constants/app_colors.dart';
import 'package:mw_clothing_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart'; 

class CustomTabBar extends StatefulWidget {
  final List<TabItemData> tabs;
  final Function(int)? onTabChanged;
  final Color? activeColor;
  final Color? inactiveColor;
  final Color? activeTextColor;
  final Color? inactiveTextColor;

  const CustomTabBar({
    super.key,
    required this.tabs,
    this.onTabChanged,
    this.activeColor,
    this.inactiveColor,
    this.activeTextColor,
    this.inactiveTextColor,
  });

  @override
  State<CustomTabBar> createState() => _CustomTabBarState();
}

class _CustomTabBarState extends State<CustomTabBar> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Tab Bar Headers
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!, width: 1),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final rowWidget = Row(
                mainAxisSize: MainAxisSize.max,
                children: List.generate(widget.tabs.length, (index) {
                  final isSelected = _selectedIndex == index;
                  final isLast = index == widget.tabs.length - 1;

                  return Expanded(
                    child: _TabButton(
                      imagePath: widget.tabs[index].imagePath,
                      label: widget.tabs[index].label,
                      isSelected: isSelected,
                      isLast: isLast,
                      activeColor:
                          widget.activeColor ?? const Color(0xFFFF9933),
                      inactiveColor: widget.inactiveColor ?? AppColors.white,
                      activeTextColor: widget.activeTextColor ?? AppColors.white,
                      inactiveTextColor:
                          widget.inactiveTextColor ?? Colors.black87,
                      onTap: () {
                        setState(() {
                          _selectedIndex = index;
                        });
                        widget.onTabChanged?.call(index);
                      },
                      isFirst: index == 0,
                    ),
                  );
                }),
              );

              return IntrinsicHeight(child: rowWidget);
            },
          ),
        ),
        16.height,
        // Tab Content
        widget.tabs[_selectedIndex].screen,
      ],
    );
  }
}

class _TabButton extends StatelessWidget {
  final String? imagePath;
  final String label;
  final bool isSelected;
  final bool isLast;
  final bool isFirst;
  final VoidCallback onTap;
  final Color activeColor;
  final Color inactiveColor;
  final Color activeTextColor;
  final Color inactiveTextColor;

  const _TabButton({
    this.imagePath,
    required this.label,
    required this.isSelected,
    required this.isLast,
    required this.isFirst,
    required this.onTap,
    required this.activeColor,
    required this.inactiveColor,
    required this.activeTextColor,
    required this.inactiveTextColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? activeColor : inactiveColor,
          borderRadius: BorderRadius.only(
            topLeft: isFirst ? const Radius.circular(7) : Radius.zero,
            bottomLeft: isFirst ? const Radius.circular(7) : Radius.zero,
            topRight: isLast ? const Radius.circular(7) : Radius.zero,
            bottomRight: isLast ? const Radius.circular(7) : Radius.zero,
          ),
          border: !isLast
              ? Border(right: BorderSide(color: Colors.grey[300]!, width: 1))
              : null,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (imagePath != null) ...[
              SvgPicture.asset(
                imagePath!,
                width: 16,
                height: 16,
                colorFilter: ColorFilter.mode(
                  isSelected ? activeTextColor : inactiveTextColor,
                  BlendMode.srcIn,
                ),
              ),
              10.width,
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: isSelected ? activeTextColor : inactiveTextColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TabItemData {
  final String? imagePath;
  final String label;
  final Widget screen;

  TabItemData({this.imagePath, required this.label, required this.screen});
}
