import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../controller/forget_password_controller.dart';

class ForgetPasswordSendOtpScreen extends StatefulWidget {
  final Map<String, dynamic>? data;
  const ForgetPasswordSendOtpScreen({super.key, this.data});

  @override
  State<ForgetPasswordSendOtpScreen> createState() =>
      _ForgetPasswordSendOtpScreenState();
}

class _ForgetPasswordSendOtpScreenState
    extends State<ForgetPasswordSendOtpScreen> {
  late final ForgetPasswordController controller;
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  final RxBool _isVerifying = false.obs;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<ForgetPasswordController>()
        ? Get.find<ForgetPasswordController>()
        : Get.put(ForgetPasswordController());
  }

  @override
  void dispose() {
    for (var c in _otpControllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _onDigitChanged(int index, String value) {
    if (value.isNotEmpty) {
      if (index < 5) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    controller.otp = _otpControllers.map((c) => c.text).join();
  }

  Future<void> _verifyOtp(String rawPhone) async {
    _isVerifying.value = true;
    final token = await controller.verifyPasswordResetOtp(rawPhone);
    _isVerifying.value = false;
    if (token != null) {
      AppRouter.push(
        AuthRoutes.changePassword,
        extra: {'token': token, 'phone': rawPhone},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    String rawPhone = widget.data?['otpPhone']?.toString() ?? '--';
    String maskedPhone = controller.maskPhoneNumber(rawPhone);

    return Scaffold(
      backgroundColor: GoangotaColors.white,
      appBar: AppBar(
        backgroundColor: GoangotaColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: GoangotaColors.text),
          onPressed: () {
            if (AppRouter.canPop()) {
              AppRouter.pop();
            } else {
              AppRouter.go(AppRoutes.forgetPassword);
            }
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              const Text(
                'Verify OTP',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: GoangotaColors.text,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "We've sent a 6-digit OTP to $maskedPhone",
                style: const TextStyle(
                  fontSize: 14,
                  color: GoangotaColors.textSecondary,
                ),
              ),
              const SizedBox(height: 36),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (index) {
                  return Flexible(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 48),
                      height: 54,
                      margin: EdgeInsets.only(right: index == 5 ? 0 : 6),
                      child: TextField(
                        controller: _otpControllers[index],
                        focusNode: _focusNodes[index],
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        maxLength: 1,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: GoangotaColors.text,
                        ),
                        onChanged: (val) => _onDigitChanged(index, val),
                        decoration: InputDecoration(
                          counterText: '',
                          filled: true,
                          fillColor: GoangotaColors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: GoangotaColors.border,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: GoangotaColors.border,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: GoangotaColors.primary,
                              width: 1.5,
                            ),
                          ),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 32),
              Obx(
                () => PrimaryButton(
                  text: 'Verify OTP',
                  isLoading: _isVerifying.value,
                  onPressed: () => _verifyOtp(rawPhone),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: GetBuilder<ForgetPasswordController>(
                  builder: (ctrl) {
                    return ctrl.canResend
                        ? GestureDetector(
                            onTap: () => ctrl.resendOtp(rawPhone),
                            child: const Text(
                              'Resend OTP',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: GoangotaColors.primary,
                              ),
                            ),
                          )
                        : Text(
                            'Resend OTP in 00:${ctrl.secondsRemaining.toString().padLeft(2, '0')}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: GoangotaColors.textSecondary,
                            ),
                          );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
