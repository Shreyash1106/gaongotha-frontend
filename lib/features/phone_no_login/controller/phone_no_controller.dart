import 'package:mw_clothing_app/features/phone_no_login/repo/send_otp_repo.dart';
import 'package:mw_clothing_app/utils/dependency_locator.dart';
import 'package:mw_clothing_app/utils/networks/toast_services/toast_services.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:mw_clothing_app/utils/constants/local_storage_key_strings.dart';

class PhoneController extends GetxController {
  final SendOtpRepo _repo;

  PhoneController({SendOtpRepo? repo}) : _repo = repo ?? getIt<SendOtpRepo>();

  final formKey = GlobalKey<FormState>();
  String selectedCode = '+91';
  bool isLoading = false;

  List<DropdownMenuItem<String>> get countryCodeItems => const [
    DropdownMenuItem(value: '+91', child: Text('+91')),
    DropdownMenuItem(value: '+1', child: Text('+1')),
    DropdownMenuItem(value: '+44', child: Text('+44')),
    DropdownMenuItem(value: '+61', child: Text('+61')),
    DropdownMenuItem(value: '+971', child: Text('+971')),
  ];

  void updateCountryCode(String value) {
    selectedCode = value;
    update();
  }

  final TextEditingController phoneController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    final savedPhone = GetStorage().read(LocalStorageKeyStrings.phoneNo);
    if (savedPhone != null) {
      phoneController.text = savedPhone.toString();
    }
  }

  @override
  void onClose() {
    phoneController.dispose();
    super.onClose();
  }

  String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter mobile number';
    }
    if (value.length != 10) {
      return 'Mobile number must be 10 digits';
    }
    if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
      return 'Please enter valid mobile number';
    }
    return null;
  }

  Future<bool> sendOtp() async {
    if (phoneController.text.isEmpty) return false;

    isLoading = true;
    update();
    try {
      GetStorage().write(LocalStorageKeyStrings.phoneNo, phoneController.text.trim());
      final response = await _repo.sendOtp(phoneController.text);
      if (response != null && response['message'] != null) {
        ToastServices.success(
          'Success',
          response['message'] ?? 'OTP Sent Successfully',
        );
        return true;
      }
      return false;
    } catch (e) {
      String errorMessage = 'Failed to send OTP. Please try again.';
      if (e is DioException) {
        final response = e.response;
        if (response != null && response.data != null && response.data is Map) {
          errorMessage = response.data['message'] ?? errorMessage;
        }
      }
      ToastServices.error('Error', errorMessage);
      return false;
    } finally {
      isLoading = false;
      update();
    }
  }
}
