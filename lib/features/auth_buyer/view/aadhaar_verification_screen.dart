import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../utils/dependency_locator.dart' show getIt;
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../controller/auth_buyer_controller.dart';

class AadhaarVerificationScreen extends StatefulWidget {
  const AadhaarVerificationScreen({super.key});

  @override
  State<AadhaarVerificationScreen> createState() =>
      _AadhaarVerificationScreenState();
}

class _AadhaarVerificationScreenState extends State<AadhaarVerificationScreen> {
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
      appBar: AppBar(
        backgroundColor: GoangotaColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: GoangotaColors.text),
          onPressed: () {
            if (AppRouter.canPop()) {
              AppRouter.pop();
            } else {
              AppRouter.go(AppRoutes.contactDetails);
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
                  value: 1.0,
                  backgroundColor: GoangotaColors.chipBg,
                  valueColor: AlwaysStoppedAnimation<Color>(GoangotaColors.primary),
                  minHeight: 6,
                ),
              ),
            ),
            const SizedBox(width: 16),
            const Text(
              'Step 3 of 3',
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
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    const Text(
                      'Aadhaar verification',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: GoangotaColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Link your Aadhaar for KYC compliance',
                      style: TextStyle(
                        fontSize: 14,
                        color: GoangotaColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 36),
                    const Text(
                      'Aadhaar number',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: GoangotaColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: controller.aadhaarController,
                      keyboardType: TextInputType.number,
                      maxLength: 14,
                      decoration: InputDecoration(
                        hintText: 'XXXX XXXX XXXX',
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
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    GestureDetector(
                      onTap: controller.verifyViaDigiLocker,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.bolt,
                            color: GoangotaColors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Verify instantly via DigiLocker / CKYC',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: GoangotaColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Obx(
                () => PrimaryButton(
                  text: 'Continue',
                  isLoading: controller.isVerifyingAadhaar.value,
                  onPressed: controller.verifyAadhaar,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
