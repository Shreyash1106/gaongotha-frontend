import '../model/onboarding_item_model.dart';

/// Abstraction over onboarding content. Kept as an interface — even though
/// content is static today — so it can later move to remote config without
/// touching the controller or UI.
abstract class OnboardingRepo {
  List<OnboardingItemModel> getOnboardingItems();
}