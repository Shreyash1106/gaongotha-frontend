import 'dart:async';
import 'package:get/get.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/handle_dio_exception.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../forget_password_repo.dart';

class ForgetPasswordController extends GetxController {
  final ForgetPasswordRepo _forgetPasswordRepo = ForgetPasswordRepo(
    networkService: getIt<NetworkService>(),
  );

  int secondsRemaining = 30;
  bool canResend = false;
  Timer? _timer;
  String otp = '';

  @override
  void onInit() {
    super.onInit();
    startTimer();
  }

  void startTimer() {
    canResend = false;
    secondsRemaining = 30;
    update();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining > 0) {
        secondsRemaining--;
        update();
      } else {
        canResend = true;
        update();
        _timer?.cancel();
      }
    });
  }

  static const String localStoredOtp = "123456";

  Future<void> resendOtp(String phoneNumber) async {
    if (!canResend) return;
    startTimer();
    ToastServices.success("OTP Resent", "Test OTP is $localStoredOtp");
  }

  Future<bool> sendInitialOtp(String phoneNumber) async {
    startTimer();
    ToastServices.success("OTP Sent", "Test OTP is $localStoredOtp");
    return true;
  }

  Future<String?> verifyPasswordResetOtp(String phoneNumber) async {
    if (otp.length < 6) {
      ToastServices.error("Invalid OTP", "Please enter a 6-digit OTP");
      return null;
    }

    // Verify against local stored OTP without calling backend API
    if (otp == localStoredOtp) {
      ToastServices.success("Success", "OTP Verified Successfully");
      return "local_verified_token";
    } else {
      ToastServices.error("Verification Failed", "Invalid OTP. Please enter $localStoredOtp");
      return null;
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  String maskPhoneNumber(String? phoneNumber) {
    if (phoneNumber == null || phoneNumber.isEmpty || phoneNumber.length < 8) {
      return phoneNumber ?? '';
    }
    String prefix = phoneNumber.substring(0, 2);
    String suffix = phoneNumber.substring(phoneNumber.length - 2);
    return "$prefix******$suffix";
  }
}
