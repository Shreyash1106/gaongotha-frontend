import 'package:mw_clothing_app/utils/networks/end_point.dart';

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
      final response = await _networkService.postRequest(
        EndPoint.verifyPasswordResetOtpUrl(),
        body: {"phone": number, "otp": otp},
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }
}
