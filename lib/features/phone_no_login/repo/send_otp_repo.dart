import 'package:mw_clothing_app/utils/networks/end_point.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/network_service.dart';

abstract class SendOtpRepo {
  Future<dynamic> sendOtp(String number);
}

class SendOtpRepoImpl extends SendOtpRepo {
  final NetworkService _networkService;

  SendOtpRepoImpl({NetworkService? service})
    : _networkService = service ?? getIt<NetworkService>();

  @override
  Future<dynamic> sendOtp(String number) async {
    try {
      final response = await _networkService.postRequest(
        EndPoint.sendOtpUrl,
        body: {"phoneNumber": number},
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }
}
