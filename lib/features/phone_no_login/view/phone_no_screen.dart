import 'package:mw_clothing_app/utils/constants/app_colors.dart';
import 'package:mw_clothing_app/utils/constants/local_storage_key_strings.dart';
import 'package:mw_clothing_app/utils/extension/sized_box_extension.dart';
import 'package:mw_clothing_app/utils/navigation/app_routes.dart';
import 'package:mw_clothing_app/utils/widgets/buttons/primary_elevated_button.dart';
import 'package:mw_clothing_app/utils/widgets/parent_bg_widget.dart';
import '../../../core/extensions/context_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../signin/widget/custom_textfiled_widget.dart';
import '../controller/phone_no_controller.dart';

class PhoneNoScreen extends StatelessWidget {
  const PhoneNoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return GetBuilder<PhoneController>(
      init: PhoneController(),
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                (screenHeight * 0.1).height,
                                Text(
                                  context.l10n.enterPhoneNumber,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w500,
                                      ),
                                ),
                                10.height,
                                Text(
                                  context.l10n.enterPhoneDesc,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.grayTextColor,
                                      ),
                                ),
                                30.height,
                                TitleTextFormField(
                                  borderColor: AppColors.pinkBorderColor,
                                  focusedBorderColor: AppColors.themePink,
                                  controller: controller.phoneController,
                                  validator: controller.validatePhoneNumber,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    LengthLimitingTextInputFormatter(10),
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  hintText: context.l10n.mobileNumber,
                                ),
                              ],
                            ),
                            Column(
                              children: [
                                20.height,
                                PrimaryElevatedButton(
                                  borderRadius: 9,
                                  height: 50,
                                  buttonColor: AppColors.themePink,
                                  label: controller.isLoading ? "" : context.l10n.sendOtp,
                                  suffixIcon: controller.isLoading
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            color: AppColors.white,
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.arrow_forward_ios,
                                          size: 16,
                                          color: AppColors.white,
                                        ),
                                  onPressed: controller.isLoading
                                      ? null
                                      : () async {
                                          if (controller.formKey.currentState
                                                  ?.validate() ??
                                              false) {
                                            final success = await controller
                                                .sendOtp();
                                            if (success) {
                                              LocalStorageKeyStrings
                                                  .appNavKey
                                                  .currentContext
                                                  ?.push(
                                                    AuthRoutes
                                                        .otpVerificationScreen,
                                                    extra: controller
                                                        .phoneController
                                                        .text,
                                                  );
                                            }
                                          }
                                        },
                                  width: double.infinity,
                                ),
                                20.height,
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 40),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        context.l10n.byContinu,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              fontSize: 14,
                                              color: AppColors.grayTextColor,
                                            ),
                                      ),
                                      Text(
                                        context.l10n.servicePrivacyPolicy,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              fontSize: 14,
                                              color: AppColors.grayTextColor,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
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
}
