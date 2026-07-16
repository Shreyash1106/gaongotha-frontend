import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../utils/dependency_locator.dart' show getIt;
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../controller/auth_buyer_controller.dart';

class PersonalDetailsScreen extends StatefulWidget {
  const PersonalDetailsScreen({super.key});

  @override
  State<PersonalDetailsScreen> createState() => _PersonalDetailsScreenState();
}

class _PersonalDetailsScreenState extends State<PersonalDetailsScreen> {
  late final AuthBuyerController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(getIt<AuthBuyerController>());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.clearBuyerSignupFields();
    });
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
                  value: 0.33,
                  backgroundColor: GoangotaColors.chipBg,
                  valueColor: AlwaysStoppedAnimation<Color>(GoangotaColors.primary),
                  minHeight: 6,
                ),
              ),
            ),
            const SizedBox(width: 16),
            const Text(
              'Step 1 of 3',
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
                      'Personal details',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: GoangotaColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Tell us a bit about yourself to get started',
                      style: TextStyle(
                        fontSize: 14,
                        color: GoangotaColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 36),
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
                      controller: controller.fullNameController,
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
                    const SizedBox(height: 20),
                    const Text(
                      'Date of birth',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: GoangotaColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: controller.dobController,
                      readOnly: true,
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime(1990, 3, 12),
                          firstDate: DateTime(1940),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          final months = [
                            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                            'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
                          ];
                          controller.dobController.text =
                              '${picked.day} ${months[picked.month - 1]} ${picked.year}';
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'Select date of birth',
                        suffixIcon: const Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                          color: GoangotaColors.textTertiary,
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
                    const Text(
                      'Gender',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: GoangotaColors.text,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Obx(() {
                      final selected = controller.selectedGender.value;
                      final options = ['Male', 'Female', 'Other'];
                      return Row(
                        children: options.map((gender) {
                          final isSelected = selected == gender;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => controller.selectedGender.value = gender,
                              child: Container(
                                margin: EdgeInsets.only(
                                  right: gender != 'Other' ? 12 : 0,
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? GoangotaColors.primary
                                      : GoangotaColors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSelected
                                        ? GoangotaColors.primary
                                        : GoangotaColors.border,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  gender,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? GoangotaColors.white
                                        : GoangotaColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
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
                  isLoading: controller.isSubmittingPersonal.value,
                  onPressed: controller.submitPersonalDetails,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
