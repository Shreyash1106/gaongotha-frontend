import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/service/app_state_service.dart';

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
    final nextRoute = AppStateService.to().isLoggedIn
        ? AppRoutes.getRoleBasedHomeRoute()
        : AuthRoutes.onboarding;
    if (_context != null) {
      _context!.go(nextRoute);
    } else {
      LocalStorageKeyStrings.appNavKey.currentContext?.go(nextRoute);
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
