import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../../utils/dependency_locator.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../../../utils/networks/toast_services/toast_services.dart';
import '../model/category_model.dart';
import '../model/farmer_model.dart';
import '../model/trade_model.dart';
import 'package:dio/dio.dart';
import '../repo/trade_repository.dart';
import '../repo/trade_repository_impl.dart';

class TradeUpdateItem {
  final String authorInitials;
  final String authorName;
  final String dayLabel;
  final String updateType; // 'Photo update', 'Video update', 'Text update', 'Milestone'
  final String caption;
  final String? imageUrl;

  TradeUpdateItem({
    required this.authorInitials,
    required this.authorName,
    required this.dayLabel,
    required this.updateType,
    required this.caption,
    this.imageUrl,
  });
}

class BuyerContractItem {
  final String id;
  final String title;
  final String batchOrUnit;
  final String statusBadge; // 'Growing - Day 42/120', 'Active - Day 150/365', 'Sold - Proceeds credited'
  final String location;
  final double inputAdvancePaid;
  final double marketPriceRef;
  final String duration;
  final bool isCompleted;
  final String? coverImage;

  BuyerContractItem({
    required this.id,
    required this.title,
    required this.batchOrUnit,
    required this.statusBadge,
    required this.location,
    required this.inputAdvancePaid,
    required this.marketPriceRef,
    required this.duration,
    required this.isCompleted,
    this.coverImage,
  });
}

class TradesController extends GetxController {
  final TradeRepository? repo;
  TradesController({TradeRepository? repo})
      : repo = repo ??
            (getIt.isRegistered<TradeRepository>()
                ? getIt<TradeRepository>()
                : TradeRepositoryImpl());

  // API Trade, Category & Farmer Lists
  final RxList<TradeModel> allTrades = <TradeModel>[].obs;
  final RxList<TradeModel> fpcTrades = <TradeModel>[].obs;
  final RxList<TradeModel> farmerAssignedTrades = <TradeModel>[].obs;
  final RxList<CategoryModel> categoriesList = <CategoryModel>[].obs;
  final RxList<FarmerModel> farmersList = <FarmerModel>[].obs;
  final RxBool isLoadingTrades = false.obs;
  final RxBool isLoadingCategories = false.obs;
  final RxBool isLoadingFarmers = false.obs;
  final RxBool isCreatingTrade = false.obs;
  final RxBool isDeletingTrade = false.obs;
  final Rx<TradeModel?> activeDetailTrade = Rx<TradeModel?>(null);
  final RxBool isLoadingDetailTrade = false.obs;

  // Deal Status stepper for Manage Trade Deal
  final RxList<String> dealStatuses = <String>[
    'Signed',
    'Chicks placed',
    'Growth phase',
    'Ready for harvest',
  ].obs;
  final RxInt currentDealStatusIndex = 2.obs; // 'Growth phase' active

  // Recent Updates list
  final RxList<TradeUpdateItem> recentUpdates = <TradeUpdateItem>[].obs;

  // Post Update form
  final RxString selectedUpdateType = 'Photo'.obs; // 'Text', 'Photo', 'Video', 'Milestone'
  late TextEditingController captionController;
  final RxString attachedMediaPath = ''.obs;
  final RxBool isSubmittingUpdate = false.obs;

  final RxString selectedMyTradesTab = 'Active (2)'.obs; // 'Active (2)', 'Completed (1)', 'All'
  final RxList<BuyerContractItem> myContracts = <BuyerContractItem>[].obs;
  final RxSet<String> bookedTradeIds = <String>{}.obs;
  final RxSet<String> savedTradeIds = <String>{}.obs;
  final RxInt totalFarmersCount = 0.obs;
  final RxInt totalBookedTradesCount = 0.obs;
  final RxMap<String, TradeModel> savedTradesCache = <String, TradeModel>{}.obs;

  // Trade Detail active tab
  final RxString selectedDetailTab = 'Overview'.obs; // 'Overview', 'Timeline', 'Docs'

  @override
  void onInit() {
    super.onInit();
    captionController = TextEditingController();
    _loadSavedTrades();
    _loadInitialData();

    // Listen to changes in savedTradeIds to load details
    ever(savedTradeIds, (_) {
      loadSavedTradesDetails();
    });

    // Also listen to allTrades to sync cache when allTrades is loaded
    ever(allTrades, (_) {
      loadSavedTradesDetails();
    });

    fetchTrades();
    fetchBookedTrades();
    fetchSavedTrades();
    fetchCategories();
    fetchFarmers();
  }

  void _loadSavedTrades() {
    final storage = GetStorage();
    final List<dynamic>? saved = storage.read('saved_trade_ids');
    if (saved != null) {
      savedTradeIds.addAll(saved.cast<String>());
    }
  }

  Future<void> loadSavedTradesDetails() async {
    if (repo == null) return;
    final storage = GetStorage();
    final List<String> errors = [];
    final List<String> staleIds = [];

    for (final tId in savedTradeIds) {
      if (!savedTradesCache.containsKey(tId)) {
        final local = allTrades.firstWhereOrNull((item) => item.id == tId);
        if (local != null) {
          savedTradesCache[tId] = local;
        } else {
          try {
            final fetched = await repo!.getTradeById(tId);
            savedTradesCache[tId] = fetched;
          } catch (e) {
            final errStr = "Error loading saved trade $tId: $e";
            debugPrint(errStr);
            errors.add(errStr);
            if (e.toString().contains('404')) {
              staleIds.add(tId);
            }
          }
        }
      }
    }

    if (staleIds.isNotEmpty) {
      savedTradeIds.removeAll(staleIds);
      storage.write('saved_trade_ids', savedTradeIds.toList());
    }

    if (errors.isNotEmpty) {
      storage.write('debug_load_errors', errors.join('\n'));
    } else {
      storage.write('debug_load_errors', 'No errors');
    }
  }

  Future<void> fetchSavedTrades() async {
    if (repo == null) return;
    try {
      final savedList = await repo!.getSavedTrades();
      final ids = <String>{};
      for (final t in savedList) {
        ids.add(t.id);
        savedTradesCache[t.id] = t;
      }
      savedTradeIds.assignAll(ids);
      final storage = GetStorage();
      storage.write('saved_trade_ids', savedTradeIds.toList());
      update();
    } catch (e) {
      debugPrint("Error fetching saved trades: $e");
    }
  }

  Future<void> fetchCategories() async {
    if (repo == null) return;
    try {
      isLoadingCategories.value = true;
      final fetched = await repo!.getAllCategories();
      categoriesList.assignAll(fetched);
    } catch (e) {
      debugPrint("Error fetching categories: $e");
    } finally {
      isLoadingCategories.value = false;
    }
  }

  Future<void> fetchFarmers() async {
    if (repo == null) return;
    try {
      isLoadingFarmers.value = true;
      final fetched = await repo!.getAllFarmers();
      farmersList.assignAll(fetched);
      if (repo is TradeRepositoryImpl && (repo as TradeRepositoryImpl).lastFarmersTotalCount > 0) {
        totalFarmersCount.value = (repo as TradeRepositoryImpl).lastFarmersTotalCount;
      } else {
        totalFarmersCount.value = farmersList.length;
      }
    } catch (e) {
      debugPrint("Error fetching farmers: $e");
    } finally {
      isLoadingFarmers.value = false;
    }
  }

  Future<TradeModel?> fetchTradeDetail(String tradeId) async {
    if (repo == null || tradeId.isEmpty) return null;
    try {
      isLoadingDetailTrade.value = true;
      final t = await repo!.getTradeById(tradeId);
      activeDetailTrade.value = t;
      final idx = allTrades.indexWhere((item) => item.id == t.id);
      if (idx != -1) {
        allTrades[idx] = t;
      }
      return t;
    } catch (e) {
      debugPrint("Error fetching trade detail by id: $e");
      return null;
    } finally {
      isLoadingDetailTrade.value = false;
    }
  }

  Future<void> fetchTrades({Map<String, dynamic>? queryParameters}) async {
    if (repo == null) return;
    try {
      isLoadingTrades.value = true;
      final fetched = await repo!.getAllTrades(queryParameters: queryParameters);
      allTrades.assignAll(fetched);

      final storage = GetStorage();
      final currentUserId = storage.read(LocalStorageKeyStrings.loggedInUserId)?.toString() ?? '';
      final userType = (storage.read(LocalStorageKeyStrings.userType) ?? '').toString().toLowerCase();
      final roleName = (storage.read('roleName') ?? storage.read('role_name') ?? '').toString().toLowerCase();
      final isBuyer = userType == 'buyer' || roleName == 'buyer';
      final isFarmer = userType == 'farmer' || userType == 'farmer_partner' || roleName == 'farmer' || roleName == 'farmer_partner';
      final isFpc = userType == 'fpc' || roleName == 'fpc';

      if (isBuyer) {
        // Buyer sees all trades that aren't already booked
        fpcTrades.assignAll(allTrades.where((t) => !bookedTradeIds.contains(t.id)).toList());
        farmerAssignedTrades.assignAll(allTrades);
      } else if (isFpc) {
        fpcTrades.assignAll(
          allTrades.where((t) =>
              t.fpcId == currentUserId ||
              t.createdBy == currentUserId ||
              userType == 'fpc').toList(),
        );
      } else {
        fpcTrades.assignAll(allTrades);
      }

      if (isFarmer && currentUserId.isNotEmpty) {
        if (farmersList.isEmpty) {
          await fetchFarmers();
        }
        final matchedFarmer = farmersList.firstWhereOrNull(
          (f) => f.userId == currentUserId || f.id == currentUserId,
        );
        final possibleIds = <String>{currentUserId};
        final roleId = storage.read('role_id')?.toString() ?? storage.read(LocalStorageKeyStrings.roleId)?.toString() ?? '';
        if (roleId.isNotEmpty) possibleIds.add(roleId);
        if (matchedFarmer != null) {
          possibleIds.add(matchedFarmer.id);
          possibleIds.add(matchedFarmer.userId);
        }

        final filtered = allTrades.where((t) =>
            possibleIds.contains(t.farmerId) ||
            possibleIds.contains(t.createdBy)).toList();

        farmerAssignedTrades.assignAll(filtered);
      } else if (!isBuyer) {
        farmerAssignedTrades.assignAll(allTrades);
      }

      await fetchBookedTrades();
    } catch (e) {
      debugPrint("Error fetching trades: $e");
    } finally {
      isLoadingTrades.value = false;
    }
  }

  Future<void> fetchBookedTrades() async {
    if (repo == null) return;
    try {
      final bookedList = await repo!.getAllBookedTrades();
      final contracts = <BuyerContractItem>[];
      final bookedIds = <String>{};

      for (final b in bookedList) {
        final tradeId = b['trade_id']?.toString() ?? '';
        if (tradeId.isEmpty) continue;
        bookedIds.add(tradeId);

        TradeModel? matched = allTrades.firstWhereOrNull((t) => t.id == tradeId);
        if (matched == null) {
          try {
            matched = await repo!.getTradeById(tradeId);
          } catch (_) {}
        }

        if (matched != null) {
          final isActive = b['is_active'] == true &&
              matched.tradeStatus.toUpperCase() != 'CLOSED' &&
              matched.tradeStatus.toUpperCase() != 'COMPLETED';
          final durationDaysVal = matched.durationDays > 0 ? matched.durationDays : 120;
          final statusBadge = !isActive ? 'Sold - Proceeds credited' : 'Active - Day 1/$durationDaysVal';
          final title = matched.title.isNotEmpty ? matched.title : 'Trade #${matched.tradeCode}';
          final batchOrUnit = '${matched.quantity.toInt()} ${matched.unit} • ${matched.breedOrVariety}';
          final location = matched.location ?? matched.fpcName ?? 'Maharashtra';

          contracts.add(
            BuyerContractItem(
              id: b['id']?.toString() ?? matched.id,
              title: title,
              batchOrUnit: batchOrUnit,
              statusBadge: statusBadge,
              location: location,
              inputAdvancePaid: matched.inputAdvance,
              marketPriceRef: matched.estimatedMarketPrice,
              duration: '$durationDaysVal Days',
              isCompleted: !isActive,
              coverImage: matched.coverImage,
            ),
          );
        }
      }

      bookedTradeIds.assignAll(bookedIds);
      myContracts.assignAll(contracts);
      if (repo is TradeRepositoryImpl && (repo as TradeRepositoryImpl).lastBookedTradesTotalCount > 0) {
        totalBookedTradesCount.value = (repo as TradeRepositoryImpl).lastBookedTradesTotalCount;
      } else {
        totalBookedTradesCount.value = bookedList.length;
      }
      _filterForBuyerIfApplicable();
    } catch (e) {
      debugPrint("Error fetching booked trades: $e");
    }
  }

  void _filterForBuyerIfApplicable() {
    final storage = GetStorage();
    final userType = (storage.read(LocalStorageKeyStrings.userType) ?? '').toString().toLowerCase();
    final roleName = (storage.read('roleName') ?? storage.read('role_name') ?? '').toString().toLowerCase();
    final isBuyer = userType == 'buyer' || roleName == 'buyer';
    if (isBuyer) {
      fpcTrades.assignAll(allTrades.where((t) => !bookedTradeIds.contains(t.id)).toList());
    }
  }

  Future<void> searchTrades({
    String? title,
    String? categoryId,
    String? productionType,
    String? status,
  }) async {
    final params = <String, dynamic>{};
    if (title != null && title.trim().isNotEmpty) params['title'] = title.trim();
    if (categoryId != null && categoryId.trim().isNotEmpty) params['category_id'] = categoryId.trim();
    if (productionType != null && productionType.trim().isNotEmpty) params['production_type'] = productionType.trim();
    if (status != null && status.trim().isNotEmpty) params['trade_status'] = status.trim();

    await fetchTrades(queryParameters: params.isNotEmpty ? params : null);
  }

  String _extractErrorMessage(dynamic e) {
    if (e is DioException) {
      if (e.response?.data != null) {
        final data = e.response!.data;
        if (data is Map) {
          return (data['message'] ?? data['error'] ?? data.toString()).toString();
        }
        return data.toString();
      }
      return e.message ?? "Network error occurred";
    }
    return e.toString().replaceAll("Exception: ", "");
  }

  Future<bool> createNewTrade(Map<String, dynamic> tradeData) async {
    if (repo == null) return false;
    try {
      isCreatingTrade.value = true;
      await repo!.createTrade(tradeData);
      ToastServices.success("Success", "Trade created successfully!");
      await fetchTrades();
      return true;
    } catch (e) {
      final msg = _extractErrorMessage(e);
      debugPrint("Create trade failed: $msg");
      ToastServices.error("Error", msg);
      return false;
    } finally {
      isCreatingTrade.value = false;
    }
  }

  Future<bool> updateExistingTrade(String tradeId, Map<String, dynamic> updateData) async {
    if (repo == null) return false;
    try {
      isCreatingTrade.value = true;
      final existing = activeDetailTrade.value?.id == tradeId
          ? activeDetailTrade.value
          : allTrades.firstWhereOrNull((t) => t.id == tradeId);
      if (existing != null) {
        final isBooked = existing.bookedSlots > 0 ||
            existing.bookingPercentage > 0 ||
            (existing.buyerName != null && existing.buyerName!.trim().isNotEmpty && existing.buyerName != 'null') ||
            existing.tradeStatus.toUpperCase() == 'CLOSED';
        if (isBooked) {
          ToastServices.error("Cannot Update", "This trade is already booked and cannot be updated.");
          return false;
        }
      }
      final finalPayload = existing != null ? { ...existing.toJson(), ...updateData } : updateData;
      final updated = await repo!.updateTrade(tradeId, finalPayload);
      activeDetailTrade.value = updated;
      ToastServices.success("Success", "Trade updated successfully!");
      await fetchTrades();
      await fetchTradeDetail(tradeId);
      return true;
    } catch (e) {
      final msg = _extractErrorMessage(e);
      debugPrint("Update trade failed: $msg");
      ToastServices.error("Error", msg);
      return false;
    } finally {
      isCreatingTrade.value = false;
    }
  }

  Future<bool> deleteExistingTrade(String tradeId) async {
    if (repo == null) return false;
    try {
      isDeletingTrade.value = true;
      final existing = activeDetailTrade.value?.id == tradeId
          ? activeDetailTrade.value
          : allTrades.firstWhereOrNull((t) => t.id == tradeId);
      if (existing != null) {
        final isBooked = existing.bookedSlots > 0 ||
            existing.bookingPercentage > 0 ||
            (existing.buyerName != null && existing.buyerName!.trim().isNotEmpty && existing.buyerName != 'null') ||
            existing.tradeStatus.toUpperCase() == 'CLOSED';
        if (isBooked) {
          ToastServices.error("Cannot Delete", "This trade is already booked and cannot be deleted.");
          return false;
        }
      }
      await repo!.deleteTrade(tradeId);
      if (activeDetailTrade.value?.id == tradeId) {
        activeDetailTrade.value = null;
      }
      ToastServices.success("Deleted", "Trade deleted successfully.");
      await fetchTrades();
      return true;
    } catch (e) {
      final msg = _extractErrorMessage(e);
      debugPrint("Delete trade failed: $msg");
      ToastServices.error("Error", msg);
      return false;
    } finally {
      isDeletingTrade.value = false;
    }
  }

  void _loadInitialData() {
    recentUpdates.assignAll([
      TradeUpdateItem(
        authorInitials: 'MS',
        authorName: 'You',
        dayLabel: 'Day 42',
        updateType: 'Photo update',
        caption: 'Birds have reached ~1.4 kg average weight, on track for target.',
      ),
      TradeUpdateItem(
        authorInitials: 'MS',
        authorName: 'You',
        dayLabel: 'Day 35',
        updateType: 'Video update',
        caption: 'Weekly walkthrough — shed conditions and bird activity.',
      ),
    ]);

    myContracts.clear();
  }

  void selectUpdateType(String type) {
    selectedUpdateType.value = type;
  }

  void attachMedia() {
    attachedMediaPath.value = 'photo_batch24_day43.jpg';
    ToastServices.message("Media Attached", "Attached photo_batch24_day43.jpg successfully");
  }

  Future<void> submitPostUpdate() async {
    if (captionController.text.trim().isEmpty && attachedMediaPath.value.isEmpty) {
      ToastServices.error("Required", "Please enter a caption or attach media.");
      return;
    }

    isSubmittingUpdate.value = true;
    await Future.delayed(const Duration(milliseconds: 600));

    recentUpdates.insert(
      0,
      TradeUpdateItem(
        authorInitials: 'MS',
        authorName: 'You',
        dayLabel: 'Day 43',
        updateType: '${selectedUpdateType.value} update',
        caption: captionController.text.trim().isEmpty
            ? 'New ${selectedUpdateType.value} update posted.'
            : captionController.text.trim(),
        imageUrl: attachedMediaPath.value.isNotEmpty ? attachedMediaPath.value : null,
      ),
    );

    captionController.clear();
    attachedMediaPath.value = '';
    isSubmittingUpdate.value = false;

    ToastServices.success("Update Posted", "Your farm update has been published.");
    AppRouter.pop();
  }

  void selectMyTradesTab(String tab) {
    selectedMyTradesTab.value = tab;
  }

  List<BuyerContractItem> get filteredMyContracts {
    if (selectedMyTradesTab.value.contains('Active')) {
      return myContracts.where((c) => !c.isCompleted).toList();
    } else if (selectedMyTradesTab.value.contains('Completed')) {
      return myContracts.where((c) => c.isCompleted).toList();
    } else if (selectedMyTradesTab.value.contains('Saved')) {
      try {
        final storage = GetStorage();
        final buffer = StringBuffer();
        buffer.writeln("=== SAVED TRADES DIAGNOSTIC ===");
        buffer.writeln("Timestamp: ${DateTime.now()}");
        buffer.writeln("savedTradeIds: ${savedTradeIds.toList()}");
        buffer.writeln("allTrades count: ${allTrades.length}");
        buffer.writeln("allTrades IDs: ${allTrades.map((t) => t.id).toList()}");
        buffer.writeln("savedTradesCache keys: ${savedTradesCache.keys.toList()}");
        buffer.writeln("myContracts count: ${myContracts.length}");
        buffer.writeln("myContracts IDs: ${myContracts.map((c) => c.id).toList()}");
        storage.write('debug_diagnostics', buffer.toString());
      } catch (e) {
        debugPrint("Failed to write diagnostics: $e");
      }
      final list = <BuyerContractItem>[];
      for (final tId in savedTradeIds) {
        final t = savedTradesCache[tId] ?? allTrades.firstWhereOrNull((item) => item.id == tId);
        if (t != null) {
          final durationDaysVal = t.durationDays > 0 ? t.durationDays : 120;
          final batchOrUnit = '${t.quantity.toInt()} ${t.unit} • ${t.breedOrVariety}';
          final location = t.location ?? t.fpcName ?? 'Maharashtra';
          list.add(
            BuyerContractItem(
              id: t.id,
              title: t.title.isNotEmpty ? t.title : 'Trade #${t.tradeCode}',
              batchOrUnit: batchOrUnit,
              statusBadge: 'Saved',
              location: location,
              inputAdvancePaid: t.inputAdvance,
              marketPriceRef: t.estimatedMarketPrice,
              duration: '$durationDaysVal Days',
              isCompleted: false,
              coverImage: t.coverImage,
            ),
          );
        }
      }
      return list;
    } else {
      return myContracts;
    }
  }

  Future<void> toggleSaveTrade(String tradeId) async {
    if (repo == null) return;
    try {
      if (savedTradeIds.contains(tradeId)) {
        savedTradeIds.remove(tradeId);
        ToastServices.success("Trade Unsaved", "Trade removed from saved contracts.");
      } else {
        savedTradeIds.add(tradeId);
        ToastServices.success("Trade Saved", "Trade saved to your contracts.");
      }
      // Persist locally
      final storage = GetStorage();
      storage.write('saved_trade_ids', savedTradeIds.toList());

      // Call API
      await repo!.saveTrade(tradeId);
      await fetchSavedTrades();

      // Update UI
      myContracts.refresh();
      savedTradeIds.refresh();
      update();
    } catch (e) {
      debugPrint("Error toggling save trade: $e");
    }
  }

  void selectDetailTab(String tab) {
    selectedDetailTab.value = tab;
  }

  @override
  void onClose() {
    captionController.dispose();
    super.onClose();
  }
}
