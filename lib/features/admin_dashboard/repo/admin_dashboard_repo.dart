import '../model/admin_user_model.dart';
import '../model/admin_models.dart';

abstract class AdminDashboardRepo {
  Future<List<AdminUserModel>> fetchFarmersAndFpc();
  Future<void> updateUserStatus(String userId, String status);
  Future<Map<String, dynamic>> fetchDashboardStats();
  Future<List<PendingFarmerModel>> fetchPendingFarmers();
  Future<List<PendingFpcModel>> fetchPendingFpcs();
  Future<PendingFarmerModel> fetchFarmerById(String farmerId);
}
