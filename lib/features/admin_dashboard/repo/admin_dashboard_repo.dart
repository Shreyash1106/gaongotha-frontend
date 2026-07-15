import '../model/admin_user_model.dart';

abstract class AdminDashboardRepo {
  Future<List<AdminUserModel>> fetchFarmersAndFpc();
  Future<void> updateUserStatus(String userId, String status);
}
