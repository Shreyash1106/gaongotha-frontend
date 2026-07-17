import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../model/home_model.dart';
import '../repo/home_repo.dart';

class HomeController extends GetxController {
  final HomeRepo _repo = HomeRepoImpl();

  HomeModel? homeData;
  bool isLoading = true;

  // Active role for dashboard rendering: 'buyer', 'farmer', 'fpc'
  final RxString activeRole = 'buyer'.obs;

  @override
  void onInit() {
    super.onInit();
    _loadStoredRole();
    loadHomeData();
  }

  void _loadStoredRole() {
    final storage = GetStorage();
    final roleId = (storage.read('role_id') ?? storage.read(LocalStorageKeyStrings.roleId) ?? '').toString().toLowerCase();
    final roleName = (storage.read('role_name') ?? storage.read('roleName') ?? '').toString().toLowerCase();
    final userType = (storage.read(LocalStorageKeyStrings.userType) ?? storage.read('userType') ?? '').toString().toLowerCase();

    if (roleId == '7bbdd707-8b38-45cf-bf9e-4742a92e30f1' || roleName == 'fpc' || userType == 'fpc') {
      activeRole.value = 'fpc';
    } else if (roleId == '3a3e8b9d-a6c7-47ee-922d-9a28268fcc6d' || roleId == '1edb172b-5248-4720-b60c-d39c74ec3b56' || roleName == 'farmer' || roleName == 'farmer_partner' || userType == 'farmer' || userType == 'farmer_partner') {
      activeRole.value = 'farmer';
    } else {
      activeRole.value = 'buyer';
    }
  }

  void switchRole(String role) {
    activeRole.value = role.toLowerCase();
    GetStorage().write(LocalStorageKeyStrings.userType, activeRole.value);
    update();
  }

  Future<void> loadHomeData() async {
    isLoading = true;
    update();
    homeData = await _repo.getHomeData();
    isLoading = false;
    update();
  }
}
