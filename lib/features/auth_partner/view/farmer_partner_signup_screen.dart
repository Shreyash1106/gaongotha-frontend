import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../utils/dependency_locator.dart' show getIt;
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../signin/widget/specialized_textfield_widgets.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.clearFarmerPartnerSignupFields();
    });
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
                        hintText: 'Enter your name',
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
                    PhoneNumberTextField(
                      controller: controller.fpMobileController,
                      hintText: 'Enter mobile number',
                      initialCountryCode: '+91',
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
                        hintText: 'Enter email address',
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
                    Obx(
                      () => TextField(
                        controller: controller.fpPasswordController,
                        obscureText: controller.obscureFpPassword.value,
                        decoration: InputDecoration(
                          hintText: 'Enter password',
                          filled: true,
                          fillColor: GoangotaColors.white,
                          suffixIcon: IconButton(
                            icon: Icon(
                              controller.obscureFpPassword.value
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: GoangotaColors.textTertiary,
                            ),
                            onPressed: controller.toggleFpPasswordVisibility,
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
                    const SizedBox(height: 18),
                    const Text(
                      'Date of Birth (DOB)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: GoangotaColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: controller.fpDobController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(8),
                        _DateFormatter(),
                      ],
                      decoration: InputDecoration(
                        hintText: 'DD/MM/YYYY',
                        filled: true,
                        fillColor: GoangotaColors.white,
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.calendar_today_outlined, color: GoangotaColors.primary),
                          onPressed: () async {
                            final now = DateTime.now();
                            final selectedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime(now.year - 20, now.month, now.day),
                              firstDate: DateTime(1920),
                              lastDate: now,
                            );
                            if (selectedDate != null) {
                              final dd = selectedDate.day.toString().padLeft(2, '0');
                              final mm = selectedDate.month.toString().padLeft(2, '0');
                              final yyyy = selectedDate.year;
                              controller.fpDobController.text = '$dd/$mm/$yyyy';
                            }
                          },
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
                        hintText: 'Enter village / location',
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
                        hintText: 'Enter years of experience',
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
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(12),
                      ],
                      decoration: InputDecoration(
                        hintText: 'Enter 12-digit Aadhaar number',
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
                        final filePath = controller.fpIdProofPath.value;
                        final hasFile = filePath.isNotEmpty;
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: GoangotaColors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: hasFile ? GoangotaColors.primary : GoangotaColors.border,
                              width: hasFile ? 1.5 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              if (hasFile) ...[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    File(filePath),
                                    height: 130,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.insert_drive_file_outlined,
                                      color: GoangotaColors.primary,
                                      size: 48,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  filePath.split('/').last,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: GoangotaColors.primary,
                                  ),
                                ),
                              ] else ...[
                                const Icon(
                                  Icons.cloud_upload_outlined,
                                  color: GoangotaColors.textTertiary,
                                  size: 36,
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Tap to upload ID proof / Aadhaar photo',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: GoangotaColors.textSecondary,
                                  ),
                                ),
                              ],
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

class _DateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll('/', '');
    if (text.length > 8) return oldValue;

    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      if (i == 2 || i == 4) buffer.write('/');
      buffer.write(text[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
