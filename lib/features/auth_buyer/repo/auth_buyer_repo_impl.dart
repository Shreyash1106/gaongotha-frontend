import 'package:get_storage/get_storage.dart';
import '../../../../core/models/user_model.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../../utils/dependency_locator.dart';
import '../../../../utils/networks/end_point.dart';
import '../../../../utils/networks/network_service.dart';
import '../../../../utils/service/app_state_service.dart';
import 'auth_buyer_repo.dart';

class AuthBuyerRepoImpl implements AuthBuyerRepo {
  NetworkService get _networkService => getIt<NetworkService>();

  @override
  Future<User> signIn({
    required String emailOrPhone,
    required String password,
  }) async {
    final response = await _networkService.postRequest(
      EndPoint.loginUrl,
      baseUrl: EndPoint.appBaseUrl,
      body: {
        "identifier": emailOrPhone,
        "password": password,
      },
    );

    if (response != null &&
        (response['success'] == true ||
            response['data'] != null ||
            response['accessToken'] != null ||
            response['access_token'] != null)) {
      final data = response['data'] ?? response;
      final accessToken = data['accessToken'] ?? data['access_token'];
      final refreshToken = data['refreshToken'] ?? data['refresh_token'];
      final userMap = data['user'] ?? {};

      if (accessToken != null) {
        final storage = GetStorage();
        storage.write(
            LocalStorageKeyStrings.accessToken, "Bearer $accessToken");
        storage.write('access_token', accessToken);
        if (refreshToken != null) {
          storage.write(LocalStorageKeyStrings.refreshToken, refreshToken);
          storage.write('refresh_token', refreshToken);
        }
        storage.write(LocalStorageKeyStrings.isLogin, true);

        final roleName = userMap['role_name']?.toString() ?? '';
        if (roleName.isNotEmpty) {
          storage.write('roleName', roleName);
        }

        if (userMap['id'] != null) {
          storage.write(
              LocalStorageKeyStrings.loggedInUserId, userMap['id'].toString());
        }
        if (userMap['phone'] != null ||
            emailOrPhone.contains('+') ||
            int.tryParse(emailOrPhone) != null) {
          storage.write(LocalStorageKeyStrings.phoneNo,
              (userMap['phone'] ?? emailOrPhone).toString());
        }

        _networkService.updateAuthToken(accessToken);
        await AppStateService.to().fetchFromLocalStorage();

        final firstName = userMap['first_name'] ?? '';
        final lastName = userMap['last_name'] ?? '';
        final fullName = "$firstName $lastName".trim();
        final userRole = roleName.toUpperCase() == 'ADMIN' ? UserRole.admin : UserRole.buyer;

        return User(
          id: userMap['id']?.toString() ??
              'user_${DateTime.now().millisecondsSinceEpoch}',
          name: fullName.isNotEmpty
              ? fullName
              : (userMap['name'] ?? 'Gaon Gotha User'),
          email: userMap['email'] ??
              (emailOrPhone.contains('@') ? emailOrPhone : ''),
          phone: userMap['phone'] ??
              (emailOrPhone.contains('@') ? '' : emailOrPhone),
          role: userRole,
          isKycVerified: userMap['is_kyc_verified'] ?? true,
        );
      }
    }
    throw Exception(response?['message'] ??
        'Login failed. Invalid identifier or password.');
  }

  @override
  Future<void> sendOtp({required String phone}) async {
    await Future.delayed(const Duration(milliseconds: 400));
  }

  @override
  Future<bool> verifyOtp({required String phone, required String otp}) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return otp.length == 6;
  }

  @override
  Future<void> submitPersonalDetails({
    required String fullName,
    required String dob,
    required String gender,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
  }

  @override
  Future<void> submitContactDetails({
    required String mobile,
    required String email,
    required String city,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
  }

  @override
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
  }) async {
    final parts = (fullName ?? 'diraj Shah').trim().split(' ');
    final firstName = parts.isNotEmpty ? parts.first : (fullName ?? 'diraj');
    final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : 'Shah';

    String formattedDob = dob ?? "1990-05-15";
    if (formattedDob.isEmpty) formattedDob = "1990-05-15";

    final response = await _networkService.postRequest(
      EndPoint.signupUrl,
      baseUrl: EndPoint.appBaseUrl,
      body: {
        "role_id": "afa045f8-0252-4c01-b7b5-b1421831f1aa",
        "first_name": firstName,
        "last_name": lastName,
        "email": (email != null && email.isNotEmpty) ? email : "dhiraj@example.com",
        "mobile": (mobile != null && mobile.isNotEmpty) ? mobile : "9120056700",
        "password": (password != null && password.isNotEmpty) ? password : "12345678",
        "buyer_dob": formattedDob,
        "buyer_gender": (gender != null && gender.isNotEmpty) ? gender.toLowerCase() : "male",
        "occupation": (occupation != null && occupation.isNotEmpty) ? occupation : "Trader",
        "aadhaar_number": aadhaarNumber.isNotEmpty ? aadhaarNumber : "123086789012",
        "pan_number": (panNumber != null && panNumber.isNotEmpty) ? panNumber : "ABCPE1234F",
      },
    );

    if (response != null &&
        (response['success'] == true ||
            response['data'] != null ||
            response['accessToken'] != null)) {
      final data = response['data'] ?? response;
      if (data is Map<String, dynamic>) {
        final accessToken = data['accessToken'] ?? data['access_token'] ?? '';
        final refreshToken = data['refreshToken'] ?? data['refresh_token'] ?? '';
        final userMap = data['user'] ?? data;

        final storage = GetStorage();
        storage.write(LocalStorageKeyStrings.isLogin, true);
        if (accessToken.isNotEmpty) {
          storage.write(LocalStorageKeyStrings.accessToken, accessToken);
        }
        if (refreshToken.isNotEmpty) {
          storage.write(LocalStorageKeyStrings.refreshToken, refreshToken);
        }
        if (userMap is Map && userMap['id'] != null) {
          storage.write(LocalStorageKeyStrings.loggedInUserId, userMap['id'].toString());
        }
        if (accessToken.isNotEmpty) {
          _networkService.updateAuthToken(accessToken);
        }
        await AppStateService.to().fetchFromLocalStorage();
      }
      return;
    }
    throw Exception(response?['message'] ?? 'Buyer signup failed. Please check your details and try again.');
  }
}
