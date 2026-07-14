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
  Future<bool> updateProfileInfo(String clientId, String userId, Map<String, dynamic> data);
  Future<String?> getClientOrganizationName(String clientId);
}

class ProfileRepositoryImpl implements ProfileRepository {
  final NetworkService _networkService = getIt<NetworkService>();

  @override
  Future<User> getUserProfile(String clientId, String userId) async {
    try {
      final response = await _networkService.getRequest(
        EndPoint.getUserProfile(clientId, userId),
      );

      if (response != null) {
        final profileModel = ProfileUserModel.fromJson(
          response as Map<String, dynamic>,
        );
        if (profileModel.user != null) {
          return profileModel.user!;
        } else {
          throw Exception('User data not found in response');
        }
      } else {
        throw Exception('No data received from server');
      }
    } catch (e) {
      throw Exception('Failed to fetch user profile: $e');
    }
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
    try {
      final response = await _networkService.getRequest(
        EndPoint.getClientDetailsUrl(clientId),
      );
      if (response != null && response is Map<String, dynamic>) {
        final clientData = response['client'] ?? response;
        if (clientData is Map<String, dynamic>) {
          final orgnDetails = clientData['orgn_details'];
          if (orgnDetails is List && orgnDetails.isNotEmpty) {
            final firstDetail = orgnDetails.first;
            if (firstDetail is Map<String, dynamic>) {
              return firstDetail['orgn_name']?.toString();
            }
          }
        }
      }
    } catch (e) {
      LoggerService.log('Failed to fetch client organization name: $e');
    }
    return null;
  }
}
