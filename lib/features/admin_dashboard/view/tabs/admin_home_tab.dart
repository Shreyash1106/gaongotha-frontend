import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:mw_clothing_app/shared/theme/app_colors.dart';
import 'package:mw_clothing_app/features/admin_dashboard/controller/admin_dashboard_controller.dart';
import 'package:mw_clothing_app/features/admin_dashboard/model/admin_models.dart';
import 'package:mw_clothing_app/utils/widgets/loader/skeletons.dart';

class AdminHomeTab extends StatelessWidget {
  final AdminDashboardController controller;
  final Function(int) onNavigateTab;

  const AdminHomeTab({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  String get _adminName {
    final name = (GetStorage().read('user_name') ?? GetStorage().read('name') ?? '').toString().trim();
    if (name.isNotEmpty) return name;
    return 'Admin';
  }

  String get _formattedCurrentDate {
    return DateFormat('d MMMM yyyy').format(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: GoangotaColors.primary,
      onRefresh: () async {
        controller.refreshCurrentTab();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Greeting
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Hello, $_adminName ',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: GoangotaColors.text,
                        ),
                      ),
                      const Text('👋', style: TextStyle(fontSize: 18)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formattedCurrentDate,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: () {
                  onNavigateTab(9); // Navigate to Send Notification
                },
                icon: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.notifications_none, color: GoangotaColors.text),
                    ),
                    Positioned(
                      right: 4,
                      top: 4,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Stats Grid Row 1: Pending Farmers & Pending FPC
          Obx(() => Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  title: 'Pending Farmers',
                  value: controller.pendingFarmersCount.value.toString().padLeft(2, '0'),
                  valueColor: const Color(0xFFE53935),
                  bgColor: const Color(0xFFFFEBEE),
                  onTap: () => onNavigateTab(1),
                  isLoading: controller.isLoadingStats.value,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricCard(
                  title: 'Pending FPC',
                  value: controller.pendingFpcCount.value.toString().padLeft(2, '0'),
                  valueColor: const Color(0xFF1E88E5),
                  bgColor: const Color(0xFFE3F2FD),
                  onTap: () => onNavigateTab(1),
                  isLoading: controller.isLoadingStats.value,
                ),
              ),
            ],
          )),
          const SizedBox(height: 12),

          // Stats Grid Row 2: Running Trades & Marketplace Orders
          Obx(() => Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  title: 'Running Trades',
                  value: controller.runningTradesCount.value.toString(),
                  valueColor: const Color(0xFF2E7D32),
                  bgColor: const Color(0xFFE8F5E9),
                  onTap: () => onNavigateTab(4),
                  isLoading: controller.isLoadingStats.value,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricCard(
                  title: 'Marketplace Orders',
                  value: controller.marketplaceOrdersCount.value.toString(),
                  valueColor: const Color(0xFFE65100),
                  bgColor: const Color(0xFFFFF3E0),
                  onTap: () => onNavigateTab(6),
                  isLoading: controller.isLoadingStats.value,
                ),
              ),
            ],
          )),
          const SizedBox(height: 24),

          // Recent Activities Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Activities',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: GoangotaColors.text,
                ),
              ),
              GestureDetector(
                onTap: () => onNavigateTab(11),
                child: const Text(
                  'View All',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: GoangotaColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Recent Activities List
          Obx(() {
            if (controller.recentActivities.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Center(
                  child: Text(
                    'No recent activities yet',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ),
              );
            }
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.recentActivities.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final act = controller.recentActivities[index];
                return _buildActivityCard(act);
              },
            );
          }),
          const SizedBox(height: 20),
        ],
      ),
    ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required Color valueColor,
    required Color bgColor,
    double fontSize = 24,
    VoidCallback? onTap,
    bool isLoading = false,
  }) {
    return InkWell(
      onTap: isLoading ? null : onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            isLoading
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: ShimmerSkeleton(
                      width: 50,
                      height: fontSize - 4,
                      radius: 4,
                    ),
                  )
                : Text(
                    value,
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w800,
                      color: valueColor,
                    ),
                  ),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityCard(RecentActivityModel activity) {
    IconData iconData = Icons.info_outline;
    Color iconBg = Colors.grey.shade100;
    Color iconColor = Colors.grey.shade700;

    if (activity.iconType == 'farmer_approved') {
      iconData = Icons.person_add_alt_1;
      iconBg = const Color(0xFFE8F5E9);
      iconColor = const Color(0xFF2E7D32);
    } else if (activity.iconType == 'fpc_rejected') {
      iconData = Icons.business_center_outlined;
      iconBg = const Color(0xFFFFEBEE);
      iconColor = const Color(0xFFC62828);
    } else if (activity.iconType == 'trade_created') {
      iconData = Icons.storefront_outlined;
      iconBg = const Color(0xFFE3F2FD);
      iconColor = const Color(0xFF1565C0);
    } else if (activity.iconType == 'order_delivered') {
      iconData = Icons.local_shipping_outlined;
      iconBg = const Color(0xFFFFF3E0);
      iconColor = const Color(0xFFEF6C00);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(iconData, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: GoangotaColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  activity.subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Text(
            activity.timeText,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}
