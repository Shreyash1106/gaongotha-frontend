import 'package:flutter/foundation.dart';
import '../../../../utils/dependency_locator.dart';
import '../../../../utils/networks/network_service.dart';
import '../../../../utils/networks/end_point.dart';
import 'admin_dashboard_repo.dart';
import '../model/admin_user_model.dart';
import '../model/admin_models.dart';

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
  Future<List<AdminUserModel>> fetchAllUsers() async {
    final response = await _networkService.getRequest(EndPoint.allUsersUrl);

    if (response != null) {
      if (response is Map<String, dynamic> && response['success'] == true) {
        final List<dynamic> dataList = response['data'] ?? [];
        return dataList.map((item) => AdminUserModel.fromJson(item as Map<String, dynamic>)).toList();
      }
      if (response is List) {
        return (response as List).map((item) => AdminUserModel.fromJson(item as Map<String, dynamic>)).toList();
      }
      if (response is Map<String, dynamic> && response.containsKey('data') && response['data'] is List) {
        final List<dynamic> dataList = response['data'];
        return dataList.map((item) => AdminUserModel.fromJson(item as Map<String, dynamic>)).toList();
      }
    }
    return [];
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

  @override
  Future<Map<String, dynamic>> fetchDashboardStats() async {
    final response = await _networkService.getRequest(
      EndPoint.adminDashboardStatsUrl,
    );

    if (response != null) {
      if (response is Map<String, dynamic>) {
        if (response['data'] is Map<String, dynamic>) {
          return response['data'] as Map<String, dynamic>;
        }
        return response;
      }
    }
    return {};
  }

  @override
  Future<List<PendingFarmerModel>> fetchPendingFarmers() async {
    final response = await _networkService.getRequest(
      EndPoint.farmersUrl,
      queryParameters: {
        'approval_status': 'pending',
      },
    );

    if (response != null && response['success'] == true) {
      final List<dynamic> dataList = response['data'] ?? [];
      return dataList.map((item) => PendingFarmerModel.fromJson(item as Map<String, dynamic>)).toList();
    }
    throw Exception(response?['message'] ?? 'Failed to fetch pending farmers');
  }

  @override
  Future<List<PendingFpcModel>> fetchPendingFpcs() async {
    final response = await _networkService.getRequest(
      EndPoint.fpcsUrl,
      queryParameters: {
        'approval_status': 'pending',
      },
    );

    if (response != null && response['success'] == true) {
      final List<dynamic> dataList = response['data'] ?? [];
      return dataList.map((item) => PendingFpcModel.fromJson(item as Map<String, dynamic>)).toList();
    }
    throw Exception(response?['message'] ?? 'Failed to fetch pending FPCs');
  }

  @override
  Future<PendingFarmerModel> fetchFarmerById(String farmerId) async {
    final response = await _networkService.getRequest(
      EndPoint.farmerDetailsUrl(farmerId),
    );

    if (response != null && response['success'] == true) {
      final data = response['data'] ?? {};
      return PendingFarmerModel.fromJson(data as Map<String, dynamic>);
    }
    throw Exception(response?['message'] ?? 'Failed to fetch farmer details');
  }

  @override
  Future<List<RecentActivityModel>> fetchRecentActivities() async {
    try {
      final response = await _networkService.getRequest(
        EndPoint.adminRecentActivitiesUrl,
        queryParameters: {
          'page': 1,
          'limit': 10,
        },
      );

      if (response != null) {
        List<dynamic> dataList = [];
        if (response is Map<String, dynamic>) {
          if (response['data'] is List) {
            dataList = response['data'];
          } else if (response['data'] is Map<String, dynamic> && response['data']['activities'] is List) {
            dataList = response['data']['activities'];
          } else if (response['activities'] is List) {
            dataList = response['activities'];
          } else if (response['recent_activities'] is List) {
            dataList = response['recent_activities'];
          }
        } else if (response is List) {
          dataList = response;
        }
        return dataList.map((item) => RecentActivityModel.fromJson(item as Map<String, dynamic>)).toList();
      }
    } catch (e) {
      debugPrint("Error in fetchRecentActivities repo: $e");
    }
    return [];
  }

  @override
  Future<List<AuditLogModel>> fetchAuditLogs() async {
    final response = await _networkService.getRequest(EndPoint.adminAuditLogsUrl);
    if (response != null && response['success'] == true) {
      final List<dynamic> dataList = response['data'] ?? [];
      return dataList.map((item) => AuditLogModel.fromJson(item as Map<String, dynamic>)).toList();
    }
    return [];
  }

  @override
  Future<List<MarketplaceProductAdminModel>> fetchMarketplaceProducts() async {
    final response = await _networkService.getRequest(EndPoint.adminProductsUrl);
    if (response != null && response['success'] == true) {
      final List<dynamic> dataList = response['data'] ?? [];
      return dataList.map((item) => MarketplaceProductAdminModel.fromJson(item as Map<String, dynamic>)).toList();
    }
    return [];
  }

  @override
  Future<List<AdminOrderModel>> fetchOrders() async {
    final response = await _networkService.getRequest(EndPoint.adminOrdersUrl);
    if (response != null && response['success'] == true) {
      final List<dynamic> dataList = response['data'] ?? [];
      return dataList.map((item) => AdminOrderModel.fromJson(item as Map<String, dynamic>)).toList();
    }
    return [];
  }

  @override
  Future<List<WithdrawalRequestModel>> fetchWithdrawalRequests() async {
    final response = await _networkService.getRequest(EndPoint.adminWithdrawalsUrl);
    if (response != null && response['success'] == true) {
      final List<dynamic> dataList = response['data'] ?? [];
      return dataList.map((item) => WithdrawalRequestModel.fromJson(item as Map<String, dynamic>)).toList();
    }
    return [];
  }

  @override
  Future<void> updateWithdrawalStatus(String id, String status) async {
    final response = await _networkService.patchRequest(
      EndPoint.adminWithdrawalStatusUrl(id),
      body: {'status': status},
    );
    if (response != null && response['success'] == true) {
      return;
    }
    throw Exception(response?['message'] ?? 'Failed to update withdrawal status');
  }

  @override
  Future<void> sendNotification({
    required String title,
    required String message,
    required String targetAudience,
    required bool isNow,
  }) async {
    final response = await _networkService.postRequest(
      EndPoint.adminNotificationsUrl,
      body: {
        'title': title,
        'message': message,
        'target_audience': targetAudience,
        'is_now': isNow,
      },
    );
    if (response != null && response['success'] == true) {
      return;
    }
    throw Exception(response?['message'] ?? 'Failed to send notification');
  }
}
