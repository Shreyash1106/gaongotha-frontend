import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'dart:io';
import '../model/admin_user_model.dart';
import '../model/admin_models.dart';
import '../repo/admin_dashboard_repo.dart';
import '../../../../utils/networks/toast_services/toast_services.dart';
import '../../../../utils/networks/handle_dio_exception.dart';
import '../../trades/repo/trade_repository.dart';
import '../../../../utils/dependency_locator.dart';

class AdminDashboardController extends GetxController {
  final AdminDashboardRepo? _repo;
  AdminDashboardController({AdminDashboardRepo? repo}) : _repo = repo;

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

  final RxBool isLoading = false.obs;
  final RxBool isLoadingStats = false.obs;

  // Summary Metrics (Dashboard Screen 2)
  final RxInt pendingFarmersCount = 0.obs;
  final RxInt pendingFpcCount = 0.obs;
  final RxInt runningTradesCount = 0.obs;
  final RxInt marketplaceOrdersCount = 0.obs;
  final RxString todaysRevenue = '0.00L'.obs;
  final RxString walletBalance = '0.00L'.obs;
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

  @override
  void onInit() {
    super.onInit();
    _loadMockData();
    fetchDashboardStats();
    fetchPendingFarmers();
    fetchPendingFpcs();
    fetchUsers();
    fetchTrades();
  }

  void _loadMockData() {
    pendingFarmers.clear();
    pendingFpcs.clear();
    farmerManagementList.clear();
    fpcManagementList.clear();
    tradesList.clear();
    recentActivities.clear();
    auditLogs.clear();

    // 6. Marketplace Products (Screen 12)
    productsList.value = [
      MarketplaceProductAdminModel(
        id: 'prod_1',
        name: 'Desi Ghee',
        unitSpec: '500 ml',
        stock: 120,
        price: 550,
        status: 'active',
        imageUrl: '',
      ),
      MarketplaceProductAdminModel(
        id: 'prod_2',
        name: 'Farm Fresh Eggs',
        unitSpec: '30 pcs',
        stock: 240,
        price: 120,
        status: 'active',
        imageUrl: '',
      ),
      MarketplaceProductAdminModel(
        id: 'prod_3',
        name: 'Turmeric Powder',
        unitSpec: '500 gm',
        stock: 98,
        price: 160,
        status: 'active',
        imageUrl: '',
      ),
      MarketplaceProductAdminModel(
        id: 'prod_4',
        name: 'Raw Honey',
        unitSpec: '500 ml',
        stock: 68,
        price: 250,
        status: 'inactive',
        imageUrl: '',
      ),
    ];

    // 7. Orders (Screen 13)
    ordersList.value = [
      AdminOrderModel(
        id: 'ord_1',
        orderNo: 'ORD1256',
        customerName: 'Akash Deshmukh',
        dateTime: '16 Jul 2026 • 10:30 AM',
        amount: 1250,
        status: 'pending',
      ),
      AdminOrderModel(
        id: 'ord_2',
        orderNo: 'ORD1255',
        customerName: 'Priya Patil',
        dateTime: '16 Jul 2026 • 09:45 AM',
        amount: 860,
        status: 'pending',
      ),
      AdminOrderModel(
        id: 'ord_3',
        orderNo: 'ORD1254',
        customerName: 'Rohit Jadhav',
        dateTime: '15 Jul 2026 • 04:20 PM',
        amount: 2100,
        status: 'pending',
      ),
      AdminOrderModel(
        id: 'ord_4',
        orderNo: 'ORD1253',
        customerName: 'Sneha K.',
        dateTime: '15 Jul 2026 • 03:10 PM',
        amount: 720,
        status: 'pending',
      ),
    ];

    // 8. Wallet Withdrawal Requests (Screen 14)
    withdrawalRequests.value = [
      WithdrawalRequestModel(
        id: 'w_1',
        name: 'Ramesh Patil',
        requesterType: 'farmer',
        date: '16 Jul 2026',
        amount: 25000,
        status: 'pending',
      ),
      WithdrawalRequestModel(
        id: 'w_2',
        name: 'Green Earth FPC',
        requesterType: 'fpc',
        date: '15 Jul 2026',
        amount: 150000,
        status: 'pending',
      ),
      WithdrawalRequestModel(
        id: 'w_3',
        name: 'Suresh Jadhav',
        requesterType: 'farmer',
        date: '15 Jul 2026',
        amount: 15000,
        status: 'pending',
      ),
    ];

    // 9. Recent Activities (Screen 2)
    recentActivities.value = [];

    // 10. Audit Logs (Screen 18)
    auditLogs.value = [];
  }

  Future<void> fetchTrades() async {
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
    } catch (e) {
      debugPrint("Error fetching trades: $e");
    }
  }

  Future<void> fetchDashboardStats() async {
    final repo = _repo;
    if (repo == null) return;
    isLoadingStats.value = true;
    try {
      final stats = await repo.fetchDashboardStats();
      if (stats.containsKey('pending_farmers') && stats['pending_farmers'] != null) {
        pendingFarmersCount.value = int.tryParse(stats['pending_farmers'].toString()) ?? pendingFarmersCount.value;
      }
      if (stats.containsKey('pending_fpc') && stats['pending_fpc'] != null) {
        pendingFpcCount.value = int.tryParse(stats['pending_fpc'].toString()) ?? pendingFpcCount.value;
      }
      if (stats.containsKey('running_trades') && stats['running_trades'] != null) {
        runningTradesCount.value = int.tryParse(stats['running_trades'].toString()) ?? runningTradesCount.value;
      }
      if (stats.containsKey('marketplace_orders') && stats['marketplace_orders'] != null) {
        marketplaceOrdersCount.value = int.tryParse(stats['marketplace_orders'].toString()) ?? marketplaceOrdersCount.value;
      }
    } catch (e) {
      // Fall back gracefully to existing counts if offline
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
      final users = await repo.fetchFarmersAndFpc();
      allUsers.value = users;
      // Filter and map farmers
      final farmers = users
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

      // Filter and map FPCs
      final fpcs = users
          .where((u) => u.fpc != null)
          .map((u) => PendingFpcModel(
                id: u.fpc!.id,
                userId: u.id,
                companyName: u.fpc!.companyName ?? 'FPC Company',
                registrationNo: 'N/A',
                gstNumber: u.fpc!.gstNumber ?? 'N/A',
                contactPerson: u.fpc!.contactPerson ?? 'Contact Person',
                mobileNumber: u.mobile ?? 'N/A',
                email: u.email ?? 'N/A',
                region: u.fpc!.operatingRegions ?? 'N/A',
                categories: 'Organic Farming',
                appliedDate: u.createdAt != null && u.createdAt!.length >= 10
                    ? u.createdAt!.substring(0, 10)
                    : 'N/A',
                status: u.fpc!.approvalStatus ?? u.status ?? 'active',
                logoUrl: u.profileImage,
                farmerCount: 0,
                tradeCount: 0,
              ))
          .toList();
      fpcManagementList.value = fpcs;
    } catch (e) {
      String errMsg = DioExceptionHandler.instance.getErrorMessage(e);
      ToastServices.error("Failed to load users", errMsg.replaceAll('Exception: ', ''));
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
        ToastServices.error("Rejected", "${fpc.companyName}'s application rejected.");
      } catch (e) {
        String errMsg = DioExceptionHandler.instance.getErrorMessage(e);
        ToastServices.error("Rejection Failed", errMsg.replaceAll('Exception: ', ''));
      }
    }
  }

  void addTrade(TradeManagementModel trade) {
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
    ToastServices.success("Trade Created", "${trade.title} published successfully.");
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

  void approveWithdrawal(String id) {
    final index = withdrawalRequests.indexWhere((w) => w.id == id);
    if (index != -1) {
      final item = withdrawalRequests[index];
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
    }
  }

  void rejectWithdrawal(String id) {
    final index = withdrawalRequests.indexWhere((w) => w.id == id);
    if (index != -1) {
      final item = withdrawalRequests[index];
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
    }
  }

  void sendNotification({
    required String title,
    required String message,
    required String targetAudience,
    required bool isNow,
  }) {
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
  }
}
