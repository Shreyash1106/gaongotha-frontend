import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../trades/controller/trades_controller.dart';
import '../../trades/model/trade_model.dart';

class MarketplaceTradeItem {
  final String id;
  final String title;
  final String batchNumber;
  final String riskBadge; // 'Low risk', 'Medium risk'
  final String location;
  final double inputAdvance;
  final double marketPriceRef;
  final String duration;
  final double bookingPercentage; // e.g. 0.78
  final int unitsBooked;
  final int totalUnits;
  final int unitsLeft;
  final String? timeRemainingBadge; // e.g. '3 days to book', '6 days to book'
  final String category; // 'Poultry', 'Crop fields', 'Dairy'
  final String? description;
  final TradeModel? rawTradeModel;

  MarketplaceTradeItem({
    required this.id,
    required this.title,
    required this.batchNumber,
    required this.riskBadge,
    required this.location,
    required this.inputAdvance,
    required this.marketPriceRef,
    required this.duration,
    required this.bookingPercentage,
    required this.unitsBooked,
    required this.totalUnits,
    required this.unitsLeft,
    this.timeRemainingBadge,
    required this.category,
    this.description,
    this.rawTradeModel,
  });
}

class MarketplaceController extends GetxController {
  late TextEditingController searchController;
  final RxString selectedCategory = 'All'.obs;
  final RxString selectedCategoryId = ''.obs;

  final RxDouble walletBalance = 34500.0.obs;
  final RxInt activeOrdersCount = 1.obs;

  // Booking closing soon filter
  final RxString selectedClosingFilter = 'Within 7 days'.obs; // 'Within 7 days', '14 days', '30 days'

  final RxList<MarketplaceTradeItem> trendingTrades = <MarketplaceTradeItem>[].obs;
  final RxList<MarketplaceTradeItem> closingSoonTrades = <MarketplaceTradeItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    searchController = TextEditingController();
    _syncLiveTrades();
  }

  void _updateFromLiveTrades(List<TradeModel> trades) {
    final tradesCtrl = Get.isRegistered<TradesController>() ? Get.find<TradesController>() : null;
    final bookedIds = tradesCtrl?.bookedTradeIds ?? <String>{};

    final filtered = trades.where((t) => !bookedIds.contains(t.id)).toList();

    if (filtered.isEmpty) {
      trendingTrades.clear();
      closingSoonTrades.clear();
      return;
    }
    final liveItems = filtered.map((t) => MarketplaceTradeItem(
          id: t.id,
          title: t.title,
          batchNumber: t.lotIdentifier.isNotEmpty ? t.lotIdentifier : 'Lot #${t.id.substring(0, t.id.length > 4 ? 4 : t.id.length)}',
          riskBadge: t.productionType.isNotEmpty ? t.productionType : 'Low risk',
          location: 'Pune Region',
          inputAdvance: t.inputAdvance,
          marketPriceRef: t.estimatedMarketPrice,
          duration: '${t.durationDays} days',
          bookingPercentage: t.bookingPercentage,
          unitsBooked: t.bookedSlots,
          totalUnits: t.totalSlots > 0 ? t.totalSlots : 100,
          unitsLeft: t.slotsRemaining,
          timeRemainingBadge: 'Active Deal',
          category: t.breedOrVariety.isNotEmpty ? t.breedOrVariety : 'Poultry',
          description: t.description,
          rawTradeModel: t,
        )).toList();

    trendingTrades.assignAll(liveItems);
    closingSoonTrades.assignAll(liveItems);
  }

  Future<void> _syncLiveTrades() async {
    try {
      final tradesCtrl = Get.isRegistered<TradesController>()
          ? Get.find<TradesController>()
          : Get.put(TradesController());

      // Listen to reactive updates from backend
      ever(tradesCtrl.allTrades, (List<TradeModel> trades) {
        _updateFromLiveTrades(trades);
      });
      ever(tradesCtrl.bookedTradeIds, (_) {
        _updateFromLiveTrades(tradesCtrl.allTrades);
      });

      if (tradesCtrl.allTrades.isNotEmpty) {
        _updateFromLiveTrades(tradesCtrl.allTrades);
      } else {
        await tradesCtrl.fetchTrades();
        if (tradesCtrl.allTrades.isNotEmpty) {
          _updateFromLiveTrades(tradesCtrl.allTrades);
        } else {
          trendingTrades.clear();
          closingSoonTrades.clear();
        }
      }
    } catch (e) {
      debugPrint("Error syncing live trades in Marketplace: $e");
      if (trendingTrades.isEmpty) {
        _loadMockTrades();
      }
    }
  }

  void _loadMockTrades() {
    trendingTrades.assignAll([
      MarketplaceTradeItem(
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
      ),
    ]);

    closingSoonTrades.assignAll([
      MarketplaceTradeItem(
        id: 'trade_paddy12',
        title: '1 Acre Kharif Paddy Field',
        batchNumber: 'Plot T-12',
        riskBadge: 'Medium risk',
        location: 'Thanjavur, Tamil Nadu',
        inputAdvance: 18000,
        marketPriceRef: 24500,
        duration: '4 mo',
        bookingPercentage: 0.92,
        unitsBooked: 12,
        totalUnits: 13,
        unitsLeft: 1,
        timeRemainingBadge: '3 days to book',
        category: 'Crop fields',
      ),
      MarketplaceTradeItem(
        id: 'trade_biogas7',
        title: '150 Broiler Birds + Biogas Co-trade',
        batchNumber: 'Unit C-7',
        riskBadge: 'Low risk',
        location: 'Coimbatore, Tamil Nadu',
        inputAdvance: 19000,
        marketPriceRef: 24000,
        duration: '9 mo',
        bookingPercentage: 0.63,
        unitsBooked: 72,
        totalUnits: 100,
        unitsLeft: 28,
        timeRemainingBadge: '6 days to book',
        category: 'Poultry',
      ),
    ]);
  }

  void selectCategory(String name, String id) {
    selectedCategory.value = name;
    selectedCategoryId.value = id;
    performSearch();
  }

  void onSearchQueryChanged(String query) {
    if (query.isEmpty) {
      performSearch();
    }
  }

  Future<void> performSearch() async {
    final query = searchController.text.trim();
    final tradesCtrl = Get.isRegistered<TradesController>()
        ? Get.find<TradesController>()
        : Get.put(TradesController());

    // Use category_id (UUID) if one is selected, otherwise no filter
    final catId = selectedCategoryId.value.trim();
    final hasCategory = selectedCategory.value != 'All' && catId.isNotEmpty;

    await tradesCtrl.searchTrades(
      title: query.isNotEmpty ? query : null,
      categoryId: hasCategory ? catId : null,
    );
  }

  void selectClosingFilter(String filter) {
    selectedClosingFilter.value = filter;
  }

  void navigateToTradeDetail(MarketplaceTradeItem trade) {
    AppRouter.push(AppRoutes.tradeDetail, extra: trade);
  }

  void navigateToBookingClosingSoon() {
    AppRouter.push(AppRoutes.bookingClosingSoon);
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
