import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../core/extensions/context_extension.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../../../utils/widgets/exit_confirmation_wrapper.dart';
import '../../../../utils/widgets/app_network_image.dart';
import '../../profile/controller/profile_controller.dart';
import '../controller/farmer_partner_dashboard_controller.dart';
import '../../../../utils/widgets/loader/dashboard_card_shimmer.dart';
import '../../trades/controller/trades_controller.dart';
import '../../trades/model/trade_model.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';

class FarmerPartnerDashboardScreen extends StatelessWidget {
  const FarmerPartnerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FarmerPartnerDashboardController>(
      init: FarmerPartnerDashboardController(),
      builder: (controller) {
        return ExitConfirmationWrapper(
          child: Scaffold(
            backgroundColor: const Color(0xFFF6F8FA),
            body: SafeArea(
              child: Column(
                children: [
                  _buildHeader(context),
                  Obx(() => _buildMetricsBar(context, controller)),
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
                        final batches = controller.filteredBatches;
                        if (batches.isEmpty) {
                          return _buildProfessionalEmptyState(context, controller.selectedTab.value);
                        }
                        return ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          itemCount: batches.length,
                          itemBuilder: (context, index) {
                            return _buildBatchCard(context, batches[index]);
                          },
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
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
                  Text(
                    context.l10n.loggedInAs,
                    style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12, fontWeight: FontWeight.w500),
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
    );
  }

  Widget _buildMetricsBar(BuildContext context, FarmerPartnerDashboardController controller) {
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
          _buildMetricItem('${controller.activeBatchesCount.value}', context.l10n.activeBatch),
          Container(height: 32, width: 1, color: const Color(0xFFE5E7EB)),
          _buildMetricItem('${controller.completedBatchesCount.value}', context.l10n.completed),
          Container(height: 32, width: 1, color: const Color(0xFFE5E7EB)),
          _buildMetricItem('★${controller.avgRating.value}', context.l10n.avgRating),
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

  Widget _buildFilterTabs(FarmerPartnerDashboardController controller) {
    return Builder(builder: (context) {
    final tabs = [context.l10n.active, context.l10n.completed];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Obx(() {
        return Row(
          children: tabs.map((tab) {
            final isSelected = controller.selectedTab.value == tab;
            return Expanded(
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
    });
  }

  Widget _buildBatchCard(BuildContext context, FarmerPartnerBatch batch) {
    return GestureDetector(
      onTap: () {
        if (batch.rawTradeModel != null) {
          AppRouter.push(AppRoutes.tradeDetail, extra: batch.rawTradeModel);
        } else {
          AppRouter.push(AppRoutes.manageTradeDeal, extra: batch);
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
            if (batch.coverImage != null && batch.coverImage!.isNotEmpty && batch.coverImage != 'null') ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AppNetworkImage(
                  url: batch.coverImage!.startsWith('http')
                      ? batch.coverImage!
                      : "https://gaongotha-storage.s3.ap-south-1.amazonaws.com/${batch.coverImage}",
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
                    '${batch.title} — ${batch.batchNumber}',
                    style: const TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    batch.status,
                    style: const TextStyle(color: Color(0xFFD97706), fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${batch.farmLocation} - Executed for ${batch.fpcName}',
              style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13),
            ),
            const SizedBox(height: 12),
            Text(
              'Day ${batch.currentDay} of ${batch.totalDays}  (${batch.daysRemaining} days remaining)',
              style: const TextStyle(color: Color(0xFF374151), fontSize: 13, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: batch.currentDay / batch.totalDays,
              backgroundColor: const Color(0xFFE5E7EB),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF16A34A)),
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => AppRouter.push(AppRoutes.manageTradeDeal, extra: batch),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Manage', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w600)),
                  ),
                ),
                if (_canPostUpdate(batch.rawTradeModel)) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => AppRouter.push(AppRoutes.postUpdate, extra: batch.rawTradeModel),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Post update', style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfessionalEmptyState(BuildContext context, String currentTab) {
    final String title = currentTab == context.l10n.completed
        ? 'No Completed Batches Yet'
        : context.l10n.noActiveBatchesAssigned;
    final String subtitle = currentTab == context.l10n.completed
        ? 'Completed and harvested batches will appear here once finalized.'
        : context.l10n.noActiveBatchesDesc;
    final IconData icon = currentTab == context.l10n.completed
        ? Icons.check_circle_outline
        : Icons.agriculture_outlined;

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
            ],
          ),
        ),
      ),
    );
  }

  bool _canPostUpdate(TradeModel? trade) {
    if (trade == null) return true;
    final storage = GetStorage();
    final currentUserId = storage.read(LocalStorageKeyStrings.loggedInUserId)?.toString() ??
        storage.read('logged_in_user_id')?.toString() ??
        storage.read('id')?.toString() ?? '';
    final farmerId = storage.read('farmer_id')?.toString() ??
        storage.read('farmerId')?.toString() ?? currentUserId;
    final currentFpcId = storage.read('fpc_id')?.toString() ??
        storage.read('fpcId')?.toString() ?? currentUserId;

    final fId = trade.fpcId?.toString().trim();
    final farmId = trade.farmerId?.toString().trim();
    final cId = trade.createdBy?.toString().trim();

    if ((fId == null || fId.isEmpty) && (farmId == null || farmId.isEmpty) && (cId == null || cId.isEmpty)) {
      return true;
    }

    final isFpcMatch = fId != null && fId.isNotEmpty && (fId == currentFpcId || fId == currentUserId);
    final isFarmerMatch = farmId != null && farmId.isNotEmpty && (farmId == farmerId || farmId == currentUserId);
    final isCreatorMatch = cId != null && cId.isNotEmpty && cId == currentUserId;

    return isFpcMatch || isFarmerMatch || isCreatorMatch;
  }
}
