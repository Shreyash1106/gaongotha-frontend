import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../marketplace/controller/marketplace_controller.dart';
import '../../trades/controller/trades_controller.dart';

class BookingClosingSoonScreen extends StatelessWidget {
  const BookingClosingSoonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MarketplaceController>(
      init: MarketplaceController(),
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
              'Booking closing soon',
              style: TextStyle(color: Color(0xFF111827), fontSize: 17, fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
          ),
          body: Column(
            children: [
              _buildFilterTabs(controller),
              Expanded(
                child: Obx(() {
                  final trades = controller.closingSoonTrades;
                  if (trades.isEmpty) {
                    return const Center(child: Text('No trades closing soon in this filter.'));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: trades.length,
                    itemBuilder: (context, index) {
                      return _buildClosingCard(trades[index], controller);
                    },
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterTabs(MarketplaceController controller) {
    final filters = ['Within 7 days', '14 days', '30 days'];
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Obx(() {
        return Row(
          children: filters.map((filter) {
            final isSelected = controller.selectedClosingFilter.value == filter;
            final flexVal = filter == 'Within 7 days' ? 4 : 3;
            return Expanded(
              flex: flexVal,
              child: GestureDetector(
                onTap: () => controller.selectClosingFilter(filter),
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
                        filter,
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

  Widget _buildClosingCard(MarketplaceTradeItem trade, MarketplaceController controller) {
    Color riskBg = trade.riskBadge == 'Low risk' ? const Color(0xFFD1FAE5) : const Color(0xFFFEF3C7);
    Color riskText = trade.riskBadge == 'Low risk' ? const Color(0xFF065F46) : const Color(0xFFD97706);

    return GestureDetector(
      onTap: () => controller.navigateToTradeDetail(trade),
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
            // Banner with time remaining badge
            Container(
              height: 110,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                gradient: trade.category == 'Crop fields'
                    ? const LinearGradient(colors: [Color(0xFF65A30D), Color(0xFF84CC16)])
                    : const LinearGradient(colors: [Color(0xFFD97706), Color(0xFFF59E0B)]),
              ),
              padding: const EdgeInsets.all(14),
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    child: Row(
                      children: [
                        if (trade.timeRemainingBadge != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              trade.timeRemainingBadge!,
                              style: const TextStyle(color: Color(0xFFB45309), fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: riskBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            trade.riskBadge,
                            style: TextStyle(color: riskText, fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: () {
                        final tradesCtrl = Get.isRegistered<TradesController>()
                            ? Get.find<TradesController>()
                            : Get.put(TradesController());
                        tradesCtrl.toggleSaveTrade(trade.id);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          shape: BoxShape.circle,
                        ),
                        child: Obx(() {
                          final tradesCtrl = Get.isRegistered<TradesController>()
                              ? Get.find<TradesController>()
                              : Get.put(TradesController());
                          final isSaved = tradesCtrl.savedTradeIds.contains(trade.id);
                          return Icon(
                            isSaved ? Icons.bookmark : Icons.bookmark_border,
                            color: isSaved ? const Color(0xFF10B981) : const Color(0xFF374151),
                            size: 18,
                          );
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Details
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${trade.title} — ${trade.batchNumber}',
                    style: const TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, color: Color(0xFF6B7280), size: 14),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          trade.location,
                          style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        flex: 4,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('INPUT ADVANCE', style: TextStyle(color: Color(0xFF6B7280), fontSize: 10, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 2),
                            Text('₹${trade.inputAdvance.toInt()}', style: const TextStyle(color: Color(0xFF111827), fontSize: 15, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('MARKET PRICE (REF.)', style: TextStyle(color: Color(0xFF6B7280), fontSize: 10, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 2),
                            Text('₹${trade.marketPriceRef.toInt()}', style: const TextStyle(color: Color(0xFF111827), fontSize: 15, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('DURATION', style: TextStyle(color: Color(0xFF6B7280), fontSize: 10, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 2),
                            Text(trade.duration, style: const TextStyle(color: Color(0xFF111827), fontSize: 15, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${(trade.bookingPercentage * 100).toInt()}% booked', style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12, fontWeight: FontWeight.w500)),
                      Text('${trade.unitsLeft} plot/unit left', style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12, fontWeight: FontWeight.w500)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: trade.bookingPercentage,
                    backgroundColor: const Color(0xFFE5E7EB),
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => controller.navigateToTradeDetail(trade),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Book this trade', style: TextStyle(fontWeight: FontWeight.bold)),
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
