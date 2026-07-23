import '../model/admin_user_model.dart';
import '../model/admin_models.dart';

abstract class AdminDashboardRepo {
  Future<List<AdminUserModel>> fetchFarmersAndFpc();
  Future<List<AdminUserModel>> fetchAllUsers();
  Future<void> updateUserStatus(String userId, String status);
  Future<Map<String, dynamic>> fetchDashboardStats();
  Future<List<PendingFarmerModel>> fetchPendingFarmers();
  Future<List<PendingFpcModel>> fetchPendingFpcs();
  Future<PendingFarmerModel> fetchFarmerById(String farmerId);
  Future<List<RecentActivityModel>> fetchRecentActivities();
  Future<List<AuditLogModel>> fetchAuditLogs();
  Future<List<MarketplaceProductAdminModel>> fetchMarketplaceProducts();
  Future<List<AdminOrderModel>> fetchOrders();
  Future<List<WithdrawalRequestModel>> fetchWithdrawalRequests();
  Future<void> updateWithdrawalStatus(String id, String status);
  Future<void> sendNotification({
    required String title,
    required String message,
    required String targetAudience,
    required bool isNow,
  });
}
