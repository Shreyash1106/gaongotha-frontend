import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../marketplace/controller/marketplace_controller.dart';
import '../controller/trades_controller.dart';
import '../model/trade_model.dart';
import '../../../../utils/widgets/app_network_image.dart';
import '../../../../utils/widgets/app_video_player.dart';
import '../../../../utils/misc/trade_unit_helper.dart';

class TradeDetailScreen extends StatefulWidget {
  final MarketplaceTradeItem? tradeItem;
  final TradeModel? apiTrade;
  final bool isBooked;
  final dynamic contract;
  const TradeDetailScreen({super.key, this.tradeItem, this.apiTrade, this.isBooked = false, this.contract});

  @override
  State<TradeDetailScreen> createState() => _TradeDetailScreenState();
}

class _TradeDetailScreenState extends State<TradeDetailScreen> {
  late PageController _pageController;
  Timer? _sliderTimer;
  int _currentImageIndex = 0;

  bool get isBooked => widget.isBooked;
  TradeModel? get apiTrade => widget.apiTrade;
  MarketplaceTradeItem? get tradeItem => widget.tradeItem;
  dynamic get contract => widget.contract;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    final controller = Get.isRegistered<TradesController>()
        ? Get.find<TradesController>()
        : Get.put(TradesController());

    final initialTradeId = widget.tradeItem?.id ?? widget.apiTrade?.id ?? widget.contract?.id;
    if (initialTradeId != null && initialTradeId.toString().isNotEmpty && !initialTradeId.toString().startsWith('trade_')) {
      // Pre-set activeDetailTrade if available locally to avoid flashing
      if (controller.activeDetailTrade.value?.id != initialTradeId) {
        controller.activeDetailTrade.value = widget.apiTrade ?? widget.tradeItem?.rawTradeModel;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.fetchTradeDetail(initialTradeId.toString());
        controller.fetchTradeUpdates(initialTradeId.toString());
      });
    }

    _sliderTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!mounted) return;
      final controller = Get.isRegistered<TradesController>() ? Get.find<TradesController>() : null;
      if (controller == null) return;
      final trade = _getEffectiveTrade(controller);
      final images = _getSliderImages(controller, trade);
      if (images.length > 1 && _pageController.hasClients) {
        int nextPage = (_pageController.page?.round() ?? 0) + 1;
        if (nextPage >= images.length) {
          nextPage = 0;
        }
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  MarketplaceTradeItem _getEffectiveTrade(TradesController controller) {
    final activeTrade = controller.activeDetailTrade.value;
    final targetId = tradeItem?.id ?? apiTrade?.id ?? contract?.id;
    final api = (activeTrade != null && activeTrade.id == targetId) ? activeTrade : apiTrade;

    if (api != null) {
      String? imgUrl;
      if (api.coverImage != null && api.coverImage!.trim().isNotEmpty && api.coverImage != 'null') {
        imgUrl = api.coverImage!.trim();
      } else if (api.images.isNotEmpty && api.images.first.trim().isNotEmpty && api.images.first != 'null') {
        imgUrl = api.images.first.trim();
      } else if (api.thumbnail != null && api.thumbnail!.trim().isNotEmpty && api.thumbnail != 'null') {
        imgUrl = api.thumbnail!.trim();
      }

      return MarketplaceTradeItem(
        id: api.id,
        title: api.title,
        batchNumber: api.lotIdentifier,
        riskBadge: api.productionType,
        location: api.location ?? 'Pune Region',
        inputAdvance: api.inputAdvance,
        marketPriceRef: api.estimatedMarketPrice,
        duration: '${api.durationDays > 0 ? api.durationDays : 90} days',
        bookingPercentage: api.bookingPercentage,
        unitsBooked: api.bookedSlots,
        totalUnits: api.totalSlots,
        unitsLeft: api.slotsRemaining,
        category: api.breedOrVariety,
        description: api.description,
        rawTradeModel: api,
        imageUrl: imgUrl ?? tradeItem?.imageUrl,
      );
    }

    final item = tradeItem;
    if (item != null) return item;

    final c = contract;
    if (c != null) {
      return MarketplaceTradeItem(
        id: c.id,
        title: c.title,
        batchNumber: c.batchOrUnit,
        riskBadge: c.statusBadge,
        location: c.location,
        inputAdvance: c.inputAdvancePaid,
        marketPriceRef: c.marketPriceRef,
        duration: c.duration,
        bookingPercentage: 1.0,
        unitsBooked: 100,
        totalUnits: 100,
        unitsLeft: 0,
        category: 'Contract',
      );
    }

    return MarketplaceTradeItem(
      id: 'trade_batch24',
      title: '100 Broiler Birds',
      batchNumber: 'Batch #24',
      riskBadge: 'Low risk',
      location: 'Namakkal, Tamil Nadu',
      inputAdvance: 12500,
      marketPriceRef: 16500,
      duration: '4 mo',
      bookingPercentage: 0.78,
      unitsBooked: 78,
      totalUnits: 100,
      unitsLeft: 22,
      category: 'Poultry',
    );
  }

  @override
  void dispose() {
    _sliderTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final storage = GetStorage();
    final userType = (storage.read(LocalStorageKeyStrings.userType) ?? storage.read('userType') ?? '').toString().toLowerCase();
    final roleName = (storage.read('role_name') ?? storage.read('roleName') ?? '').toString().toLowerCase();
    final roleId = (storage.read('role_id') ?? storage.read('roleId') ?? '').toString().toLowerCase();
    final isFpc = userType == 'fpc' || roleName == 'fpc' || roleId == '7bbdd707-8b38-45cf-bf9e-4742a92e30f1';
    final isFarmer = userType == 'farmer' || roleName == 'farmer' || roleName == 'farmer_partner' || roleName.contains('farmer') || roleId == '3871b5fb-c5c0-4ae8-ab40-91300545ac1b' || roleId == 'bd19a3cf-3034-4513-9ec7-c25da259e2ec';

    return GetBuilder<TradesController>(
      init: Get.isRegistered<TradesController>() ? Get.find<TradesController>() : TradesController(),
      builder: (controller) {
        final trade = _getEffectiveTrade(controller);
        return Scaffold(
          backgroundColor: const Color(0xFFF6F8FA),
          body: Stack(
            children: [
              RefreshIndicator(
                onRefresh: () async {
                  await controller.fetchTradeDetail(trade.id);
                  await controller.fetchTradeUpdates(trade.id);
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeroBanner(controller, trade),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildStatusBadges(trade),
                            const SizedBox(height: 12),
                            Text(
                              '${trade.title} — ${trade.batchNumber}',
                              style: const TextStyle(color: Color(0xFF111827), fontSize: 22, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Icon(Icons.location_on_outlined, color: Color(0xFF6B7280), size: 16),
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    trade.location,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            _buildFinancialBox(trade),
                            const SizedBox(height: 16),
                            _buildProgressBox(trade),
                            const SizedBox(height: 20),
                            _buildTabsBar(controller),
                            const SizedBox(height: 16),
                            _buildTabContent(controller, trade),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, -4)),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Input advance payable',
                                style: TextStyle(color: Color(0xFF6B7280), fontSize: 12, fontWeight: FontWeight.w500),
                              ),
                              Text(
                                '₹${trade.inputAdvance.toInt()}',
                                style: const TextStyle(color: Color(0xFF111827), fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          flex: 6,
                          child: isFpc
                              ? Builder(
                                  builder: (ctx) {
                                    bool isBooked = false;
                                    final targetModel = controller.activeDetailTrade.value ?? apiTrade ?? tradeItem?.rawTradeModel;
                                    if (targetModel != null) {
                                      isBooked = targetModel.bookedSlots > 0 ||
                                          targetModel.bookingPercentage > 0 ||
                                          (targetModel.buyerName != null && targetModel.buyerName!.trim().isNotEmpty && targetModel.buyerName != 'null') ||
                                          targetModel.tradeStatus.toUpperCase() == 'CLOSED';
                                    } else if (tradeItem != null) {
                                      isBooked = tradeItem!.unitsBooked > 0 || tradeItem!.bookingPercentage > 0;
                                    }
                                    if (isBooked) {
                                      return Container(
                                        alignment: Alignment.center,
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF3F4F6),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: const Color(0xFFD1D5DB)),
                                        ),
                                        child: const Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.lock_outline, size: 15, color: Color(0xFF6B7280)),
                                            SizedBox(width: 6),
                                            Flexible(
                                              child: Text(
                                                'Trade Booked (Locked)',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(color: Color(0xFF4B5563), fontSize: 12, fontWeight: FontWeight.w600),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }
                                    return Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton(
                                            onPressed: () {
                                              final targetModel = controller.activeDetailTrade.value ?? apiTrade ?? tradeItem?.rawTradeModel;
                                              if (targetModel != null) {
                                                _showEditDealModal(context, targetModel);
                                              } else if (apiTrade != null) {
                                                AppRouter.push(AppRoutes.createTrade, extra: apiTrade);
                                              }
                                            },
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: const Color(0xFF1F2937),
                                              side: const BorderSide(color: Color(0xFFD1D5DB)),
                                              padding: const EdgeInsets.symmetric(vertical: 14),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                            ),
                                            child: const Text('Edit Deal', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () {
                                              final targetModel = controller.activeDetailTrade.value ?? apiTrade ?? tradeItem?.rawTradeModel;
                                              if (targetModel != null) {
                                                _showDeleteConfirmationModal(context, targetModel);
                                              } else {
                                                final id = apiTrade?.id ?? trade.id;
                                                _showDeleteConfirmationModalForId(context, id, trade.title);
                                              }
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: const Color(0xFFEF4444),
                                              foregroundColor: Colors.white,
                                              padding: const EdgeInsets.symmetric(vertical: 14),
                                              elevation: 0,
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                            ),
                                            child: const Text('Delete', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                )
                              : ((isFarmer || _canUserPostUpdate(controller.activeDetailTrade.value ?? apiTrade ?? tradeItem?.rawTradeModel))
                                  ? ElevatedButton.icon(
                                      onPressed: () {
                                        final targetModel = controller.activeDetailTrade.value ?? apiTrade ?? tradeItem?.rawTradeModel;
                                        if (targetModel != null) {
                                          AppRouter.push(AppRoutes.postUpdate, extra: targetModel);
                                        }
                                      },
                                      icon: const Icon(Icons.add_a_photo_outlined, size: 18, color: Colors.white),
                                      label: const Text('Post update', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF10B981),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(vertical: 14),
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                    )
                                  : ElevatedButton(
                                      onPressed: () => AppRouter.push(AppRoutes.forwardPurchaseAgreement, extra: trade),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF10B981),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(vertical: 14),
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                      child: const Text('Book this trade', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                    )),
                        ),
                      ],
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

  List<String> _getSliderImages(TradesController controller, MarketplaceTradeItem trade) {
    final TradeModel? liveTrade = (controller.activeDetailTrade.value?.id == trade.id)
        ? controller.activeDetailTrade.value
        : (apiTrade ?? trade.rawTradeModel);

    final List<String> result = [];
    final cover = liveTrade?.coverImage;
    if (cover != null && cover.trim().isNotEmpty) {
      result.add(cover.trim());
    }
    final imgList = liveTrade?.images;
    if (imgList != null && imgList.isNotEmpty) {
      for (final img in imgList) {
        if (img.trim().isNotEmpty && !result.contains(img.trim())) {
          result.add(img.trim());
        }
      }
    }
    return result;
  }

  Widget _buildHeroBanner(TradesController controller, MarketplaceTradeItem trade) {
    return Obx(() {
      final images = _getSliderImages(controller, trade);
      final hasImages = images.isNotEmpty;

      return Container(
        height: 220,
        decoration: BoxDecoration(
          gradient: trade.category == 'Crop fields'
              ? const LinearGradient(colors: [Color(0xFF65A30D), Color(0xFF84CC16)])
              : const LinearGradient(colors: [Color(0xFFD97706), Color(0xFFF59E0B)]),
        ),
        child: Stack(
          children: [
            if (hasImages)
              PageView.builder(
                controller: _pageController,
                itemCount: images.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentImageIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  return AppNetworkImage(
                    url: images[index],
                    fit: BoxFit.cover,
                  );
                },
              ),
            if (hasImages)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.45),
                        Colors.transparent,
                        Colors.black.withOpacity(0.45),
                      ],
                    ),
                  ),
                ),
              ),
            if (hasImages && images.length > 1)
              Positioned(
                bottom: 12,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(images.length, (index) {
                    final isCurrent = _currentImageIndex == index;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: isCurrent ? 20 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: isCurrent ? Colors.white : Colors.white.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
              ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => AppRouter.pop(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1F2937), size: 18),
                      ),
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => controller.toggleSaveTrade(trade.id),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              shape: BoxShape.circle,
                            ),
                            child: Obx(() {
                              final isSaved = controller.savedTradeIds.contains(trade.id);
                              return Icon(
                                isSaved ? Icons.bookmark : Icons.bookmark_border,
                                color: isSaved ? const Color(0xFF10B981) : const Color(0xFF1F2937),
                                size: 18,
                              );
                            }),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.share_outlined, color: Color(0xFF1F2937), size: 18),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildStatusBadges(MarketplaceTradeItem trade) {
    Color riskBg = trade.riskBadge == 'Low risk' ? const Color(0xFFD1FAE5) : const Color(0xFFFEF3C7);
    Color riskText = trade.riskBadge == 'Low risk' ? const Color(0xFF065F46) : const Color(0xFFD97706);
    final tradeRating = trade.rawTradeModel?.rating ?? 0.0;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFECFDF5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'Status: Open for booking',
            style: TextStyle(color: Color(0xFF065F46), fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: riskBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            trade.riskBadge,
            style: TextStyle(color: riskText, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
        if (tradeRating > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 14),
                const SizedBox(width: 4),
                Text(
                  '${tradeRating.toStringAsFixed(1)} Rating',
                  style: const TextStyle(color: Color(0xFFB45309), fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildFinancialBox(MarketplaceTradeItem trade) {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('INPUT ADVANCE', style: TextStyle(color: Color(0xFF6B7280), fontSize: 11, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text('₹${trade.inputAdvance.toInt()}', style: const TextStyle(color: Color(0xFF111827), fontSize: 18, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('MARKET PRICE (REF.)', style: TextStyle(color: Color(0xFF6B7280), fontSize: 11, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text('₹${trade.marketPriceRef.toInt()}', style: const TextStyle(color: Color(0xFF111827), fontSize: 18, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('DURATION', style: TextStyle(color: Color(0xFF6B7280), fontSize: 11, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(trade.duration, style: const TextStyle(color: Color(0xFF111827), fontSize: 18, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            '*Market price estimate is indicative, based on the previous cycle\'s realized market price. Not a guaranteed return.',
            style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 11, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBox(MarketplaceTradeItem trade) {
    final unitLabel = TradeUnitHelper.getTradeUnitLabel(
      category: trade.category,
      title: trade.title,
      breedOrVariety: trade.rawTradeModel?.breedOrVariety,
      unitFromModel: trade.rawTradeModel?.unit,
    );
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${trade.unitsBooked} of ${trade.totalUnits} $unitLabel booked',
                style: const TextStyle(color: Color(0xFF111827), fontSize: 13, fontWeight: FontWeight.bold),
              ),
              Text(
                '${trade.unitsLeft} $unitLabel left',
                style: const TextStyle(color: Color(0xFF10B981), fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: trade.bookingPercentage,
            backgroundColor: const Color(0xFFE5E7EB),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }

  Widget _buildTabsBar(TradesController controller) {
    final tabs = ['Overview', 'Timeline', 'Docs'];
    return Obx(() {
      return Container(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
        ),
        child: Row(
          children: tabs.map((tab) {
            final isSelected = controller.selectedDetailTab.value == tab;
            return GestureDetector(
              onTap: () => controller.selectDetailTab(tab),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isSelected ? const Color(0xFF10B981) : Colors.transparent,
                      width: 2.5,
                    ),
                  ),
                ),
                child: Text(
                  tab,
                  style: TextStyle(
                    color: isSelected ? const Color(0xFF10B981) : const Color(0xFF6B7280),
                    fontSize: 15,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    });
  }

  Widget _buildTabContent(TradesController controller, MarketplaceTradeItem trade) {
    return Obx(() {
      if (controller.selectedDetailTab.value == 'Timeline') {
        return _buildTimelineView(controller);
      } else if (controller.selectedDetailTab.value == 'Docs') {
        return _buildDocsView(controller, trade);
      }
      return _buildOverviewContent(controller, trade);
    });
  }

  Widget _buildOverviewContent(TradesController controller, MarketplaceTradeItem trade) {
    final TradeModel? liveTrade = (controller.activeDetailTrade.value?.id == trade.id)
        ? controller.activeDetailTrade.value
        : (apiTrade ?? trade.rawTradeModel);

    String dynamicDesc = 'No description available for this trade.';
    final desc = trade.description;
    final rawDesc = trade.rawTradeModel?.description;
    if (desc != null && desc.trim().isNotEmpty) {
      dynamicDesc = desc;
    } else if (rawDesc != null && rawDesc.trim().isNotEmpty) {
      dynamicDesc = rawDesc;
    }

    final breed = liveTrade?.breedOrVariety;
    final feed = liveTrade?.feedType;
    final vaccine = liveTrade?.vaccinationPlan;
    final other = liveTrade?.otherSpecifications;
    final farm = liveTrade?.farmShedLocation;
    final village = liveTrade?.villageArea;
    final dist = liveTrade?.district;
    final st = liveTrade?.state;
    final pin = liveTrade?.pincode;
    final bStart = liveTrade?.bookingStartDate;
    final bEnd = liveTrade?.bookingEndDate;
    final saleDate = liveTrade?.expectedSaleDate;

    String specKey(String k) => TradeUnitHelper.getSpecificationLabel(
          k,
          category: trade.category,
          title: trade.title,
          breedOrVariety: breed,
        );

    final specs = <String, String>{
      if (breed != null && breed.trim().isNotEmpty && breed != 'Standard')
        specKey('Breed / Variety'): breed.trim(),
      if (feed != null && feed.trim().isNotEmpty && feed != 'Natural')
        specKey('Feed Type'): feed.trim(),
      if (vaccine != null && vaccine.trim().isNotEmpty)
        specKey('Vaccination Plan'): vaccine.trim(),
      if (other != null && other.trim().isNotEmpty)
        specKey('Other Specifications'): other.trim(),
      if (farm != null && farm.trim().isNotEmpty)
        specKey('Farm / Shed'): farm.trim(),
      if (village != null && village.trim().isNotEmpty)
        'Village / Area': village.trim(),
      if (dist != null && dist.trim().isNotEmpty)
        'District': dist.trim(),
      if (st != null && st.trim().isNotEmpty)
        'State': '${st.trim()}${pin != null && pin.trim().isNotEmpty ? ' - ${pin.trim()}' : ''}',
      if (bStart != null && bStart.trim().isNotEmpty)
        'Booking Window': '${bStart.trim()} to ${bEnd ?? ''}',
      if (saleDate != null && saleDate.trim().isNotEmpty)
        'Expected Sale Date': saleDate.trim(),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'About this trade',
          style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          dynamicDesc,
          style: const TextStyle(color: Color(0xFF4B5563), fontSize: 14, height: 1.5),
        ),
        if (specs.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Text(
            'Specifications & Details',
            style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE5E7EB)),
              boxShadow: const [
                BoxShadow(color: Color(0x0A000000), blurRadius: 8, offset: Offset(0, 2)),
              ],
            ),
            child: Column(
              children: specs.entries.map((entry) {
                final isLast = specs.entries.last.key == entry.key;
                return Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Text(
                          entry.key,
                          style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ),
                      Expanded(
                        flex: 7,
                        child: Text(
                          entry.value,
                          style: const TextStyle(color: Color(0xFF111827), fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }

  bool _canUserPostUpdate(TradeModel? trade) {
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

  Widget _buildTimelineView(TradesController controller) {
    final liveTrade = controller.activeDetailTrade.value ?? apiTrade ?? tradeItem?.rawTradeModel;
    final canUpdate = _canUserPostUpdate(liveTrade);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFarmerPostsSection(controller, liveTrade, canUpdate),
        const SizedBox(height: 24),
        const Text(
          'Grow-out Cycle Schedule',
          style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        const Text(
          '• Day 1: Chick placement and vaccination\n• Day 14: First weight check and health inspection\n• Day 28: Feed transition phase\n• Day 42: Final fattening audit\n• Day 45: Harvest and settlement processing',
          style: TextStyle(color: Color(0xFF4B5563), fontSize: 14, height: 1.6),
        ),
      ],
    );
  }

  Widget _buildFarmerPostsSection(TradesController controller, TradeModel? liveTrade, bool canUpdate) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Farmer Posts & Updates',
              style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold),
            ),
            if (canUpdate && liveTrade != null)
              ElevatedButton.icon(
                onPressed: () => AppRouter.push(AppRoutes.postUpdate, extra: liveTrade),
                icon: const Icon(Icons.add_a_photo_outlined, size: 15, color: Colors.white),
                label: const Text('Post update', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  elevation: 0,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Obx(() {
          if (controller.isLoadingUpdates.value) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: CircularProgressIndicator(color: Color(0xFF10B981)),
              ),
            );
          }
          if (controller.recentUpdates.isEmpty) {
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                children: [
                  const Text(
                    'No updates posted by farmer yet for this cycle.',
                    style: TextStyle(color: Color(0xFF6B7280), fontSize: 13),
                  ),
                  if (canUpdate && liveTrade != null) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => AppRouter.push(AppRoutes.postUpdate, extra: liveTrade),
                      icon: const Icon(Icons.edit_note, size: 18, color: Color(0xFF10B981)),
                      label: const Text('Add First Update', style: TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF10B981)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }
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
                        Expanded(
                          child: Text(
                            '${update.authorName} - ${update.dayLabel} • ${update.updateType}',
                            style: const TextStyle(color: Color(0xFF111827), fontSize: 13, fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      update.caption,
                      style: const TextStyle(color: Color(0xFF4B5563), fontSize: 13, height: 1.4),
                    ),
                    if (update.imageUrl != null && update.imageUrl!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: AppNetworkImage(
                              url: update.imageUrl!,
                              height: 160,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned.fill(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _showZoomableImage(context, update.imageUrl!),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ] else if (update.videoUrl != null && update.videoUrl!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      AppVideoPlayer(videoUrl: update.videoUrl!),
                    ],
                  ],
                ),
              );
            },
          );
        }),
      ],
    );
  }

  String _getOriginalDocName(String url) {
    try {
      final uri = Uri.parse(url);
      String filename = uri.pathSegments.isNotEmpty ? uri.pathSegments.last : url;
      if (filename.contains('?')) {
        filename = filename.split('?').first;
      }
      final decoded = Uri.decodeFull(filename);
      final cleanName = decoded.replaceFirst(RegExp(r'^\d+-'), '');
      return cleanName.isNotEmpty ? cleanName : decoded;
    } catch (_) {
      return 'Document.pdf';
    }
  }

  Future<void> _openDocument(String url) async {
    try {
      final fullUrl = url.startsWith('http')
          ? url
          : "https://gaongotha-storage.s3.ap-south-1.amazonaws.com/$url";
      final uri = Uri.parse(fullUrl);
      if (await canLaunchUrl(uri)) {
        if (!await launchUrl(uri, mode: LaunchMode.inAppBrowserView)) {
          if (!await launchUrl(uri, mode: LaunchMode.inAppWebView)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          }
        }
      } else {
        await launchUrl(uri);
      }
    } catch (e) {
      debugPrint("Error opening document: $e");
    }
  }

  Widget _buildDocsView(TradesController controller, MarketplaceTradeItem trade) {
    final TradeModel? liveTrade = (controller.activeDetailTrade.value?.id == trade.id)
        ? controller.activeDetailTrade.value
        : (apiTrade ?? trade.rawTradeModel);

    final documents = liveTrade?.documents ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Legal & Compliance Documents',
          style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (documents.isNotEmpty)
          ...documents.map((docUrl) {
            final docName = _getOriginalDocName(docUrl);
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: ListTile(
                leading: const Icon(Icons.picture_as_pdf, color: Color(0xFFEF4444), size: 28),
                title: Text(
                  docName,
                  style: const TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('PDF Document • Tap to open & view', style: TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
                trailing: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.open_in_new, color: Color(0xFF4B5563), size: 18),
                ),
                onTap: () => _openDocument(docUrl),
              ),
            );
          }).toList()
        else
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            alignment: Alignment.center,
            child: const Column(
              children: [
                Icon(Icons.folder_open_outlined, color: Color(0xFF9CA3AF), size: 36),
                SizedBox(height: 8),
                Text(
                  'No compliance documents uploaded yet',
                  style: TextStyle(color: Color(0xFF4B5563), fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
      ],
    );
  }

  void _showEditDealModal(BuildContext context, TradeModel tradeToEdit) {
    final titleCtrl = TextEditingController(text: tradeToEdit.title);
    final quantityCtrl = TextEditingController(text: tradeToEdit.quantity.toInt().toString());
    final bookedSlotsCtrl = TextEditingController(text: tradeToEdit.bookedSlots.toString());
    final priceCtrl = TextEditingController(text: tradeToEdit.estimatedMarketPrice.toInt().toString());
    String selectedStatus = tradeToEdit.tradeStatus.toUpperCase();
    if (!['OPEN', 'CLOSED', 'GROWING'].contains(selectedStatus)) {
      selectedStatus = 'OPEN';
    }
    bool isActive = tradeToEdit.isActive;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setStateModal) {
            return Container(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Edit Trade Deal',
                          style: TextStyle(color: Color(0xFF111827), fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Color(0xFF6B7280)),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Title
                    const Text('Title', style: TextStyle(color: Color(0xFF374151), fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: titleCtrl,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Quantity & Booked Slots Row
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Quantity', style: TextStyle(color: Color(0xFF374151), fontSize: 13, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 6),
                              TextField(
                                controller: quantityCtrl,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Booked Slots', style: TextStyle(color: Color(0xFF374151), fontSize: 13, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 6),
                              TextField(
                                controller: bookedSlotsCtrl,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // Estimated Market Price
                    const Text('Estimated Market Price (₹)', style: TextStyle(color: Color(0xFF374151), fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Trade Status
                    const Text('Trade Status', style: TextStyle(color: Color(0xFF374151), fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: selectedStatus,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'OPEN', child: Text('OPEN (Open for booking)')),
                        DropdownMenuItem(value: 'GROWING', child: Text('GROWING (In progress)')),
                        DropdownMenuItem(value: 'CLOSED', child: Text('CLOSED (Sold / Settled)')),
                      ],
                      onChanged: (val) {
                        if (val != null) setStateModal(() => selectedStatus = val);
                      },
                    ),
                    const SizedBox(height: 14),
                    // Is Active toggle
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Active Status', style: TextStyle(color: Color(0xFF374151), fontSize: 13, fontWeight: FontWeight.w600)),
                        Switch(
                          value: isActive,
                          activeColor: const Color(0xFF10B981),
                          onChanged: (val) => setStateModal(() => isActive = val),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: Obx(() {
                        final controller = Get.find<TradesController>();
                        return ElevatedButton(
                          onPressed: controller.isCreatingTrade.value
                              ? null
                              : () async {
                                  final payload = {
                                    ...tradeToEdit.toJson(),
                                    "title": titleCtrl.text.trim(),
                                    "quantity": double.tryParse(quantityCtrl.text.trim()) ?? tradeToEdit.quantity,
                                    "trade_status": selectedStatus,
                                    "booked_slots": int.tryParse(bookedSlotsCtrl.text.trim()) ?? tradeToEdit.bookedSlots,
                                    "estimated_market_price": double.tryParse(priceCtrl.text.trim()) ?? tradeToEdit.estimatedMarketPrice,
                                    "is_active": isActive,
                                  };
                                  final ok = await controller.updateExistingTrade(tradeToEdit.id, payload);
                                  if (ok && ctx.mounted) {
                                    Navigator.pop(ctx);
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                          child: controller.isCreatingTrade.value
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Text('Update Deal', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showDeleteConfirmationModal(BuildContext context, TradeModel tradeToDelete) {
    _showDeleteConfirmationModalForId(context, tradeToDelete.id, tradeToDelete.title);
  }

  void _showDeleteConfirmationModalForId(BuildContext context, String tradeId, String tradeTitle) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Delete Trade Deal', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF111827))),
          content: Text('Are you sure you want to permanently delete "$tradeTitle"? This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: Color(0xFF6B7280), fontWeight: FontWeight.w600)),
            ),
            Obx(() {
              final controller = Get.find<TradesController>();
              return ElevatedButton(
                onPressed: controller.isDeletingTrade.value
                    ? null
                    : () async {
                        final ok = await controller.deleteExistingTrade(tradeId);
                        if (ok && ctx.mounted) {
                          Navigator.pop(ctx);
                          AppRouter.pop();
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF4444),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: controller.isDeletingTrade.value
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Delete', style: TextStyle(fontWeight: FontWeight.bold)),
              );
            }),
          ],
        );
      },
    );
  }

  void _showZoomableImage(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.9),
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.zero,
          child: Stack(
            children: [
              // Main Zoomable Image Viewer
              Positioned.fill(
                child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: Center(
                    child: AppNetworkImage(
                      url: imageUrl,
                      fit: BoxFit.contain,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                ),
              ),
              // Close Button
              Positioned(
                top: MediaQuery.of(context).padding.top + 16,
                right: 16,
                child: CircleAvatar(
                  backgroundColor: Colors.black.withOpacity(0.5),
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
