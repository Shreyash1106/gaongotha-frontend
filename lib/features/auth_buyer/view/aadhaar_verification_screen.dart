import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
                      maxLength: 12,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(12),
                      ],
                      decoration: InputDecoration(
                        hintText: '12-digit Aadhaar number',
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
                    const SizedBox(height: 28),
                    const Text(
                      'Upload Aadhaar Card / Photo',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: GoangotaColors.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Obx(() {
                      final path = controller.aadhaarPhotoPath.value;
                      final name = controller.aadhaarPhotoName.value;
                      return GestureDetector(
                        onTap: controller.pickAadhaarPhoto,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          decoration: BoxDecoration(
                            color: GoangotaColors.chipBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: path.isNotEmpty ? GoangotaColors.primary : GoangotaColors.border,
                              style: path.isNotEmpty ? BorderStyle.solid : BorderStyle.none,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: path.isNotEmpty ? GoangotaColors.primary.withOpacity(0.1) : GoangotaColors.white,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  path.isNotEmpty ? Icons.check_circle : Icons.cloud_upload_outlined,
                                  color: path.isNotEmpty ? GoangotaColors.primary : GoangotaColors.textSecondary,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      path.isNotEmpty ? (name.isNotEmpty ? name : 'Aadhaar Photo Selected') : 'Upload Aadhaar Document',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: path.isNotEmpty ? FontWeight.w600 : FontWeight.w500,
                                        color: path.isNotEmpty ? GoangotaColors.text : GoangotaColors.textSecondary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      path.isNotEmpty ? 'Click to change photo' : 'Supported formats: PNG, JPG (Max 5MB)',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: path.isNotEmpty ? GoangotaColors.primary : GoangotaColors.textSecondary.withOpacity(0.8),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (path.isNotEmpty)
                                IconButton(
                                  icon: const Icon(Icons.close, color: GoangotaColors.textSecondary, size: 20),
                                  onPressed: () {
                                    controller.aadhaarPhotoPath.value = '';
                                    controller.aadhaarPhotoName.value = '';
                                  },
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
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
