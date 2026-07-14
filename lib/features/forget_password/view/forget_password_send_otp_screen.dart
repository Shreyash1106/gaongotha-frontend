import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/parent_bg_widget.dart';
import '../../../utils/widgets/text_form_fields/otp_text_feild.dart';
import '../controller/forget_password_controller.dart';
import '../widget/maked_phone_email_widget.dart';
import 'package:get/get.dart';

class ForgetPasswordSendOtpScreen extends StatelessWidget {
  final Map<String, dynamic>? data;
  const ForgetPasswordSendOtpScreen({super.key, this.data});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ForgetPasswordController>();
    String rawPhone = data?['otpPhone']?.toString() ?? '--';
    String maskedPhone = controller.maskPhoneNumber(rawPhone);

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
                          "Forgot Password?",
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                color: AppColors.textColor,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        10.height,
                        Text(
                          "Please fill the below fields to reset the password.",
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppColors.grayTextColor),
                        ),
                        40.height,
                        MaskedPhoneTile(
                          label: 'Mobile Number',
                          phoneNumber: maskedPhone,
                          isVerified: true,
                        ),
                        30.height,
                        OtpInputField(
                          onChanged: (value) {
                            controller.otp = value;
                          },
                          borderColor: AppColors.themePink.withValues(alpha: 0.3),
                          filledColor: const Color(0xFFE5E7E9),
                          focusedBorderColor: AppColors.themePink,
                          boxColor: const Color(0xFFE5E7E9),
                        ),
                        15.height,
                        GetBuilder<ForgetPasswordController>(
                          builder: (controller) {
                            return Row(
                              children: [
                                RichText(
                                  text: TextSpan(
                                    text: "Didn't receive code? ",
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: AppColors.grayTextColor,
                                        ),
                                    children: [
                                      WidgetSpan(
                                        alignment: PlaceholderAlignment.middle,
                                        child: InkWell(
                                          onTap: controller.canResend
                                              ? () => controller.resendOtp(
                                                  rawPhone,
                                                )
                                              : null,
                                          child: Text(
                                            "Resend OTP",
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  color: controller.canResend
                                                      ? AppColors.themePink
                                                      : AppColors.grayTextColor,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                        ),
                                      ),
                                      if (!controller.canResend)
                                        TextSpan(
                                          text:
                                              " (${controller.secondsRemaining}s)",
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                color: AppColors.grayTextColor,
                                              ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const Spacer(),
                        PrimaryElevatedButton(
                          onPressed: () async {
                            final token = await controller
                                .verifyPasswordResetOtp(rawPhone);
                            if (token != null) {
                              LocalStorageKeyStrings.appNavKey.currentContext
                                  ?.push(AuthRoutes.changePassword,
                                      extra: {'token': token, 'phone': rawPhone});
                            }
                          },
                          label: "SUBMIT",
                          buttonColor: AppColors.themePink,
                          width: double.infinity,
                          height: 50,
                        ),
                        60.height,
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
