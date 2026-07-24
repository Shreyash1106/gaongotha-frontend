import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../utils/misc/app_constants.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../profile/controller/profile_controller.dart';
import '../../trades/controller/trades_controller.dart';
import '../../trades/model/category_model.dart';
import '../../marketplace/controller/marketplace_controller.dart';
import '../../../../utils/widgets/app_network_image.dart';
import '../../../../utils/misc/trade_unit_helper.dart';
import '../../explore/widget/explore_skeleton.dart';

class BuyerHomeTradesScreen extends StatelessWidget {
  const BuyerHomeTradesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<MarketplaceController>()
        ? Get.find<MarketplaceController>()
        : Get.put(MarketplaceController(), permanent: true);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(controller),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  final tradesCtrl = Get.isRegistered<TradesController>()
                      ? Get.find<TradesController>()
                      : Get.put(TradesController());
                  await tradesCtrl.fetchTrades(forceRefresh: true);
                  await controller.fetchLiveTrades();
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSearchBar(controller),
                      const SizedBox(height: 16),
                      _buildActiveOrdersStrip(controller),
                      const SizedBox(height: 18),
                      _buildCategoryFilters(controller),
                      const SizedBox(height: 24),
                      _buildTrendingSection(controller),
                      const SizedBox(height: 28),
                      _buildClosingSoonSection(controller),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(MarketplaceController controller) {
    final profileCtrl = Get.isRegistered<ProfileController>()
        ? Get.find<ProfileController>()
        : Get.put(ProfileController(), permanent: true);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GetBuilder<ProfileController>(
            id: ProfileController.profileHeaderId,
            builder: (_) {
              final storedName = GetStorage().read('user_name');
              final name = (profileCtrl.userName.isNotEmpty && profileCtrl.userName != '--')
                  ? profileCtrl.userName
                  : (storedName != null && storedName.toString().trim().isNotEmpty)
                      ? storedName.toString().trim()
                      : 'Member';
              final greeting = AppConstants.getTimeBasedGreeting();
              return Text(
                '$greeting\n$name',
                style: const TextStyle(color: Color(0xFF111827), fontSize: 18, fontWeight: FontWeight.bold, height: 1.2),
              );
            },
          ),
          Obx(() {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFD1FAE5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.account_balance_wallet_outlined, color: Color(0xFF065F46), size: 16),
                  const SizedBox(width: 6),
                  Text(
                    '₹${controller.walletBalance.value.toInt()}',
                    style: const TextStyle(color: Color(0xFF065F46), fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSearchBar(MarketplaceController controller) {
    return TextField(
      controller: controller.searchController,
      onChanged: (val) => controller.onSearchQueryChanged(val),
      onSubmitted: (val) => controller.performSearch(),
      decoration: InputDecoration(
        hintText: 'Search trades, categories',
        hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
        prefixIcon: const Icon(Icons.search, color: Color(0xFF6B7280), size: 20),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF10B981), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      ),
    );
  }

  Widget _buildActiveOrdersStrip(MarketplaceController controller) {
    return Obx(() {
      return GestureDetector(
        onTap: () => AppRouter.push(AppRoutes.myTrades),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.local_shipping_outlined, color: Color(0xFF374151), size: 20),
                  const SizedBox(width: 10),
                  Text(
                    'My orders — ${controller.activeOrdersCount.value} active',
                    style: const TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const Text(
                'Track >',
                style: TextStyle(color: Color(0xFF10B981), fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildCategoryFilters(MarketplaceController controller) {
    final tradesCtrl = Get.isRegistered<TradesController>()
        ? Get.find<TradesController>()
        : Get.put(TradesController());
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Obx(() {
        final categories = <CategoryModel>[
          CategoryModel(id: '', name: 'All'),
          ...tradesCtrl.categoriesList,
        ];

        if (tradesCtrl.categoriesList.isEmpty) {
          final fallback = ['All', 'Poultry', 'Crop fields', 'Dairy'];
          return Row(
            children: fallback.map((cat) {
              final isSelected = controller.selectedCategory.value == cat;
              return GestureDetector(
                onTap: () => controller.selectCategory(cat, ''),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF10B981) : Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF10B981) : const Color(0xFFE5E7EB),
                    ),
                  ),
                  child: Text(
                    cat,
                    style: TextStyle(
                      color: isSelected ? Colors.white : const Color(0xFF4B5563),
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        }

        return Row(
          children: categories.map((cat) {
            final isSelected = controller.selectedCategory.value == cat.name;
            return GestureDetector(
              onTap: () => controller.selectCategory(cat.name, cat.id),
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF10B981) : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isSelected ? const Color(0xFF10B981) : const Color(0xFFE5E7EB),
                  ),
                ),
                child: Text(
                  cat.name,
                  style: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFF4B5563),
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        );
      }),
    );
  }

  Widget _buildTrendingSection(MarketplaceController controller) {
    final tradesCtrl = Get.isRegistered<TradesController>()
        ? Get.find<TradesController>()
        : Get.put(TradesController());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'All Trades (Live)',
              style: TextStyle(color: Color(0xFF111827), fontSize: 17, fontWeight: FontWeight.bold),
            ),
            GestureDetector(
              onTap: () => controller.navigateToBookingClosingSoon(),
              child: const Text(
                'See all',
                style: TextStyle(color: Color(0xFF10B981), fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Obx(() {
          if (tradesCtrl.isLoadingTrades.value) {
            return _buildSkeletonList();
          }
          if (controller.trendingTrades.isEmpty) {
            return Container(
              padding: const EdgeInsets.all(24),
              alignment: Alignment.center,
              child: const Text(
                'No live trades available right now.',
                style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
              ),
            );
          }
          return ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.trendingTrades.length,
            itemBuilder: (context, index) {
              return _buildTradeCard(controller.trendingTrades[index], controller);
            },
          );
        }),
      ],
    );
  }

  Widget _buildClosingSoonSection(MarketplaceController controller) {
    final tradesCtrl = Get.isRegistered<TradesController>()
        ? Get.find<TradesController>()
        : Get.put(TradesController());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Booking closes soon',
              style: TextStyle(color: Color(0xFF111827), fontSize: 17, fontWeight: FontWeight.bold),
            ),
            GestureDetector(
              onTap: () => controller.navigateToBookingClosingSoon(),
              child: const Text(
                'See all',
                style: TextStyle(color: Color(0xFF10B981), fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Obx(() {
          if (tradesCtrl.isLoadingTrades.value) {
            return const SizedBox.shrink();
          }
          if (controller.closingSoonTrades.isEmpty) {
            return const SizedBox.shrink();
          }
          return ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.closingSoonTrades.length,
            itemBuilder: (context, index) {
              return _buildTradeCard(controller.closingSoonTrades[index], controller);
            },
          );
        }),
      ],
    );
  }

  Widget _buildSkeletonList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 2,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(color: Color(0x0A000000), blurRadius: 12, offset: Offset(0, 6)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                child: SkeletonBox(height: 140, radius: 0),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SkeletonBox(height: 18, width: 220),
                    const SizedBox(height: 8),
                    Row(
                      children: const [
                        SkeletonBox(height: 14, width: 14, radius: 7),
                        SizedBox(width: 6),
                        SkeletonBox(height: 14, width: 150),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SkeletonBox(height: 10, width: 80),
                              SizedBox(height: 4),
                              SkeletonBox(height: 16, width: 60),
                            ],
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SkeletonBox(height: 10, width: 100),
                              SizedBox(height: 4),
                              SkeletonBox(height: 16, width: 70),
                            ],
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SkeletonBox(height: 10, width: 60),
                              SizedBox(height: 4),
                              SkeletonBox(height: 16, width: 50),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        SkeletonBox(height: 14, width: 120),
                        SkeletonBox(height: 14, width: 80),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const SkeletonBox(height: 6, width: double.infinity),
                    const SizedBox(height: 16),
                    const SkeletonBox(height: 40, width: double.infinity, radius: 12),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTradeCard(MarketplaceTradeItem trade, MarketplaceController controller) {
    Color riskBg;
    Color riskText;
    if (trade.riskBadge == 'Low risk') {
      riskBg = const Color(0xFFD1FAE5);
      riskText = const Color(0xFF065F46);
    } else {
      riskBg = const Color(0xFFFEF3C7);
      riskText = const Color(0xFFD97706);
    }

    return GestureDetector(
      onTap: () => controller.navigateToTradeDetail(trade),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(color: Color(0x0A000000), blurRadius: 12, offset: Offset(0, 6)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top colored illustration/banner header
            // Top colored illustration/banner header
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: Container(
                height: 140,
                decoration: BoxDecoration(
                  gradient: trade.category == 'Crop fields'
                      ? const LinearGradient(colors: [Color(0xFF65A30D), Color(0xFF84CC16)])
                      : const LinearGradient(colors: [Color(0xFFD97706), Color(0xFFF59E0B)]),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (trade.imageUrl != null && trade.imageUrl!.isNotEmpty && trade.imageUrl != 'null')
                      AppNetworkImage(
                        url: trade.imageUrl!,
                        fit: BoxFit.cover,
                      ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.4),
                            Colors.transparent,
                            Colors.black.withOpacity(0.25),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 14,
                      left: 14,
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
                      top: 14,
                      right: 14,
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
            ),
            // Content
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
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.person_outline, size: 16, color: Color(0xFF10B981)),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                trade.farmerName ?? 'Satish Polatry Farm',
                                style: const TextStyle(color: Color(0xFF111827), fontSize: 13, fontWeight: FontWeight.bold),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Builder(builder: (context) {
                        final unitLabel = TradeUnitHelper.getTradeUnitLabel(
                          category: trade.category,
                          title: trade.title,
                          breedOrVariety: trade.rawTradeModel?.breedOrVariety,
                          unitFromModel: trade.rawTradeModel?.unit,
                        );
                        return Text(
                          '${trade.unitsLeft} $unitLabel left',
                          style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12, fontWeight: FontWeight.w500),
                        );
                      }),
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
                        backgroundColor: const Color(0xFF16A34A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                        side: BorderSide.none,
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
