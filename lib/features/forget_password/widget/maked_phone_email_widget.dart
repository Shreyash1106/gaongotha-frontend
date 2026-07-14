import 'package:mw_clothing_app/utils/constants/app_colors.dart';
import 'package:mw_clothing_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';

class MaskedPhoneTile extends StatelessWidget {
  final String label;
  final String phoneNumber;
  final bool isVerified;
  final Color? backgroundColor;
  final TextStyle? labelStyle;
  final TextStyle? phoneStyle;
  final Widget? verifiedBadge;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;

  const MaskedPhoneTile({
    super.key,
    required this.label,
    required this.phoneNumber,
    this.isVerified = false,
    this.backgroundColor,
    this.labelStyle,
    this.phoneStyle,
    this.verifiedBadge,
    this.borderRadius = 16.0,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? AppColors.transparent;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style:
                labelStyle ??
                Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF7A9CAD),
                  letterSpacing: 0.2,
                ),
          ),
          10.height,
          Row(
            children: [
              Expanded(
                child: Text(
                  phoneNumber,
                  style:
                      phoneStyle ??
                      Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 18.0,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF2B3E47),
                        letterSpacing: 1.2,
                      ),
                ),
              ),
              if (isVerified) verifiedBadge ?? const _VerifiedShieldBadge(),
            ],
          ),
        ],
      ),
    );
  }
}

class _VerifiedShieldBadge extends StatelessWidget {
  const _VerifiedShieldBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: const Color(0xFF3A8FA3).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Center(
        child: Icon(
          Icons.verified_user_rounded,
          size: 20,
          color: Color(0xFF3A8FA3),
        ),
      ),
    );
  }
}
