import 'package:mw_clothing_app/features/signin/repo/register_repo.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:mw_clothing_app/utils/constants/local_storage_key_strings.dart';
import 'dart:developer' as developer;
import '../../../utils/constants/regex_strings.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/service/app_state_service.dart';

class RegisterController extends GetxController {
  final RegisterRepo _authRepository = RegisterRepoImpl();

  final TextEditingController dateController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

bool isEmailValid = false;

  String countryCode = '+91';
  bool isLoading = false;

  String passkey = 'passkey';
  Future<dynamic> register() async {
    try {
      isLoading = true;
      update();

      String? clientId = GetStorage().read(LocalStorageKeyStrings.signUpClientId);
      String? roleId = GetStorage().read(LocalStorageKeyStrings.signUpRoleId);

      clientId ??= '38ba8938-a9fc-4659-a606-d3c5a069ea86';
      roleId ??= '22552747-b3fe-4671-a5df-95d4e3976d26';

      developer.log('[RegisterController] Registering with client_id: $clientId, role_id: $roleId');

      final now = DateTime.now();
      final joiningDate =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      final data = {
        'first_name': firstNameController.text.trim(),
        'middle_name': null,
        'last_name': lastNameController.text.trim(),
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
        'country_code': countryCode,
        'client_id': clientId,
        'role_id': roleId,
        'status': 'active',
        'password': passwordController.text.trim(),
        'joining_date': joiningDate,
      };
      final result = await _authRepository.registerUser(
        data: data,
        clientId: clientId,
      );
      if (result != null) {
        if (result is Map) {
          if (result['success'] == false || result.containsKey('error')) {
            String errorMessage =
                result['error'] ?? result['message'] ?? 'Registration failed';
            ToastServices.error("Error!", _formatErrorMessage(errorMessage));
            return null;
          }
        }

        ToastServices.success("Success", "Registration Successful");

        final responseData = result['data'] ?? result;
        final accessToken = responseData['access_token'];
        if (accessToken != null) {
          final storage = GetStorage();
          storage.write(
            LocalStorageKeyStrings.accessToken,
            "Bearer $accessToken",
          );
          storage.write(
            'access_token',
            accessToken,
          );

          if (responseData['refresh_token'] != null) {
            storage.write(
              LocalStorageKeyStrings.refreshToken,
              responseData['refresh_token'],
            );
            storage.write(
              'refresh_token',
              responseData['refresh_token'],
            );
          }

          storage.write(LocalStorageKeyStrings.userType, 'Customer');

          final user = responseData['user'];
          if (user != null) {
            if (user['id'] != null) {
              storage.write(
                LocalStorageKeyStrings.loggedInUserId,
                user['id'].toString(),
              );
            }
            if (user['phone'] != null) {
              storage.write(
                LocalStorageKeyStrings.phoneNo,
                user['phone'].toString(),
              );
            }
          }

          storage.write(LocalStorageKeyStrings.isLogin, true);

          getIt<NetworkService>().updateAuthToken(accessToken);

          await AppStateService.to().fetchFromLocalStorage();
          await AppStateService.to().initializeAppData(clientId);

          final int redirectIndex = storage.read<int>('reg_redirect_index') ?? 1;
          storage.remove('reg_redirect_index');

          String route = AppRoutes.profile;
          if (redirectIndex == 3) {
            route = AppRoutes.profile;
          }
          LocalStorageKeyStrings.appNavKey.currentContext?.go(route);
        }

        return result;
      }
      ToastServices.error("Error!", "Registration failed");
      return null;
    } catch (e) {
      String errorMessage = _parseErrorMessage(e.toString());
      ToastServices.error("Error!", errorMessage);
      return null;
    } finally {
      isLoading = false;
      update();
    }
  }

  String _parseErrorMessage(String error) {
    error = error.replaceAll(RegExp(r'^(Exception|Error):\s*'), '');
    String lowerError = error.toLowerCase();

    if (lowerError.contains('user is already mapped to this client') ||
        lowerError.contains('user already exists') ||
        lowerError.contains('already registered')) {
      return 'This user is already registered with this account';
    }

    if (lowerError.contains('timeout') || lowerError.contains('timed out')) {
      return 'Request timed out. Please try again';
    }

    if (lowerError.contains('service unavailable') ||
        lowerError.contains('503')) {
      return 'Service is temporarily unavailable. Please try again later';
    }

    if (lowerError.contains('bad request') || lowerError.contains('400')) {
      return 'Invalid registration data. Please check your information';
    }

    if (error.isEmpty || error == 'null' || lowerError == 'null') {
      return 'Registration failed. Please try again';
    }

    return error;
  }

  String _formatErrorMessage(String message) {
    return message;
  }

  bool isPasswordHidden = true;

  void togglePasswordVisibility() {
    isPasswordHidden = !isPasswordHidden;
    update([passkey, 'emailValidation']);
  }

  void validateEmail(String email) {
  isEmailValid = RegexStrings.emailRegex.hasMatch(email);
  update(['emailValidation']);
}

  @override
  void onInit() {
    super.onInit();
    final savedPhone = GetStorage().read(LocalStorageKeyStrings.phoneNo);
    if (savedPhone != null) {
      phoneController.text = savedPhone.toString();
    }
    isEmailValid = RegexStrings.emailRegex.hasMatch(emailController.text);
  }

  @override
  void onClose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    dateController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
