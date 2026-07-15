import 'package:get/get.dart';
import '../model/admin_user_model.dart';
import '../repo/admin_dashboard_repo.dart';
import '../../../../utils/networks/toast_services/toast_services.dart';
import '../../../../utils/networks/handle_dio_exception.dart';

class AdminDashboardController extends GetxController {
  final AdminDashboardRepo _repo;
  AdminDashboardController({required AdminDashboardRepo repo}) : _repo = repo;

  final RxList<AdminUserModel> allUsers = <AdminUserModel>[].obs;
  final RxList<AdminUserModel> filteredUsers = <AdminUserModel>[].obs;

  final RxBool isLoading = false.obs;
  final RxString selectedFilter = 'all'.obs; // all, pending, approved, rejected
  final RxString searchQuery = ''.obs;

  // Stats
  final RxInt totalCount = 0.obs;
  final RxInt pendingCount = 0.obs;
  final RxInt approvedCount = 0.obs;
  final RxInt rejectedCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    isLoading.value = true;
    try {
      final users = await _repo.fetchFarmersAndFpc();
      allUsers.value = users;
      _calculateStats();
      applyFiltersAndSearch();
    } catch (e) {
      String errMsg = DioExceptionHandler.instance.getErrorMessage(e);
      ToastServices.error("Failed to load users", errMsg.replaceAll('Exception: ', ''));
    } finally {
      isLoading.value = false;
    }
  }

  void _calculateStats() {
    totalCount.value = allUsers.length;
    pendingCount.value = allUsers.where((u) => u.status?.toLowerCase() == 'pending').length;
    approvedCount.value = allUsers.where((u) => u.status?.toLowerCase() == 'approved').length;
    rejectedCount.value = allUsers.where((u) => u.status?.toLowerCase() == 'rejected').length;
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
    applyFiltersAndSearch();
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
    applyFiltersAndSearch();
  }

  void applyFiltersAndSearch() {
    var list = allUsers.toList();

    // 1. Apply Status Filter
    if (selectedFilter.value != 'all') {
      list = list.where((u) => u.status?.toLowerCase() == selectedFilter.value).toList();
    }

    // 2. Apply Search
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((u) {
        final name = u.fullName.toLowerCase();
        final email = (u.email ?? '').toLowerCase();
        final mobile = (u.mobile ?? '').toLowerCase();
        final role = (u.role?.name ?? '').toLowerCase();
        final farmType = (u.farmer?.farmType ?? '').toLowerCase();
        final companyName = (u.fpc?.companyName ?? '').toLowerCase();

        return name.contains(q) ||
            email.contains(q) ||
            mobile.contains(q) ||
            role.contains(q) ||
            farmType.contains(q) ||
            companyName.contains(q);
      }).toList();
    }

    filteredUsers.value = list;
  }

  Future<void> updateUserStatus(String userId, String status) async {
    isLoading.value = true;
    try {
      await _repo.updateUserStatus(userId, status);
      ToastServices.success("Success", "User status updated to $status successfully.");
      await fetchUsers();
    } catch (e) {
      String errMsg = DioExceptionHandler.instance.getErrorMessage(e);
      ToastServices.error("Status Update Failed", errMsg.replaceAll('Exception: ', ''));
      isLoading.value = false;
    }
  }
}
