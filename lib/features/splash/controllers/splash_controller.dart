import 'package:mw_clothing_app/utils/service/app_state_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/navigation/app_routes.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/local_storage_key_strings.dart';

class SplashController extends GetxController with GetTickerProviderStateMixin {
  late AnimationController animationController;
  late Animation<double> fadeAnimation;
  BuildContext? _context;

  void setContext(BuildContext context) {
    _context = context;
  }

  @override
  void onInit() {
    super.onInit();
    _initializeAnimation();
    _initApp();
  }

  void _initializeAnimation() {
    animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: animationController, curve: Curves.easeInOut),
    );

    animationController.forward().then((_) {
      animationController.reverse();
    });
  }

  void _navigateToNextScreen() {
    bool isLogin = GetStorage().read(LocalStorageKeyStrings.isLogin) ?? false;
    
    if (isLogin) {
      final String storedClientId = GetStorage().read(LocalStorageKeyStrings.signUpClientId) ?? "38ba8938-a9fc-4659-a606-d3c5a069ea86";
      AppStateService.to().initializeAppData(storedClientId);
      GetStorage().write(LocalStorageKeyStrings.clientId, storedClientId);

      if (_context != null) {
        _context!.go(AppRoutes.profile);
      } else {
        LocalStorageKeyStrings.appNavKey.currentContext?.go(
          AppRoutes.profile,
        );
      }
    } else {
      if (_context != null) {
        _context!.go(AuthRoutes.signin);
      } else {
        LocalStorageKeyStrings.appNavKey.currentContext?.go(AuthRoutes.signin);
      }
    }
  }

  Future<void> _initApp() async {
    await Future.delayed(const Duration(seconds: 3));
    if (isClosed) return;
    _navigateToNextScreen();
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }
}
