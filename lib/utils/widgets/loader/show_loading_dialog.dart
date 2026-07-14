import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/local_storage_key_strings.dart';

bool _isLoadingDialogShowing = false;

void showLoadingDialog() {
  final context = LocalStorageKeyStrings.appNavKey.currentContext;
  if (context == null || _isLoadingDialogShowing) {
    return;
  }
  
  try {
    _isLoadingDialogShowing = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (BuildContext dialogContext) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.tealBlue),
        );
      },
    );
  } catch (e) {
    _isLoadingDialogShowing = false;
  }
}

void hideLoadingDialog() {
  if (!_isLoadingDialogShowing) {
    return;
  }
  
  final context = LocalStorageKeyStrings.appNavKey.currentContext;
  if (context == null) {
    _isLoadingDialogShowing = false;
    return;
  }
  
  try {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
    _isLoadingDialogShowing = false;
  } catch (e) {
    _isLoadingDialogShowing = false;
  }
}
