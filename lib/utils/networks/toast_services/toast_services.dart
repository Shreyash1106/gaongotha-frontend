import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_images.dart';
import '../../constants/local_storage_key_strings.dart';
import '../../widgets/custom_toast_widget.dart';

class ToastServices {
  ToastServices._();

  static void showToast({
    required String title,
    required String message,
    required Color backgroundColor,
    required Color textColor,
    required Color bubbleColor,
    required Color iconColor,
    String? leadingIcon,
    IconData? leadingIconData,
    String? trailingIcon,
    Duration duration = const Duration(seconds: 3),
  }) {
    if (LocalStorageKeyStrings.appNavKey.currentContext != null) {
      ScaffoldMessenger.of(LocalStorageKeyStrings.appNavKey.currentContext!)
          .showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          elevation: 20.0,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          backgroundColor: Colors.transparent,
          content: CustomToastWidget(
            title: title,
            message: message,
            backgroundColor: backgroundColor,
            textColor: textColor,
            leadingIcon: leadingIcon,
            leadingIconData: leadingIconData,
            trailingIcon: trailingIcon,
            bubbleColor: bubbleColor,
            iconColor: iconColor,
          ),
          duration: duration,
        ),
      );
    }
  }

  static void success(
    String title,
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    showToast(
      title: title,
      message: message,
      backgroundColor: AppColors.successToastBgColor1,
      textColor: Colors.black,
      leadingIconData: Icons.check_circle,  
      trailingIcon: AppImagesIconsStatus.unionCancel,
      bubbleColor: AppColors.successBubbleColor,
      iconColor: AppColors.successToastIconColor,
      duration: duration,
    );
  }

  static void error(
    String title,
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    showToast(
      title: title,
      message: message,
      backgroundColor: AppColors.errorToastBgColor1,
      textColor: Colors.black,
      leadingIconData: Icons.error,
      trailingIcon: AppImagesIconsStatus.unionCancel,
      bubbleColor: AppColors.errorBubbleColor,
      iconColor: AppColors.errorToastIconColor,
      duration: duration,
    );
  }

  static void warning(
    String title,
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    showToast(
      title: title,
      message: message,
      backgroundColor: AppColors.warningToastBgColor,
      textColor: Colors.black,
      bubbleColor: AppColors.warningBubbleColor,
      leadingIcon: AppImagesToast.warning,
      iconColor: AppColors.warningToastIconColor,
      duration: duration,
    );
  }

  static void message(
    String title,
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    showToast(
      title: title,
      message: message,
      backgroundColor: AppColors.messageToastBgColor,
      textColor: Colors.black,
      bubbleColor: AppColors.messageBubbleColor,
      leadingIcon: AppImagesToast.message,
      iconColor: AppColors.messageToastIconColor,
      duration: duration,
    );
  }
}