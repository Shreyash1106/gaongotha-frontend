import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../controller/trades_controller.dart';

class ManageTradeDealScreen extends StatelessWidget {
  const ManageTradeDealScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TradesController>(
      init: TradesController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: const Color(0xFFF6F8FA),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF1F2937), size: 20),
              onPressed: () => AppRouter.pop(),
            ),
            title: const Text(
              '100 Broiler Birds — Batch #24',
              style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
          ),
          body: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailsSummaryCard(),
                    const SizedBox(height: 20),
                    _buildDealStatusSection(controller),
                    const SizedBox(height: 24),
                    _buildRecentUpdatesSection(controller),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, -4)),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () => AppRouter.push(AppRoutes.postUpdate),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text(
                      'Post an update',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailsSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          _buildInfoRow('Buyer', 'Arjun M.'),
          const SizedBox(height: 12),
          _buildInfoRow('Input advance received', '₹12,500'),
          const SizedBox(height: 12),
          _buildInfoRow('Farmer partner', 'Murugan Selvam'),
          const SizedBox(height: 12),
          _buildInfoRow('Farm location', 'Namakkal, TN'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
        ),
        Text(
          value,
          style: const TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildDealStatusSection(TradesController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Deal status',
          style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(controller.dealStatuses.length, (index) {
              final status = controller.dealStatuses[index];
              final isCompleted = index < controller.currentDealStatusIndex.value;
              final isActive = index == controller.currentDealStatusIndex.value;

              Color bgColor;
              Color textColor;
              if (isActive) {
                bgColor = const Color(0xFF10B981);
                textColor = Colors.white;
              } else if (isCompleted) {
                bgColor = const Color(0xFFD1FAE5);
                textColor = const Color(0xFF065F46);
              } else {
                bgColor = const Color(0xFFF3F4F6);
                textColor = const Color(0xFF9CA3AF);
              }

              return Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isCompleted) ...[
                      const Icon(Icons.check, color: Color(0xFF065F46), size: 14),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      status,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 13,
                        fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentUpdatesSection(TradesController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent updates posted',
          style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Obx(() {
          return ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.recentUpdates.length,
            itemBuilder: (context, index) {
              final update = controller.recentUpdates[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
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
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: const Color(0xFFD1FAE5),
                          child: Text(
                            update.authorInitials,
                            style: const TextStyle(color: Color(0xFF065F46), fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${update.authorName} - ${update.dayLabel} • ${update.updateType}',
                          style: const TextStyle(color: Color(0xFF111827), fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      update.caption,
                      style: const TextStyle(color: Color(0xFF4B5563), fontSize: 13, height: 1.4),
                    ),
                  ],
                ),
              );
            },
          );
        }),
      ],
    );
  }
}
