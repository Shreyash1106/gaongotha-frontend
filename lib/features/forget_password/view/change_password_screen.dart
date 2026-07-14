import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/parent_bg_widget.dart';
import '../../signin/widget/custom_textfiled_widget.dart';
import '../controller/change_password_controller.dart';
import '../widget/maked_phone_email_widget.dart';

class ChangePasswordScreen extends StatelessWidget {
  final String? token;
  final String? phone;
  const ChangePasswordScreen({super.key, this.token, this.phone});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ChangePasswordController>();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    String maskPhoneNumber(String? phoneNumber) {
      if (phoneNumber == null ||
          phoneNumber.isEmpty ||
          phoneNumber.length < 8) {
        return phoneNumber ?? '';
      }
      String prefix = phoneNumber.substring(0, 2);
      String suffix = phoneNumber.substring(phoneNumber.length - 2);
      return "$prefix******$suffix";
    }

    String maskedPhone = maskPhoneNumber(phone);

    return Scaffold(
      body: ParentBgWidget(
        gradientColors: const [
          AppColors.gradientTopPink,
          AppColors.gradientMiddlePink,
          AppColors.gradientBottomPink,
        ],
        showBackArrow: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        60.height,
                        Text(
                          "Change Password",
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                color: AppColors.textColor,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        10.height,
                        Text(
                          "Please enter your new password below.",
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppColors.grayTextColor),
                        ),
                        40.height,
                        MaskedPhoneTile(
                          label: 'Mobile Number',
                          phoneNumber: maskedPhone,
                          isVerified: true,
                        ),
                        40.height,
                        Obx(() => TitleTextFormField(
                              controller: newPasswordController,
                              borderColor: AppColors.pinkBorderColor,
                              focusedBorderColor: AppColors.themePink,
                              title: "New Password",
                              hintText: "Enter new password",
                              obscureText: controller.obscureNewPassword.value,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  controller.obscureNewPassword.value
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: AppColors.textGreyColor,
                                  size: 20,
                                ),
                                onPressed: () {
                                  controller.toggleNewPasswordVisibility();
                                },
                              ),
                            )),
                        20.height,
                        Obx(() => TitleTextFormField(
                              controller: confirmPasswordController,
                              borderColor: AppColors.pinkBorderColor,
                              focusedBorderColor: AppColors.themePink,
                              title: "Confirm Password",
                              hintText: "Enter confirm password",
                              obscureText:
                                  controller.obscureConfirmPassword.value,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  controller.obscureConfirmPassword.value
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: AppColors.textGreyColor,
                                  size: 20,
                                ),
                                onPressed: () {
                                  controller.toggleConfirmPasswordVisibility();
                                },
                              ),
                            )),
                        const Spacer(),
                        PrimaryElevatedButton(
                          onPressed: () async {
                            if (newPasswordController.text !=
                                confirmPasswordController.text) {
                               ToastServices.error(
                                  "Error", "Passwords do not match");
                              return;
                            }
                          
                            try {
                              await controller.changePassword(
                                newPassword: newPasswordController.text,
                                confirmPassword: confirmPasswordController.text,
                                token: token!,
                              );
                              // Show success and navigate to login splash
                              ToastServices.success("Success", "Password Changed Successfully");
                              LocalStorageKeyStrings.appNavKey.currentContext?.go(AuthRoutes.signin);
                            } catch (e) {
                             // Show error message
                             
                            }
                          },
                          label: "SUBMIT",
                          buttonColor: AppColors.themePink,
                          width: double.infinity,
                          height: 50,
                        ),
                        80.height,
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
