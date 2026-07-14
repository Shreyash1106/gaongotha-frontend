import 'package:mw_clothing_app/utils/constants/local_storage_key_strings.dart';
import 'package:mw_clothing_app/utils/extension/sized_box_extension.dart';
import 'package:mw_clothing_app/utils/navigation/app_routes.dart';
import 'package:mw_clothing_app/utils/widgets/buttons/primary_outlined_button.dart';
import 'package:mw_clothing_app/utils/widgets/parent_bg_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/button_strings.dart';
import '../../../utils/constants/regex_strings.dart';
import '../../../utils/constants/validator_error_msg.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../controller/signin_controller.dart';
import '../widget/custom_textfiled_widget.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SigninController signInController = Get.find<SigninController>();
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: ParentBgWidget(
          gradientColors: const [
            AppColors.gradientTopPink,
            AppColors.gradientMiddlePink,
            AppColors.gradientBottomPink,
          ],
          child: GetBuilder<SigninController>(
            builder: (controller) {
              return Stack(
                children: [
                  Column(
                    children: [
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return SingleChildScrollView(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: constraints.maxHeight,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 20,
                                    horizontal: 24,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      24.height,
                                      Text(
                                        "Sign in to your Account",
                                        textAlign: TextAlign.start,
                                        style: Theme.of(context).textTheme.titleLarge
                                            ?.copyWith(
                                              color: AppColors.textColor,
                                              fontSize: 27,
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      8.height,
                                      Text(
                                        "Enter your email and password to log in ",
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context).textTheme.bodyMedium
                                            ?.copyWith(
                                              color: AppColors.textGreyColor,
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              height: 1.4,
                                            ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      62.height,
                                      Form(
                                        key: signInController.emailFormKey,
                                        child: TitleTextFormField(
                                          hintText: 'Enter Your Email',
                                          borderColor: AppColors.pinkBorderColor,
                                          focusedBorderColor: AppColors.themePink,
                                          controller: signInController
                                              .emailTextEditingController,
                                          onChanged: (String? e) =>
                                              signInController.validateLoginBtn(),
                                          inputFormatters: [
                                            FilteringTextInputFormatter.allow(RegExp(r'[a-z0-9@.]')),
                                          ],
                                          keyboardType: TextInputType.emailAddress,
                                          validator: (String? str) {
                                            if (str?.isEmpty ?? true) {
                                              return ValidatorErrorMsg.emailRequired;
                                            } else if (!RegexStrings.emailRegex
                                                .hasMatch(str ?? '')) {
                                              return ValidatorErrorMsg.invalidEmail;
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                      16.height,
                                      GetBuilder<SigninController>(
                                        id: signInController.passEyeWidgetKey,
                                        builder: (controller) {
                                          return TitleTextFormField(
                                            hintText: 'Enter Your Password',
                                            borderColor: AppColors.pinkBorderColor,
                                            focusedBorderColor: AppColors.themePink,
                                            controller: signInController
                                                .passwordTextEditingController,
                                            obscureText:
                                                signInController.isObscuredPassword,
                                            onChanged: (String? e) =>
                                                signInController.validateLoginBtn(),
                                            onToggleVisibility:
                                                signInController.updateObscurePassword,
                                            validator: (String? value) {
                                              if (value?.isEmpty ?? true) {
                                                return ValidatorErrorMsg.passwordLength;
                                              }
                                              return null;
                                            },
                                          );
                                        },
                                      ),
                                      17.height,
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          GetBuilder<SigninController>(
                                            builder: (controller) {
                                              return Row(
                                                children: [
                                                  SizedBox(
                                                    height: 20,
                                                    width: 20,
                                                    child: Checkbox(
                                                      value:
                                                          signInController.rememberMe,
                                                      onChanged: signInController
                                                          .toggleRememberMe,
                                                      activeColor: AppColors.themePink,
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(4),
                                                      ),
                                                    ),
                                                  ),
                                                  8.width,
                                                  Text(
                                                    "Remember Me",
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodyMedium
                                                        ?.copyWith(
                                                          color:
                                                              AppColors.textGreyColor,
                                                          fontSize: 12,
                                                          fontWeight: FontWeight.bold,
                                                          height: 1.5,
                                                        ),
                                                  ),
                                                ],
                                              );
                                            },
                                          ),
                                          InkWell(
                                            onTap: () async {
                                              final response = await signInController
                                                  .resetPasswordSendOtp();
                                              if (response != null) {
                                                LocalStorageKeyStrings
                                                    .appNavKey
                                                    .currentContext
                                                    ?.push(
                                                      AuthRoutes.forgetPassword,
                                                      extra: response,
                                                    );
                                              }
                                            },
                                            child: Text(
                                              "Forget Password",
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    color: AppColors.themePink,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                    height: 1.5,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      20.height,
                                      SizedBox(
                                        width: double.infinity,
                                        child: GetBuilder<SigninController>(
                                          id: signInController.loginBtnWidgetKey,
                                          builder: (controller) {
                                            return SizedBox(
                                              height: 50,
                                              child: PrimaryElevatedButton(
                                                label: ButtonStrings.loginBtnText,
                                                buttonColor: AppColors.themePink,
                                                borderRadius: 9,
                                                onPressed:
                                                    signInController
                                                                .isLoginButtonEnabled &&
                                                            !controller.isLoading
                                                        ? () => signInController.userLogin()
                                                        : null,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                      16.height,
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Divider(
                                              color: AppColors.textGreyColor,
                                              thickness: 0.9,
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8.0,
                                            ),
                                            child: Text(
                                              "Or",
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    color: AppColors.textGreyColor,
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Divider(
                                              color: AppColors.textGreyColor,
                                              thickness: 0.9,
                                            ),
                                          ),
                                        ],
                                      ),
                                      30.height,
                                      PrimaryOutlinedButton(
                                        width: double.infinity,
                                        borderWidth: 1.5,
                                        buttonColor: AppColors.transparent,
                                        borderColor: AppColors.themePink,
                                        textColor: AppColors.themePink,
                                        prefixIcon: Icon(
                                          Icons.phone_android,
                                          color: AppColors.themePink,
                                        ),
                                        label: "Login with OTP",
                                        borderRadius: 9,
                                        onPressed: () {
                                          LocalStorageKeyStrings
                                              .appNavKey
                                              .currentContext
                                              ?.push(AuthRoutes.phoneNoScreen);
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  if (controller.isLoading)
                    Container(
                      color: AppColors.black.withValues(alpha: 0.3),
                      child: const Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.themePink,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
