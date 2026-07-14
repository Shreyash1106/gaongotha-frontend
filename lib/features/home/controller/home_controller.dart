import 'package:get/get.dart';
import '../model/home_model.dart';
import '../repo/home_repo.dart';

class HomeController extends GetxController {
  final HomeRepo _repo = HomeRepoImpl();

  HomeModel? homeData;
  bool isLoading = true;

  @override
  void onInit() {
    super.onInit();
    loadHomeData();
  }

  Future<void> loadHomeData() async {
    isLoading = true;
    update();
    homeData = await _repo.getHomeData();
    isLoading = false;
    update();
  }
}
