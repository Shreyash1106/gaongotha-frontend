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
    final storedRole = GetStorage().read(LocalStorageKeyStrings.userType) ??
        GetStorage().read(LocalStorageKeyStrings.roleId) ??
        'buyer';
    activeRole.value = storedRole.toString().toLowerCase();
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
