import 'package:get/get.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/network_service.dart';
import '../repo/change_password_repo.dart';

class ChangePasswordController extends GetxController {
  final ChangePasswordRepo _changePasswordRepo = ChangePasswordRepo(
    getIt<NetworkService>(),
  );

  var obscureNewPassword = true.obs;
  var obscureConfirmPassword = true.obs;

  void toggleNewPasswordVisibility() {
    obscureNewPassword.value = !obscureNewPassword.value;
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.value = !obscureConfirmPassword.value;
  }

  Future<dynamic> changePassword({
    required String newPassword,
    required String confirmPassword,
    required String token,
  }) async {
    try {
      final response = await _changePasswordRepo.changePassword(
        newPassword: newPassword,
        confirmPassword: confirmPassword,
        token: token,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }
}
