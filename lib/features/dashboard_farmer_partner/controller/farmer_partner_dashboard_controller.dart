import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../trades/controller/trades_controller.dart';
import '../../trades/model/trade_model.dart';

class FarmerPartnerBatch {
  final String id;
  final String title;
  final String batchNumber;
  final String status; // 'Growing', 'Completed'
  final String fpcName;
  final String farmLocation;
  final int currentDay;
  final int totalDays;
  final int daysRemaining;
  final String? coverImage;
  final TradeModel? rawTradeModel;

  FarmerPartnerBatch({
    required this.id,
    required this.title,
    required this.batchNumber,
    required this.status,
    required this.fpcName,
    required this.farmLocation,
    required this.currentDay,
    required this.totalDays,
    required this.daysRemaining,
    this.coverImage,
    this.rawTradeModel,
  });
}

class FarmerPartnerDashboardController extends GetxController {
  final RxString selectedTab = 'Active'.obs; // 'Active', 'Completed'

  final RxInt activeBatchesCount = 0.obs;
  final RxInt completedBatchesCount = 0.obs;
  final RxDouble avgRating = 0.0.obs;

  final RxList<FarmerPartnerBatch> batches = <FarmerPartnerBatch>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadMockBatches();
    _syncLiveBatches();
  }

  Future<void> _syncLiveBatches() async {
    try {
      final tradesCtrl = Get.isRegistered<TradesController>()
          ? Get.find<TradesController>()
          : Get.put(TradesController());
      await tradesCtrl.fetchTrades();
      final assigned = tradesCtrl.farmerAssignedTrades;
      batches.clear();
      if (assigned.isNotEmpty) {
        final liveBatches = assigned.map((t) {
          final fpc = (t.fpcName != null && t.fpcName!.trim().isNotEmpty && t.fpcName != 'null')
              ? t.fpcName!
              : (t.fpcId != null && t.fpcId!.trim().isNotEmpty && t.fpcId != 'null' ? 'FPC Partner' : 'Assigned FPC');
          final loc = (t.location != null && t.location!.trim().isNotEmpty && t.location != 'null')
              ? t.location!
              : (t.productionType.isNotEmpty && t.productionType != 'null' ? '${t.productionType} Farm' : 'Farm Location');

          int dur = t.durationDays > 0 ? t.durationDays : 90;
          int curDay = 1;
          if (t.productionStartDate != null && t.productionStartDate!.isNotEmpty) {
            try {
              final start = DateTime.parse(t.productionStartDate!);
              curDay = DateTime.now().difference(start).inDays.clamp(1, dur);
            } catch (_) {}
          } else if (t.createdAt != null && t.createdAt!.isNotEmpty) {
            try {
              final start = DateTime.parse(t.createdAt!);
              curDay = DateTime.now().difference(start).inDays.clamp(1, dur);
            } catch (_) {}
          }
          int remaining = (dur - curDay).clamp(0, dur);

          return FarmerPartnerBatch(
            id: t.id,
            title: (t.title.isNotEmpty && t.title != 'null') ? t.title : 'Lot #${t.tradeCode}',
            batchNumber: (t.lotIdentifier.isNotEmpty && t.lotIdentifier != 'null') ? t.lotIdentifier : 'Lot #${t.tradeCode}',
            status: t.tradeStatus.toUpperCase() == 'OPEN' || t.tradeStatus.toUpperCase() == 'GROWING' ? 'Growing' : 'Completed',
            fpcName: fpc,
            farmLocation: loc,
            currentDay: curDay,
            totalDays: dur,
            daysRemaining: remaining,
            coverImage: t.coverImage,
            rawTradeModel: t,
          );
        }).toList();

        batches.assignAll(liveBatches);
        activeBatchesCount.value = batches.where((b) => b.status == 'Growing').length;
        completedBatchesCount.value = batches.where((b) => b.status == 'Completed').length;
        avgRating.value = 0.0; // Dynamic rating calculation can be plugged in when rating API is available
      } else {
        activeBatchesCount.value = 0;
        completedBatchesCount.value = 0;
        avgRating.value = 0.0;
      }
    } catch (e) {
      debugPrint("Error syncing live batches in FarmerPartnerDashboard: $e");
    }
  }

  Future<void> refreshData() async {
    await _syncLiveBatches();
  }

  void _loadMockBatches() {
    batches.clear();
  }

  void selectTab(String tab) {
    selectedTab.value = tab;
  }

  List<FarmerPartnerBatch> get filteredBatches {
    if (selectedTab.value == 'Active') {
      return batches.where((b) => b.status == 'Growing').toList();
    } else {
      return batches.where((b) => b.status == 'Completed').toList();
    }
  }
}
