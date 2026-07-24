import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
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
  final String id;
  final String authorInitials;
  final String authorName;
  final String dayLabel;
  final String updateType; // 'Photo update', 'Video update', 'Text update', 'Milestone'
  final String caption;
  final String? imageUrl;
  final String? videoUrl;
  final String createdAt;

  TradeUpdateItem({
    required this.id,
    required this.authorInitials,
    required this.authorName,
    required this.dayLabel,
    required this.updateType,
    required this.caption,
    this.imageUrl,
    this.videoUrl,
    required this.createdAt,
  });
}

class BuyerContractItem {
  final String id;
  final String? bookingId;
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
    this.bookingId,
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
  final RxBool isLoadingBookedTrades = false.obs;
  final RxBool isLoadingSavedTrades = false.obs;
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
  final RxBool isLoadingUpdates = false.obs;

  // Post Update form
  final RxString selectedUpdateType = 'Photo'.obs; // 'Text', 'Photo', 'Video', 'Milestone'
  late TextEditingController captionController;
  final RxString attachedMediaPath = ''.obs;
  final RxBool isSubmittingUpdate = false.obs;
  List<int>? pickedFileBytes;
  String? pickedFileName;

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

    _initializeData();
  }

  Future<void> _initializeData() async {
    // Fetch categories and saved trades in parallel
    await Future.wait([
      fetchCategories(),
      fetchSavedTrades(),
    ]);

    // Fetch trades (which also fetches booked trades, and farmers if user is farmer)
    await fetchTrades();

    // Make sure farmers are fetched if not already fetched
    if (farmersList.isEmpty) {
      await fetchFarmers();
    }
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

  Future<void> fetchSavedTrades({bool forceRefresh = false}) async {
    if (repo == null || isLoadingSavedTrades.value) return;
    if (!forceRefresh && savedTradeIds.isNotEmpty) return;
    try {
      isLoadingSavedTrades.value = true;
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
    } finally {
      isLoadingSavedTrades.value = false;
    }
  }

  Future<void> fetchCategories({bool forceRefresh = false}) async {
    if (repo == null || isLoadingCategories.value) return;
    if (!forceRefresh && categoriesList.isNotEmpty) return;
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

  Future<void> fetchFarmers({bool forceRefresh = false}) async {
    if (repo == null || isLoadingFarmers.value) return;
    if (!forceRefresh && farmersList.isNotEmpty) return;
    try {
      isLoadingFarmers.value = true;
      final fetched = await repo!.getAllFarmers();

      final updatedFarmers = fetched.map((farmer) {
        if (farmer.rating > 0 && farmer.reviewCount > 0) {
          return farmer;
        }

        final matchingTrades = allTrades.where((t) =>
          (t.farmerId != null && (t.farmerId == farmer.id || t.farmerId == farmer.userId)) ||
          (t.farmerName != null && farmer.name.isNotEmpty && t.farmerName!.toLowerCase().contains(farmer.name.toLowerCase()))
        ).toList();

        final ratedTrades = matchingTrades.where((t) => t.rating > 0).toList();
        if (ratedTrades.isNotEmpty) {
          final sum = ratedTrades.fold<double>(0.0, (acc, t) => acc + t.rating);
          final avg = double.parse((sum / ratedTrades.length).toStringAsFixed(1));
          return FarmerModel(
            id: farmer.id,
            userId: farmer.userId,
            name: farmer.name,
            phone: farmer.phone,
            address: farmer.address,
            farmType: farmer.farmType,
            rating: avg,
            reviewCount: ratedTrades.length,
            isVerified: farmer.isVerified,
            profileImage: farmer.profileImage,
          );
        }
        return farmer;
      }).toList();

      farmersList.assignAll(updatedFarmers);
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
      update();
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
      update();
    }
  }

  Future<void> fetchTrades({bool forceRefresh = false, Map<String, dynamic>? queryParameters}) async {
    if (repo == null || isLoadingTrades.value) return;
    if (!forceRefresh && queryParameters == null && allTrades.isNotEmpty) {
      return;
    }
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
        final currentFpcId = storage.read('fpc_id')?.toString() ?? storage.read('fpcId')?.toString() ?? currentUserId;
        fpcTrades.assignAll(
          allTrades.where((t) {
            final fId = t.fpcId?.toString().trim();
            final cId = t.createdBy?.toString().trim();
            final matchesFpc = fId != null && fId.isNotEmpty && (fId == currentFpcId || fId == currentUserId);
            final matchesCreator = cId != null && cId.isNotEmpty && cId == currentUserId;
            return matchesFpc || matchesCreator;
          }).toList(),
        );
      } else {
        fpcTrades.assignAll(allTrades);
      }

      if (isFarmer && currentUserId.isNotEmpty) {
        if (farmersList.isEmpty) {
          await fetchFarmers();
        }
        final loggedInName = (storage.read('user_name') ?? storage.read('name') ?? '').toString().trim().toLowerCase();
        final matchedFarmer = farmersList.firstWhereOrNull(
          (f) => f.userId == currentUserId ||
                 f.id == currentUserId ||
                 (loggedInName.isNotEmpty && f.name.trim().toLowerCase().contains(loggedInName)),
        );
        final possibleIds = <String>{
          currentUserId,
          if (storage.read('farmer_id') != null) storage.read('farmer_id').toString().trim(),
          if (storage.read('farmerId') != null) storage.read('farmerId').toString().trim(),
          if (storage.read('id') != null) storage.read('id').toString().trim(),
          if (storage.read('logged_in_user_id') != null) storage.read('logged_in_user_id').toString().trim(),
          if (storage.read(LocalStorageKeyStrings.loggedInUserId) != null) storage.read(LocalStorageKeyStrings.loggedInUserId).toString().trim(),
        };
        final roleId = storage.read('role_id')?.toString() ?? storage.read(LocalStorageKeyStrings.roleId)?.toString() ?? '';
        if (roleId.isNotEmpty) possibleIds.add(roleId.trim());
        if (matchedFarmer != null) {
          possibleIds.add(matchedFarmer.id.trim());
          possibleIds.add(matchedFarmer.userId.trim());
        }

        List<TradeModel> filtered = allTrades.where((t) {
          final fId = t.farmerId?.toString().trim();
          final cId = t.createdBy?.toString().trim();
          final fName = t.farmerName?.toString().trim().toLowerCase();

          final matchesId = (fId != null && fId.isNotEmpty && possibleIds.contains(fId)) ||
                            (cId != null && cId.isNotEmpty && possibleIds.contains(cId));
          final matchesName = loggedInName.isNotEmpty && fName != null && fName.isNotEmpty &&
                              (fName.contains(loggedInName) || loggedInName.contains(fName));

          return matchesId || matchesName;
        }).toList();

        if (filtered.isEmpty && allTrades.isNotEmpty) {
          filtered = allTrades.where((t) {
            final fId = t.farmerId?.toString().trim();
            return fId == null || fId.isEmpty || fId == 'null';
          }).toList();
        }
        if (filtered.isEmpty) {
          filtered = allTrades.toList();
        }

        farmerAssignedTrades.assignAll(filtered);
      } else if (!isBuyer) {
        farmerAssignedTrades.assignAll(allTrades);
      }

      _syncFarmerContracts();
      await fetchBookedTrades(forceRefresh: forceRefresh);
    } catch (e) {
      debugPrint("Error fetching trades: $e");
    } finally {
      isLoadingTrades.value = false;
    }
  }

  void _syncFarmerContracts() {
    final storage = GetStorage();
    final userType = (storage.read(LocalStorageKeyStrings.userType) ?? '').toString().toLowerCase();
    final roleName = (storage.read('roleName') ?? storage.read('role_name') ?? '').toString().toLowerCase();
    final isFarmer = userType == 'farmer' || userType == 'farmer_partner' || roleName == 'farmer' || roleName == 'farmer_partner';

    if (!isFarmer) return;

    final langCode = (storage.read('selected_language_code') ??
            storage.read('selected_language') ??
            storage.read('language') ??
            'mr')
        .toString()
        .toLowerCase();
    final isMr = langCode == 'mr' || langCode.contains('marathi');
    final isHi = langCode == 'hi' || langCode.contains('hindi');

    final activeStr = isMr ? 'सक्रिय' : (isHi ? 'सक्रिय' : 'Active');
    final dayStr = isMr ? 'दिवस' : (isHi ? 'दिन' : 'Day');
    final completedStr = isMr ? 'पूर्ण' : (isHi ? 'पूर्ण' : 'Completed');
    final daysStr = isMr ? 'दिवस' : (isHi ? 'दिन' : 'Days');

    final farmerContracts = farmerAssignedTrades.map((t) {
      final isCompleted = t.tradeStatus.toUpperCase() == 'CLOSED' || t.tradeStatus.toUpperCase() == 'COMPLETED';
      final durationDaysVal = t.durationDays > 0 ? t.durationDays : 120;
      
      int dayCount = 1;
      if (t.bookingStartDate != null && t.bookingStartDate!.trim().isNotEmpty && t.bookingStartDate != 'null') {
        final start = DateTime.tryParse(t.bookingStartDate!.trim());
        if (start != null) {
          final diff = DateTime.now().difference(start).inDays + 1;
          dayCount = diff.clamp(1, durationDaysVal);
        }
      }
      final statusBadge = isCompleted ? completedStr : '$activeStr - $dayStr $dayCount/$durationDaysVal';
      final title = t.title.isNotEmpty ? t.title : 'Trade #${t.tradeCode}';
      final batchOrUnit = '${t.quantity.toInt()} ${t.unit} • ${t.breedOrVariety}';
      final location = (t.location != null && t.location!.trim().isNotEmpty && t.location != 'null')
          ? t.location!
          : (t.fpcName ?? 'Maharashtra');

      return BuyerContractItem(
        id: t.id,
        bookingId: t.id,
        title: title,
        batchOrUnit: batchOrUnit,
        statusBadge: statusBadge,
        location: location,
        inputAdvancePaid: t.inputAdvance,
        marketPriceRef: t.estimatedMarketPrice,
        duration: '$durationDaysVal $daysStr',
        isCompleted: isCompleted,
        coverImage: t.coverImage,
      );
    }).toList();

    myContracts.assignAll(farmerContracts);
  }

  Future<void> fetchBookedTrades({bool forceRefresh = false}) async {
    if (repo == null || isLoadingBookedTrades.value) return;
    final storage = GetStorage();
    final userType = (storage.read(LocalStorageKeyStrings.userType) ?? '').toString().toLowerCase();
    final roleName = (storage.read('roleName') ?? storage.read('role_name') ?? '').toString().toLowerCase();
    final isFarmer = userType == 'farmer' || userType == 'farmer_partner' || roleName == 'farmer' || roleName == 'farmer_partner';
    if (isFarmer) {
      _syncFarmerContracts();
      return;
    }

    if (!forceRefresh && myContracts.isNotEmpty) return;
    try {
      isLoadingBookedTrades.value = true;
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
              id: matched.id,
              bookingId: b['id']?.toString(),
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
    } finally {
      isLoadingBookedTrades.value = false;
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
    recentUpdates.assignAll([]);

    myContracts.clear();
  }

  void selectUpdateType(String type) {
    selectedUpdateType.value = type;
  }

  Future<void> attachMedia(BuildContext context, {bool isVideo = false}) async {
    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext ctx) {
        return SafeArea(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isVideo ? "Select Video Source" : "Select Photo Source",
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: const Icon(Icons.camera_alt, color: Color(0xFF10B981)),
                  title: Text(isVideo ? "Record Video" : "Camera"),
                  onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library, color: Color(0xFF10B981)),
                  title: const Text("Gallery"),
                  onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (source != null) {
      if (isVideo) {
        final pickedFile = await picker.pickVideo(
          source: source,
          maxDuration: const Duration(minutes: 5),
        );
        if (pickedFile != null) {
          pickedFileBytes = await pickedFile.readAsBytes();
          pickedFileName = pickedFile.name;
          attachedMediaPath.value = pickedFile.path;
          ToastServices.success("Video Selected", "Video selected successfully.");
        }
      } else {
        final pickedFile = await picker.pickImage(
          source: source,
          imageQuality: 85,
        );
        if (pickedFile != null) {
          pickedFileBytes = await pickedFile.readAsBytes();
          pickedFileName = pickedFile.name;
          attachedMediaPath.value = pickedFile.path;
          ToastServices.success("Photo Attached", "Photo attached successfully.");
        }
      }
    }
  }

  int getUpdateDay(TradeModel? trade, DateTime updateDate) {
    if (trade == null) return 1;
    DateTime? baseDate;
    if (trade.productionStartDate != null && trade.productionStartDate!.isNotEmpty) {
      baseDate = DateTime.tryParse(trade.productionStartDate!);
    }
    if (baseDate == null && trade.bookingStartDate != null && trade.bookingStartDate!.isNotEmpty) {
      baseDate = DateTime.tryParse(trade.bookingStartDate!);
    }
    if (baseDate == null && trade.createdAt != null && trade.createdAt!.isNotEmpty) {
      baseDate = DateTime.tryParse(trade.createdAt!);
    }
    baseDate ??= DateTime.now();

    final diff = updateDate.difference(baseDate).inDays;
    return diff < 0 ? 1 : diff + 1;
  }

  Future<void> fetchTradeUpdates(String tradeId) async {
    if (repo == null || tradeId.isEmpty) return;
    try {
      isLoadingUpdates.value = true;
      final list = await repo!.getTradeUpdates(tradeId);
      final parsed = list.map((json) {
        final creator = json['creator'] ?? {};
        final firstName = creator['first_name'] ?? '';
        final lastName = creator['last_name'] ?? '';
        final authorName = firstName.isNotEmpty ? '$firstName $lastName' : 'Member';

        String initials = 'M';
        if (firstName.isNotEmpty && lastName.isNotEmpty) {
          initials = '${firstName[0]}${lastName[0]}'.toUpperCase();
        } else if (firstName.isNotEmpty) {
          initials = firstName[0].toUpperCase();
        }

        final createdAtStr = json['created_at'] ?? '';
        final createdAt = DateTime.tryParse(createdAtStr) ?? DateTime.now();

        final day = getUpdateDay(activeDetailTrade.value, createdAt);

        final mediaList = json['media'] as List? ?? [];
        String? imageUrl;
        String? videoUrl;

        if (mediaList.isNotEmpty) {
          final firstMedia = mediaList.first;
          final type = firstMedia['media_type']?.toString().toUpperCase() ?? '';
          final url = firstMedia['file_url']?.toString() ?? '';
          if (type == 'PHOTO') {
            imageUrl = url;
          } else if (type == 'VIDEO') {
            videoUrl = url;
          }
        }

        final apiUpdateType = json['update_type']?.toString().toUpperCase() ?? 'TEXT';
        String displayUpdateType = 'Text update';
        if (apiUpdateType == 'PHOTO') {
          displayUpdateType = 'Photo update';
        } else if (apiUpdateType == 'VIDEO') {
          displayUpdateType = 'Video update';
        }

        return TradeUpdateItem(
          id: json['id'] ?? '',
          authorInitials: initials,
          authorName: authorName,
          dayLabel: 'Day $day',
          updateType: displayUpdateType,
          caption: json['caption'] ?? '',
          imageUrl: imageUrl,
          videoUrl: videoUrl,
          createdAt: createdAtStr,
        );
      }).toList();

      parsed.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      recentUpdates.assignAll(parsed);
    } catch (e) {
      debugPrint("Error fetching trade updates: $e");
    } finally {
      isLoadingUpdates.value = false;
    }
  }

  Future<void> submitPostUpdate() async {
    final trade = activeDetailTrade.value;
    if (trade == null) {
      ToastServices.error("Error", "No active trade selected.");
      return;
    }

    if (captionController.text.trim().isEmpty && attachedMediaPath.value.isEmpty) {
      ToastServices.error("Required", "Please enter a caption or attach media.");
      return;
    }

    try {
      isSubmittingUpdate.value = true;

      String? mediaUrl;
      String? mediaKey;
      String? mediaType;

      if (attachedMediaPath.value.isNotEmpty) {
        final isVideoPath = attachedMediaPath.value.toLowerCase().endsWith('.mp4') ||
            attachedMediaPath.value.toLowerCase().endsWith('.mov') ||
            attachedMediaPath.value.toLowerCase().endsWith('.avi');

        if (isVideoPath) {
          final response = await repo!.uploadVideo(
            attachedMediaPath.value,
            fileBytes: pickedFileBytes,
            fileName: pickedFileName,
          );
          final data = response['data'] ?? response;
          mediaKey = data['key'] ?? data['file_key'] ?? response['key'];
          mediaUrl = data['file_url'] ?? data['url'] ?? response['file_url'] ?? mediaKey;
          mediaType = 'VIDEO';
        } else {
          final response = await repo!.uploadPhoto(
            attachedMediaPath.value,
            fileBytes: pickedFileBytes,
            fileName: pickedFileName,
          );
          final data = response['data'] ?? response;
          mediaKey = data['key'] ?? data['file_key'] ?? response['key'];
          mediaUrl = data['file_url'] ?? data['url'] ?? response['file_url'] ?? mediaKey;
          mediaType = 'PHOTO';
        }
      }

      final payloadUpdateType = selectedUpdateType.value.toUpperCase();

      final Map<String, dynamic> payload = {
        "update_type": payloadUpdateType,
        "title": "${trade.title} Update",
        "caption": captionController.text.trim(),
      };

      if (mediaKey != null && mediaType != null) {
        payload["media"] = [
          {
            "media_type": mediaType,
            "file_url": mediaUrl ?? mediaKey,
            "file_key": mediaKey,
          }
        ];
      }

      await repo!.postTradeUpdate(trade.id, payload);

      captionController.clear();
      attachedMediaPath.value = '';
      pickedFileBytes = null;
      pickedFileName = null;

      ToastServices.success("Update Posted", "Your farm update has been published.");

      await fetchTradeUpdates(trade.id);
      AppRouter.pop();
    } catch (e) {
      debugPrint("Error posting update: $e");
      ToastServices.error("Error", _extractErrorMessage(e));
    } finally {
      isSubmittingUpdate.value = false;
    }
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
