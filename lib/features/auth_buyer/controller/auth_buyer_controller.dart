import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../../../utils/networks/handle_dio_exception.dart';
import '../../../../utils/networks/toast_services/toast_services.dart';
import '../repo/auth_buyer_repo.dart';

class AuthBuyerController extends GetxController {
  final AuthBuyerRepo _repo;
  AuthBuyerController({required AuthBuyerRepo repo}) : _repo = repo;

  // Sign In state
  final emailOrPhoneController = TextEditingController();
  final passwordController = TextEditingController();
  final RxBool obscurePassword = true.obs;
  final RxBool isLoadingSignIn = false.obs;
  final RxString signInError = ''.obs;

  // Verify OTP state
  final List<TextEditingController> otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> otpFocusNodes = List.generate(6, (_) => FocusNode());
  final RxInt timerSeconds = 30.obs;
  final RxBool isVerifyingOtp = false.obs;
  Timer? _countdownTimer;

  // Personal Details state (Step 2 of 4)
  // Personal Details state (Step 2 of 4)
  final fullNameController = TextEditingController(text: 'diraj Shah');
  final dobController = TextEditingController(text: '1990-05-15');
  final RxString selectedGender = 'Male'.obs; // Male, Female, Other
  final RxBool isSubmittingPersonal = false.obs;

  // Contact Details state (Step 3 of 4)
  final mobileController = TextEditingController(text: '9120056700');
  final contactEmailController =
      TextEditingController(text: 'dhiraj@example.com');
  final signupPasswordController = TextEditingController(text: '12345678');
  final occupationController = TextEditingController(text: 'Trader');
  final RxString selectedCity = 'Chennai'.obs;
  final RxBool isSubmittingContact = false.obs;

  // Aadhaar Verification state (Step 4 of 4)
  final aadhaarController = TextEditingController(text: '123086789012');
  final panController = TextEditingController(text: 'ABCPE1234F');
  final RxBool isVerifyingAadhaar = false.obs;

  @override
  void onClose() {
    emailOrPhoneController.dispose();
    passwordController.dispose();
    for (var c in otpControllers) {
      c.dispose();
    }
    for (var f in otpFocusNodes) {
      f.dispose();
    }
    fullNameController.dispose();
    dobController.dispose();
    mobileController.dispose();
    contactEmailController.dispose();
    signupPasswordController.dispose();
    occupationController.dispose();
    aadhaarController.dispose();
    panController.dispose();
    _countdownTimer?.cancel();
    super.onClose();
  }

  void togglePasswordVisibility() => obscurePassword.toggle();

  Future<void> signIn() async {
    final emailPhone = emailOrPhoneController.text.trim();
    final pass = passwordController.text;
    if (emailPhone.isEmpty || pass.isEmpty) {
      signInError.value = 'Please enter both email/phone and password';
      return;
    }
    signInError.value = '';
    isLoadingSignIn.value = true;
    try {
      await _repo.signIn(emailOrPhone: emailPhone, password: pass);
      isLoadingSignIn.value = false;
      ToastServices.success("Success", "Login Successfully");
      AppRouter.go(AppRoutes.home);
    } catch (e) {
      isLoadingSignIn.value = false;
      String errorMessage = DioExceptionHandler.instance.getErrorMessage(e);
      signInError.value = errorMessage.replaceAll('Exception: ', '');
      ToastServices.error("Login Failed", signInError.value);
    }
  }

  Future<void> signInWithBiometrics() async {
    isLoadingSignIn.value = true;
    await Future.delayed(const Duration(milliseconds: 600));
    isLoadingSignIn.value = false;
    AppRouter.go(AppRoutes.home);
  }

  void startOtpTimer() {
    _countdownTimer?.cancel();
    timerSeconds.value = 30;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (timerSeconds.value > 0) {
        timerSeconds.value--;
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> resendOtp() async {
    startOtpTimer();
    await _repo.sendOtp(phone: mobileController.text);
  }

  void onOtpDigitChanged(int index, String value) {
    if (value.isNotEmpty && index < 5) {
      otpFocusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      otpFocusNodes[index - 1].requestFocus();
    }
  }

  Future<void> verifyOtp() async {
    final otp = otpControllers.map((c) => c.text).join();
    if (otp.length < 6) return;
    isVerifyingOtp.value = true;
    final success = await _repo.verifyOtp(phone: mobileController.text, otp: otp);
    isVerifyingOtp.value = false;
    if (success) {
      AppRouter.go(AppRoutes.personalDetails);
    }
  }

  Future<void> submitPersonalDetails() async {
    if (fullNameController.text.trim().isEmpty || dobController.text.trim().isEmpty) return;
    isSubmittingPersonal.value = true;
    await _repo.submitPersonalDetails(
      fullName: fullNameController.text.trim(),
      dob: dobController.text.trim(),
      gender: selectedGender.value,
    );
    isSubmittingPersonal.value = false;
    AppRouter.go(AppRoutes.contactDetails);
  }

  Future<void> submitContactDetails() async {
    if (mobileController.text.trim().isEmpty || contactEmailController.text.trim().isEmpty) return;
    isSubmittingContact.value = true;
    await _repo.submitContactDetails(
      mobile: mobileController.text.trim(),
      email: contactEmailController.text.trim(),
      city: selectedCity.value,
    );
    isSubmittingContact.value = false;
    AppRouter.go(AppRoutes.aadhaarVerification);
  }

  Future<void> verifyAadhaar() async {
    final aadhaar = aadhaarController.text.trim();
    isVerifyingAadhaar.value = true;
    try {
      await _repo.verifyAadhaar(
        aadhaarNumber: aadhaar,
        fullName: fullNameController.text.trim(),
        dob: dobController.text.trim(),
        gender: selectedGender.value,
        mobile: mobileController.text.trim(),
        email: contactEmailController.text.trim(),
        password: signupPasswordController.text.isNotEmpty
            ? signupPasswordController.text
            : (passwordController.text.isNotEmpty
                ? passwordController.text
                : "12345678"),
        occupation: occupationController.text.trim(),
        panNumber: panController.text.trim(),
      );
      isVerifyingAadhaar.value = false;
      ToastServices.success("Success", "Account created successfully");
      AppRouter.go(AppRoutes.home);
    } catch (e) {
      isVerifyingAadhaar.value = false;
      String errorMessage = DioExceptionHandler.instance.getErrorMessage(e);
      ToastServices.error(
          "Signup Failed", errorMessage.replaceAll('Exception: ', ''));
    }
  }

  Future<void> verifyViaDigiLocker() async {
    isVerifyingAadhaar.value = true;
    await Future.delayed(const Duration(milliseconds: 700));
    isVerifyingAadhaar.value = false;
    AppRouter.go(AppRoutes.home);
  }
}
