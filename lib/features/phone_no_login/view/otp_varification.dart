import 'package:mw_clothing_app/utils/constants/app_colors.dart';
import 'package:mw_clothing_app/utils/extension/sized_box_extension.dart';
import 'package:mw_clothing_app/utils/widgets/buttons/primary_elevated_button.dart';
import 'package:mw_clothing_app/utils/widgets/parent_bg_widget.dart';
import '../../../core/extensions/context_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controller/otp_controller.dart';

class OtpVerificationScreen extends StatelessWidget {
  final String? phoneNumber;

  const OtpVerificationScreen({super.key, this.phoneNumber = "9827367393"});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return GetBuilder<OtpController>(
      init: OtpController(),
      builder: (controller) {
        return Scaffold(
          resizeToAvoidBottomInset: true,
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
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.05,
                      ),
                      child: Form(
                        key: controller.formKey,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                (screenHeight * 0.1).height,
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    color: AppColors.themePink.withValues(alpha: 0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.check_circle_outline,
                                    size: 50,
                                    color: AppColors.themePink,
                                  ),
                                ),
                                30.height,
                                Text(
                                  context.l10n.verifyOtp,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                                15.height,
                                Text(
                                  "${context.l10n.otpSentTo}+91 $phoneNumber",
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.grayTextColor,
                                      ),
                                ),
                                40.height,
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _buildOTPField(
                                      context,
                                      controller,
                                      controller.otp1Controller,
                                      null,
                                      true,
                                    ),
                                    8.width,
                                    _buildOTPField(
                                      context,
                                      controller,
                                      controller.otp2Controller,
                                      controller.otp1Controller,
                                      false,
                                    ),
                                    8.width,
                                    _buildOTPField(
                                      context,
                                      controller,
                                      controller.otp3Controller,
                                      controller.otp2Controller,
                                      false,
                                    ),
                                    8.width,
                                    _buildOTPField(
                                      context,
                                      controller,
                                      controller.otp4Controller,
                                      controller.otp3Controller,
                                      false,
                                    ),
                                    8.width,
                                    _buildOTPField(
                                      context,
                                      controller,
                                      controller.otp5Controller,
                                      controller.otp4Controller,
                                      false,
                                    ),
                                    8.width,
                                    _buildOTPField(
                                      context,
                                      controller,
                                      controller.otp6Controller,
                                      controller.otp5Controller,
                                      false,
                                    ),
                                  ],
                                ),
                                if (controller.errorText != null)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: 5.0,
                                      left: 55,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        const Icon(
                                          Icons.error,
                                          color: AppColors.validationRed,
                                          size: 16,
                                        ),
                                        5.width,
                                        Text(
                                          controller.errorText!,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                color: AppColors.validationRed,
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                30.height,
                                Text(
                                  context.l10n.didntReceiveCode,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.grayTextColor,
                                      ),
                                ),
                                5.height,
                                controller.canResendOtp
                                    ? TextButton(
                                        onPressed: () {
                                          controller.resendOtp(
                                            phoneNumber ?? "",
                                          );
                                        },
                                        child: Text(
                                          context.l10n.resendCode,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.themePink,
                                              ),
                                        ),
                                      )
                                    : Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                        child: RichText(
                                          text: TextSpan(
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                  color:
                                                      AppColors.grayTextColor,
                                                ),
                                            children: [
                                              const TextSpan(
                                                text: "Resend OTP in ",
                                              ),
                                              TextSpan(
                                                text:
                                                    "${controller.secondsRemaining}s",
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          AppColors.textColor,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 40),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  PrimaryElevatedButton(
                                    buttonColor: AppColors.themePink,
                                    label: controller.isLoading
                                        ? ""
                                        : context.l10n.verifyContinue,
                                    suffixIcon: controller.isLoading
                                        ? const SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(
                                              color: AppColors.white,
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : null,
                                    onPressed: controller.isLoading
                                        ? null
                                        : () async {
                                            if (controller.formKey.currentState
                                                    ?.validate() ??
                                                false) {
                                              await controller.verifyOtp(
                                                phoneNumber ?? "",
                                                context,
                                              );
                                            }
                                          },
                                    width: double.infinity,
                                  ),
                                  20.height,
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.lock_outline,
                                        size: 14,
                                        color: AppColors.grayTextColor,
                                      ),
                                      5.width,
                                      Text(
                                        context.l10n.secureVerification,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.grayTextColor,
                                              letterSpacing: 0.5,
                                            ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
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
      },
    );
  }

  Widget _buildOTPField(
    BuildContext context,
    OtpController otpController,
    TextEditingController controller,
    TextEditingController? prevController,
    bool autoFocus,
  ) {
    return SizedBox(
      width: 45,
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: AppColors.textColor,
        ),
        textAlign: TextAlign.center,
        inputFormatters: [
          OtpInputFormatter(),
        ],
        onTap: () {
          controller.selection = TextSelection.fromPosition(
            TextPosition(offset: controller.text.length),
          );
        },
        onChanged: (value) {
          otpController.onOtpChanged();
          if (value.length == 2) {
            FocusScope.of(context).nextFocus();
          } else if (value.isEmpty) {
            controller.text = '\u200b';
            if (prevController != null) {
              prevController.text = '\u200b';
              FocusScope.of(context).previousFocus();
            }
          }
        },
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.themePink, width: 2),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.themePink, width: 2),
          ),
          border: UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.themePink, width: 2),
          ),
        ),
      ),
    );
  }
}

class OtpInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    String newText = newValue.text;
    if (!newText.startsWith('\u200b')) {
      newText = '\u200b$newText';
    }

    final digits = newText.substring(1).replaceAll(RegExp(r'\D'), '');
    final finalDigits = digits.isNotEmpty ? digits.substring(0, 1) : '';
    final finalText = '\u200b$finalDigits';

    return TextEditingValue(
      text: finalText,
      selection: TextSelection.collapsed(offset: finalText.length),
    );
  }
}
