import 'package:flutter/material.dart';

/// Full-bleed background image with top scrim matching Goangota_Redesign 2.html (S1, S2, S3).
/// Renders custom agricultural illustration gradients/patterns so legacy MW logos never appear.
class OnboardingBackgroundImage extends StatelessWidget {
  const OnboardingBackgroundImage({super.key, required this.imageAsset});

  final String imageAsset;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        _buildIllustration(),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.black.withOpacity(0.35), Colors.transparent],
              stops: const [0.0, 0.28],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIllustration() {
    if (imageAsset.contains('aerial_farm')) {
      // S1: img-aerial (linear-gradient(135deg,#3f6212,#65a30d 45%,#84cc16 65%,#4d7c0f) + diagonal stripes)
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF3F6212),
              Color(0xFF65A30D),
              Color(0xFF84CC16),
              Color(0xFF4D7C0F),
            ],
            stops: [0.0, 0.45, 0.65, 1.0],
          ),
        ),
        child: CustomPaint(
          painter: _DiagonalStripesPainter(),
        ),
      );
    } else if (imageAsset.contains('farmstead')) {
      // S2: img-farmstead (sky over green field: linear-gradient(180deg,#7dd3fc 0%,#bae6fd 38%,#65a30d 38%,#3f6212 100%))
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF7DD3FC),
              Color(0xFFBAE6FD),
              Color(0xFF65A30D),
              Color(0xFF3F6212),
            ],
            stops: [0.0, 0.38, 0.38, 1.0],
          ),
        ),
      );
    } else if (imageAsset.contains('wheat_field')) {
      // S3: img-wheat (sky over golden wheat: linear-gradient(180deg,#7dd3fc 0%,#bae6fd 28%,#facc15 28%,#eab308 65%,#ca8a04 100%))
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF7DD3FC),
              Color(0xFFBAE6FD),
              Color(0xFFFACC15),
              Color(0xFFEAB308),
              Color(0xFFCA8A04),
            ],
            stops: [0.0, 0.28, 0.28, 0.65, 1.0],
          ),
        ),
      );
    }

    // Default fallback
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF16A34A), Color(0xFF0E7C39)],
        ),
      ),
    );
  }
}

class _DiagonalStripesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke;

    const spacing = 24.0;
    for (double i = -size.height; i < size.width + size.height; i += spacing) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i + size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}