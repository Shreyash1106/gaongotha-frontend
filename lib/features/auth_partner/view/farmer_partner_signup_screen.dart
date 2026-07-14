import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../utils/dependency_locator.dart' show getIt;
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../controller/auth_partner_controller.dart';

class FarmerPartnerSignupScreen extends StatefulWidget {
  const FarmerPartnerSignupScreen({super.key});

  @override
  State<FarmerPartnerSignupScreen> createState() =>
      _FarmerPartnerSignupScreenState();
}

class _FarmerPartnerSignupScreenState
    extends State<FarmerPartnerSignupScreen> {
  late final AuthPartnerController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(getIt<AuthPartnerController>());
  }

  @override
  Widget build(BuildContext context) {
    final categories = ['Poultry', 'Dairy', 'Paddy', 'Fruits', 'Organic'];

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
              AppRouter.go(AppRoutes.joinAsPartner);
            }
          },
        ),
        title: const Text('Farmer partner signup'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Full name',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: GoangotaColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: controller.fpNameController,
                      decoration: InputDecoration(
                        hintText: 'e.g. Murugan Selvam',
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
                      'Mobile number',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: GoangotaColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: controller.fpMobileController,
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
                      'Email address',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: GoangotaColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: controller.fpEmailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: 'e.g. santosh@example.com',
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
                      'Create password',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: GoangotaColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: controller.fpPasswordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        hintText: 'Enter password',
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
                      'Gender',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: GoangotaColors.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Obx(() {
                      final selectedGender = controller.fpGender.value;
                      final genders = ['male', 'female', 'other'];
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: genders.map((gen) {
                          final isSelected = selectedGender == gen;
                          return GestureDetector(
                            onTap: () => controller.selectFpGender(gen),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? GoangotaColors.primary
                                    : GoangotaColors.chipBg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                gen.capitalizeFirst ?? gen,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? GoangotaColors.white
                                      : GoangotaColors.chipText,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    }),
                    const SizedBox(height: 18),
                    const Text(
                      'Village / location',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: GoangotaColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: controller.fpLocationController,
                      decoration: InputDecoration(
                        hintText: 'e.g. Namakkal, Tamil Nadu',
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
                      'Years of farming experience',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: GoangotaColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: controller.fpExperienceController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'e.g. 14',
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
                      'Primary category',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: GoangotaColors.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Obx(() {
                      final selected = controller.fpSelectedCategory.value;
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: categories.map((cat) {
                          final isSelected = selected == cat;
                          return GestureDetector(
                            onTap: () => controller.selectFpCategory(cat),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? GoangotaColors.primary
                                    : GoangotaColors.chipBg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                cat,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? GoangotaColors.white
                                      : GoangotaColors.chipText,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    }),
                    const SizedBox(height: 18),
                    const Text(
                      'Aadhaar / ID number',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: GoangotaColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: controller.fpAadhaarController,
                      decoration: InputDecoration(
                        hintText: 'XXXX XXXX XXXX',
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
                      'Upload ID proof',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: GoangotaColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: controller.pickFpIdProof,
                      child: Obx(() {
                        final hasFile = controller.fpIdProofPath.value.isNotEmpty;
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          decoration: BoxDecoration(
                            color: GoangotaColors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: GoangotaColors.border,
                              style: BorderStyle.none, // Or custom dashed
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                hasFile
                                    ? Icons.check_circle_outline
                                    : Icons.insert_drive_file_outlined,
                                color: hasFile
                                    ? GoangotaColors.primary
                                    : GoangotaColors.textTertiary,
                                size: 32,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                hasFile
                                    ? controller.fpIdProofPath.value
                                    : 'Tap to upload document',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: hasFile
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: hasFile
                                      ? GoangotaColors.primary
                                      : GoangotaColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Obx(
                () => PrimaryButton(
                  text: 'Submit application',
                  isLoading: controller.isLoadingSubmitFp.value,
                  onPressed: controller.submitFarmerPartnerApplication,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
