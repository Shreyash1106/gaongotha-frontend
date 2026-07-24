import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../../../utils/widgets/exit_confirmation_wrapper.dart';
import '../../../../utils/widgets/app_network_image.dart';
import '../../profile/controller/profile_controller.dart';
import '../controller/fpc_dashboard_controller.dart';
import '../../../../utils/widgets/loader/dashboard_card_shimmer.dart';
import '../../trades/controller/trades_controller.dart';

class FpcDashboardScreen extends StatelessWidget {
  const FpcDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FpcDashboardController>(
      init: FpcDashboardController(),
      builder: (controller) {
        return ExitConfirmationWrapper(
          child: Scaffold(
            backgroundColor: const Color(0xFFF6F8FA),
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                Obx(() => _buildMetricsBar(controller)),
                _buildFilterTabs(controller),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async => await controller.refreshData(),
                    child: Obx(() {
                      final tradesCtrl = Get.isRegistered<TradesController>()
                          ? Get.find<TradesController>()
                          : null;
                      if (tradesCtrl != null && tradesCtrl.isLoadingTrades.value) {
                        return const DashboardCardShimmer();
                      }
                      final deals = controller.filteredDeals;
                      if (deals.isEmpty) {
                        return _buildProfessionalEmptyState(context, controller.selectedTab.value);
                      }
                      return ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        itemCount: deals.length,
                        itemBuilder: (context, index) {
                          return _buildDealCard(context, deals[index]);
                        },
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ));
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GetBuilder<ProfileController>(
            init: Get.find<ProfileController>(),
            id: ProfileController.profileHeaderId,
            builder: (profileCtrl) {
              final storedName = GetStorage().read('user_name');
              final name = (profileCtrl.userName.isNotEmpty && profileCtrl.userName != '--')
                  ? profileCtrl.userName
                  : (storedName != null && storedName.toString().trim().isNotEmpty)
                      ? storedName.toString().trim()
                      : 'Member';
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Logged in as',
                    style: TextStyle(color: Color(0xFF6B7280), fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    name,
                    style: const TextStyle(color: Color(0xFF111827), fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              );
            },
          ),
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: () => AppRouter.push(AppRoutes.createTrade),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Trade', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  elevation: 0,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.notifications_none_outlined, color: Color(0xFF1F2937), size: 22),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsBar(FpcDashboardController controller) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildMetricItem('${controller.activeDealsCount.value}', 'Active deals'),
          Container(height: 32, width: 1, color: const Color(0xFFE5E7EB)),
          _buildMetricItem('${controller.farmerPartnersCount.value}', 'Farmer partners'),
          Container(height: 32, width: 1, color: const Color(0xFFE5E7EB)),
          _buildMetricItem('★${controller.avgRating.value}', 'Avg rating'),
        ],
      ),
    );
  }

  Widget _buildMetricItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(color: Color(0xFF111827), fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildFilterTabs(FpcDashboardController controller) {
    final tabs = ['Active', 'Awaiting action', 'Completed'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Obx(() {
        return Row(
          children: tabs.map((tab) {
            final isSelected = controller.selectedTab.value == tab;
            final flexVal = tab == 'Awaiting action' ? 4 : (tab == 'Completed' ? 3 : 2);
            return Expanded(
              flex: flexVal,
              child: GestureDetector(
                onTap: () => controller.selectTab(tab),
                child: Container(
                  height: 40,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF10B981) : Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF10B981) : const Color(0xFFE5E7EB),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        tab,
                        maxLines: 1,
                        style: TextStyle(
                          color: isSelected ? Colors.white : const Color(0xFF4B5563),
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      }),
    );
  }

  Widget _buildDealCard(BuildContext context, FpcBatchDeal deal) {
    Color badgeColor;
    Color badgeTextColor;
    if (deal.status == 'Growing') {
      badgeColor = const Color(0xFFFEF3C7);
      badgeTextColor = const Color(0xFFD97706);
    } else if (deal.status == 'Open for booking') {
      badgeColor = const Color(0xFFD1FAE5);
      badgeTextColor = const Color(0xFF065F46);
    } else {
      badgeColor = const Color(0xFFE5E7EB);
      badgeTextColor = const Color(0xFF374151);
    }

    return GestureDetector(
      onTap: () {
        if (deal.rawTradeModel != null) {
          AppRouter.push(AppRoutes.tradeDetail, extra: deal.rawTradeModel);
        } else {
          AppRouter.push(AppRoutes.manageTradeDeal);
        }
      },
      child: Container(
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
          if (deal.coverImage != null && deal.coverImage!.isNotEmpty && deal.coverImage != 'null') ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AppNetworkImage(
                url: deal.coverImage!.startsWith('http')
                    ? deal.coverImage!
                    : "https://gaongotha-storage.s3.ap-south-1.amazonaws.com/${deal.coverImage}",
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${deal.title} — ${deal.batchNumber}',
                  style: const TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  deal.status,
                  style: TextStyle(color: badgeTextColor, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'INPUT ADVANCE',
                      style: TextStyle(color: Color(0xFF6B7280), fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '₹${(deal.inputAdvance ?? deal.rawTradeModel?.inputAdvance ?? 0).toInt()}',
                      style: const TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'MARKET PRICE (EST.)',
                      style: TextStyle(color: Color(0xFF6B7280), fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '₹${(deal.estimatedMarketPrice ?? deal.rawTradeModel?.estimatedMarketPrice ?? 0).toInt()}',
                      style: const TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.person_outline, size: 16, color: Color(0xFF4B5563)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Farmer partner: ${deal.farmerPartnerName ?? deal.rawTradeModel?.farmerName ?? "Assigned Partner"}',
                        style: const TextStyle(color: Color(0xFF374151), fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                if ((deal.buyerName != null && deal.buyerName!.trim().isNotEmpty) ||
                    (deal.rawTradeModel?.buyerName != null && deal.rawTradeModel!.buyerName!.trim().isNotEmpty)) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.shopping_bag_outlined, size: 16, color: Color(0xFF059669)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Booked by: ${deal.buyerName ?? deal.rawTradeModel?.buyerName}',
                          style: const TextStyle(color: Color(0xFF065F46), fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (deal.status == 'Sold - Settled')
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => AppRouter.push(AppRoutes.manageTradeDeal, extra: deal),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  side: const BorderSide(color: Color(0xFFD1D5DB)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('View', style: TextStyle(color: Color(0xFF374151), fontWeight: FontWeight.w600)),
              ),
            )
          else if (deal.status == 'Open for booking')
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => AppRouter.push(AppRoutes.manageTradeDeal, extra: deal),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(color: Color(0xFFD1D5DB)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Manage', style: TextStyle(color: Color(0xFF374151), fontWeight: FontWeight.w600)),
                  ),
                ),
                if (_canPostUpdate(deal)) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => AppRouter.push(AppRoutes.postUpdate, extra: deal.rawTradeModel),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Post update', style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ],
            )
          else if (_canPostUpdate(deal))
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => AppRouter.push(AppRoutes.postUpdate, extra: deal.rawTradeModel),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Post update', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
        ],
      ),
    ),
    );
  }

  Widget _buildProfessionalEmptyState(BuildContext context, String currentTab) {
    String title = 'No Active Trades Found';
    String subtitle = 'You currently don\'t have any active trade deals. Start by adding a new trade or check back once contracts are initiated.';
    IconData icon = Icons.handshake_outlined;

    if (currentTab == 'Awaiting action') {
      title = 'No Trades Awaiting Action';
      subtitle = 'There are no trade deals currently awaiting booking or pending actions.';
      icon = Icons.pending_actions_outlined;
    } else if (currentTab == 'Completed') {
      title = 'No Completed Trades Yet';
      subtitle = 'Completed and settled trades will appear here once deals are finalized.';
      icon = Icons.check_circle_outline;
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(color: Color(0x0A000000), blurRadius: 15, offset: Offset(0, 6)),
            ],
            border: Border.all(color: const Color(0xFFF3F4F6)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: Color(0xFFD1FAE5),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 36, color: Color(0xFF10B981)),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF111827),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              if (currentTab == 'Active' || currentTab == 'Awaiting action')
                ElevatedButton.icon(
                  onPressed: () => AppRouter.push(AppRoutes.createTrade),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add New Trade', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    elevation: 0,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  bool _canPostUpdate(FpcBatchDeal deal) {
    final rawModel = deal.rawTradeModel;
    if (rawModel == null) return true;
    final storage = GetStorage();
    final currentUserId = storage.read('loggedInUserId')?.toString() ?? storage.read('id')?.toString() ?? '';
    final currentFpcId = storage.read('fpc_id')?.toString() ?? storage.read('fpcId')?.toString() ?? currentUserId;

    if (currentUserId.isEmpty) return false;

    final fId = rawModel.fpcId?.toString().trim();
    final farmId = rawModel.farmerId?.toString().trim();
    final cId = rawModel.createdBy?.toString().trim();

    final isFpcMatch = fId != null && fId.isNotEmpty && (fId == currentFpcId || fId == currentUserId);
    final isFarmerMatch = farmId != null && farmId.isNotEmpty && farmId == currentUserId;
    final isCreatorMatch = cId != null && cId.isNotEmpty && cId == currentUserId;

    if ((fId == null || fId.isEmpty) && (farmId == null || farmId.isEmpty) && (cId == null || cId.isEmpty)) {
      return true;
    }
    return isFpcMatch || isFarmerMatch || isCreatorMatch;
  }
}

