import 'package:flutter/foundation.dart';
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

        final roleId = (userMap['role_id'] ?? '').toString();
        final roleLower = roleName.toLowerCase();
        final isAdminRole = roleLower == 'admin' || roleLower == 'superadmin' || roleLower == 'super_admin' || roleId == '52b976a1-9833-4bfb-8f0b-d4a79a09d494';
        final isFpcRole = isFpc || roleLower == 'fpc' || roleId == '7bbdd707-8b38-45cf-bf9e-4742a92e30f1';
        final userTypeStr = isAdminRole ? 'admin' : (isFpcRole ? 'fpc' : 'farmer');

        storage.write(LocalStorageKeyStrings.userType, userTypeStr);
        storage.write('userType', userTypeStr);
        final fpcIdVal = userMap['fpc_id'] ?? data['fpc_id'] ?? userMap['organization_id'] ?? data['organization_id'] ?? (userTypeStr == 'fpc' ? '029b6557-69de-4fc3-8aab-907857ed71db' : null);
        if (fpcIdVal != null) {
          storage.write('fpc_id', fpcIdVal.toString());
          storage.write('fpcId', fpcIdVal.toString());
        }
        if (roleId.isNotEmpty) storage.write('role_id', roleId);
        if (roleName.isNotEmpty) storage.write('role_name', roleName);

        final firstName = userMap['first_name'] ?? '';
        final lastName = userMap['last_name'] ?? '';
        final fullName = "$firstName $lastName".trim();
        final nameToStore = fullName.isNotEmpty
            ? fullName
            : (userMap['name'] ?? (isFpc ? 'AgriExec Partners' : 'Murugan Selvam'));
        storage.write('user_name', nameToStore.toString());

        await AppStateService.to().fetchFromLocalStorage();

        UserRole userRole;
        if (isAdmin) {
          userRole = UserRole.admin;
        } else if (userTypeStr == 'fpc') {
          userRole = UserRole.fpc;
        } else {
          userRole = UserRole.farmer;
        }

        return User(
          id: userMap['id']?.toString() ?? 'partner_001',
          name: nameToStore.toString(),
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

    String? uploadedKey;
    if (idProofPath != null && idProofPath.isNotEmpty && !idProofPath.startsWith('http')) {
      try {
        final uploadResp = await _networkService.postFileRequest(
          EndPoint.uploadPhotoUrl,
          filePath: idProofPath,
        );
        if (uploadResp is Map<String, dynamic> && uploadResp['data'] is Map<String, dynamic>) {
          uploadedKey = (uploadResp['data'] as Map<String, dynamic>)['key']?.toString();
        }
      } catch (e) {
        debugPrint("Error uploading partner photo: $e");
      }
    } else if (idProofPath != null && idProofPath.isNotEmpty) {
      uploadedKey = idProofPath;
    }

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
        "profile_image": "photo/default.png",
        "upload_adhar_photo": uploadedKey ?? idProofPath ?? "photo/default.png",
        "upload_aadhaar_photo": uploadedKey ?? idProofPath ?? "photo/default.png",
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
    String? password,
  }) async {
    String? uploadedKey;
    if (certificatePath != null && certificatePath.isNotEmpty && !certificatePath.startsWith('http')) {
      try {
        final uploadResp = await _networkService.postFileRequest(
          EndPoint.uploadPhotoUrl,
          filePath: certificatePath,
        );
        if (uploadResp is Map<String, dynamic> && uploadResp['data'] is Map<String, dynamic>) {
          uploadedKey = (uploadResp['data'] as Map<String, dynamic>)['key']?.toString();
        }
      } catch (e) {
        debugPrint("Error uploading FPC certificate photo: $e");
      }
    } else if (certificatePath != null && certificatePath.isNotEmpty) {
      uploadedKey = certificatePath;
    }

    final parts = contactPerson.trim().split(' ');
    final firstName = parts.isNotEmpty ? parts.first : contactPerson.trim();
    final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';

    final response = await _networkService.postRequest(
      EndPoint.signupUrl,
      baseUrl: EndPoint.appBaseUrl,
      body: {
        "role_id": "7bbdd707-8b38-45cf-bf9e-4742a92e30f1",
        "first_name": firstName,
        "last_name": lastName,
        "email": email.isNotEmpty ? email : "$mobile@example.com",
        "mobile": mobile,
        "password": (password != null && password.isNotEmpty) ? password : "12345678",
        "company_name": companyName,
        "gst_number": gstNumber,
        "operating_regions": operatingRegions,
        "categories_handled": categoriesHandled,
        "profile_image": "photo/default.png",
        "certificate_photo": uploadedKey ?? certificatePath ?? "photo/default.png",
      },
    );

    if (response != null && (response['success'] == true || response['data'] != null)) {
      return;
    }
    throw Exception(response?['message'] ?? 'Failed to submit FPC application. Please try again.');
  }
}
