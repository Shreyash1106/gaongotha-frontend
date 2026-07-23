import 'package:flutter/material.dart';
import 'skeletons.dart';

class DashboardCardShimmer extends StatelessWidget {
  const DashboardCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: 2,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, 4)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cover image skeleton
              const ShimmerSkeleton(
                height: 140,
                width: double.infinity,
                radius: 12,
              ),
              const SizedBox(height: 14),
              
              // Title skeleton
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  ShimmerSkeleton(
                    height: 20,
                    width: 180,
                    radius: 4,
                  ),
                  ShimmerSkeleton(
                    height: 20,
                    width: 60,
                    radius: 12,
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Subtitle/Executed info skeleton
              const ShimmerSkeleton(
                height: 14,
                width: double.infinity,
                radius: 3,
              ),
              const SizedBox(height: 6),
              const ShimmerSkeleton(
                height: 14,
                width: 150,
                radius: 3,
              ),
              const SizedBox(height: 16),

              // Day info skeleton
              const ShimmerSkeleton(
                height: 14,
                width: 220,
                radius: 3,
              ),
              const SizedBox(height: 8),

              // Progress bar skeleton
              const ShimmerSkeleton(
                height: 6,
                width: double.infinity,
                radius: 3,
              ),
              const SizedBox(height: 16),

              // Button skeleton
              const ShimmerSkeleton(
                height: 40,
                width: double.infinity,
                radius: 12,
              ),
            ],
          ),
        );
      },
    );
  }
}
