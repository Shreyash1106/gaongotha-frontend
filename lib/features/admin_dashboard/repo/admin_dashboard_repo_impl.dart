import '../../../../utils/dependency_locator.dart';
import '../../../../utils/networks/network_service.dart';
import 'admin_dashboard_repo.dart';
import '../model/admin_user_model.dart';

class AdminDashboardRepoImpl implements AdminDashboardRepo {
  NetworkService get _networkService => getIt<NetworkService>();

  @override
  Future<List<AdminUserModel>> fetchFarmersAndFpc() async {
    final response = await _networkService.getRequest(
      '/gaongotha/api/users/farmers-fpc',
    );

    if (response != null && response['success'] == true) {
      final List<dynamic> dataList = response['data'] ?? [];
      return dataList.map((item) => AdminUserModel.fromJson(item)).toList();
    }
    throw Exception(response?['message'] ?? 'Failed to fetch farmers and FPCs');
  }

  @override
  Future<void> updateUserStatus(String userId, String status) async {
    final response = await _networkService.patchRequest(
      '/gaongotha/api/users/$userId/status',
      body: {
        'status': status,
      },
    );

    if (response != null && response['success'] == true) {
      return;
    }
    throw Exception(response?['message'] ?? 'Failed to update user status to $status');
  }
}
