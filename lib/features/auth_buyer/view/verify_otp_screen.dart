import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../utils/dependency_locator.dart' show getIt;
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../controller/auth_buyer_controller.dart';

class VerifyOtpScreen extends StatefulWidget {
  const VerifyOtpScreen({super.key});

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  late final AuthBuyerController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(getIt<AuthBuyerController>());
    controller.startOtpTimer();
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
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.all(Radius.circular(4)),
                child: LinearProgressIndicator(
                  value: 0.25,
                  backgroundColor: GoangotaColors.chipBg,
                  valueColor: AlwaysStoppedAnimation<Color>(GoangotaColors.primary),
                  minHeight: 6,
                ),
              ),
            ),
            const SizedBox(width: 16),
            const Text(
              'Step 1 of 4',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: GoangotaColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Padding(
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
              const Text(
                "We've sent a 6-digit OTP to +91 98765 43210",
                style: TextStyle(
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
                        controller: controller.otpControllers[index],
                        focusNode: controller.otpFocusNodes[index],
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        maxLength: 1,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: GoangotaColors.text,
                        ),
                        onChanged: (val) => controller.onOtpDigitChanged(index, val),
                        decoration: InputDecoration(
                          counterText: '',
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
                  isLoading: controller.isVerifyingOtp.value,
                  onPressed: controller.verifyOtp,
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Obx(
                  () => controller.timerSeconds.value > 0
                      ? Text(
                          'Resend OTP in 00:${controller.timerSeconds.value.toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: GoangotaColors.textSecondary,
                          ),
                        )
                      : GestureDetector(
                          onTap: controller.resendOtp,
                          child: const Text(
                            'Resend OTP',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: GoangotaColors.primary,
                            ),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
