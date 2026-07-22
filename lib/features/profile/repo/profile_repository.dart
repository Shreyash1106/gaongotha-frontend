import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/misc/logger_service.dart';
import '../model/user_profile_model.dart';

abstract class ProfileRepository {
  Future<User> getUserProfile(String clientId, String userId);
  Future<bool> updateProfileImage(
    String clientId,
    String userId,
    String imagePath, {
    List<int>? fileBytes,
    String? fileName,
  });
  Future<String?> uploadImage(
    String userId,
    String imagePath, {
    List<int>? fileBytes,
    String? fileName,
  });
  Future<bool> updateProfileInfo(String clientId, String userId, Map<String, dynamic> data);
  Future<String?> getClientOrganizationName(String clientId);
  Future<Map<String, String>?> getClientOrganizationDetails(String clientId);
}

class ProfileRepositoryImpl implements ProfileRepository {
  final NetworkService _networkService = getIt<NetworkService>();

  @override
  Future<User> getUserProfile(String clientId, String userId) async {
    final storage = GetStorage();
    final currentUserId = userId.isNotEmpty
        ? userId
        : (storage.read(LocalStorageKeyStrings.loggedInUserId)?.toString() ??
            storage.read('user_id')?.toString() ??
            storage.read('id')?.toString() ??
            '');

    final userType = (storage.read('userType') ?? storage.read(LocalStorageKeyStrings.userType) ?? '').toString().toLowerCase();
    final roleName = (storage.read('role_name') ?? storage.read('roleName') ?? '').toString().toLowerCase();
    final roleIdVal = (storage.read('role_id') ?? storage.read(LocalStorageKeyStrings.roleId) ?? '').toString().toLowerCase();

    final isFpc = userType == 'fpc' || roleName == 'fpc' || roleIdVal == '7bbdd707-8b38-45cf-bf9e-4742a92e30f1';
    final isFarmer = userType == 'farmer' || userType == 'farmer_partner' || roleName == 'farmer' || roleName == 'farmer_partner' || roleIdVal == '3a3e8b9d-a6c7-47ee-922d-9a28268fcc6d' || roleIdVal == '1edb172b-5248-4720-b60c-d39c74ec3b56';
    final isBuyer = userType == 'buyer' || roleName == 'buyer' || roleIdVal == 'afa045f8-0252-4c01-b7b5-b1421831f1aa';

    dynamic response;

    try {
      response = await _networkService.getRequest("/gaongotha/api/users/$currentUserId");
    } catch (e) {
      LoggerService.log("Error fetching /users/$currentUserId: $e");
    }

    if (response == null || (response is Map && (response.containsKey('error') || response['success'] == false))) {
      if (isFarmer) {
        final farmerId = storage.read('farmer_id')?.toString() ??
            currentUserId;
        try {
          response = await _networkService.getRequest("/gaongotha/api/farmers/$farmerId");
        } catch (e) {
          LoggerService.log("Error fetching /farmers/$farmerId: $e");
        }
      } else if (isFpc) {
        final fpcId = storage.read('fpc_id')?.toString() ??
            currentUserId;
        try {
          response = await _networkService.getRequest("/gaongotha/api/fpc/$fpcId");
        } catch (e) {
          LoggerService.log("Error fetching /fpc/$fpcId: $e");
        }
      } else if (isBuyer) {
        final buyerId = storage.read('buyer_id')?.toString() ??
            currentUserId;
        try {
          response = await _networkService.getRequest("/gaongotha/api/buyers/$buyerId");
        } catch (e) {
          LoggerService.log("Error fetching /buyers/$buyerId: $e");
        }
      }

      if (response == null || (response is Map && (response.containsKey('error') || response['success'] == false))) {
        try {
          response = await _networkService.getRequest(EndPoint.getUserProfile(clientId, currentUserId));
        } catch (e) {
          LoggerService.log("Error fetching getUserProfile endpoint: $e");
        }
      }
    }

    if (response != null && response is Map<String, dynamic>) {
      try {
        Map<String, dynamic> mergedMap = {};

        void extractAndMerge(dynamic resp) {
          if (resp == null || resp is! Map<String, dynamic>) return;
          if (resp.containsKey('error') || resp['success'] == false) return;

          dynamic target = resp;
          if (resp.containsKey('data') && resp['data'] != null && resp['data'] is Map<String, dynamic>) {
            target = resp['data'];
          } else if (resp.containsKey('user') && resp['user'] != null && resp['user'] is Map<String, dynamic>) {
            target = resp['user'];
          }

          if (target is Map<String, dynamic>) {
            if (target.containsKey('user') && target['user'] != null && target['user'] is Map<String, dynamic>) {
              (target['user'] as Map<String, dynamic>).forEach((k, v) {
                if (v != null && v.toString().trim().isNotEmpty && v.toString() != 'null') {
                  mergedMap[k] = v;
                }
              });
            }
            if (target.containsKey('profile') && target['profile'] != null && target['profile'] is Map<String, dynamic>) {
              (target['profile'] as Map<String, dynamic>).forEach((k, v) {
                if (v != null && v.toString().trim().isNotEmpty && v.toString() != 'null') {
                  mergedMap[k] = v;
                }
              });
            }
            if (target.containsKey('buyerProfile') && target['buyerProfile'] != null && target['buyerProfile'] is Map<String, dynamic>) {
              (target['buyerProfile'] as Map<String, dynamic>).forEach((k, v) {
                if (v != null && v.toString().trim().isNotEmpty && v.toString() != 'null') {
                  mergedMap[k] = v;
                }
              });
            }
            if (target.containsKey('fpc') && target['fpc'] != null && target['fpc'] is Map<String, dynamic>) {
              (target['fpc'] as Map<String, dynamic>).forEach((k, v) {
                if (v != null && v.toString().trim().isNotEmpty && v.toString() != 'null') {
                  mergedMap[k] = v;
                }
              });
            }
            if (target.containsKey('kyc') && target['kyc'] != null && target['kyc'] is Map<String, dynamic>) {
              (target['kyc'] as Map<String, dynamic>).forEach((k, v) {
                if (v != null && v.toString().trim().isNotEmpty && v.toString() != 'null') {
                  mergedMap[k] = v;
                }
              });
            }
            target.forEach((k, v) {
              if (k != 'user' && k != 'profile' && k != 'buyerProfile' && k != 'fpc' && k != 'kyc' && v != null && v.toString().trim().isNotEmpty && v.toString() != 'null') {
                mergedMap[k] = v;
              }
            });
          }
        }

        extractAndMerge(response);

        if (mergedMap.isNotEmpty) {
          final addressVal = mergedMap['address'] ?? mergedMap['office_address'] ?? mergedMap['location'] ?? mergedMap['city'];
          if (addressVal != null && addressVal.toString().trim().isNotEmpty) {
            if (mergedMap['personal_details'] is Map<String, dynamic>) {
              (mergedMap['personal_details'] as Map<String, dynamic>).putIfAbsent('address', () => addressVal);
            } else if (mergedMap['personal_details'] == null) {
              mergedMap['personal_details'] = {'address': addressVal};
            }
          }

          final phoneVal = mergedMap['phone_number'] ?? mergedMap['contact_number'] ?? mergedMap['mobile'] ?? mergedMap['phone'];
          if (phoneVal != null && mergedMap['phone'] == null) {
            mergedMap['phone'] = phoneVal;
          }

          if (isBuyer) {
            if (mergedMap['occupation'] == null || mergedMap['occupation'].toString().trim().isEmpty || mergedMap['occupation'] == 'null') {
              mergedMap['occupation'] = storage.read('occupation')?.toString() ?? storage.read('buyer_occupation')?.toString() ?? '--';
            }
            if (mergedMap['aadhaar_number'] == null || mergedMap['aadhaar_number'].toString().trim().isEmpty || mergedMap['aadhaar_number'] == 'null') {
              mergedMap['aadhaar_number'] = storage.read('aadhaar_number')?.toString() ?? storage.read('aadhaarNumber')?.toString() ?? storage.read('adhar_id')?.toString() ?? '--';
            }
            if (mergedMap['pan_number'] == null || mergedMap['pan_number'].toString().trim().isEmpty || mergedMap['pan_number'] == 'null') {
              mergedMap['pan_number'] = storage.read('pan_number')?.toString() ?? storage.read('panNumber')?.toString() ?? '--';
            }
            if (mergedMap['kyc_status'] == null || mergedMap['kyc_status'].toString().trim().isEmpty || mergedMap['kyc_status'] == 'null') {
              mergedMap['kyc_status'] = storage.read('kyc_status')?.toString() ?? storage.read('kycStatus')?.toString() ?? 'PENDING';
            }
            if (mergedMap['kyc_verified'] == null) {
              mergedMap['kyc_verified'] = storage.read('kyc_verified') == true || storage.read('kycVerified') == true || storage.read('kyc_verified')?.toString() == 'true';
            }
          } else if (isFpc) {
            if (mergedMap['company_name'] == null || mergedMap['company_name'].toString().trim().isEmpty || mergedMap['company_name'] == 'null') {
              mergedMap['company_name'] = storage.read('company_name')?.toString() ?? '--';
            }
            if (mergedMap['registration_number'] == null || mergedMap['registration_number'].toString().trim().isEmpty || mergedMap['registration_number'] == 'null') {
              mergedMap['registration_number'] = storage.read('registration_number')?.toString() ?? '--';
            }
            if (mergedMap['gst_number'] == null || mergedMap['gst_number'].toString().trim().isEmpty || mergedMap['gst_number'] == 'null') {
              mergedMap['gst_number'] = storage.read('gst_number')?.toString() ?? '--';
            }
            if (mergedMap['contact_person'] == null || mergedMap['contact_person'].toString().trim().isEmpty || mergedMap['contact_person'] == 'null') {
              mergedMap['contact_person'] = storage.read('contact_person')?.toString() ?? '--';
            }
            if (mergedMap['operating_state'] == null || mergedMap['operating_state'].toString().trim().isEmpty || mergedMap['operating_state'] == 'null') {
              mergedMap['operating_state'] = storage.read('operating_state')?.toString() ?? '--';
            }
          }

          return User.fromJson(mergedMap);
        }

        // ignore: unnecessary_null_comparison
        if (response != null) {
          final profileModel = ProfileUserModel.fromJson(response);
          if (profileModel.user != null) {
            return profileModel.user!;
          }
        }
      } catch (e) {
        LoggerService.log('Failed to parse user profile response: $e');
      }
    }

    // Fallback to local storage if API fails or returns 500
    final storedName = storage.read('user_name')?.toString().split(' ') ?? ['Member'];
    final firstName = storedName.isNotEmpty ? storedName.first : 'Member';
    final lastName = storedName.length > 1 ? storedName.sublist(1).join(' ') : '';
    return User(
      id: currentUserId,
      firstName: firstName,
      lastName: lastName,
      email: storage.read('user_email')?.toString() ?? storage.read(LocalStorageKeyStrings.savedEmail)?.toString() ?? '--',
      phone: storage.read(LocalStorageKeyStrings.phoneNo)?.toString() ?? storage.read('user_phone')?.toString() ?? '--',
      role: storage.read('userType')?.toString() ?? storage.read('role_name')?.toString() ?? '',
      companyName: storage.read('company_name')?.toString() ?? '--',
      registrationNumber: storage.read('registration_number')?.toString() ?? '--',
      gstNumber: storage.read('gst_number')?.toString() ?? '--',
      contactPerson: storage.read('contact_person')?.toString() ?? '--',
      operatingState: storage.read('operating_state')?.toString() ?? '--',
      occupation: storage.read('occupation')?.toString() ?? storage.read('buyer_occupation')?.toString() ?? '--',
      aadhaarNumber: storage.read('aadhaar_number')?.toString() ?? storage.read('aadhaarNumber')?.toString() ?? storage.read('adhar_id')?.toString() ?? '--',
      panNumber: storage.read('pan_number')?.toString() ?? storage.read('panNumber')?.toString() ?? '--',
      kycStatus: storage.read('kyc_status')?.toString() ?? storage.read('kycStatus')?.toString() ?? 'PENDING',
      kycVerified: storage.read('kyc_verified') == true || storage.read('kycVerified') == true || storage.read('kyc_verified')?.toString() == 'true',
      dob: storage.read('dob')?.toString() ?? storage.read('date_of_birth')?.toString() ?? '--',
      gender: storage.read('gender')?.toString() ?? '--',
    );
  }

  @override
  Future<bool> updateProfileImage(
    String clientId,
    String userId,
    String imagePath, {
    List<int>? fileBytes,
    String? fileName,
  }) async {
    try {
       if (imagePath.isEmpty) {
        final response = await _networkService.putRequest(
          EndPoint.updateProfileInfo(clientId, userId),
          body: {"profile_image": null},
        );
        if (response != null) {
          return true;
        }
        return false;
      }

      final uploadResponse = await _networkService.postFileRequest(
        EndPoint.uploadUserProfileImage(userId),
        filePath: imagePath,
        fileBytes: fileBytes,
        fileName: fileName,
        // fieldName: 'file',
      );

      final uploadedKey = uploadResponse is Map<String, dynamic>
          ? (uploadResponse['data'] is Map<String, dynamic>
              ? (uploadResponse['data'] as Map<String, dynamic>)['key']?.toString()
              : null)
          : null;

      if (uploadResponse is Map<String, dynamic> &&
          uploadResponse['success'] == true &&
          uploadedKey != null &&
          uploadedKey.isNotEmpty) {
        final updateResponse = await _networkService.putRequest(
          EndPoint.updateProfileInfo(clientId, userId),
          body: {"profile_image": uploadedKey},
        );

        if (updateResponse != null) {
          return true;
        }
      }

      return false;
    } catch (e) {
      LoggerService.log('Failed to update profile image: $e');
      throw Exception('Failed to update profile image: $e');
    }
  }

  @override
  Future<String?> uploadImage(
    String userId,
    String imagePath, {
    List<int>? fileBytes,
    String? fileName,
  }) async {
    try {
      if (imagePath.isEmpty) return null;

      final uploadResponse = await _networkService.postFileRequest(
        EndPoint.uploadUserProfileImage(userId),
        filePath: imagePath,
        fileBytes: fileBytes,
        fileName: fileName,
      );

      final uploadedKey = uploadResponse is Map<String, dynamic>
          ? (uploadResponse['data'] is Map<String, dynamic>
              ? (uploadResponse['data'] as Map<String, dynamic>)['key']?.toString()
              : null)
          : null;

      return uploadedKey;
    } catch (e) {
      LoggerService.log('Failed to upload image: $e');
      throw Exception('Failed to upload image: $e');
    }
  }

  @override
  Future<bool> updateProfileInfo(String clientId, String userId, Map<String, dynamic> data) async {
    try {
      final response = await _networkService.putRequest(
        EndPoint.updateProfileInfo(clientId, userId),
        body: data,
      );

      if (response != null) {
        return true;
      }
      return false;
    } catch (e) {
      throw Exception('Failed to update profile info: $e');
    }
  }

  @override
  Future<String?> getClientOrganizationName(String clientId) async {
    final details = await getClientOrganizationDetails(clientId);
    return details?['name'];
  }

  @override
  Future<Map<String, String>?> getClientOrganizationDetails(String clientId) async {
    try {
      final response = await _networkService.getRequest(
        EndPoint.getClientDetailsUrl(clientId),
      );
      if (response != null && response is Map<String, dynamic>) {
        final clientData = response['client'] ?? response;
        if (clientData is Map<String, dynamic>) {
          String? name;
          String? address;
          final orgnDetails = clientData['orgn_details'];
          if (orgnDetails is List && orgnDetails.isNotEmpty) {
            final firstDetail = orgnDetails.first;
            if (firstDetail is Map<String, dynamic>) {
              name = firstDetail['orgn_name']?.toString();
              address = firstDetail['address']?.toString();
            }
          }
          if (address == null || address.isEmpty || address == 'null') {
            address = clientData['address']?.toString() ?? clientData['location']?.toString();
          }
          if (name == null || name.isEmpty || name == 'null') {
            name = clientData['orgn_name']?.toString() ?? clientData['name']?.toString();
          }
          return {
            if (name != null && name.trim().isNotEmpty && name != 'null') 'name': name.trim(),
            if (address != null && address.trim().isNotEmpty && address != 'null') 'address': address.trim(),
          };
        }
      }
    } catch (e) {
      LoggerService.log('Failed to fetch client organization details: $e');
    }
    return null;
  }
}
