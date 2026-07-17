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
    dynamic response;

    try {
      response = await _networkService.getRequest("/gaongotha/api/users/$currentUserId");
    } catch (e) {
      LoggerService.log("Error fetching /users/$currentUserId: $e");
    }

    if (response == null || (response is Map && (response.containsKey('error') || response['success'] == false))) {
      final userType = (storage.read('userType') ?? storage.read(LocalStorageKeyStrings.userType) ?? '').toString().toLowerCase();
      final roleName = (storage.read('role_name') ?? '').toString().toLowerCase();
      final isFarmer = userType == 'farmer' || userType == 'farmer_partner' || roleName == 'farmer' || roleName == 'farmer_partner';

      if (isFarmer) {
        final farmerId = storage.read('role_id')?.toString() ??
            storage.read(LocalStorageKeyStrings.roleId)?.toString() ??
            storage.read('farmer_id')?.toString() ??
            currentUserId;
        try {
          response = await _networkService.getRequest("/gaongotha/api/farmers/$farmerId");
        } catch (e) {
          LoggerService.log("Error fetching /farmers/$farmerId: $e");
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
        if (response.containsKey('data') && response['data'] != null) {
          final dataObj = response['data'];
          if (dataObj is Map<String, dynamic>) {
            Map<String, dynamic> userMap = {};
            if (dataObj.containsKey('user') && dataObj['user'] != null && dataObj['user'] is Map<String, dynamic>) {
              userMap = Map<String, dynamic>.from(dataObj['user'] as Map<String, dynamic>);
            } else {
              userMap = Map<String, dynamic>.from(dataObj);
            }

            // Merge details from nested 'profile' map (where FPC/Farmer specific fields live)
            if (dataObj.containsKey('profile') && dataObj['profile'] != null && dataObj['profile'] is Map<String, dynamic>) {
              final profileMap = dataObj['profile'] as Map<String, dynamic>;
              profileMap.forEach((key, value) {
                if (value != null && value.toString().trim().isNotEmpty && value.toString() != 'null') {
                  userMap.putIfAbsent(key, () => value);
                }
              });

              // Ensure address is set from profile
              final addressVal = profileMap['address'] ?? profileMap['office_address'] ?? profileMap['location'] ?? profileMap['city'];
              if (addressVal != null && addressVal.toString().trim().isNotEmpty) {
                if (userMap['personal_details'] is Map<String, dynamic>) {
                  (userMap['personal_details'] as Map<String, dynamic>).putIfAbsent('address', () => addressVal);
                } else if (userMap['personal_details'] == null) {
                  userMap['personal_details'] = {'address': addressVal};
                }
              }

              // Ensure phone/mobile is populated
              final phoneVal = profileMap['phone_number'] ?? profileMap['contact_number'] ?? profileMap['mobile'] ?? userMap['mobile'];
              if (phoneVal != null && userMap['phone'] == null) {
                userMap['phone'] = phoneVal;
              }

              // Ensure profile_image is picked up whether inside profile or user
              if ((userMap['profile_image'] == null || userMap['profile_image'].toString().isEmpty) && profileMap['profile_image'] != null) {
                userMap['profile_image'] = profileMap['profile_image'];
              }
            }

            // Also merge any top-level properties that aren't user or profile
            dataObj.forEach((key, value) {
              if (key != 'user' && key != 'profile' && value != null && value.toString() != 'null') {
                userMap.putIfAbsent(key, () => value);
              }
            });

            return User.fromJson(userMap);
          }
        } else if (response.containsKey('user') && response['user'] != null && response['user'] is Map<String, dynamic>) {
          return User.fromJson(response['user'] as Map<String, dynamic>);
        } else if (response.containsKey('id') || response.containsKey('first_name')) {
          return User.fromJson(response);
        }

        final profileModel = ProfileUserModel.fromJson(response);
        if (profileModel.user != null) {
          return profileModel.user!;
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
      companyName: storage.read('company_name')?.toString() ?? '--',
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
