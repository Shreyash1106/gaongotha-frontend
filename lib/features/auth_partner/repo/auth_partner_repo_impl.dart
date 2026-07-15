import 'package:get_storage/get_storage.dart';
import '../../../../core/models/user_model.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../../utils/dependency_locator.dart';
import '../../../../utils/networks/end_point.dart';
import '../../../../utils/networks/network_service.dart';
import '../../../../utils/service/app_state_service.dart';
import 'auth_partner_repo.dart';

class AuthPartnerRepoImpl implements AuthPartnerRepo {
  NetworkService get _networkService => getIt<NetworkService>();

  @override
  Future<User> signIn({
    required String mobile,
    required String password,
    required bool isFpc,
  }) async {
    final response = await _networkService.postRequest(
      EndPoint.loginUrl,
      baseUrl: EndPoint.appBaseUrl,
      body: {
        "identifier": mobile,
        "password": password,
      },
    );

    if (response != null && (response['success'] == true || response['data'] != null)) {
      final data = response['data'] ?? response;
      if (data is Map<String, dynamic>) {
        final userMap = data['user'] ?? {};
        final status = userMap['status']?.toString().toLowerCase() ?? '';
        final isVerified = userMap['is_kyc_verified'] ?? (status != 'pending');
        final roleName = userMap['role_name']?.toString() ?? '';
        final isAdmin = roleName.toUpperCase() == 'ADMIN';

        if (status == 'pending' && !isAdmin) {
          throw Exception("PENDING_APPROVAL: Your partner account is under review. You will be able to login once approved by the administrator.");
        }

        final accessToken = data['accessToken'] ?? data['access_token'] ?? '';
        final refreshToken = data['refreshToken'] ?? data['refresh_token'] ?? '';
        final storage = GetStorage();
        storage.write(LocalStorageKeyStrings.isLogin, true);
        if (roleName.isNotEmpty) {
          storage.write('roleName', roleName);
        }
        if (accessToken.isNotEmpty) {
          storage.write(LocalStorageKeyStrings.accessToken, accessToken);
          _networkService.updateAuthToken(accessToken);
        }
        if (refreshToken.isNotEmpty) {
          storage.write(LocalStorageKeyStrings.refreshToken, refreshToken);
        }
        if (userMap['id'] != null) {
          storage.write(LocalStorageKeyStrings.loggedInUserId, userMap['id'].toString());
        }
        if (userMap['phone'] != null || mobile.isNotEmpty) {
          storage.write(LocalStorageKeyStrings.phoneNo, (userMap['phone'] ?? mobile).toString());
        }
        await AppStateService.to().fetchFromLocalStorage();

        final firstName = userMap['first_name'] ?? '';
        final lastName = userMap['last_name'] ?? '';
        final fullName = "$firstName $lastName".trim();
        final userRole = isAdmin ? UserRole.admin : (isFpc ? UserRole.fpc : UserRole.farmer);

        return User(
          id: userMap['id']?.toString() ?? 'partner_001',
          name: fullName.isNotEmpty ? fullName : (userMap['name'] ?? 'Murugan Selvam'),
          email: userMap['email'] ?? '',
          phone: userMap['mobile'] ?? userMap['phone'] ?? mobile,
          role: userRole,
          isKycVerified: isVerified,
        );
      }
    }
    throw Exception(response?['message'] ?? 'Login failed. Invalid mobile number or password.');
  }

  @override
  Future<void> submitFarmerPartnerApplication({
    required String fullName,
    required String mobile,
    required String location,
    required String experienceYears,
    required String primaryCategory,
    required String aadhaarId,
    required String? idProofPath,
    String? email,
    String? password,
    String? gender,
  }) async {
    final parts = fullName.trim().split(' ');
    final firstName = parts.isNotEmpty ? parts.first : fullName.trim();
    final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';

    final expYears = int.tryParse(experienceYears.trim()) ?? 1;

    final response = await _networkService.postRequest(
      EndPoint.signupUrl,
      baseUrl: EndPoint.appBaseUrl,
      body: {
        "role_id": "1edb172b-5248-4720-b60c-d39c74ec3b56",
        "first_name": firstName,
        "last_name": lastName,
        "email": (email != null && email.isNotEmpty)
            ? email
            : "$mobile@example.com",
        "mobile": mobile,
        "password": (password != null && password.isNotEmpty)
            ? password
            : "12345678",
        "gender": (gender != null && gender.isNotEmpty) ? gender : "male",
        "farm_type": primaryCategory,
        "experience_years": expYears,
        "address": location,
        "adhar_id": aadhaarId,
        "profile_image": idProofPath ?? "www.com",
      },
    );

    if (response != null &&
        (response['success'] == true || response['data'] != null)) {
      return;
    }
    throw Exception(response?['message'] ??
        'Failed to create account. Please verify details and try again.');
  }

  @override
  Future<void> submitFpcApplication({
    required String companyName,
    required String gstNumber,
    required String contactPerson,
    required String mobile,
    required String email,
    required String operatingRegions,
    required List<String> categoriesHandled,
    required String? certificatePath,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
  }
}
