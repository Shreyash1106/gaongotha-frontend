import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mw_clothing_app/shared/theme/app_colors.dart';
import 'package:mw_clothing_app/features/admin_dashboard/controller/admin_dashboard_controller.dart';
import 'package:mw_clothing_app/features/admin_dashboard/model/admin_models.dart';
import 'package:mw_clothing_app/features/admin_dashboard/view/details/create_trade_admin_screen.dart';
import 'package:mw_clothing_app/utils/widgets/app_network_image.dart';

class TradeManagementTab extends StatefulWidget {
  final AdminDashboardController controller;

  const TradeManagementTab({super.key, required this.controller});

  @override
  State<TradeManagementTab> createState() => _TradeManagementTabState();
}

class _TradeManagementTabState extends State<TradeManagementTab> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.controller.fetchTrades();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: Column(
        children: [
          // Header / Search Bar & Filter
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (val) => widget.controller.tradeMgmtSearchQuery.value = val,
                      decoration: const InputDecoration(
                        hintText: 'Search trade by name or ID',
                        hintStyle: TextStyle(fontSize: 13, color: Colors.grey),
                        prefixIcon: Icon(Icons.search, size: 20, color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  height: 44,
                  width: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: const Icon(Icons.tune_outlined, color: GoangotaColors.text, size: 20),
                ),
              ],
            ),
          ),

          // List of Trades
          Expanded(
            child: Obx(() {
              final query = widget.controller.tradeMgmtSearchQuery.value.trim().toLowerCase();
              final list = widget.controller.tradesList.where((t) {
                return t.title.toLowerCase().contains(query) ||
                    t.fpcName.toLowerCase().contains(query) ||
                    t.batchOrSeason.toLowerCase().contains(query);
              }).toList();

              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final trade = list[index];
                  return _buildTradeCard(trade);
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateTradeAdminScreen()),
          );
        },
        backgroundColor: GoangotaColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Create Trade',
          style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildTradeCard(TradeManagementModel trade) {
    Color badgeBg = const Color(0xFFE8F5E9);
    Color badgeTextColor = const Color(0xFF2E7D32);
    String statusLabel = 'Running';

    if (trade.status == 'open') {
      badgeBg = const Color(0xFFE3F2FD);
      badgeTextColor = const Color(0xFF1565C0);
      statusLabel = 'Open';
    } else if (trade.status == 'completed') {
      badgeBg = Colors.grey.shade200;
      badgeTextColor = Colors.grey.shade800;
      statusLabel = 'Completed';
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
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AppNetworkImage(
              url: trade.imageUrl,
              width: 50,
              height: 50,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 50,
                height: 50,
                color: Colors.grey.shade100,
                child: const Icon(Icons.shopping_bag_outlined, color: GoangotaColors.primary, size: 26),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      trade.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: GoangotaColors.text,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: badgeTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  trade.batchOrSeason,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                Text(
                  'FPC: ${trade.fpcName}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 4),
                Text(
                  'Booked ${trade.bookedPercentage.toInt()}%',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: GoangotaColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
