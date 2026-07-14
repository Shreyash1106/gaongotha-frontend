import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/networks/end_point.dart';

abstract class AuthRepository {
  Future<dynamic> loginRequest(Map<String, String?> data);
  Future<dynamic> getCustomerDetails(
    String clientId,
    Map<String, dynamic> data,
  );
  Future<dynamic> resetPasswordSendOtp(String email);
}

class AuthRepositoryImpl implements AuthRepository {
  final NetworkService _service;

  AuthRepositoryImpl({NetworkService? service})
    : _service = service ?? getIt<NetworkService>();

  @override
  Future<dynamic> loginRequest(Map<String, String?> data) async {
    try {
      final loginResp = await _service.postRequest(
        EndPoint.loginUrl,
        baseUrl: EndPoint.appBaseUrl,
        body: data,
      );
      return loginResp;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<dynamic> getCustomerDetails(
    String clientId,
    Map<String, dynamic> data,
  ) async {
    try {
      // final response = await _service.postRequest(
      //   EndPoint.getCustomerDetailsUrl(clientId),
      //   baseUrl: EndPoint.appBaseUrl,
      //   body: data,
      // );
      // return response;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<dynamic> resetPasswordSendOtp(String email) async {
    try {
      final response = await _service.postRequest(
        EndPoint.resetPasswordSendOtpUrl(),
        baseUrl: EndPoint.appBaseUrl,
        body: {"email": email},
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }
}
