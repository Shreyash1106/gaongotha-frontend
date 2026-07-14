import 'package:flutter/foundation.dart';

/// Immutable data model representing a single onboarding page.
@immutable
class OnboardingItemModel {
  const OnboardingItemModel({
    required this.imageAsset,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
  });

  /// Background image path — must be declared under `flutter/assets` in pubspec.yaml.
  final String imageAsset;
  final String title;
  final String subtitle;
  final String ctaLabel;
}