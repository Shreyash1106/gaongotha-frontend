import 'package:mw_clothing_app/utils/constants/app_colors.dart';
import 'package:mw_clothing_app/utils/constants/local_storage_key_strings.dart';
import 'package:mw_clothing_app/utils/constants/regex_strings.dart';
import 'package:mw_clothing_app/utils/extension/sized_box_extension.dart';
import 'package:mw_clothing_app/utils/widgets/buttons/primary_elevated_button.dart';
import 'package:mw_clothing_app/utils/widgets/parent_bg_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controller/register_controller.dart';
import '../widget/custom_textfiled_widget.dart';
import '../widget/specialized_textfield_widgets.dart';

class RegistrationScreen extends StatelessWidget {
  RegistrationScreen({super.key});

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ParentBgWidget(
        gradientColors: const [
          AppColors.gradientTopPink,
          AppColors.gradientMiddlePink,
          AppColors.gradientBottomPink,
        ],
        onBackPressed: () {
          LocalStorageKeyStrings.appNavKey.currentState!.pop();
        },
        showBackArrow: true,
        child: GetBuilder<RegisterController>(
          builder: (controller) {
            return Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Registration",
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 28,
                              ),
                        ),
                        Text(
                          "Create an account to continue! ",
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textGreyColor,
                                fontSize: 12,
                              ),
                        ),
                        32.height,
                        TitleTextFormField(
                          hintText: 'First Name',
                          borderColor: AppColors.pinkBorderColor,
                          focusedBorderColor: AppColors.themePink,
                          keyboardType: TextInputType.name,
                          controller: controller.firstNameController,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your first name';
                            }
                            return null;
                          },
                        ),
                        16.height,
                        TitleTextFormField(
                          hintText: 'Last Name',
                          borderColor: AppColors.pinkBorderColor,
                          focusedBorderColor: AppColors.themePink,
                          keyboardType: TextInputType.name,
                          controller: controller.lastNameController,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your last name';
                            }
                            return null;
                          },
                        ),
                        16.height,
                        TitleTextFormField(
                          hintText: 'Email',
                          borderColor: AppColors.pinkBorderColor,
                          focusedBorderColor: AppColors.themePink,
                          keyboardType: TextInputType.emailAddress,
                          controller: controller.emailController,
                          onChanged: controller.validateEmail,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[a-z0-9@.]')),
                          ],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your email';
                            }
                            if (!RegexStrings.emailRegex.hasMatch(value)) {
                              return 'Please enter a valid email address';
                            }
                            return null;
                          },
                        ),
                        16.height,
                        PhoneNumberTextField(
                          readOnly: true,
                          hintText: 'Phone Number',
                          controller: controller.phoneController,
                          initialCountryCode: '+91',
                          onCountryCodeChanged: (code) {
                            controller.countryCode = code;
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your phone number';
                            }
                            if (value.length < 10) {
                              return 'Phone number must be at least 10 digits';
                            }
                            return null;
                          },
                        ),
                        GetBuilder<RegisterController>(
                          id: 'emailValidation',
                          builder: (controller) {
                            if (!controller.isEmailValid) {
                              return const SizedBox.shrink();
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                16.height,
                                TitleTextFormField(
                                  hintText: 'Password',
                                  borderColor: AppColors.pinkBorderColor,
                                  focusedBorderColor: AppColors.themePink,
                                  controller: controller.passwordController,
                                  obscureText: controller.isPasswordHidden,
                                  onToggleVisibility: () {
                                    controller.togglePasswordVisibility();
                                  },
                                  validator: (value) {
                                    if (!controller.isEmailValid) {
                                      return null;
                                    }
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your password';
                                    }
                                    if (value.length < 6) {
                                      return 'Password must be at least 6 characters long';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            );
                          },
                        ),

                        50.height,
                        Column(
                          children: [
                            PrimaryElevatedButton(
                              width: double.infinity,
                              buttonColor: AppColors.themePink,
                              textColor: AppColors.white,
                              label: "Register",
                              borderRadius: 10,
                              onPressed: controller.isLoading
                                  ? null
                                  : () {
                                      if (_formKey.currentState!.validate()) {
                                        controller.register();
                                      }
                                    },
                            ),
                            50.height,
                            Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "Already have an account?",
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: AppColors.textGreyColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  InkWell(
                                    onTap: controller.isLoading
                                        ? null
                                        : () {
                                            LocalStorageKeyStrings
                                                .appNavKey
                                                .currentState!
                                                .pop();
                                          },
                                    child: Text(
                                      " Log in",
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: AppColors.themePink,
                                            fontWeight: FontWeight.bold,
                                          ),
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
    );
  }
}
