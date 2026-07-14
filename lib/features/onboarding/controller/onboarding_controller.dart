import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../model/onboarding_item_model.dart';
import '../repo/onboarding_repo.dart';
// TODO(verify): confirm these match your actual navigation file names/API.
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/navigation/route_manager.dart';

/// ViewModel for the onboarding flow — owns the [PageController], current
/// index, persistence, and the CTA action. The view holds no logic of its own.
class OnboardingController extends GetxController {
  OnboardingController({required OnboardingRepo repo}) : _repo = repo;

  final OnboardingRepo _repo;

  static const String _hasSeenOnboardingKey = 'has_seen_onboarding';

  late final PageController pageController;
  late final List<OnboardingItemModel> items;

  final RxInt currentPage = 0.obs;

  bool get isLastPage => currentPage.value == items.length - 1;

  @override
  void onInit() {
    super.onInit();
    items = _repo.getOnboardingItems();
    pageController = PageController();
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  void onPageChanged(int index) => currentPage.value = index;

  void onNextPressed() {
    if (isLastPage) {
      _completeOnboarding();
      return;
    }
    pageController.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  void onSkipPressed() => _completeOnboarding();

  void _completeOnboarding() {
    // Storage failure must never block navigation — swallow deliberately.
    try {
      GetStorage().write(_hasSeenOnboardingKey, true);
    } catch (_) {}
    AppRouter.go(AppRoutes.buyerSignIn);
  }
}