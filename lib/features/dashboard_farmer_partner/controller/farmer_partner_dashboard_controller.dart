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
    final tradesCtrl = Get.isRegistered<TradesController>()
        ? Get.find<TradesController>()
        : Get.put(TradesController());

    ever(tradesCtrl.farmerAssignedTrades, (_) => _syncLiveBatches());
    ever(tradesCtrl.allTrades, (_) => _syncLiveBatches());

    _loadMockBatches();
    _syncLiveBatches();
  }

  Future<void> refreshBatches() async {
    final tradesCtrl = Get.isRegistered<TradesController>()
        ? Get.find<TradesController>()
        : Get.put(TradesController());
    await tradesCtrl.fetchTrades(forceRefresh: true);
  }

  void _syncLiveBatches() {
    try {
      final tradesCtrl = Get.isRegistered<TradesController>()
          ? Get.find<TradesController>()
          : Get.put(TradesController());
      if (tradesCtrl.allTrades.isEmpty && !tradesCtrl.isLoadingTrades.value) {
        tradesCtrl.fetchTrades();
      }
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
          DateTime? startDate;
          DateTime? endDate;

          if (t.bookingStartDate != null && t.bookingStartDate!.trim().isNotEmpty && t.bookingStartDate != 'null') {
            startDate = DateTime.tryParse(t.bookingStartDate!.trim());
          }
          if (startDate == null && t.productionStartDate != null && t.productionStartDate!.trim().isNotEmpty && t.productionStartDate != 'null') {
            startDate = DateTime.tryParse(t.productionStartDate!.trim());
          }
          if (startDate == null && t.createdAt != null && t.createdAt!.trim().isNotEmpty && t.createdAt != 'null') {
            startDate = DateTime.tryParse(t.createdAt!.trim());
          }
          startDate ??= DateTime.now();

          if (t.bookingEndDate != null && t.bookingEndDate!.trim().isNotEmpty && t.bookingEndDate != 'null') {
            endDate = DateTime.tryParse(t.bookingEndDate!.trim());
          } else if (t.expectedSaleDate != null && t.expectedSaleDate!.trim().isNotEmpty && t.expectedSaleDate != 'null') {
            endDate = DateTime.tryParse(t.expectedSaleDate!.trim());
          }

          if (endDate != null) {
            final calcDur = endDate.difference(startDate).inDays;
            if (calcDur > 0) dur = calcDur;
          } else {
            endDate = startDate.add(Duration(days: dur));
          }

          final now = DateTime.now();
          int curDay = 1;
          if (now.isAfter(startDate)) {
            curDay = now.difference(startDate).inDays + 1;
          }
          if (curDay > dur) curDay = dur;
          if (curDay < 1) curDay = 1;

          int remaining = (dur - curDay).clamp(0, dur);

          final tradeStatusUpper = t.tradeStatus.toUpperCase();
          final isCompleted = tradeStatusUpper == 'COMPLETED' ||
              tradeStatusUpper == 'CLOSED' ||
              now.isAfter(endDate);

          final batchStatus = isCompleted ? 'Completed' : 'Growing';

          return FarmerPartnerBatch(
            id: t.id,
            title: (t.title.isNotEmpty && t.title != 'null') ? t.title : 'Lot #${t.tradeCode}',
            batchNumber: (t.lotIdentifier.isNotEmpty && t.lotIdentifier != 'null') ? t.lotIdentifier : 'Lot #${t.tradeCode}',
            status: batchStatus,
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
        avgRating.value = 0.0;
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
    await refreshBatches();
  }

  void _loadMockBatches() {
    batches.clear();
  }

  void selectTab(String tab) {
    selectedTab.value = tab;
  }

  List<FarmerPartnerBatch> get filteredBatches {
    final isTabActive = selectedTab.value.toLowerCase().contains('active');
    if (isTabActive) {
      return batches.where((b) => b.status == 'Growing').toList();
    } else {
      return batches.where((b) => b.status == 'Completed').toList();
    }
  }
}
