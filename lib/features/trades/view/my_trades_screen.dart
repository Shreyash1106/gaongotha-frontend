import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/extensions/context_extension.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../controller/trades_controller.dart';
import '../../../../utils/widgets/app_network_image.dart';

import 'package:get_storage/get_storage.dart';

class MyTradesScreen extends StatelessWidget {
  const MyTradesScreen({super.key});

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
              onPressed: () {
                if (AppRouter.canPop()) {
                  AppRouter.pop();
                } else {
                  AppRouter.go(AppRoutes.fpcDashboard);
                }
              },
            ),
            title: GestureDetector(
              onDoubleTap: () {
                final storage = GetStorage();
                final diag = storage.read('debug_diagnostics') ?? 'No diagnostics yet.';
                final errs = storage.read('debug_load_errors') ?? 'No errors logged.';
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text("Debug Diagnostics"),
                    content: SingleChildScrollView(
                      child: SelectableText("DIAGNOSTICS:\n$diag\n\nERRORS:\n$errs"),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text("Close"),
                      ),
                    ],
                  ),
                );
              },
              child: Text(
                context.l10n.myContracts,
                style: const TextStyle(color: Color(0xFF111827), fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            centerTitle: true,
          ),
          body: Column(
            children: [
              _buildFilterTabs(context, controller),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    await controller.fetchBookedTrades();
                    await controller.fetchSavedTrades();
                  },
                  child: Obx(() {
                    final contracts = controller.filteredMyContracts;
                    if (contracts.isEmpty) {
                      return SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Container(
                          height: 300,
                          alignment: Alignment.center,
                          child: Text(context.l10n.noContractsInTab),
                        ),
                      );
                    }
                    return ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount: contracts.length,
                      itemBuilder: (context, index) {
                        return _buildContractCard(context, contracts[index], controller);
                      },
                    );
                  }),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterTabs(BuildContext context, TradesController controller) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Obx(() {
        final activeCount = controller.myContracts.where((c) => !c.isCompleted).length;
        final completedCount = controller.myContracts.where((c) => c.isCompleted).length;
        final savedCount = controller.savedTradeIds.length;

        final activeLabel = '${context.l10n.active} ($activeCount)';
        final completedLabel = '${context.l10n.completed} ($completedCount)';
        final savedLabel = '${context.l10n.saved} ($savedCount)';
        final allLabel = context.l10n.all;

        final tabs = [activeLabel, completedLabel, savedLabel, allLabel];
        return Row(
          children: tabs.map((tab) {
            final isSelected = controller.selectedMyTradesTab.value == tab ||
                (controller.selectedMyTradesTab.value.contains(context.l10n.active) && tab.contains(context.l10n.active)) ||
                (controller.selectedMyTradesTab.value.contains('Active') && tab.contains(context.l10n.active)) ||
                (controller.selectedMyTradesTab.value.contains(context.l10n.completed) && tab.contains(context.l10n.completed)) ||
                (controller.selectedMyTradesTab.value.contains('Completed') && tab.contains(context.l10n.completed)) ||
                (controller.selectedMyTradesTab.value.contains(context.l10n.saved) && tab.contains(context.l10n.saved)) ||
                (controller.selectedMyTradesTab.value.contains('Saved') && tab.contains(context.l10n.saved)) ||
                (controller.selectedMyTradesTab.value == context.l10n.all && tab == context.l10n.all) ||
                (controller.selectedMyTradesTab.value == 'All' && tab == context.l10n.all);
            final flexVal = tab.contains(context.l10n.completed) || tab.contains('Completed')
                ? 4
                : (tab.contains(context.l10n.active) || tab.contains('Active')
                    ? 3
                    : (tab.contains(context.l10n.saved) || tab.contains('Saved') ? 3 : 2));
            return Expanded(
              flex: flexVal,
              child: GestureDetector(
                onTap: () => controller.selectMyTradesTab(tab),
                child: Container(
                  height: 40,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF10B981) : const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(24),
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

  Widget _buildContractCard(BuildContext context, BuyerContractItem contract, TradesController controller) {
    Color badgeBg;
    Color badgeText;
    if (contract.statusBadge.contains('Growing') ||
        contract.statusBadge.contains('Active') ||
        contract.statusBadge.contains('सक्रिय') ||
        contract.statusBadge.contains('सक्रिय')) {
      badgeBg = const Color(0xFFFEF3C7);
      badgeText = const Color(0xFFD97706);
    } else {
      badgeBg = const Color(0xFFD1FAE5);
      badgeText = const Color(0xFF065F46);
    }

    return GestureDetector(
      onTap: () {
        final matchedTrade = controller.allTrades.firstWhereOrNull((t) => t.id == contract.id);
        AppRouter.push(
          AppRoutes.tradeDetail,
          extra: {
            'contract': contract,
            'isBooked': true,
            if (matchedTrade != null) 'apiTrade': matchedTrade,
          },
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top colored status bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: contract.isCompleted ? const Color(0xFFECFDF5) : const Color(0xFFFFFBEB),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      contract.statusBadge,
                      style: TextStyle(color: badgeText, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios, color: Color(0xFF9CA3AF), size: 14),
                ],
              ),
            ),
            // Details
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (contract.coverImage != null && contract.coverImage!.isNotEmpty && contract.coverImage != 'null') ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AppNetworkImage(
                        url: contract.coverImage!,
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Text(
                    '${contract.title} — ${contract.batchOrUnit}',
                    style: const TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, color: Color(0xFF6B7280), size: 14),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          contract.location,
                          style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        flex: 4,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.l10n.inputAdvance.toUpperCase(), style: const TextStyle(color: Color(0xFF6B7280), fontSize: 10, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 2),
                            Text('₹${contract.inputAdvancePaid.toInt()}', style: const TextStyle(color: Color(0xFF111827), fontSize: 15, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.l10n.marketPriceRef.toUpperCase(), style: const TextStyle(color: Color(0xFF6B7280), fontSize: 10, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 2),
                            Text('₹${contract.marketPriceRef.toInt()}', style: const TextStyle(color: Color(0xFF111827), fontSize: 15, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.l10n.duration.toUpperCase(), style: const TextStyle(color: Color(0xFF6B7280), fontSize: 10, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 2),
                            Text(contract.duration, style: const TextStyle(color: Color(0xFF111827), fontSize: 15, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
