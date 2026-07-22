import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../model/admin_user_model.dart';
import '../model/admin_models.dart';
import '../repo/admin_dashboard_repo.dart';
import '../../../../utils/networks/toast_services/toast_services.dart';
import '../../../../utils/networks/handle_dio_exception.dart';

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
  final RxString marketplaceSearchQuery = ''.obs;
  final RxString orderSearchQuery = ''.obs;
  final RxString orderStatusFilter = 'all'.obs; // 'all', 'pending', 'processing'
  final RxString auditSearchQuery = ''.obs;

  final RxBool isLoading = false.obs;

  // Summary Metrics (Dashboard Screen 2)
  final RxInt pendingFarmersCount = 26.obs;
  final RxInt pendingFpcCount = 8.obs;
  final RxInt runningTradesCount = 132.obs;
  final RxInt marketplaceOrdersCount = 245.obs;
  final RxString todaysRevenue = '12.45L'.obs;
  final RxString walletBalance = '98.76L'.obs;
  final RxInt supportTicketsCount = 7.obs;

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
  }

  void _loadMockData() {
    // 1. Pending Farmers (Screens 3 & 4)
    pendingFarmers.value = [
      PendingFarmerModel(
        id: 'farmer_1',
        fullName: 'Ramesh Patil',
        mobileNumber: '98765 43210',
        aadharNumber: 'XXXX XXXX 1234',
        dateOfBirth: '12 Jan 1988',
        village: 'Sonsal, Tal. Karad, Satara',
        category: 'Dairy Farming',
        experience: '8 Years',
        appliedDate: '16 Jul 2026',
        status: 'pending',
        documentPhotos: ['Aadhar Card', 'Farm Photo 1', 'Farm Photo 2'],
      ),
      PendingFarmerModel(
        id: 'farmer_2',
        fullName: 'Suresh Jadhav',
        mobileNumber: '98123 45678',
        aadharNumber: 'XXXX XXXX 5678',
        dateOfBirth: '05 Aug 1982',
        village: 'Khedgaon, Nashik',
        category: 'Goat Farming',
        experience: '5 Years',
        appliedDate: '16 Jul 2026',
        status: 'pending',
      ),
      PendingFarmerModel(
        id: 'farmer_3',
        fullName: 'Mahadev More',
        mobileNumber: '97654 32109',
        aadharNumber: 'XXXX XXXX 9012',
        dateOfBirth: '22 Nov 1990',
        village: 'Walwande, Thane',
        category: 'Poultry',
        experience: '6 Years',
        appliedDate: '15 Jul 2026',
        status: 'pending',
      ),
      PendingFarmerModel(
        id: 'farmer_4',
        fullName: 'Vijay Shinde',
        mobileNumber: '98901 23456',
        aadharNumber: 'XXXX XXXX 3456',
        dateOfBirth: '14 Mar 1985',
        village: 'Palshi, Pune',
        category: 'Crop Farming',
        experience: '12 Years',
        appliedDate: '15 Jul 2026',
        status: 'pending',
      ),
    ];

    // 2. Pending FPCs (Screens 6 & 7)
    pendingFpcs.value = [
      PendingFpcModel(
        id: 'fpc_1',
        companyName: 'Green Earth FPC',
        registrationNo: 'U01100MH2022PTC212345',
        gstNumber: '27AACFG1234D1Z9',
        contactPerson: 'Sanjay Deshmukh',
        mobileNumber: '87604 32109',
        email: 'info@greenearthfpc.in',
        region: 'Kolhapur, Maharashtra',
        categories: 'Dairy, Poultry, Goat Farming',
        appliedDate: '16 Jul 2026',
        status: 'pending',
        farmerCount: 125,
        tradeCount: 18,
        documentPhotos: ['GST Certificate', 'Registration Cert.', 'Bylaws'],
      ),
      PendingFpcModel(
        id: 'fpc_2',
        companyName: 'Satara Farmers FPC',
        registrationNo: 'U01100MH2021PTC198765',
        gstNumber: '27AABCS9876E1Z2',
        contactPerson: 'Anand Patil',
        mobileNumber: '98220 11223',
        email: 'contact@satarafarmers.org',
        region: 'Satara, Maharashtra',
        categories: 'Crop Farming, Vegetables',
        appliedDate: '15 Jul 2026',
        status: 'pending',
        farmerCount: 98,
        tradeCount: 12,
      ),
      PendingFpcModel(
        id: 'fpc_3',
        companyName: 'Sahyadri Agri FPC',
        registrationNo: 'U01100MH2020PTC145678',
        gstNumber: '27AABCS4321F1Z5',
        contactPerson: 'Vikas Kadam',
        mobileNumber: '97665 44332',
        email: 'support@sahyadriagri.com',
        region: 'Pune, Maharashtra',
        categories: 'Fruits & Spices',
        appliedDate: '15 Jul 2026',
        status: 'pending',
        farmerCount: 75,
        tradeCount: 10,
      ),
      PendingFpcModel(
        id: 'fpc_4',
        companyName: 'Krishna Valley FPC',
        registrationNo: 'U01100MH2023PTC256789',
        gstNumber: '27AACFK7890G1Z1',
        contactPerson: 'Rajesh Mane',
        mobileNumber: '98500 88776',
        email: 'krishnavalley@gmail.com',
        region: 'Sangli, Maharashtra',
        categories: 'Sugarcane, Dairy',
        appliedDate: '14 Jul 2026',
        status: 'pending',
        farmerCount: 60,
        tradeCount: 7,
      ),
    ];

    // 3. Farmer Management (Screen 8)
    farmerManagementList.value = [
      PendingFarmerModel(
        id: 'fm_1',
        fullName: 'Ramesh Patil',
        mobileNumber: '98765 43210',
        aadharNumber: 'XXXX XXXX 1234',
        dateOfBirth: '12 Jan 1988',
        village: 'Sonsal',
        category: 'Dairy Farming',
        experience: '8 Years',
        appliedDate: '10 Jan 2026',
        status: 'active',
      ),
      PendingFarmerModel(
        id: 'fm_2',
        fullName: 'Suresh Jadhav',
        mobileNumber: '98123 45678',
        aadharNumber: 'XXXX XXXX 5678',
        dateOfBirth: '05 Aug 1982',
        village: 'Khedgaon',
        category: 'Goat Farming',
        experience: '5 Years',
        appliedDate: '12 Feb 2026',
        status: 'active',
      ),
      PendingFarmerModel(
        id: 'fm_3',
        fullName: 'Mahadev More',
        mobileNumber: '97654 32109',
        aadharNumber: 'XXXX XXXX 9012',
        dateOfBirth: '22 Nov 1990',
        village: 'Walwande',
        category: 'Poultry',
        experience: '6 Years',
        appliedDate: '01 Mar 2026',
        status: 'inactive',
      ),
      PendingFarmerModel(
        id: 'fm_4',
        fullName: 'Vijay Shinde',
        mobileNumber: '98901 23456',
        aadharNumber: 'XXXX XXXX 3456',
        dateOfBirth: '14 Mar 1985',
        village: 'Palshi',
        category: 'Crop Farming',
        experience: '12 Years',
        appliedDate: '15 Apr 2026',
        status: 'inactive',
      ),
      PendingFarmerModel(
        id: 'fm_5',
        fullName: 'Anil Chavan',
        mobileNumber: '99221 44556',
        aadharNumber: 'XXXX XXXX 7788',
        dateOfBirth: '08 Dec 1980',
        village: 'Nandur',
        category: 'Dairy Farming',
        experience: '15 Years',
        appliedDate: '20 May 2026',
        status: 'blocked',
      ),
    ];

    // 4. FPC Management (Screen 9)
    fpcManagementList.value = [
      PendingFpcModel(
        id: 'fpcm_1',
        companyName: 'Green Earth FPC',
        registrationNo: 'U01100MH2022PTC212345',
        gstNumber: '27AACFG1234D1Z9',
        contactPerson: 'Sanjay Deshmukh',
        mobileNumber: '87604 32109',
        email: 'info@greenearthfpc.in',
        region: 'Kolhapur',
        categories: 'Dairy, Poultry',
        appliedDate: '01 Jan 2026',
        status: 'active',
        farmerCount: 125,
        tradeCount: 18,
      ),
      PendingFpcModel(
        id: 'fpcm_2',
        companyName: 'Satara Farmers FPC',
        registrationNo: 'U01100MH2021PTC198765',
        gstNumber: '27AABCS9876E1Z2',
        contactPerson: 'Anand Patil',
        mobileNumber: '98220 11223',
        email: 'contact@satarafarmers.org',
        region: 'Satara',
        categories: 'Crops',
        appliedDate: '15 Feb 2026',
        status: 'active',
        farmerCount: 98,
        tradeCount: 12,
      ),
      PendingFpcModel(
        id: 'fpcm_3',
        companyName: 'Sahyadri Agri FPC',
        registrationNo: 'U01100MH2020PTC145678',
        gstNumber: '27AABCS4321F1Z5',
        contactPerson: 'Vikas Kadam',
        mobileNumber: '97665 44332',
        email: 'support@sahyadriagri.com',
        region: 'Pune',
        categories: 'Fruits',
        appliedDate: '10 Mar 2026',
        status: 'active',
        farmerCount: 75,
        tradeCount: 10,
      ),
      PendingFpcModel(
        id: 'fpcm_4',
        companyName: 'Krishna Valley FPC',
        registrationNo: 'U01100MH2023PTC256789',
        gstNumber: '27AACFK7890G1Z1',
        contactPerson: 'Rajesh Mane',
        mobileNumber: '98500 88776',
        email: 'krishnavalley@gmail.com',
        region: 'Sangli',
        categories: 'Dairy',
        appliedDate: '05 Apr 2026',
        status: 'inactive',
        farmerCount: 60,
        tradeCount: 7,
      ),
    ];

    // 5. Trade Management (Screen 10)
    tradesList.value = [
      TradeManagementModel(
        id: 'trade_1',
        title: 'Broiler Chicken',
        batchOrSeason: 'Batch 46',
        fpcName: 'Green Earth FPC',
        status: 'running',
        bookedPercentage: 80,
        category: 'Poultry',
        location: 'Kolhapur',
        quantity: '1000 kg',
        price: '₹140/kg',
        imageUrl: '',
      ),
      TradeManagementModel(
        id: 'trade_2',
        title: 'Goat Farming',
        batchOrSeason: 'Batch 12',
        fpcName: 'Satara Farmers FPC',
        status: 'open',
        bookedPercentage: 60,
        category: 'Livestock',
        location: 'Satara',
        quantity: '50 Animals',
        price: '₹7500/head',
        imageUrl: '',
      ),
      TradeManagementModel(
        id: 'trade_3',
        title: 'Turmeric Crop',
        batchOrSeason: 'Season 2026',
        fpcName: 'Sahyadri Agri FPC',
        status: 'open',
        bookedPercentage: 40,
        category: 'Spices',
        location: 'Sangli',
        quantity: '500 kg',
        price: '₹160/kg',
        imageUrl: '',
      ),
      TradeManagementModel(
        id: 'trade_4',
        title: 'Cow Milk Supply',
        batchOrSeason: 'Batch 89',
        fpcName: 'Green Earth FPC',
        status: 'completed',
        bookedPercentage: 100,
        category: 'Dairy',
        location: 'Kolhapur',
        quantity: '5000 Litres',
        price: '₹42/Litre',
        imageUrl: '',
      ),
    ];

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
    recentActivities.value = [
      RecentActivityModel(
        id: 'act_1',
        title: 'Ramesh Patil',
        subtitle: 'Farmer application approved',
        timeText: '10:30 AM',
        iconType: 'farmer_approved',
      ),
      RecentActivityModel(
        id: 'act_2',
        title: 'Green Earth FPC',
        subtitle: 'FPC application rejected',
        timeText: '09:15 AM',
        iconType: 'fpc_rejected',
      ),
      RecentActivityModel(
        id: 'act_3',
        title: 'New trade created',
        subtitle: 'Broiler Chicken - Batch 46',
        timeText: 'Yesterday',
        iconType: 'trade_created',
      ),
      RecentActivityModel(
        id: 'act_4',
        title: 'Order #ORD1234 delivered',
        subtitle: 'Buyer: Akash Deshmukh',
        timeText: 'Yesterday',
        iconType: 'order_delivered',
      ),
    ];

    // 10. Audit Logs (Screen 18)
    auditLogs.value = [
      AuditLogModel(
        id: 'log_1',
        adminName: 'Admin (You)',
        actionDescription: 'Approved farmer application',
        dateTime: '16 Jul 2026 • 10:30 AM',
      ),
      AuditLogModel(
        id: 'log_2',
        adminName: 'Admin (You)',
        actionDescription: 'Rejected FPC application',
        dateTime: '16 Jul 2026 • 09:15 AM',
      ),
      AuditLogModel(
        id: 'log_3',
        adminName: 'Admin (You)',
        actionDescription: 'Created new trade',
        dateTime: '15 Jul 2026 • 04:20 PM',
      ),
      AuditLogModel(
        id: 'log_4',
        adminName: 'Admin (You)',
        actionDescription: 'Updated product details',
        dateTime: '15 Jul 2026 • 02:10 PM',
      ),
      AuditLogModel(
        id: 'log_5',
        adminName: 'Admin (You)',
        actionDescription: 'Approved withdrawal request',
        dateTime: '15 Jul 2026 • 11:45 AM',
      ),
    ];
  }

  Future<void> fetchDashboardStats() async {
    final repo = _repo;
    if (repo == null) return;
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
    }
  }

  Future<void> fetchPendingFarmers() async {
    final repo = _repo;
    if (repo == null) return;
    isLoading.value = true;
    try {
      final list = await repo.fetchPendingFarmers();
      if (list.isNotEmpty) {
        pendingFarmers.value = list;
        pendingFarmersCount.value = list.length;
      }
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
      if (list.isNotEmpty) {
        pendingFpcs.value = list;
        pendingFpcCount.value = list.length;
      }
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
