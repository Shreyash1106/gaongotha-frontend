import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/constants/regex_strings.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/networks/handle_dio_exception.dart';
import '../../../utils/service/app_state_service.dart';
import '../model/login_input_data.dart';
import '../repo/authorization_repo.dart';

class SigninController extends GetxController {
  /// Keys to update UI components
  final String emailWidgetKey = 'emailWidgetKey';
  final String passwordWidgetKey = 'passWidgetKey';
  final String loginBtnWidgetKey = 'loginBtnWidgetKey';
  final String passEyeWidgetKey = 'passEyeWidgetKey';

  final String newPasswordVisibilityKey = 'newPasswordVisibility';
  final String confirmPasswordVisibilityKey = 'confirmPasswordVisibility';

  final AuthRepository _authRepository = AuthRepositoryImpl();
  final ScrollController scrollController = ScrollController();
  final LoginInputData _loginInput = LoginInputData();

  final TextEditingController emailTextEditingController =
      TextEditingController();
  final TextEditingController passwordTextEditingController =
      TextEditingController();
  final TextEditingController passwordUpdateEditingController =
      TextEditingController();

  final emailFormKey = GlobalKey<FormState>();
  final passFormKey = GlobalKey<FormState>();

  bool _isObscuredPassword = true;
  bool _isLoginButtonEnabled = false;
  String? _accessToken;
  bool isLoading = false;

  /// Getters
  bool get isObscuredPassword => _isObscuredPassword;

  bool get isLoginButtonEnabled => _isLoginButtonEnabled;

  String? get accessToken => _accessToken;

  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final TextEditingController forgetUsernameEmailController =
      TextEditingController();

  bool _isNewPasswordObscured = true;
  bool _isConfirmPasswordObscured = true;

  bool get isNewPasswordObscured => _isNewPasswordObscured;

  bool get isConfirmPasswordObscured => _isConfirmPasswordObscured;

  bool _isForgetButtonEnabled = false;

  bool get isForgetButtonEnabled => _isForgetButtonEnabled;

  void toggleNewPasswordVisibility() {
    _isNewPasswordObscured = !_isNewPasswordObscured;
    update([newPasswordVisibilityKey]);
  }

  void toggleConfirmPasswordVisibility() {
    _isConfirmPasswordObscured = !_isConfirmPasswordObscured;
    update([confirmPasswordVisibilityKey]);
  }

  void validateForgetBtn() {
    bool isValid = isValidEmail(emailTextEditingController.text.trim());
    if (_isForgetButtonEnabled != isValid) {
      _isForgetButtonEnabled = isValid;
      update([loginBtnWidgetKey]);
    }
  }

  @override
  void onInit() {
    validateLoginBtn();
    _loadSavedCredentials();
    super.onInit();
  }

  void _loadSavedCredentials() {
    rememberMe = GetStorage().read(LocalStorageKeyStrings.rememberMe) ?? false;
    if (rememberMe) {
      emailTextEditingController.text =
          GetStorage().read(LocalStorageKeyStrings.savedEmail) ?? '';
      passwordTextEditingController.text =
          GetStorage().read(LocalStorageKeyStrings.savedPassword) ?? '';
      validateLoginBtn();
    }
    update();
  }

  /// Validate email format
  bool isValidEmail(String email) {
    return email.trim().isNotEmpty && RegexStrings.emailRegex.hasMatch(email);
  }

  /// Validate password length
  bool isValidPassword(String password) {
    return password.trim().isNotEmpty && password.length >= 6;
  }

  /// Validate login button state and update UI
  void validateLoginBtn() {
    bool isValid =
        isValidEmail(emailTextEditingController.text) &&
        isValidPassword(passwordTextEditingController.text);

    if (_isLoginButtonEnabled != isValid) {
      _isLoginButtonEnabled = isValid;
      update([loginBtnWidgetKey]);
    }
  }

  /// Toggle password visibility
  void updateObscurePassword() {
    _isObscuredPassword = !_isObscuredPassword;
    update([passEyeWidgetKey, passwordWidgetKey]);
  }

  final NetworkService service = getIt<NetworkService>();

  /// Handle API Login Request
  Future<void> userLogin() async {
    final context = LocalStorageKeyStrings.appNavKey.currentContext;
    if (context == null) {
      ToastServices.error(
        "Error",
        "Unable to access application context. Please try again.",
      );
      return;
    }

    FocusScope.of(context).unfocus();

    if (!isValidEmail(emailTextEditingController.text.trim())) {
      ToastServices.error(
        "Invalid Email",
        "Please enter a valid email address.",
      );
      return;
    }

    if (!isValidPassword(passwordTextEditingController.text.trim())) {
      ToastServices.error(
        "Invalid Password",
        "Password must be at least 6 characters long.",
      );
      return;
    }

    if (!isLoginButtonEnabled) {
      ToastServices.error(
        "Validation Error",
        "Please fill in all required fields correctly.",
      );
      return;
    }

    _loginInput.userEmail = emailTextEditingController.text.trim();
    _loginInput.userPassword = passwordTextEditingController.text.trim();

    isLoading = true;
    update();

    try {
      final loginResponse = await _authRepository.loginRequest(_loginInput.toJson());

      if (loginResponse != null) {
        final data = loginResponse['data'] ?? loginResponse;
        final token = data['accessToken'] ?? data['access_token'];
        final refreshToken = data['refreshToken'] ?? data['refresh_token'];
        final userMap = data['user'] ?? loginResponse['user'] ?? {};

        if (token != null) {
          _accessToken = token;
          GetStorage().remove('role_id');
          GetStorage().remove(LocalStorageKeyStrings.roleId);
          GetStorage().remove('role_name');
          GetStorage().remove('userType');
          GetStorage().remove(LocalStorageKeyStrings.userType);
          GetStorage().remove('fpc_id');

          GetStorage().write(
            LocalStorageKeyStrings.accessToken,
            "Bearer $_accessToken",
          );
          GetStorage().write(
            'access_token',
            _accessToken,
          );
          if (refreshToken != null) {
            GetStorage().write(
              LocalStorageKeyStrings.refreshToken,
              refreshToken,
            );
            GetStorage().write(
              'refresh_token',
              refreshToken,
            );
          }
          if (rememberMe) {
            GetStorage().write(LocalStorageKeyStrings.rememberMe, true);
            GetStorage().write(
              LocalStorageKeyStrings.savedEmail,
              emailTextEditingController.text.trim(),
            );
            GetStorage().write(
              LocalStorageKeyStrings.savedPassword,
              passwordTextEditingController.text.trim(),
            );
          } else {
            GetStorage().write(LocalStorageKeyStrings.rememberMe, false);
            GetStorage().remove(LocalStorageKeyStrings.savedEmail);
            GetStorage().remove(LocalStorageKeyStrings.savedPassword);
          }

          GetStorage().write(LocalStorageKeyStrings.isLogin, true);

          service.updateAuthToken(accessToken ?? '');
          await AppStateService.to().fetchFromLocalStorage();
          ToastServices.success("Success", "Login Successfully");
          emailTextEditingController.clear();
          passwordTextEditingController.clear();

          if (userMap['id'] != null) {
            String userId = userMap['id'].toString();
            GetStorage().write(LocalStorageKeyStrings.loggedInUserId, userId);
            GetStorage().write('user_id', userId);
            GetStorage().write('id', userId);
          }

          final roleIdVal = (userMap['role_id'] ?? data['role_id'] ?? '').toString();
          final roleNameVal = (userMap['role_name'] ?? data['role_name'] ?? '').toString();
          if (roleIdVal.isNotEmpty) {
            GetStorage().write('role_id', roleIdVal);
            GetStorage().write(LocalStorageKeyStrings.roleId, roleIdVal);
          }
          if (roleNameVal.isNotEmpty || roleIdVal.isNotEmpty) {
            final roleLower = roleNameVal.toLowerCase();
            GetStorage().write('role_name', roleNameVal);
            final isFpcRole = roleLower == 'fpc' || roleIdVal == '7bbdd707-8b38-45cf-bf9e-4742a92e30f1';
            final isFarmerRole = roleLower == 'farmer' || roleLower == 'farmer_partner' || roleIdVal == '3a3e8b9d-a6c7-47ee-922d-9a28268fcc6d' || roleIdVal == '1edb172b-5248-4720-b60c-d39c74ec3b56';
            final isAdminRole = roleLower == 'admin' || roleLower == 'super_admin' || roleLower == 'superadmin' || roleIdVal == '52b976a1-9833-4bfb-8f0b-d4a79a09d494';
            final userTypeStr = isAdminRole ? 'admin' : (isFpcRole ? 'fpc' : (isFarmerRole ? 'farmer' : 'buyer'));
            GetStorage().write('userType', userTypeStr);
            GetStorage().write(LocalStorageKeyStrings.userType, userTypeStr);
          }

          final firstName = userMap['first_name'] ?? userMap['firstName'] ?? '';
          final lastName = userMap['last_name'] ?? userMap['lastName'] ?? '';
          final fullName = "$firstName $lastName".trim();
          if (fullName.isNotEmpty) {
            GetStorage().write('user_name', fullName);
          } else if (userMap['name'] != null) {
            GetStorage().write('user_name', userMap['name'].toString());
          }
          if (userMap['email'] != null) {
            GetStorage().write('user_email', userMap['email'].toString());
          }
          if (userMap['phone'] != null || int.tryParse(emailTextEditingController.text.trim()) != null) {
            String phoneNo = (userMap['phone'] ?? emailTextEditingController.text.trim()).toString();
            GetStorage().write(LocalStorageKeyStrings.phoneNo, phoneNo);
            GetStorage().write('user_phone', phoneNo);
          }

          final navContext = LocalStorageKeyStrings.appNavKey.currentContext;
          final String storedClientId = GetStorage().read(LocalStorageKeyStrings.signUpClientId) ?? "38ba8938-a9fc-4659-a606-d3c5a069ea86";
          await AppStateService.to().initializeAppData(storedClientId);
          isLoading = false;
          update();
          navContext?.go(AppRoutes.getRoleBasedHomeRoute());
          return;
        }
      }
      
      isLoading = false;
      update();
      ToastServices.error(
        "Login Failed",
        loginResponse?['message'] ?? "Please enter valid email/phone or password.",
      );
    } catch (e) {
      isLoading = false;
      update();

      String errorMessage = "Please enter valid email or password.";
      final errorStr = e.toString().toLowerCase();

      if (errorStr.contains("network") ||
          errorStr.contains("connection") ||
          errorStr.contains("timeout") ||
          errorStr.contains("socket")) {
        errorMessage =
            "Network error. Please check your internet connection and try again.";
      }

      ToastServices.error("Login Failed", errorMessage);
    }
  }

  Future<T?> _handleApiRequest<T>(Future<T> Function() apiCall) async {
    try {
      final result = await apiCall();
      return result;
    } catch (e) {
      if (e is DioException) {
        DioExceptionHandler.instance.handle(e);
      } else {
        ToastServices.error("Error", e.toString());
      }
      return null;
    }
  }

  bool rememberMe = false;

  void toggleRememberMe(bool? value) {
    rememberMe = value ?? false;
    update();
  }

  Future<dynamic> resetPasswordSendOtp() async {
    String email = emailTextEditingController.text.trim();
    return await _handleApiRequest(() async {
      return await _authRepository.resetPasswordSendOtp(email);
    });
  }

  @override
  void onClose() {
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    emailTextEditingController.dispose();
    passwordTextEditingController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}
