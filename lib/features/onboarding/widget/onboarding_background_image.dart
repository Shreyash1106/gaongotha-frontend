import 'package:flutter/material.dart';

/// Full-bleed background image with a top scrim so overlaid controls
/// (status bar, Skip pill) stay legible on any photo. Falls back to a
/// brand gradient if the asset is missing — never a red error box in prod.
class OnboardingBackgroundImage extends StatelessWidget {
  const OnboardingBackgroundImage({super.key, required this.imageAsset});

  final String imageAsset;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          imageAsset,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF16A34A), Color(0xFF0E7C39)],
              ),
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.black.withOpacity(0.28), Colors.transparent],
              stops: const [0.0, 0.25],
            ),
          ),
        ),
      ],
    );
  }
}