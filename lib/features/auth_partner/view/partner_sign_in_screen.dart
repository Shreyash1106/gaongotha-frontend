import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../utils/dependency_locator.dart' show getIt;
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../controller/auth_partner_controller.dart';

class PartnerSignInScreen extends StatefulWidget {
  const PartnerSignInScreen({super.key});

  @override
  State<PartnerSignInScreen> createState() => _PartnerSignInScreenState();
}

class _PartnerSignInScreenState extends State<PartnerSignInScreen> {
  late final AuthPartnerController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(getIt<AuthPartnerController>());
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
              const SizedBox(height: 16),
              const Text(
                'Partner sign in',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: GoangotaColors.text,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'For farmer partners & execution agencies',
                style: TextStyle(
                  fontSize: 14,
                  color: GoangotaColors.textSecondary,
                ),
              ),
              const SizedBox(height: 28),
              Obx(() {
                final isFpc = controller.isFpcTabSelected.value;
                return Container(
                  height: 46,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: GoangotaColors.chipBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => controller.selectTab(false),
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: !isFpc ? GoangotaColors.white : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: !isFpc
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.06),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Text(
                              'Farmer partner',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: !isFpc ? FontWeight.w700 : FontWeight.w500,
                                color: !isFpc ? GoangotaColors.text : GoangotaColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => controller.selectTab(true),
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isFpc ? GoangotaColors.white : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: isFpc
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.06),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Text(
                              'FPC',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: isFpc ? FontWeight.w700 : FontWeight.w500,
                                color: isFpc ? GoangotaColors.text : GoangotaColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 32),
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
                controller: controller.signInMobileController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  hintText: '+91 90000 00000',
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
                  controller: controller.signInPasswordController,
                  obscureText: controller.obscurePassword.value,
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
                  text: 'Sign In',
                  isLoading: controller.isLoadingSignIn.value,
                  onPressed: controller.signIn,
                ),
              ),
              const SizedBox(height: 32),
              Center(
                child: GestureDetector(
                  onTap: () {
                    AppRouter.go(AppRoutes.joinAsPartner);
                  },
                  child: RichText(
                    text: const TextSpan(
                      text: 'New partner? ',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: GoangotaColors.textSecondary,
                        fontFamily: 'Figtree',
                      ),
                      children: [
                        TextSpan(
                          text: 'Join as Farmer Partner or FPC',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: GoangotaColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: GestureDetector(
                  onTap: () {
                    AppRouter.go(AppRoutes.buyerSignIn);
                  },
                  child: const Text(
                    'Back to Buyer Sign in',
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
