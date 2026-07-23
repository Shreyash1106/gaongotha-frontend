import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'dart:io';
import '../model/admin_user_model.dart';
import '../model/admin_models.dart';
import '../repo/admin_dashboard_repo.dart';
import '../../../../utils/networks/toast_services/toast_services.dart';
import '../../../../utils/networks/handle_dio_exception.dart';
import '../../../../utils/dependency_locator.dart';
import '../../trades/repo/trade_repository.dart';

class AdminDashboardController extends GetxController {
  final AdminDashboardRepo? _repo;
  AdminDashboardController({AdminDashboardRepo? repo}) : _repo = repo;

  final RxBool isLoading = false.obs;
  final RxBool isLoadingStats = false.obs;

  // Selected Bottom Navigation Index
  final RxInt selectedTabIndex = 0.obs;

  // Search & Filter queries
  final RxString pendingSearchQuery = ''.obs;
  final RxString pendingTypeFilter = 'farmers'.obs; // 'farmers' or 'fpc'

  final RxString farmerMgmtSearchQuery = ''.obs;
  final RxString farmerMgmtStatusFilter = 'all'.obs; // 'all', 'active', 'inactive', 'blocked'

  final RxString fpcMgmtSearchQuery = ''.obs;
  final RxString tradeMgmtSearchQuery = ''.obs;
  final RxString tradeMgmtStatusFilter = 'all'.obs; // 'all', 'running', 'open', 'completed'
  final RxString marketplaceSearchQuery = ''.obs;
  final RxString orderSearchQuery = ''.obs;
  final RxString orderStatusFilter = 'all'.obs; // 'all', 'pending', 'processing'
  final RxString auditSearchQuery = ''.obs;

  final RxInt pendingFarmersCount = 0.obs;
  final RxInt pendingFpcCount = 0.obs;
  final RxInt runningTradesCount = 0.obs;
  final RxInt marketplaceOrdersCount = 0.obs;
  final RxString todaysRevenue = '₹0'.obs;
  final RxString walletBalance = '₹0'.obs;
  final RxInt supportTicketsCount = 0.obs;

  // Lists
  final RxList<PendingFarmerModel> pendingFarmers = <PendingFarmerModel>[].obs;
  final RxList<PendingFpcModel> pendingFpcs = <PendingFpcModel>[].obs;

  final RxList<PendingFarmerModel> farmerManagementList = <PendingFarmerModel>[].obs;
  final RxList<PendingFpcModel> fpcManagementList = <PendingFpcModel>[].obs;

  final RxList<TradeManagementModel> tradesList = <TradeManagementModel>[].obs;
  final RxList<MarketplaceProductAdminModel> productsList = <MarketplaceProductAdminModel>[].obs;
  final RxList<AdminOrderModel> ordersList = <AdminOrderModel>[].obs;
  final RxList<WithdrawalRequestModel> withdrawalRequests = <WithdrawalRequestModel>[].obs;
  final RxList<AuditLogModel> auditLogs = <AuditLogModel>[].obs;
  final RxList<RecentActivityModel> recentActivities = <RecentActivityModel>[].obs;

  // Legacy list from API
  final RxList<AdminUserModel> allUsers = <AdminUserModel>[].obs;

  // In-flight request guards to prevent duplicate overlapping network calls
  bool _isFetchingRecentActivities = false;
  bool _isFetchingAuditLogs = false;
  bool _isFetchingProducts = false;
  bool _isFetchingOrders = false;
  bool _isFetchingWithdrawals = false;
  bool _isFetchingTrades = false;

  Worker? _tabWorker;

  @override
  void onInit() {
    super.onInit();
    fetchTabApiData(selectedTabIndex.value, force: true);

    // Listen for tab switches and automatically re-fetch fresh API data
    _tabWorker = ever(selectedTabIndex, (int index) {
      fetchTabApiData(index);
    });
  }

  @override
  void onClose() {
    _tabWorker?.dispose();
    super.onClose();
  }

  void refreshCurrentTab() {
    fetchTabApiData(selectedTabIndex.value, force: true);
  }

  void fetchTabApiData(int index, {bool force = false}) {
    switch (index) {
      case 0: // Dashboard Overview
        fetchDashboardStats();
        fetchRecentActivities();
        fetchTrades();
        fetchUsers();
        break;
      case 1: // Pending Requests
        fetchPendingFarmers();
        fetchPendingFpcs();
        break;
      case 2: // Farmer Management / Users
        fetchUsers();
        break;
      case 3: // FPC Management
        fetchPendingFpcs();
        fetchUsers();
        break;
      case 4: // Trade Management
        fetchTrades();
        break;
      case 5: // Marketplace Products
        fetchProducts();
        break;
      case 6: // Orders
        fetchOrders();
        break;
      case 7: // Wallet Management
        fetchWithdrawals();
        break;
      case 11: // Audit Logs
        fetchAuditLogs();
        break;
      default:
        fetchDashboardStats();
        fetchRecentActivities();
        break;
    }
  }

  Future<void> fetchRecentActivities() async {
    final repo = _repo;
    if (repo == null || _isFetchingRecentActivities) return;
    _isFetchingRecentActivities = true;
    try {
      final list = await repo.fetchRecentActivities();
      if (list.isNotEmpty) recentActivities.value = list;
    } catch (e) {
      debugPrint("Error fetching recent activities: $e");
    } finally {
      _isFetchingRecentActivities = false;
    }
  }

  Future<void> fetchAuditLogs() async {
    final repo = _repo;
    if (repo == null || _isFetchingAuditLogs) return;
    _isFetchingAuditLogs = true;
    try {
      final list = await repo.fetchAuditLogs();
      if (list.isNotEmpty) auditLogs.value = list;
    } catch (e) {
      debugPrint("Error fetching audit logs: $e");
    } finally {
      _isFetchingAuditLogs = false;
    }
  }

  Future<void> fetchProducts() async {
    final repo = _repo;
    if (repo == null || _isFetchingProducts) return;
    _isFetchingProducts = true;
    try {
      final list = await repo.fetchMarketplaceProducts();
      if (list.isNotEmpty) productsList.value = list;
    } catch (e) {
      debugPrint("Error fetching marketplace products: $e");
    } finally {
      _isFetchingProducts = false;
    }
  }

  Future<void> fetchOrders() async {
    final repo = _repo;
    if (repo == null || _isFetchingOrders) return;
    _isFetchingOrders = true;
    try {
      final list = await repo.fetchOrders();
      if (list.isNotEmpty) ordersList.value = list;
    } catch (e) {
      debugPrint("Error fetching orders: $e");
    } finally {
      _isFetchingOrders = false;
    }
  }

  Future<void> fetchWithdrawals() async {
    final repo = _repo;
    if (repo == null || _isFetchingWithdrawals) return;
    _isFetchingWithdrawals = true;
    try {
      final list = await repo.fetchWithdrawalRequests();
      if (list.isNotEmpty) withdrawalRequests.value = list;
    } catch (e) {
      debugPrint("Error fetching withdrawal requests: $e");
    } finally {
      _isFetchingWithdrawals = false;
    }
  }

  Future<void> fetchTrades() async {
    if (_isFetchingTrades) return;
    _isFetchingTrades = true;
    try {
      final tradeRepo = getIt<TradeRepository>();
      final list = await tradeRepo.getAllTrades();
      
      debugPrint("FETCHED TRADES: ${list.length} trades found.");
      for (var trade in list) {
        debugPrint("TRADE LOG -> ID: ${trade.id}, Title: ${trade.title}, FPC: ${trade.fpcName}, FPC ID: ${trade.fpcId}, Lot: ${trade.lotIdentifier}, Status: ${trade.tradeStatus}, json: ${trade.toJson()}");
      }

      tradesList.value = list.map((trade) {
        // Resolve FPC Name from FPC management list or user list
        String resolvedFpcName = trade.fpcName ?? 'N/A';
        if (resolvedFpcName == 'N/A' || resolvedFpcName.trim().isEmpty) {
          final matchedFpc = fpcManagementList.firstWhereOrNull(
            (f) => f.id == trade.fpcId || f.userId == trade.fpcId || f.userId == trade.createdBy
          );
          if (matchedFpc != null) {
            resolvedFpcName = matchedFpc.companyName;
          } else {
            final matchedUser = allUsers.firstWhereOrNull(
              (u) => u.id == trade.createdBy || u.id == trade.fpcId || u.fpc?.id == trade.fpcId
            );
            if (matchedUser != null && matchedUser.fpc != null) {
              resolvedFpcName = matchedUser.fpc!.companyName ?? 'N/A';
            }
          }
        }

        // Clean FPC name prefix if present
        if (resolvedFpcName.startsWith('FPC:')) {
          resolvedFpcName = resolvedFpcName.replaceFirst('FPC:', '').trim();
        }

        // Format batch/season label nicely
        String batchSeason = 'Batch N/A';
        if (trade.lotIdentifier.isNotEmpty) {
          final isCrop = trade.productionType.toLowerCase().contains('crop') ||
              trade.title.toLowerCase().contains('crop') ||
              trade.title.toLowerCase().contains('turmeric') ||
              trade.title.toLowerCase().contains('wheat') ||
              trade.title.toLowerCase().contains('rice') ||
              trade.title.toLowerCase().contains('banana') ||
              trade.title.toLowerCase().contains('watermelon');
          batchSeason = isCrop ? 'Season ${trade.lotIdentifier}' : 'Batch ${trade.lotIdentifier}';
        }

        return TradeManagementModel(
          id: trade.id,
          title: trade.title,
          batchOrSeason: batchSeason,
          fpcName: resolvedFpcName,
          status: (trade.tradeStatus.toLowerCase() == 'booked' || trade.tradeStatus.toLowerCase() == 'growing')
              ? 'running'
              : trade.tradeStatus.toLowerCase(),
          bookedPercentage: trade.bookingPercentage * 100,
          category: trade.productionType.isNotEmpty ? trade.productionType : 'N/A',
          location: trade.location ?? 'N/A',
          quantity: '${trade.quantity} ${trade.unit}',
          price: '₹${trade.estimatedMarketPrice}/${trade.unit}',
          imageUrl: trade.coverImage ?? '',
        );
      }).toList();
      recalculateCounts();
    } catch (e) {
      debugPrint("Error fetching trades: $e");
    } finally {
      _isFetchingTrades = false;
    }
  }

  void recalculateCounts() {
    int farmersPending = pendingFarmers.length;
    if (farmersPending == 0 && farmerManagementList.isNotEmpty) {
      farmersPending = farmerManagementList.where((f) {
        final s = f.status.toLowerCase();
        return s == 'pending' || s == 'inactive';
      }).length;
    }
    pendingFarmersCount.value = farmersPending;

    int fpcPending = pendingFpcs.length;
    if (fpcPending == 0 && fpcManagementList.isNotEmpty) {
      fpcPending = fpcManagementList.where((f) {
        final s = f.status.toLowerCase();
        return s == 'pending' || s == 'inactive';
      }).length;
    }
    pendingFpcCount.value = fpcPending;

    runningTradesCount.value = tradesList.where((t) {
      final s = t.status.toLowerCase();
      return s == 'running' || s == 'open' || s == 'growing' || s == 'booked';
    }).length;

    marketplaceOrdersCount.value = ordersList.length;
  }

  Future<void> fetchDashboardStats() async {
    final repo = _repo;
    if (repo == null) return;
    isLoadingStats.value = true;
    try {
      final statsMap = await repo.fetchDashboardStats();
      debugPrint("STATS API RESPONSE: $statsMap");

      dynamic pf = statsMap['pending_farmers'] ??
          statsMap['pendingFarmers'] ??
          statsMap['pending_farmer_count'] ??
          statsMap['farmers_pending'] ??
          statsMap['pending_farmers_count'];

      dynamic pfpc = statsMap['pending_fpc'] ??
          statsMap['pendingFpc'] ??
          statsMap['pending_fpcs'] ??
          statsMap['pending_fpc_count'] ??
          statsMap['fpcs_pending'] ??
          statsMap['pending_fpcs_count'];

      dynamic rt = statsMap['running_trades'] ??
          statsMap['runningTrades'] ??
          statsMap['running_trades_count'] ??
          statsMap['active_trades'] ??
          statsMap['total_trades'] ??
          statsMap['trades_count'];

      dynamic mo = statsMap['marketplace_orders'] ??
          statsMap['marketplaceOrders'] ??
          statsMap['orders'] ??
          statsMap['total_orders'] ??
          statsMap['orders_count'];

      if (pf != null) {
        pendingFarmersCount.value = int.tryParse(pf.toString()) ?? pendingFarmersCount.value;
      }
      if (pfpc != null) {
        pendingFpcCount.value = int.tryParse(pfpc.toString()) ?? pendingFpcCount.value;
      }
      if (rt != null) {
        runningTradesCount.value = int.tryParse(rt.toString()) ?? runningTradesCount.value;
      }
      if (mo != null) {
        marketplaceOrdersCount.value = int.tryParse(mo.toString()) ?? marketplaceOrdersCount.value;
      }

      // If any metric count is still 0, recalculate from actual loaded lists as fallback
      if (runningTradesCount.value == 0 && tradesList.isNotEmpty) {
        runningTradesCount.value = tradesList.where((t) {
          final s = t.status.toLowerCase();
          return s == 'running' || s == 'open' || s == 'growing' || s == 'booked';
        }).length;
      }

      if (marketplaceOrdersCount.value == 0 && ordersList.isNotEmpty) {
        marketplaceOrdersCount.value = ordersList.length;
      }
    } catch (e) {
      debugPrint("Error fetching dashboard stats: $e");
      recalculateCounts();
    } finally {
      isLoadingStats.value = false;
    }
  }

  Future<void> fetchPendingFarmers() async {
    final repo = _repo;
    if (repo == null) return;
    isLoading.value = true;
    try {
      final list = await repo.fetchPendingFarmers();
      pendingFarmers.value = list;
      pendingFarmersCount.value = list.length;
    } catch (e) {
      debugPrint("Error fetching pending farmers: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchPendingFpcs() async {
    final repo = _repo;
    if (repo == null) return;
    isLoading.value = true;
    try {
      final list = await repo.fetchPendingFpcs();
      pendingFpcs.value = list;
      pendingFpcCount.value = list.length;
    } catch (e) {
      debugPrint("Error fetching pending FPCs: $e");
    } finally {
      isLoading.value = false;
    }
  }

  final Rx<PendingFarmerModel?> selectedFarmerDetails = Rx<PendingFarmerModel?>(null);
  final RxBool isLoadingFarmerDetails = false.obs;

  Future<void> fetchFarmerById(String farmerId) async {
    final repo = _repo;
    if (repo == null || farmerId.isEmpty) return;
    isLoadingFarmerDetails.value = true;
    try {
      final detail = await repo.fetchFarmerById(farmerId);
      selectedFarmerDetails.value = detail;
    } catch (e) {
      debugPrint("Error fetching farmer details: $e");
    } finally {
      isLoadingFarmerDetails.value = false;
    }
  }

  Future<void> fetchUsers() async {
    final repo = _repo;
    if (repo == null) return;
    isLoading.value = true;
    try {
      final users = await repo.fetchAllUsers();
      if (users.isNotEmpty) {
        allUsers.value = users;

        final mappedUsers = users.map((u) {
          String village = 'N/A';
          if (u.farmer?.address != null && u.farmer!.address!.isNotEmpty) {
            village = u.farmer!.address!;
          } else if (u.fpc?.operatingRegions != null && u.fpc!.operatingRegions!.isNotEmpty) {
            village = u.fpc!.operatingRegions!;
          } else if (u.mobile != null && u.mobile!.isNotEmpty) {
            village = u.mobile!;
          }

          String userRole = 'User';
          if (u.role?.name != null && u.role!.name.isNotEmpty) {
            userRole = u.role!.name;
          } else if (u.farmer != null) {
            userRole = 'Farmer';
          } else if (u.fpc != null) {
            userRole = 'FPC';
          }

          final roleUpper = userRole.toUpperCase();
          if (roleUpper == 'FARMER') userRole = 'Farmer';
          else if (roleUpper == 'FPC') userRole = 'FPC';
          else if (roleUpper == 'ADMIN') userRole = 'Admin';
          else if (roleUpper == 'BUYER') userRole = 'Buyer';
          else if (roleUpper == 'USER') userRole = 'User';

          String category = 'Role: $userRole';
          if (u.farmer?.farmType != null && u.farmer!.farmType!.isNotEmpty) {
            category = 'Role: $userRole • ${u.farmer!.farmType}';
          }

          String status = (u.status ?? u.farmer?.approvalStatus ?? 'active').toLowerCase();

          return PendingFarmerModel(
            id: u.farmer?.id ?? u.id,
            userId: u.id,
            fullName: u.fullName,
            mobileNumber: u.mobile ?? 'N/A',
            aadharNumber: u.farmer?.adharId ?? 'N/A',
            dateOfBirth: 'N/A',
            village: village,
            category: category,
            experience: u.farmer?.experienceYears != null ? '${u.farmer!.experienceYears} Years' : 'N/A',
            appliedDate: u.createdAt != null && u.createdAt!.length >= 10
                ? u.createdAt!.substring(0, 10)
                : 'N/A',
            status: status,
            documentPhotos: u.farmer?.uploadAdharPhoto != null && u.farmer!.uploadAdharPhoto!.isNotEmpty
                ? [u.farmer!.uploadAdharPhoto!]
                : [],
            profileImage: u.profileImage,
          );
        }).toList();

        farmerManagementList.value = mappedUsers;
      } else {
        final fallbackUsers = await repo.fetchFarmersAndFpc();
        allUsers.value = fallbackUsers;
        final farmers = fallbackUsers
            .where((u) => u.farmer != null)
            .map((u) => PendingFarmerModel(
                  id: u.farmer!.id,
                  userId: u.id,
                  fullName: u.fullName,
                  mobileNumber: u.mobile ?? 'N/A',
                  aadharNumber: u.farmer!.adharId ?? 'N/A',
                  dateOfBirth: 'N/A',
                  village: u.farmer!.address ?? 'N/A',
                  category: u.farmer!.farmType ?? 'Dairy Farming',
                  experience: '${u.farmer!.experienceYears ?? 0} Years',
                  appliedDate: u.createdAt != null && u.createdAt!.length >= 10
                      ? u.createdAt!.substring(0, 10)
                      : 'N/A',
                  status: u.farmer!.approvalStatus ?? u.status ?? 'active',
                  documentPhotos: u.farmer!.uploadAdharPhoto != null && u.farmer!.uploadAdharPhoto!.isNotEmpty
                      ? [u.farmer!.uploadAdharPhoto!]
                      : [],
                  profileImage: u.profileImage,
                ))
            .toList();
        farmerManagementList.value = farmers;
      }
      recalculateCounts();
    } catch (e) {
      debugPrint("Error fetching all users: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // --- ACTIONS & METHODS ---

  Future<void> approveFarmer(String id) async {
    final index = pendingFarmers.indexWhere((f) => f.id == id || f.userId == id);
    if (index != -1) {
      final farmer = pendingFarmers[index];
      final targetUserId = farmer.userId.isNotEmpty ? farmer.userId : farmer.id;

      try {
        final repo = _repo;
        if (repo != null && targetUserId.isNotEmpty) {
          await repo.updateUserStatus(targetUserId, 'approved');
        }
        pendingFarmers.removeAt(index);
        farmerManagementList.add(PendingFarmerModel(
          id: farmer.id,
          userId: farmer.userId,
          fullName: farmer.fullName,
          mobileNumber: farmer.mobileNumber,
          aadharNumber: farmer.aadharNumber,
          dateOfBirth: farmer.dateOfBirth,
          village: farmer.village,
          category: farmer.category,
          experience: farmer.experience,
          appliedDate: farmer.appliedDate,
          status: 'active',
        ));
        pendingFarmersCount.value = pendingFarmers.length;
        auditLogs.insert(
          0,
          AuditLogModel(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            adminName: 'Admin (You)',
            actionDescription: 'Approved farmer application for ${farmer.fullName}',
            dateTime: 'Just now',
          ),
        );
        recentActivities.insert(
          0,
          RecentActivityModel(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: farmer.fullName,
            subtitle: 'Farmer application approved',
            timeText: 'Just now',
            iconType: 'farmer_approved',
          ),
        );
        ToastServices.success("Approved", "${farmer.fullName}'s farmer application approved.");
      } catch (e) {
        String errMsg = DioExceptionHandler.instance.getErrorMessage(e);
        ToastServices.error("Approval Failed", errMsg.replaceAll('Exception: ', ''));
      }
    }
  }

  Future<void> rejectFarmer(String id, String reason) async {
    final index = pendingFarmers.indexWhere((f) => f.id == id || f.userId == id);
    if (index != -1) {
      final farmer = pendingFarmers[index];
      final targetUserId = farmer.userId.isNotEmpty ? farmer.userId : farmer.id;

      try {
        final repo = _repo;
        if (repo != null && targetUserId.isNotEmpty) {
          await repo.updateUserStatus(targetUserId, 'rejected');
        }
        pendingFarmers.removeAt(index);
        pendingFarmersCount.value = pendingFarmers.length;
        auditLogs.insert(
          0,
          AuditLogModel(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            adminName: 'Admin (You)',
            actionDescription: 'Rejected farmer application for ${farmer.fullName} ($reason)',
            dateTime: 'Just now',
          ),
        );
        recentActivities.insert(
          0,
          RecentActivityModel(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: farmer.fullName,
            subtitle: 'Farmer application rejected',
            timeText: 'Just now',
            iconType: 'fpc_rejected',
          ),
        );
        ToastServices.error("Rejected", "${farmer.fullName}'s application rejected.");
      } catch (e) {
        String errMsg = DioExceptionHandler.instance.getErrorMessage(e);
        ToastServices.error("Rejection Failed", errMsg.replaceAll('Exception: ', ''));
      }
    }
  }

  Future<void> approveFpc(String id) async {
    final index = pendingFpcs.indexWhere((f) => f.id == id || f.userId == id);
    if (index != -1) {
      final fpc = pendingFpcs[index];
      final targetUserId = fpc.userId.isNotEmpty ? fpc.userId : fpc.id;

      try {
        final repo = _repo;
        if (repo != null && targetUserId.isNotEmpty) {
          await repo.updateUserStatus(targetUserId, 'approved');
        }
        pendingFpcs.removeAt(index);
        fpcManagementList.add(PendingFpcModel(
          id: fpc.id,
          userId: fpc.userId,
          companyName: fpc.companyName,
          registrationNo: fpc.registrationNo,
          gstNumber: fpc.gstNumber,
          contactPerson: fpc.contactPerson,
          mobileNumber: fpc.mobileNumber,
          email: fpc.email,
          region: fpc.region,
          categories: fpc.categories,
          appliedDate: fpc.appliedDate,
          status: 'active',
          farmerCount: fpc.farmerCount,
          tradeCount: fpc.tradeCount,
        ));
        pendingFpcCount.value = pendingFpcs.length;
        auditLogs.insert(
          0,
          AuditLogModel(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            adminName: 'Admin (You)',
            actionDescription: 'Approved FPC application for ${fpc.companyName}',
            dateTime: 'Just now',
          ),
        );
        recentActivities.insert(
          0,
          RecentActivityModel(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: fpc.companyName,
            subtitle: 'FPC application approved',
            timeText: 'Just now',
            iconType: 'farmer_approved',
          ),
        );
        ToastServices.success("Approved", "${fpc.companyName}'s FPC application approved.");
      } catch (e) {
        String errMsg = DioExceptionHandler.instance.getErrorMessage(e);
        ToastServices.error("Approval Failed", errMsg.replaceAll('Exception: ', ''));
      }
    }
  }

  Future<void> rejectFpc(String id, String reason) async {
    final index = pendingFpcs.indexWhere((f) => f.id == id || f.userId == id);
    if (index != -1) {
      final fpc = pendingFpcs[index];
      final targetUserId = fpc.userId.isNotEmpty ? fpc.userId : fpc.id;

      try {
        final repo = _repo;
        if (repo != null && targetUserId.isNotEmpty) {
          await repo.updateUserStatus(targetUserId, 'rejected');
        }
        pendingFpcs.removeAt(index);
        pendingFpcCount.value = pendingFpcs.length;
        auditLogs.insert(
          0,
          AuditLogModel(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            adminName: 'Admin (You)',
            actionDescription: 'Rejected FPC application for ${fpc.companyName} ($reason)',
            dateTime: 'Just now',
          ),
        );
        recentActivities.insert(
          0,
          RecentActivityModel(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: fpc.companyName,
            subtitle: 'FPC application rejected',
            timeText: 'Just now',
            iconType: 'fpc_rejected',
          ),
        );
        ToastServices.error("Rejected", "${fpc.companyName}'s application rejected.");
      } catch (e) {
        String errMsg = DioExceptionHandler.instance.getErrorMessage(e);
        ToastServices.error("Rejection Failed", errMsg.replaceAll('Exception: ', ''));
      }
    }
  }

  Future<void> addTrade(TradeManagementModel trade, {Map<String, dynamic>? rawPayload}) async {
    try {
      final tradeRepo = getIt<TradeRepository>();
      final payload = rawPayload ?? {
        'title': trade.title,
        'production_type': trade.category,
        'quantity': double.tryParse(trade.quantity.split(' ').first) ?? 100,
        'unit': trade.quantity.contains(' ') ? trade.quantity.split(' ').last : 'kg',
        'estimated_market_price': double.tryParse(trade.price.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 500,
        'location': trade.location,
        'lot_identifier': trade.batchOrSeason,
        'trade_status': 'OPEN',
      };

      await tradeRepo.createTrade(payload);

      tradesList.insert(0, trade);
      runningTradesCount.value++;
      auditLogs.insert(
        0,
        AuditLogModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          adminName: 'Admin (You)',
          actionDescription: 'Created new trade: ${trade.title}',
          dateTime: 'Just now',
        ),
      );
      recentActivities.insert(
        0,
        RecentActivityModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: 'New trade created',
          subtitle: '${trade.title} - ${trade.batchOrSeason}',
          timeText: 'Just now',
          iconType: 'trade_created',
        ),
      );
      ToastServices.success("Trade Created", "${trade.title} published successfully.");
      fetchTrades();
    } catch (e) {
      String errMsg = DioExceptionHandler.instance.getErrorMessage(e);
      ToastServices.error("Failed to Create Trade", errMsg.replaceAll('Exception: ', ''));
    }
  }

  void addProduct(MarketplaceProductAdminModel product) {
    productsList.insert(0, product);
    auditLogs.insert(
      0,
      AuditLogModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        adminName: 'Admin (You)',
        actionDescription: 'Added new marketplace product: ${product.name}',
        dateTime: 'Just now',
      ),
    );
    ToastServices.success("Product Added", "${product.name} added to marketplace.");
  }

  Future<void> approveWithdrawal(String id) async {
    final index = withdrawalRequests.indexWhere((w) => w.id == id);
    if (index != -1) {
      final item = withdrawalRequests[index];
      try {
        final repo = _repo;
        if (repo != null) {
          await repo.updateWithdrawalStatus(id, 'approved');
        }
        withdrawalRequests[index] = WithdrawalRequestModel(
          id: item.id,
          name: item.name,
          requesterType: item.requesterType,
          date: item.date,
          amount: item.amount,
          status: 'approved',
        );
        auditLogs.insert(
          0,
          AuditLogModel(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            adminName: 'Admin (You)',
            actionDescription: 'Approved withdrawal request for ${item.name} (₹${item.amount.toStringAsFixed(0)})',
            dateTime: 'Just now',
          ),
        );
        ToastServices.success("Approved", "Withdrawal request for ${item.name} approved.");
      } catch (e) {
        String errMsg = DioExceptionHandler.instance.getErrorMessage(e);
        ToastServices.error("Approval Failed", errMsg.replaceAll('Exception: ', ''));
      }
    }
  }

  Future<void> rejectWithdrawal(String id) async {
    final index = withdrawalRequests.indexWhere((w) => w.id == id);
    if (index != -1) {
      final item = withdrawalRequests[index];
      try {
        final repo = _repo;
        if (repo != null) {
          await repo.updateWithdrawalStatus(id, 'rejected');
        }
        withdrawalRequests[index] = WithdrawalRequestModel(
          id: item.id,
          name: item.name,
          requesterType: item.requesterType,
          date: item.date,
          amount: item.amount,
          status: 'rejected',
        );
        auditLogs.insert(
          0,
          AuditLogModel(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            adminName: 'Admin (You)',
            actionDescription: 'Rejected withdrawal request for ${item.name}',
            dateTime: 'Just now',
          ),
        );
        ToastServices.error("Rejected", "Withdrawal request for ${item.name} rejected.");
      } catch (e) {
        String errMsg = DioExceptionHandler.instance.getErrorMessage(e);
        ToastServices.error("Rejection Failed", errMsg.replaceAll('Exception: ', ''));
      }
    }
  }

  Future<void> sendNotification({
    required String title,
    required String message,
    required String targetAudience,
    required bool isNow,
  }) async {
    try {
      final repo = _repo;
      if (repo != null) {
        await repo.sendNotification(
          title: title,
          message: message,
          targetAudience: targetAudience,
          isNow: isNow,
        );
      }
      auditLogs.insert(
        0,
        AuditLogModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          adminName: 'Admin (You)',
          actionDescription: 'Sent push notification "$title" to $targetAudience',
          dateTime: 'Just now',
        ),
      );
      ToastServices.success("Notification Sent", "Push notification dispatched to $targetAudience.");
    } catch (e) {
      String errMsg = DioExceptionHandler.instance.getErrorMessage(e);
      ToastServices.error("Failed to Send", errMsg.replaceAll('Exception: ', ''));
    }
  }
}
