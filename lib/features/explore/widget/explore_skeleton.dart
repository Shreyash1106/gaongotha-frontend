import 'package:flutter/material.dart';
import '../../../utils/widgets/loader/skeletons.dart';

/// Reusable skeleton shimmer tile for list items
class SkeletonBox extends StatelessWidget {
  final double width;
  final double height;
  final double radius;
  const SkeletonBox({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerSkeleton(
      width: width,
      height: height,
      radius: radius,
    );
  }
}

/// Skeleton for a trade card
class ExploreTradeCardSkeleton extends StatelessWidget {
  const ExploreTradeCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image placeholder
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: const SkeletonBox(height: 140, radius: 0),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonBox(height: 14, width: 200),
                const SizedBox(height: 8),
                const SkeletonBox(height: 11, width: 140),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    SkeletonBox(height: 16, width: 80),
                    SkeletonBox(height: 11, width: 50),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Skeleton for farmer / FPC list tile
class ExplorePeopleCardSkeleton extends StatelessWidget {
  const ExplorePeopleCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          const SkeletonBox(width: 46, height: 46, radius: 23),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonBox(height: 14, width: 160),
                const SizedBox(height: 6),
                const SkeletonBox(height: 11, width: 120),
                const SizedBox(height: 8),
                Row(children: const [
                  SkeletonBox(height: 22, width: 60, radius: 20),
                  SizedBox(width: 8),
                  SkeletonBox(height: 22, width: 60, radius: 20),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
