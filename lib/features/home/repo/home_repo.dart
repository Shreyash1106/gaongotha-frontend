import '../model/home_model.dart';

abstract class HomeRepo {
  Future<HomeModel> getHomeData();
}

class HomeRepoImpl implements HomeRepo {
  @override
  Future<HomeModel> getHomeData() async {
    // Simulate fetching data or return initial model
    return HomeModel.initial();
  }
}
