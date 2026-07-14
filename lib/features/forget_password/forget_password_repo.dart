import 'package:get_storage/get_storage.dart';
import '../../utils/constants/local_storage_key_strings.dart';
import '../../utils/networks/end_point.dart';
import '../../utils/networks/network_service.dart';

class ForgetPasswordRepo {
  final NetworkService _networkService;

  ForgetPasswordRepo({required NetworkService networkService})
    : _networkService = networkService;

  Future<dynamic> resendOtp(String number) async {
    try {
      final response = await _networkService.postRequest(
        EndPoint.requestOtpUrl(),
        body: {"phoneNumber": number},
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> verifyPasswordResetOtp(String number, String otp) async {
    try {
      final String storedClientId =
          GetStorage().read(LocalStorageKeyStrings.signUpClientId) ??
          "38ba8938-a9fc-4659-a606-d3c5a069ea86";
      final response = await _networkService.postRequest(
        EndPoint.verifyOtpUrl,
        body: {
          "phoneNumber": number,
          "otp": otp,
          "client_id": storedClientId,
        },
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }
}
