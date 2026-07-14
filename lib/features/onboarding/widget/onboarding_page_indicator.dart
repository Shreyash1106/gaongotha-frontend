import 'package:flutter/material.dart';

/// Segmented progress bar shown at the top of each onboarding page.
class OnboardingPageIndicator extends StatelessWidget {
  const OnboardingPageIndicator({
    super.key,
    required this.itemCount,
    required this.currentIndex,
  });

  final int itemCount;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(itemCount, (index) {
        final bool isActive = index == currentIndex;
        return Container(
          margin: EdgeInsets.only(right: index == itemCount - 1 ? 0 : 4),
          width: 18,
          height: 5,
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.white.withOpacity(0.4),
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}