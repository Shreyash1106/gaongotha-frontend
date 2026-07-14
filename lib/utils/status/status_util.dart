import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class StatusInfo {
  final String displayName;
  final Color backgroundColor;
  final Color textColor;

  const StatusInfo({
    required this.displayName,
    required this.backgroundColor,
    required this.textColor,
  });
}

class StatusUtil {
  static const Map<String, StatusInfo> _statusMap = {
    'pending_approval': StatusInfo(
      displayName: 'Pending Approval',
      backgroundColor: AppColors.antiguaSunriseColor,
      textColor: AppColors.orangealiciousColor,
    ),
    'approved': StatusInfo(
      displayName: 'Approved',
      backgroundColor: AppColors.transparentGreenColor,
      textColor: AppColors.shamRockGreenColor,
    ),
    'rejected': StatusInfo(
      displayName: 'Rejected',
      backgroundColor: AppColors.lavenderBlushColor,
      textColor: AppColors.redColorDark,
    ),
    'draft': StatusInfo(
      displayName: 'Draft',
      backgroundColor: AppColors.lightGreyColor,
      textColor: AppColors.davyGreyColor,
    ),
    'pending': StatusInfo(
      displayName: 'Pending',
      backgroundColor: AppColors.antiguaSunriseColor,
      textColor: AppColors.orangealiciousColor,
    ),
    'closed': StatusInfo(
      displayName: 'Closed',
      backgroundColor: AppColors.lightGreyColor,
      textColor: AppColors.davyGreyColor,
    ),
    'reopen': StatusInfo(
      displayName: 'Reopen',
      backgroundColor: AppColors.faintblueColor,
      textColor: AppColors.blueColor,
    ),
    'completed': StatusInfo(
      displayName: 'Completed',
      backgroundColor: AppColors.transparentGreenColor,
      textColor: AppColors.shamRockGreenColor,
    ),
    'canceled': StatusInfo(
      displayName: 'Cancelled',
      backgroundColor: AppColors.lavenderBlushColor,
      textColor: AppColors.redColorDark,
    ),
    'cancelled': StatusInfo(
      displayName: 'Cancelled',
      backgroundColor: AppColors.lavenderBlushColor,
      textColor: AppColors.redColorDark,
    ),
    'accepted': StatusInfo(
      displayName: 'Accepted',
      backgroundColor: AppColors.transparentGreenColor,
      textColor: AppColors.shamRockGreenColor,
    ),
    'delivered': StatusInfo(
      displayName: 'Delivered',
      backgroundColor: AppColors.transparentGreenColor,
      textColor: AppColors.shamRockGreenColor,
    ),
    'scheduled': StatusInfo(
      displayName: 'Scheduled',
      backgroundColor: AppColors.lightGreyColor,
      textColor: AppColors.davyGreyColor,
    ),
    'paid': StatusInfo(
      displayName: 'Paid',
      backgroundColor: AppColors.transparentGreenColor,
      textColor: AppColors.shamRockGreenColor,
    ),
    'na': StatusInfo(
      displayName: 'NA',
      backgroundColor: AppColors.lightGreyColor,
      textColor: AppColors.davyGreyColor,
    ),
    'shipped': StatusInfo(
      displayName: 'Shipped',
      backgroundColor: AppColors.faintblueColor,
      textColor: AppColors.blueColor,
    ),
    'sourcing': StatusInfo(
      displayName: 'Sourcing',
      backgroundColor: AppColors.faintblueColor,
      textColor: AppColors.blueColor,
    ),
    'expired': StatusInfo(
      displayName: 'Expired',
      backgroundColor: AppColors.lightGreyColor,
      textColor: AppColors.davyGreyColor,
    ),
    'in_progress': StatusInfo(
      displayName: 'In Progress',
      backgroundColor: AppColors.faintblueColor,
      textColor: AppColors.blueColor,
    ),
    'converted_to_order': StatusInfo(
      displayName: 'Converted to Order',
      backgroundColor: AppColors.convertedBg,
      textColor: AppColors.convertedText,
    ),
    'in_process': StatusInfo(
      displayName: 'In Process',
      backgroundColor: AppColors.primaryBlue,
      textColor: AppColors.white,
    ),
    'converted_to_invoice': StatusInfo(
      displayName: 'Converted to Invoice',
      backgroundColor: AppColors.faintblueColor,
      textColor: AppColors.blueColor,
    ),
    'viewed': StatusInfo(
      displayName: 'Viewed',
      backgroundColor: AppColors.lightGreyColor,
      textColor: AppColors.davyGreyColor,
    ),
    'negotiation': StatusInfo(
      displayName: 'Negotiation',
      backgroundColor: AppColors.antiguaSunriseColor,
      textColor: AppColors.orangealiciousColor,
    ),
    'revised': StatusInfo(
      displayName: 'Revised',
      backgroundColor: AppColors.faintblueColor,
      textColor: AppColors.blueColor,
    ),
    'confirmed': StatusInfo(
      displayName: 'Confirmed',
      backgroundColor: AppColors.transparentGreenColor,
      textColor: AppColors.shamRockGreenColor,
    ),
    'partially_delivered': StatusInfo(
      displayName: 'Partially Delivered',
      backgroundColor: AppColors.faintblueColor,
      textColor: AppColors.blueColor,
    ),
    'partially-delivered': StatusInfo(
      displayName: 'Partially Delivered',
      backgroundColor: AppColors.faintblueColor,
      textColor: AppColors.blueColor,
    ),
  };

  static String getDisplayName(String? status) {
    if (status == null || status.trim().isEmpty) {
      return '--';
    }
    final key = status.trim().toLowerCase();
    return _statusMap[key]?.displayName ?? _capitalizeFirst(status);
  }

  /// Get status background color
  static Color getBackgroundColor(String? status) {
    if (status == null || status.trim().isEmpty) {
      return AppColors.lightGreyColor;
    }
    final key = status.trim().toLowerCase();
    return _statusMap[key]?.backgroundColor ?? AppColors.lightGreyColor;
  }

  /// Get status text color
  static Color getTextColor(String? status) {
    if (status == null || status.trim().isEmpty) {
      return AppColors.davyGreyColor;
    }
    final key = status.trim().toLowerCase();
    return _statusMap[key]?.textColor ?? AppColors.davyGreyColor;
  }

  /// Get complete status info
  static StatusInfo getStatusInfo(String? status) {
    if (status == null || status.trim().isEmpty) {
      return const StatusInfo(
        displayName: '--',
        backgroundColor: AppColors.lightGreyColor,
        textColor: AppColors.davyGreyColor,
      );
    }
    final key = status.trim().toLowerCase();
    return _statusMap[key] ??
        StatusInfo(
          displayName: _capitalizeFirst(status),
          backgroundColor: AppColors.lightGreyColor,
          textColor: AppColors.davyGreyColor,
        );
  }

  /// Capitalize first letter of status
  static String _capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text
        .replaceAll(RegExp(r'[_-]'), ' ')
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ');
  }
}
