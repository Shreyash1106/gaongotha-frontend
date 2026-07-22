import 'package:mw_clothing_app/utils/constants/app_colors.dart';
import 'dart:async';
import 'package:mw_clothing_app/utils/constants/local_storage_key_strings.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import '../misc/logger_service.dart';
import '../widgets/network_popup_dialog.dart';

class NetworkConnectivityService {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  bool _isDialogShowing = false;

  void initialize() {
    _startMonitoring();
    _checkInitialConnectivity();
  }

  Future<void> _checkInitialConnectivity() async {
    try {
      final List<ConnectivityResult> result = await _connectivity.checkConnectivity();
      _handleConnectivityChange(result);
    } catch (e) {
      LoggerService.log('Error checking initial connectivity: $e');
    }
  }

  void _startMonitoring() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _handleConnectivityChange,
      onError: (error) {
        LoggerService.log('Connectivity stream error: $error');
      },
    );
  }

  void _handleConnectivityChange(List<ConnectivityResult> results) {
    final bool isOffline = results.isEmpty || results.contains(ConnectivityResult.none);

    LoggerService.log('Network connectivity changed: ${results.toString()} | Offline: $isOffline');

    if (isOffline) {
      if (!_isDialogShowing) {
        _showNoInternetDialog();
      }
    } else {
      if (_isDialogShowing) {
        _hideNoInternetDialog();
      }
    }
  }

  void _showNoInternetDialog() {
    if (_isDialogShowing) return;

    final context = LocalStorageKeyStrings.appNavKey.currentContext;
    if (context == null) {
      return;
    }

    _isDialogShowing = true;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: AppColors.black.withValues(alpha: 0.5),
      builder: (context) => const NetworkPopupDialog(),
    );
  }

  void _hideNoInternetDialog() {
    if (!_isDialogShowing) return;

    final context = LocalStorageKeyStrings.appNavKey.currentContext;
    if (context == null) {
       _isDialogShowing = false;
       return;
    }

    _isDialogShowing = false;
    
    try {
      Navigator.of(context, rootNavigator: true).pop();
    } catch (e) {
      // Ignore pop errors when navigator is unmounted
    }
  }

  void dispose() {
    _connectivitySubscription?.cancel();
    _connectivitySubscription = null;
  }

  Future<bool> isOffline() async {
    try {
      final List<ConnectivityResult> result = await _connectivity.checkConnectivity();
      return result.isEmpty || result.contains(ConnectivityResult.none);
    } catch (e) {
      LoggerService.log('Error checking connectivity: $e');
      return false;
    }
  }
}

