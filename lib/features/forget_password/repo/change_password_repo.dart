import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';

class ChangePasswordRepo {
  final NetworkService _networkService;

  ChangePasswordRepo(this._networkService);

  Future<dynamic> changePassword({
    required String newPassword,
    required String confirmPassword,
    required String token,
  }) async {
    try {
      final response = await _networkService.postRequest(
        EndPoint.changePasswordUrl(),
        body: {
          "new_password": newPassword,
          "confirm_password": confirmPassword,
          "token": token,
        },
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }
}
