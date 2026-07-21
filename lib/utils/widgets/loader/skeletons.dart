import 'dart:ui';
import 'package:flutter/material.dart';
import '../app_network_image.dart';


enum SkeletonStyle { shimmer, pulse, wave }

/// 1. Shimmer Skeleton: Left-to-right shining animation
class ShimmerSkeleton extends StatefulWidget {
  final double width;
  final double height;
  final double radius;
  final Color? baseColor;
  final Color? highlightColor;

  const ShimmerSkeleton({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.radius = 8,
    this.baseColor,
    this.highlightColor,
  });

  @override
  State<ShimmerSkeleton> createState() => _ShimmerSkeletonState();
}

class _ShimmerSkeletonState extends State<ShimmerSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = widget.baseColor ?? const Color(0xFFE5E7EB);
    final highlight = widget.highlightColor ?? const Color(0xFFF3F4F6);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(-2.0 + _controller.value * 4.0, -0.3),
              end: Alignment(0.0 + _controller.value * 4.0, 0.3),
              colors: [base, highlight, base],
              stops: const [0.35, 0.5, 0.65],
            ),
          ),
        );
      },
    );
  }
}

/// 2. Pulse Skeleton: Smooth opacity fade in/fade out
class PulseSkeleton extends StatefulWidget {
  final double width;
  final double height;
  final double radius;
  final Color? color;

  const PulseSkeleton({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.radius = 8,
    this.color,
  });

  @override
  State<PulseSkeleton> createState() => _PulseSkeletonState();
}

class _PulseSkeletonState extends State<PulseSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = widget.color ?? const Color(0xFFE5E7EB);
    return FadeTransition(
      opacity: _animation,
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}

/// 3. Wave Skeleton: Rotational diagonal sweep wave animation
class WaveSkeleton extends StatefulWidget {
  final double width;
  final double height;
  final double radius;
  final Color? baseColor;
  final Color? waveColor;

  const WaveSkeleton({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.radius = 8,
    this.baseColor,
    this.waveColor,
  });

  @override
  State<WaveSkeleton> createState() => _WaveSkeletonState();
}

class _WaveSkeletonState extends State<WaveSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = widget.baseColor ?? const Color(0xFFE2E8F0);
    final wave = widget.waveColor ?? const Color(0xFFCBD5E1);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(-3.0 + _controller.value * 6.0, -1.0),
              end: Alignment(-1.0 + _controller.value * 6.0, 1.0),
              colors: [base, wave, base],
              stops: const [0.25, 0.5, 0.75],
            ),
          ),
        );
      },
    );
  }
}

/// General reusable placeholder based on animation style
class SkeletonPlaceholder extends StatelessWidget {
  final double width;
  final double height;
  final double radius;
  final SkeletonStyle style;

  const SkeletonPlaceholder({
    super.key,
    required this.width,
    required this.height,
    this.radius = 8,
    this.style = SkeletonStyle.shimmer,
  });

  @override
  Widget build(BuildContext context) {
    switch (style) {
      case SkeletonStyle.pulse:
        return PulseSkeleton(width: width, height: height, radius: radius);
      case SkeletonStyle.wave:
        return WaveSkeleton(width: width, height: height, radius: radius);
      case SkeletonStyle.shimmer:
      default:
        return ShimmerSkeleton(width: width, height: height, radius: radius);
    }
  }
}

/// 4. Wireframe Layouts combining multiple placeholders
class WireframeSkeleton {
  /// Profile Card Wireframe
  static Widget profile({SkeletonStyle style = SkeletonStyle.shimmer}) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          SkeletonPlaceholder(width: 80, height: 80, radius: 40, style: style),
          const SizedBox(height: 16),
          SkeletonPlaceholder(width: 150, height: 18, radius: 4, style: style),
          const SizedBox(height: 8),
          SkeletonPlaceholder(width: 220, height: 14, radius: 4, style: style),
        ],
      ),
    );
  }

  /// Standard List Tile Wireframe
  static Widget listTile({SkeletonStyle style = SkeletonStyle.shimmer}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      child: Row(
        children: [
          SkeletonPlaceholder(width: 50, height: 50, radius: 25, style: style),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonPlaceholder(width: 140, height: 14, radius: 4, style: style),
                const SizedBox(height: 8),
                SkeletonPlaceholder(width: 200, height: 10, radius: 4, style: style),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Card Layout Wireframe (e.g. Products / Trades)
  static Widget card({SkeletonStyle style = SkeletonStyle.shimmer}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonPlaceholder(width: double.infinity, height: 150, radius: 16, style: style),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonPlaceholder(width: 180, height: 16, radius: 4, style: style),
                const SizedBox(height: 10),
                SkeletonPlaceholder(width: 120, height: 12, radius: 4, style: style),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SkeletonPlaceholder(width: 70, height: 14, radius: 4, style: style),
                    SkeletonPlaceholder(width: 50, height: 14, radius: 4, style: style),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Dashboard Layout Wireframe
  static Widget dashboard({SkeletonStyle style = SkeletonStyle.shimmer}) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonPlaceholder(width: 120, height: 24, radius: 4, style: style),
              SkeletonPlaceholder(width: 40, height: 40, radius: 20, style: style),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: SkeletonPlaceholder(width: double.infinity, height: 100, radius: 12, style: style)),
              const SizedBox(width: 16),
              Expanded(child: SkeletonPlaceholder(width: double.infinity, height: 100, radius: 12, style: style)),
            ],
          ),
          const SizedBox(height: 24),
          SkeletonPlaceholder(width: 200, height: 16, radius: 4, style: style),
          const SizedBox(height: 12),
          SkeletonPlaceholder(width: double.infinity, height: 120, radius: 12, style: style),
        ],
      ),
    );
  }

  /// Form Page Wireframe
  static Widget form({SkeletonStyle style = SkeletonStyle.shimmer}) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonPlaceholder(width: 100, height: 14, radius: 4, style: style),
          const SizedBox(height: 8),
          SkeletonPlaceholder(width: double.infinity, height: 45, radius: 8, style: style),
          const SizedBox(height: 20),
          SkeletonPlaceholder(width: 80, height: 14, radius: 4, style: style),
          const SizedBox(height: 8),
          SkeletonPlaceholder(width: double.infinity, height: 45, radius: 8, style: style),
          const SizedBox(height: 20),
          SkeletonPlaceholder(width: 120, height: 14, radius: 4, style: style),
          const SizedBox(height: 8),
          SkeletonPlaceholder(width: double.infinity, height: 100, radius: 8, style: style),
          const SizedBox(height: 30),
          SkeletonPlaceholder(width: double.infinity, height: 48, radius: 12, style: style),
        ],
      ),
    );
  }
}

/// 5. Blur Placeholder: Renders a blurred preview container, then fades in the actual image.
class BlurPlaceholder extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double radius;

  const BlurPlaceholder({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: AppNetworkImage(
        url: imageUrl,
        fit: fit,
        width: width,
        height: height,
        useBlurPlaceholder: true,
      ),
    );
  }
}
