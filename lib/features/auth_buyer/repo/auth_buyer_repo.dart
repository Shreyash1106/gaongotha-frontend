import '../../../../core/models/user_model.dart';

abstract class AuthBuyerRepo {
  Future<User> signIn({required String emailOrPhone, required String password});
  Future<void> sendOtp({required String phone});
  Future<bool> verifyOtp({required String phone, required String otp});
  Future<void> submitPersonalDetails({
    required String fullName,
    required String dob,
    required String gender,
  });
  Future<void> submitContactDetails({
    required String mobile,
    required String email,
    required String city,
  });
  Future<void> verifyAadhaar({
    required String aadhaarNumber,
    String? fullName,
    String? dob,
    String? gender,
    String? mobile,
    String? email,
    String? password,
    String? occupation,
    String? panNumber,
    String? profileImagePath,
    List<int>? profileImageBytes,
    String? profileImageName,
  });
}
