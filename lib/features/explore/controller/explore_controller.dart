import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../model/fpc_model.dart';
import '../../trades/controller/trades_controller.dart';
import '../../trades/model/trade_model.dart';
import '../../trades/model/farmer_model.dart';
import '../../trades/model/category_model.dart';

class ExploreController extends GetxController {
  // ── Tabs ──────────────────────────────────────────────
  final RxInt selectedTabIndex = 0.obs; // 0=Trades, 1=Farmers, 2=FPCs

  // ── Loading ───────────────────────────────────────────
  final RxBool isLoadingFpcs = false.obs;
  final RxBool isLoadingTrades = false.obs;
  final RxBool isLoadingFarmers = false.obs;

  // ── Data ─────────────────────────────────────────────
  final RxList<TradeModel> trades = <TradeModel>[].obs;
  final RxList<FarmerModel> farmers = <FarmerModel>[].obs;
  final RxList<FpcModel> fpcs = <FpcModel>[].obs;
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;

  // ── Trade Filters ─────────────────────────────────────
  final RxString searchQuery = ''.obs;
  final RxString selectedCategoryId = 'all'.obs;
  final RxString selectedLocation = 'Any'.obs;
  final RxString selectedSort = 'Newest'.obs;
  final RxString selectedRisk = 'Any'.obs;

  // ── Farmer/FPC Filters ───────────────────────────────
  final RxString farmerLocation = 'Any'.obs;
  final RxString farmerMinRating = 'Any'.obs;
  final RxString farmerTag = 'Any'.obs;
  final RxString fpcLocation = 'Any'.obs;
  final RxString fpcMinRating = 'Any'.obs;
  final RxString fpcTag = 'Any'.obs;

  @override
  void onInit() {
    super.onInit();
    _syncFromTradesController();
    fetchFpcs();
  }

  void _syncFromTradesController() {
    final tradesCtrl = Get.isRegistered<TradesController>()
        ? Get.find<TradesController>()
        : Get.put(TradesController(), permanent: true);

    trades.assignAll(tradesCtrl.allTrades);
    farmers.assignAll(tradesCtrl.farmersList);
    categories.assignAll(tradesCtrl.categoriesList);

    // React to changes and notify GetBuilder
    ever<List<TradeModel>>(tradesCtrl.allTrades, (list) {
      trades.assignAll(list);
      update();
    });
    ever<List<FarmerModel>>(tradesCtrl.farmersList, (list) {
      farmers.assignAll(list);
      update();
    });
    ever<List<CategoryModel>>(tradesCtrl.categoriesList, (list) {
      categories.assignAll(list);
      update();
    });
    ever<bool>(tradesCtrl.isLoadingTrades, (v) {
      isLoadingTrades.value = v;
      update();
    });
    ever<bool>(tradesCtrl.isLoadingFarmers, (v) {
      isLoadingFarmers.value = v;
      update();
    });
  }

  Future<void> fetchFpcs() async {
    try {
      isLoadingFpcs.value = true;
      update();
      // API not ready yet — will integrate later
      // final response = await _networkService.getRequest(
      //   EndPoint.fpcsUrl,
      //   baseUrl: EndPoint.appBaseUrl,
      // );
      await Future.delayed(const Duration(milliseconds: 600)); // simulate load
      fpcs.clear();
    } catch (e) {
      debugPrint('Error fetching FPCs: $e');
    } finally {
      isLoadingFpcs.value = false;
      update();
    }
  }

  Future<void> refreshAll() async {
    final tradesCtrl = Get.isRegistered<TradesController>()
        ? Get.find<TradesController>()
        : Get.put(TradesController(), permanent: true);
    await tradesCtrl.fetchTrades();
    await tradesCtrl.fetchFarmers();
    await tradesCtrl.fetchCategories();
    await fetchFpcs();
  }

  // ── Filtered Trades ───────────────────────────────────
  List<TradeModel> get filteredTrades {
    var list = trades.toList();

    // Search
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((t) {
        return t.title.toLowerCase().contains(q) ||
            (t.location?.toLowerCase().contains(q) ?? false) ||
            t.productionType.toLowerCase().contains(q) ||
            t.tradeCode.toLowerCase().contains(q);
      }).toList();
    }

    // Category
    if (selectedCategoryId.value != 'all') {
      list = list.where((t) => t.categoryId == selectedCategoryId.value).toList();
    }

    // Risk filter (based on booking percentage)
    if (selectedRisk.value != 'Any') {
      list = list.where((t) {
        final pct = t.bookingPercentage;
        switch (selectedRisk.value) {
          case 'Low':    return pct < 30;
          case 'Medium': return pct >= 30 && pct < 70;
          case 'High':   return pct >= 70;
          default:       return true;
        }
      }).toList();
    }

    // Sort
    if (selectedSort.value == 'Newest') {
      list.sort((a, b) => (b.createdAt ?? '').compareTo(a.createdAt ?? ''));
    } else if (selectedSort.value == 'Oldest') {
      list.sort((a, b) => (a.createdAt ?? '').compareTo(b.createdAt ?? ''));
    } else if (selectedSort.value == 'Price') {
      list.sort((a, b) => b.estimatedMarketPrice.compareTo(a.estimatedMarketPrice));
    }

    return list;
  }

  // ── Filtered Farmers ──────────────────────────────────
  List<FarmerModel> get filteredFarmers {
    var list = farmers.toList();
    if (farmerLocation.value != 'Any') {
      list = list.where((f) =>
          f.address?.toLowerCase().contains(farmerLocation.value.toLowerCase()) ?? false
      ).toList();
    }
    return list;
  }

  // ── Filtered FPCs ─────────────────────────────────────
  List<FpcModel> get filteredFpcs {
    var list = fpcs.toList();
    if (fpcLocation.value != 'Any') {
      list = list.where((f) =>
          f.region.toLowerCase().contains(fpcLocation.value.toLowerCase())
      ).toList();
    }
    if (fpcMinRating.value != 'Any') {
      final minR = double.tryParse(fpcMinRating.value) ?? 0;
      list = list.where((f) => f.rating >= minR).toList();
    }
    return list;
  }

  String riskLabel(TradeModel t) {
    final pct = t.bookingPercentage;
    if (pct >= 70) return 'High risk';
    if (pct >= 30) return 'Medium risk';
    return 'Low risk';
  }

  Color riskColor(TradeModel t) {
    final pct = t.bookingPercentage;
    if (pct >= 70) return const Color(0xFFEF4444);
    if (pct >= 30) return const Color(0xFFF59E0B);
    return const Color(0xFF10B981);
  }
}
