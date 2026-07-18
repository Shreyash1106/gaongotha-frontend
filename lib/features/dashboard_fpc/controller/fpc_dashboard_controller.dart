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
    this.rawTradeModel,
    this.coverImage,
  });
}

class FpcDashboardController extends GetxController {
  final RxString selectedTab = 'Active'.obs; // 'Active', 'Awaiting action', 'Completed'

  final RxInt activeDealsCount = 6.obs;
  final RxInt farmerPartnersCount = 12.obs;
  final RxDouble avgRating = 4.8.obs;

  final RxList<FpcBatchDeal> deals = <FpcBatchDeal>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadMockDeals();
    _syncLiveDeals();
    final tradesCtrl = Get.isRegistered<TradesController>()
        ? Get.find<TradesController>()
        : Get.put(TradesController());
    ever(tradesCtrl.allTrades, (_) => _updateDealsFromList(tradesCtrl.allTrades));
  }

  void _updateDealsFromList(List<TradeModel> tradesList) {
    if (tradesList.isNotEmpty) {
      final liveDeals = tradesList.map((t) => FpcBatchDeal(
            id: t.id,
            title: t.title,
            batchNumber: t.lotIdentifier,
            status: t.tradeStatus == 'OPEN' ? 'Open for booking' : (t.tradeStatus == 'CLOSED' ? 'Sold - Settled' : 'Growing'),
            buyerName: t.bookedSlots > 0 ? 'Assigned Buyer' : null,
            farmerPartnerName: 'Assigned Partner',
            bookingPercentage: t.bookingPercentage,
            rawTradeModel: t,
            coverImage: t.coverImage,
          )).toList();

      deals.assignAll(liveDeals);
      activeDealsCount.value = deals.where((d) => d.status != 'Sold - Settled').length;
    }
  }

  Future<void> _syncLiveDeals() async {
    try {
      final tradesCtrl = Get.isRegistered<TradesController>()
          ? Get.find<TradesController>()
          : Get.put(TradesController());
      await tradesCtrl.fetchTrades();
      _updateDealsFromList(tradesCtrl.allTrades);
    } catch (e) {
      debugPrint("Error syncing live deals in FpcDashboardController: $e");
    }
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
      ),
      FpcBatchDeal(
        id: 'deal_2',
        title: '150 Broiler + Biogas',
        batchNumber: 'Unit C-7',
        status: 'Open for booking',
        bookingPercentage: 0.63,
        farmerPartnerName: 'Karthik Raja',
      ),
      FpcBatchDeal(
        id: 'deal_3',
        title: '1 Acre Kharif Paddy',
        batchNumber: 'Plot T-12',
        status: 'Sold - Settled',
        buyerName: 'Arjun M.',
        farmerPartnerName: 'Ramesh Iyer',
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
