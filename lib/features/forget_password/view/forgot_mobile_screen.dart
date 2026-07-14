import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../controller/forget_password_controller.dart';

class ForgotMobileScreen extends StatefulWidget {
  const ForgotMobileScreen({super.key});

  @override
  State<ForgotMobileScreen> createState() => _ForgotMobileScreenState();
}

class _ForgotMobileScreenState extends State<ForgotMobileScreen> {
  final TextEditingController _mobileController = TextEditingController();
  final RxBool _isLoading = false.obs;
  final RxString _errorText = ''.obs;

  @override
  void dispose() {
    _mobileController.dispose();
    super.dispose();
  }

  void _sendOtp() async {
    final phone = _mobileController.text.trim();
    if (phone.isEmpty) {
      _errorText.value = 'Please enter your mobile number';
      return;
    }
    if (phone.length < 10) {
      _errorText.value = 'Please enter a valid 10-digit mobile number';
      return;
    }
    _errorText.value = '';
    _isLoading.value = true;

    final controller = Get.isRegistered<ForgetPasswordController>()
        ? Get.find<ForgetPasswordController>()
        : Get.put(ForgetPasswordController());

    await controller.sendInitialOtp(phone);
    _isLoading.value = false;

    AppRouter.push(
      AppRoutes.forgetPasswordSendOtp,
      extra: {'otpPhone': phone},
    );
  }

  @override
  Widget build(BuildContext context) {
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
              AppRouter.go(AppRoutes.buyerSignIn);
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
                'Forgot Password',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: GoangotaColors.text,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Enter your registered mobile number to receive a verification code (OTP).',
                style: TextStyle(
                  fontSize: 14,
                  color: GoangotaColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 36),
              const Text(
                'Registered mobile number',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: GoangotaColors.text,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _mobileController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: InputDecoration(
                  counterText: '',
                  hintText: '98765 43210',
                  prefixText: '+91  ',
                  prefixStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: GoangotaColors.text,
                  ),
                  filled: true,
                  fillColor: GoangotaColors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: GoangotaColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: GoangotaColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: GoangotaColors.primary,
                      width: 1.5,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Obx(
                () => _errorText.value.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Text(
                          _errorText.value,
                          style: const TextStyle(
                            color: GoangotaColors.redSoftText,
                            fontSize: 13,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(height: 12),
              Obx(
                () => PrimaryButton(
                  text: 'Send OTP',
                  isLoading: _isLoading.value,
                  onPressed: _sendOtp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
