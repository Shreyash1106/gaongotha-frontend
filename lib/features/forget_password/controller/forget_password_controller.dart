import 'dart:async';
import 'package:get/get.dart';
import '../../../utils/dependency_locator.dart';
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

  Future<void> resendOtp(String phoneNumber) async {
    if (!canResend) return;

    try {
      final response = await _forgetPasswordRepo.resendOtp(phoneNumber);
      if (response != null) {
        startTimer();
      }
    } catch (e) {
      // Handle error if needed
    }
  }

  Future<String?> verifyPasswordResetOtp(String phoneNumber) async {
    if (otp.length < 6) {
      ToastServices.error("Invalid OTP", "Please enter a 6-digit OTP");
      return null;
    }

    try {
      final response = await _forgetPasswordRepo.verifyPasswordResetOtp(
        phoneNumber,
        otp,
      );
      if (response != null && response is Map && response['success'] == true) {
        ToastServices.success("Success", "OTP Verified Successfully");
        return response['reset_token'];
      } else {
        String msg =
            (response is Map ? response['message'] : null) ??
            "Invalid OTP. Please try again.";
        ToastServices.error("Verification Failed", msg);
        return null;
      }
    } catch (e) {
      ToastServices.error("Error", "Something went wrong: $e");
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
