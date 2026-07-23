import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mw_clothing_app/shared/theme/app_colors.dart';
import 'package:mw_clothing_app/features/admin_dashboard/controller/admin_dashboard_controller.dart';
import 'package:mw_clothing_app/features/admin_dashboard/model/admin_models.dart';
import 'package:mw_clothing_app/features/admin_dashboard/view/details/create_trade_admin_screen.dart';
import 'package:mw_clothing_app/features/trades/view/trade_detail_screen.dart';
import 'package:mw_clothing_app/features/trades/model/trade_model.dart';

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

          // Filter Chips
          Obx(() {
            final filter = widget.controller.tradeMgmtStatusFilter.value;
            final trades = widget.controller.tradesList;
            
            final allCount = trades.length;
            final runningCount = trades.where((t) => t.status == 'running' || t.status == 'growing').length;
            final openCount = trades.where((t) => t.status == 'open').length;
            final completedCount = trades.where((t) => t.status == 'completed' || t.status == 'closed').length;

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  _buildFilterChip('All ($allCount)', 'all', filter),
                  const SizedBox(width: 8),
                  _buildFilterChip('Running ($runningCount)', 'running', filter),
                  const SizedBox(width: 8),
                  _buildFilterChip('Open ($openCount)', 'open', filter),
                  const SizedBox(width: 8),
                  _buildFilterChip('Completed ($completedCount)', 'completed', filter),
                ],
              ),
            );
          }),
          const SizedBox(height: 12),

          // List of Trades
          Expanded(
            child: Obx(() {
              final query = widget.controller.tradeMgmtSearchQuery.value.trim().toLowerCase();
              final statusFilter = widget.controller.tradeMgmtStatusFilter.value;
              
              var list = widget.controller.tradesList.toList();

              // Status Filter
              if (statusFilter != 'all') {
                if (statusFilter == 'running') {
                  list = list.where((t) => t.status == 'running' || t.status == 'growing').toList();
                } else if (statusFilter == 'completed') {
                  list = list.where((t) => t.status == 'completed' || t.status == 'closed').toList();
                } else {
                  list = list.where((t) => t.status == statusFilter).toList();
                }
              }

              // Search Query Filter
              if (query.isNotEmpty) {
                list = list.where((t) {
                  return t.title.toLowerCase().contains(query) ||
                      t.fpcName.toLowerCase().contains(query) ||
                      t.batchOrSeason.toLowerCase().contains(query);
                }).toList();
              }

              if (list.isEmpty) {
                return RefreshIndicator(
                  color: GoangotaColors.primary,
                  onRefresh: () async {
                    widget.controller.fetchTrades();
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height * 0.5,
                      child: Center(
                        child: Text(
                          'No trades found',
                          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                        ),
                      ),
                    ),
                  ),
                );
              }

              return RefreshIndicator(
                color: GoangotaColors.primary,
                onRefresh: () async {
                  widget.controller.fetchTrades();
                },
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final trade = list[index];
                    return _buildTradeCard(trade);
                  },
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateTradeAdminScreen()),
          );
          widget.controller.fetchTrades();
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

  Widget _buildFilterChip(String label, String value, String currentFilter) {
    final isSelected = currentFilter == value;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.grey.shade700,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          fontSize: 12,
        ),
      ),
      selected: isSelected,
      selectedColor: GoangotaColors.primary,
      backgroundColor: Colors.white,
      side: BorderSide(color: isSelected ? GoangotaColors.primary : Colors.grey.shade300),
      onSelected: (_) => widget.controller.tradeMgmtStatusFilter.value = value,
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
    } else if (trade.status == 'completed' || trade.status == 'closed') {
      badgeBg = Colors.grey.shade200;
      badgeTextColor = Colors.grey.shade800;
      statusLabel = 'Completed';
    } else if (trade.status == 'running' || trade.status == 'growing') {
      badgeBg = const Color(0xFFE8F5E9);
      badgeTextColor = const Color(0xFF2E7D32);
      statusLabel = 'Running';
    }

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TradeDetailScreen(
              apiTrade: TradeModel.fromJson({
                'id': trade.id,
                'trade_code': trade.batchOrSeason,
                'title': trade.title,
                'description': trade.title,
                'production_type': trade.category,
                'estimated_market_price': double.tryParse(trade.price.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0,
                'unit': trade.quantity.contains(' ') ? trade.quantity.split(' ').last : 'kg',
                'quantity': double.tryParse(trade.quantity.split(' ').first) ?? 0,
                'location': trade.location,
                'lot_identifier': trade.batchOrSeason,
                'trade_status': trade.status.toUpperCase(),
                'fpc_name': trade.fpcName,
                'booking_percentage': trade.bookedPercentage,
                'cover_image': trade.imageUrl,
                'is_active': true,
              }),
            ),
          ),
        );
        widget.controller.fetchTrades();
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.shopping_bag_outlined, color: GoangotaColors.primary, size: 26),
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
      ),
    );
  }
}
