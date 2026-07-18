import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../trades/controller/trades_controller.dart';
import '../../trades/model/trade_model.dart';

class FpcBatchDeal {
  final String id;
  final String title;
  final String batchNumber;
  final String status; // 'Growing', 'Open for booking', 'Sold - Settled'
  final String? buyerName;
  final String? farmerPartnerName;
  final String? unitOrLotInfo;
  final double? bookingPercentage;
  final double? inputAdvance;
  final double? estimatedMarketPrice;
  final TradeModel? rawTradeModel;
  final String? coverImage;

  FpcBatchDeal({
    required this.id,
    required this.title,
    required this.batchNumber,
    required this.status,
    this.buyerName,
    this.farmerPartnerName,
    this.unitOrLotInfo,
    this.bookingPercentage,
    this.inputAdvance,
    this.estimatedMarketPrice,
    this.rawTradeModel,
    this.coverImage,
  });
}

class FpcDashboardController extends GetxController {
  final RxString selectedTab = 'Active'.obs; // 'Active', 'Awaiting action', 'Completed'

  final RxInt activeDealsCount = 0.obs;
  final RxInt farmerPartnersCount = 0.obs;
  final RxDouble avgRating = 4.8.obs;

  final RxList<FpcBatchDeal> deals = <FpcBatchDeal>[].obs;

  @override
  void onInit() {
    super.onInit();
    final tradesCtrl = Get.isRegistered<TradesController>()
        ? Get.find<TradesController>()
        : Get.put(TradesController());

    ever(tradesCtrl.allTrades, (_) => _updateDealsFromList(tradesCtrl.allTrades));
    ever(tradesCtrl.farmersList, (_) => _updateFarmersCount(tradesCtrl.farmersList));
    ever(tradesCtrl.totalFarmersCount, (_) => _updateFarmersCount(tradesCtrl.farmersList));
    ever(tradesCtrl.totalBookedTradesCount, (_) => _updateActiveDealsCount());
    ever(tradesCtrl.bookedTradeIds, (_) => _updateActiveDealsCount());

    if (tradesCtrl.allTrades.isNotEmpty) {
      _updateDealsFromList(tradesCtrl.allTrades);
    } else {
      _loadMockDeals();
    }
    if (tradesCtrl.farmersList.isNotEmpty || tradesCtrl.totalFarmersCount.value > 0) {
      _updateFarmersCount(tradesCtrl.farmersList);
    }

    _syncLiveDeals();
  }

  void _updateFarmersCount(List<dynamic> farmers) {
    final tradesCtrl = Get.isRegistered<TradesController>() ? Get.find<TradesController>() : null;
    if (tradesCtrl != null && tradesCtrl.totalFarmersCount.value > 0) {
      farmerPartnersCount.value = tradesCtrl.totalFarmersCount.value;
    } else if (farmers.isNotEmpty) {
      farmerPartnersCount.value = farmers.length;
    } else {
      farmerPartnersCount.value = 0;
    }
  }

  void _updateActiveDealsCount() {
    final tradesCtrl = Get.isRegistered<TradesController>() ? Get.find<TradesController>() : null;
    if (tradesCtrl != null && tradesCtrl.totalBookedTradesCount.value > 0) {
      activeDealsCount.value = tradesCtrl.totalBookedTradesCount.value;
    } else if (tradesCtrl != null && tradesCtrl.bookedTradeIds.isNotEmpty) {
      activeDealsCount.value = tradesCtrl.bookedTradeIds.length;
    } else {
      activeDealsCount.value = deals.where((d) => d.status != 'Sold - Settled').length;
    }
  }

  void _updateDealsFromList(List<TradeModel> tradesList) {
    if (tradesList.isNotEmpty) {
      final tradesCtrl = Get.isRegistered<TradesController>() ? Get.find<TradesController>() : null;
      final farmers = tradesCtrl?.farmersList ?? [];

      final liveDeals = tradesList.map((t) {
        String? fName = t.farmerName;
        if ((fName == null || fName.trim().isEmpty || fName == 'Assigned Partner') && t.farmerId != null && t.farmerId!.isNotEmpty) {
          final foundFarmer = farmers.firstWhereOrNull((f) => f.id == t.farmerId || f.userId == t.farmerId);
          if (foundFarmer != null) {
            fName = foundFarmer.name;
          }
        }
        fName = (fName != null && fName.trim().isNotEmpty) ? fName.trim() : (t.farmerId != null && t.farmerId!.length >= 6 ? 'Partner (${t.farmerId!.substring(0, 6)})' : 'Assigned Partner');

        String? bName = t.buyerName;
        if (bName != null && bName.trim().isEmpty) bName = null;
        if (bName == null && t.bookedSlots > 0) {
          bName = 'Booked Buyer';
        }

        return FpcBatchDeal(
          id: t.id,
          title: t.title,
          batchNumber: t.lotIdentifier,
          status: t.tradeStatus == 'OPEN' ? 'Open for booking' : (t.tradeStatus == 'CLOSED' ? 'Sold - Settled' : 'Growing'),
          buyerName: bName,
          farmerPartnerName: fName,
          unitOrLotInfo: '${t.quantity} ${t.unit}',
          bookingPercentage: t.bookingPercentage,
          inputAdvance: t.inputAdvance,
          estimatedMarketPrice: t.estimatedMarketPrice,
          rawTradeModel: t,
          coverImage: t.coverImage,
        );
      }).toList();

      deals.assignAll(liveDeals);
      _updateActiveDealsCount();
    }
  }

  Future<void> _syncLiveDeals() async {
    try {
      final tradesCtrl = Get.isRegistered<TradesController>()
          ? Get.find<TradesController>()
          : Get.put(TradesController());
      await Future.wait([
        tradesCtrl.fetchTrades(),
        tradesCtrl.fetchFarmers(),
        tradesCtrl.fetchBookedTrades(),
      ]);
      _updateDealsFromList(tradesCtrl.allTrades);
      _updateFarmersCount(tradesCtrl.farmersList);
      _updateActiveDealsCount();
    } catch (e) {
      debugPrint("Error syncing live deals in FpcDashboardController: $e");
    }
  }

  Future<void> refreshData() async {
    await _syncLiveDeals();
  }

  void _loadMockDeals() {
    deals.assignAll([
      FpcBatchDeal(
        id: 'deal_1',
        title: '100 Broiler Birds',
        batchNumber: 'Batch #24',
        status: 'Growing',
        buyerName: 'Arjun M.',
        farmerPartnerName: 'Murugan Selvam',
        inputAdvance: 12500,
        estimatedMarketPrice: 16500,
      ),
      FpcBatchDeal(
        id: 'deal_2',
        title: '150 Broiler + Biogas',
        batchNumber: 'Unit C-7',
        status: 'Open for booking',
        bookingPercentage: 0.63,
        farmerPartnerName: 'Karthik Raja',
        inputAdvance: 20000,
        estimatedMarketPrice: 28000,
      ),
      FpcBatchDeal(
        id: 'deal_3',
        title: '1 Acre Kharif Paddy',
        batchNumber: 'Plot T-12',
        status: 'Sold - Settled',
        buyerName: 'Arjun M.',
        farmerPartnerName: 'Ramesh Iyer',
        inputAdvance: 15000,
        estimatedMarketPrice: 22000,
      ),
    ]);
  }

  void selectTab(String tab) {
    selectedTab.value = tab;
  }

  List<FpcBatchDeal> get filteredDeals {
    if (selectedTab.value == 'Active') {
      return deals.where((d) => d.status == 'Growing' || d.status == 'Open for booking').toList();
    } else if (selectedTab.value == 'Awaiting action') {
      return deals.where((d) => d.status == 'Open for booking').toList();
    } else {
      return deals.where((d) => d.status == 'Sold - Settled').toList();
    }
  }
}
