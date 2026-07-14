import 'package:mw_clothing_app/utils/status/status_util.dart';
import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final String? label;
  final double? fontSize;
  final EdgeInsetsGeometry? padding;
  final double? borderRadius;

  const StatusBadge({
    super.key,
    required this.status,
    this.label,
    this.fontSize,
    this.padding,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final statusInfo = StatusUtil.getStatusInfo(status);

    return Container(
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: statusInfo.backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius ?? 20),
      ),
      child: Text(
        label ?? statusInfo.displayName,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: statusInfo.textColor,
          fontWeight: FontWeight.bold,
          fontSize: fontSize ?? 12,
        ),
      ),
    );
  }
}
