import '../model/onboarding_item_model.dart';
import 'onboarding_repo.dart';

class OnboardingRepoImpl implements OnboardingRepo {
  @override
  List<OnboardingItemModel> getOnboardingItems() {
    return const [
      OnboardingItemModel(
        imageAsset: 'assets/images/onboarding_aerial_farm.jpg',
        title: 'Own real farm trade assets',
        subtitle:
            'Own specific poultry batches, crop fields and livestock outright '
            'through Forward Purchase Agreements — reared and grown by vetted '
            'FPC partners on the ground.',
        ctaLabel: 'Next',
      ),
      OnboardingItemModel(
        imageAsset: 'assets/images/onboarding_farmstead.jpg',
        title: 'Track your trade, start to sale',
        subtitle:
            'Follow your birds, crop or livestock from procurement through to '
            'final sale with verified milestone updates from your FPC.',
        ctaLabel: 'Next',
      ),
      OnboardingItemModel(
        imageAsset: 'assets/images/onboarding_wheat_field.jpg',
        title: 'Get paid when the trade closes',
        subtitle:
            'When your FPC completes the sale, net proceeds are credited '
            'straight to your wallet and the contract ends.',
        ctaLabel: 'Get Started',
      ),
    ];
  }
}