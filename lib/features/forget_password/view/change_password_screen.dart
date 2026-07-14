import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../../../utils/networks/handle_dio_exception.dart';
import '../../../../utils/networks/toast_services/toast_services.dart';
import '../controller/change_password_controller.dart';

class ChangePasswordScreen extends StatefulWidget {
  final String? token;
  final String? phone;
  const ChangePasswordScreen({super.key, this.token, this.phone});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  late final ChangePasswordController controller;
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final RxBool _isSubmitting = false.obs;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<ChangePasswordController>()
        ? Get.find<ChangePasswordController>()
        : Get.put(ChangePasswordController());
  }

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submitChangePassword() async {
    if (_newPasswordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      ToastServices.error('Error', 'Please fill in both password fields');
      return;
    }
    if (_newPasswordController.text.length < 6) {
      ToastServices.error(
        'Error',
        'Password must be at least 6 characters long',
      );
      return;
    }
    if (_newPasswordController.text != _confirmPasswordController.text) {
      ToastServices.error('Error', 'Passwords do not match');
      return;
    }

    _isSubmitting.value = true;
    await Future.delayed(const Duration(milliseconds: 500));
    _isSubmitting.value = false;
    ToastServices.success('Success', 'Password Changed Successfully');
    AppRouter.go(AuthRoutes.buyerSignIn);
  }

  @override
  Widget build(BuildContext context) {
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

    String maskedPhone = maskPhoneNumber(widget.phone);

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
                'Change Password',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: GoangotaColors.text,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Create a new password for $maskedPhone',
                style: const TextStyle(
                  fontSize: 14,
                  color: GoangotaColors.textSecondary,
                ),
              ),
              const SizedBox(height: 36),
              const Text(
                'New Password',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: GoangotaColors.text,
                ),
              ),
              const SizedBox(height: 6),
              Obx(
                () => TextField(
                  controller: _newPasswordController,
                  obscureText: controller.obscureNewPassword.value,
                  decoration: InputDecoration(
                    hintText: 'Enter new password',
                    filled: true,
                    fillColor: GoangotaColors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: GoangotaColors.border,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: GoangotaColors.border,
                      ),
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
                    suffixIcon: IconButton(
                      icon: Icon(
                        controller.obscureNewPassword.value
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: GoangotaColors.textSecondary,
                        size: 20,
                      ),
                      onPressed: controller.toggleNewPasswordVisibility,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Confirm Password',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: GoangotaColors.text,
                ),
              ),
              const SizedBox(height: 6),
              Obx(
                () => TextField(
                  controller: _confirmPasswordController,
                  obscureText: controller.obscureConfirmPassword.value,
                  decoration: InputDecoration(
                    hintText: 'Re-enter new password',
                    filled: true,
                    fillColor: GoangotaColors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: GoangotaColors.border,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: GoangotaColors.border,
                      ),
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
                    suffixIcon: IconButton(
                      icon: Icon(
                        controller.obscureConfirmPassword.value
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: GoangotaColors.textSecondary,
                        size: 20,
                      ),
                      onPressed: controller.toggleConfirmPasswordVisibility,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 36),
              Obx(
                () => PrimaryButton(
                  text: 'SUBMIT',
                  isLoading: _isSubmitting.value,
                  onPressed: _submitChangePassword,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
