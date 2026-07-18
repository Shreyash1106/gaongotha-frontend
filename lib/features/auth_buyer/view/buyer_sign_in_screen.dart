import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../utils/dependency_locator.dart' show getIt;
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../controller/auth_buyer_controller.dart';

class BuyerSignInScreen extends StatefulWidget {
  const BuyerSignInScreen({super.key});

  @override
  State<BuyerSignInScreen> createState() => _BuyerSignInScreenState();
}

class _BuyerSignInScreenState extends State<BuyerSignInScreen> {
  late final AuthBuyerController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(getIt<AuthBuyerController>());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GoangotaColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              const Text(
                'Welcome back',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: GoangotaColors.text,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Sign in to your Goangota account',
                style: TextStyle(
                  fontSize: 14,
                  color: GoangotaColors.textSecondary,
                ),
              ),
              const SizedBox(height: 36),
              const Text(
                'Email or phone',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: GoangotaColors.text,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: controller.emailOrPhoneController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  hintText: 'arjun@email.com',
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
                    borderSide: const BorderSide(color: GoangotaColors.primary, width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Password',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: GoangotaColors.text,
                ),
              ),
              const SizedBox(height: 6),
              Obx(
                () => TextField(
                  controller: controller.passwordController,
                  obscureText: controller.obscurePassword.value,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => controller.signIn(),
                  decoration: InputDecoration(
                    hintText: '••••••••',
                    filled: true,
                    fillColor: GoangotaColors.white,
                    suffixIcon: IconButton(
                      icon: Icon(
                        controller.obscurePassword.value
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: GoangotaColors.textTertiary,
                      ),
                      onPressed: controller.togglePasswordVisibility,
                    ),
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
                      borderSide: const BorderSide(color: GoangotaColors.primary, width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () {
                    AppRouter.push(AppRoutes.forgetPassword);
                  },
                  child: const Text(
                    'Forgot password?',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: GoangotaColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Obx(
                () => controller.signInError.value.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Text(
                          controller.signInError.value,
                          style: const TextStyle(
                            color: GoangotaColors.redSoftText,
                            fontSize: 13,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              Obx(
                () => PrimaryButton(
                  text: 'Sign in',
                  isLoading: controller.isLoadingSignIn.value,
                  onPressed: controller.signIn,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: controller.signInWithBiometrics,
                  icon: const Icon(Icons.fingerprint, size: 20, color: GoangotaColors.text),
                  label: const Text(
                    'Sign in with biometrics',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: GoangotaColors.text,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: GoangotaColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Don't have an account? ",
                    style: TextStyle(
                      fontSize: 13.5,
                      color: GoangotaColors.textSecondary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      AppRouter.go(AppRoutes.personalDetails);
                    },
                    child: const Text(
                      'Sign up',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: GoangotaColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Center(
                child: GestureDetector(
                  onTap: () {
                    AppRouter.go(AppRoutes.partnerSignIn);
                  },
                  child: const Text(
                    'Are you a Partner or FPC? Partner Sign in',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: GoangotaColors.textSecondary,
                      decoration: TextDecoration.underline,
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
