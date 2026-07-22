import 'dart:async';
import 'package:mw_clothing_app/features/phone_no_login/repo/send_otp_repo.dart';
import 'package:mw_clothing_app/features/phone_no_login/repo/verify_otp_repo.dart';
import 'package:mw_clothing_app/utils/constants/local_storage_key_strings.dart';
import 'package:mw_clothing_app/utils/dependency_locator.dart';
import 'package:mw_clothing_app/utils/navigation/app_routes.dart';
import 'package:mw_clothing_app/utils/service/app_state_service.dart';
import 'package:mw_clothing_app/utils/networks/toast_services/toast_services.dart';
// import 'package:mw_clothing_app/utils/misc/logger_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/networks/handle_dio_exception.dart';
import '../../../utils/networks/network_service.dart';
 
class OtpController extends GetxController {
  final VerifyOtpRepo _repo;
  final SendOtpRepo _sendOtpRepo;
 
  OtpController({VerifyOtpRepo? repo, SendOtpRepo? sendOtpRepo})
    : _repo = repo ?? getIt<VerifyOtpRepo>(),
      _sendOtpRepo = sendOtpRepo ?? getIt<SendOtpRepo>();
 
  final formKey = GlobalKey<FormState>();
  final otp1Controller = TextEditingController(text: '\u200b');
  final otp2Controller = TextEditingController(text: '\u200b');
  final otp3Controller = TextEditingController(text: '\u200b');
  final otp4Controller = TextEditingController(text: '\u200b');
  final otp5Controller = TextEditingController(text: '\u200b');
  final otp6Controller = TextEditingController(text: '\u200b');
 
  bool isLoading = false;
  Timer? _timer;
  int secondsRemaining = 30;
  bool canResendOtp = false;
  String? errorText;
 
  @override
  void onInit() {
    super.onInit();
    startTimer();
  }
 
  void startTimer() {
    canResendOtp = false;
    secondsRemaining = 30;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining > 0) {
        secondsRemaining--;
        update();
      } else {
        canResendOtp = true;
        _timer?.cancel();
        update();
      }
    });
  }
 
  @override
  void onClose() {
    otp1Controller.dispose();
    otp2Controller.dispose();
    otp3Controller.dispose();
    otp4Controller.dispose();
    otp5Controller.dispose();
    otp6Controller.dispose();
    _timer?.cancel();
    super.onClose();
  }
 
  String get fullOtp {
    String clean(String val) => val.replaceAll('\u200b', '');
    return clean(otp1Controller.text) +
        clean(otp2Controller.text) +
        clean(otp3Controller.text) +
        clean(otp4Controller.text) +
        clean(otp5Controller.text) +
        clean(otp6Controller.text);
  }
 
  void onOtpChanged() {
    if (errorText != null) {
      errorText = null;
      update();
    }
  }
 
  void clearOtp() {
    otp1Controller.text = '\u200b';
    otp2Controller.text = '\u200b';
    otp3Controller.text = '\u200b';
    otp4Controller.text = '\u200b';
    otp5Controller.text = '\u200b';
    otp6Controller.text = '\u200b';
    errorText = null;
    update();
  }
 
  Future<bool> verifyOtp(String phoneNumber, BuildContext context) async {
    errorText = null;
    if (fullOtp.length != 6) {
      errorText = 'Please enter valid 6-digit OTP';
      ToastServices.error('Error', 'Please enter valid 6-digit OTP');
      update();
      return false;
    }
 
    isLoading = true;
    update();
    try {
      final response = await _repo.verifyOtp(phoneNumber, fullOtp);
      if (response != null) {
        final tokenResponse = response['tokenResponse'] ?? response;
        final accessToken = tokenResponse['access_token'];
        if (accessToken != null) {
          GetStorage().write(
            LocalStorageKeyStrings.accessToken,
            "Bearer $accessToken",
          );

          GetStorage().write(
            'access_token',
            accessToken,
          );

          GetStorage().write(
            LocalStorageKeyStrings.refreshToken,
            tokenResponse['refresh_token'],
          );

          GetStorage().write(
            'refresh_token',
            tokenResponse['refresh_token'],
          );

          GetStorage().write(
            LocalStorageKeyStrings.publicToken,
            tokenResponse['public_token'],
          );

          GetStorage().write(
            'publicToken',
            tokenResponse['public_token'],
          );

          GetStorage().write(
            'public_token',
            tokenResponse['public_token'],
          );

          final user = tokenResponse['user'];
          if (user != null) {
            if (user['id'] != null) {
              GetStorage().write(
                LocalStorageKeyStrings.loggedInUserId,
                user['id'].toString(),
              );
            }
            if (user['phone'] != null) {
              GetStorage().write(
                LocalStorageKeyStrings.phoneNo,
                user['phone'].toString(),
              );
            }
            if (user['type'] != null || user['role_name'] != null || user['role_id'] != null) {
              final roleIdVal = (user['role_id'] ?? '').toString();
              final roleNameVal = (user['role_name'] ?? user['type'] ?? '').toString();
              if (roleIdVal.isNotEmpty) {
                GetStorage().write('role_id', roleIdVal);
                GetStorage().write(LocalStorageKeyStrings.roleId, roleIdVal);
              }
              if (roleNameVal.isNotEmpty || roleIdVal.isNotEmpty) {
                final roleLower = roleNameVal.toLowerCase();
                GetStorage().write('role_name', roleNameVal);
                final isAdminRole = roleLower == 'admin' || roleLower == 'super_admin' || roleLower == 'superadmin' || roleIdVal == '52b976a1-9833-4bfb-8f0b-d4a79a09d494';
                final isFpcRole = roleLower == 'fpc' || roleIdVal == '7bbdd707-8b38-45cf-bf9e-4742a92e30f1';
                final isFarmerRole = roleLower == 'farmer' || roleLower == 'farmer_partner' || roleIdVal == '3a3e8b9d-a6c7-47ee-922d-9a28268fcc6d' || roleIdVal == '1edb172b-5248-4720-b60c-d39c74ec3b56';
                final userTypeStr = isAdminRole ? 'admin' : (isFpcRole ? 'fpc' : (isFarmerRole ? 'farmer' : 'buyer'));
                GetStorage().write('userType', userTypeStr);
                GetStorage().write(LocalStorageKeyStrings.userType, userTypeStr);
              }
            }
          }

          GetStorage().write(LocalStorageKeyStrings.isLogin, true);
          
          getIt<NetworkService>().updateAuthToken(accessToken);
          await AppStateService.to().fetchFromLocalStorage();
          
          ToastServices.success('Success', 'OTP Verified Successfully');
          final String storedClientId = GetStorage().read(LocalStorageKeyStrings.signUpClientId) ?? "38ba8938-a9fc-4659-a606-d3c5a069ea86";
          // try {
          //   await _repo.checkClientExists(phoneNumber, storedClientId);
          // } catch (e) {
          //   LoggerService.error("Error checking client exists: $e");
          // }
          await AppStateService.to().initializeAppData(storedClientId);
          if (context.mounted) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) {
                context.go(AppRoutes.getRoleBasedHomeRoute());
              }
            });
          }
          return true;
        } else {
          ToastServices.error(
            'Error',
            response['message'] ?? 'Invalid OTP. Please try again.',
          );
          return false;
        }
      } else {
        ToastServices.error('Error', 'Invalid OTP. Please try again.');
        return false;
      }
    } catch (e) {
      String errorMessage = DioExceptionHandler.instance.getErrorMessage(e);
      ToastServices.error('Error', errorMessage);
      return false;
    } finally {
      isLoading = false;
      update();
    }
  }
 
  Future<void> resendOtp(String phoneNumber) async {
    if (!canResendOtp) return;
 
    try {
      final response = await _sendOtpRepo.sendOtp(phoneNumber);
      if (response != null && response['success'] == true) {
        startTimer();
      }
    } catch (e) {
      String errorMessage = DioExceptionHandler.instance.getErrorMessage(e);
      ToastServices.error('Error', errorMessage);
    }
  }
}