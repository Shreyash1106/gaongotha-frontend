// import 'dart:io';
import 'package:mw_clothing_app/utils/networks/end_point.dart';
import 'package:mw_clothing_app/utils/networks/network_service.dart';
import 'package:get_storage/get_storage.dart';
import 'package:mw_clothing_app/utils/constants/local_storage_key_strings.dart';
import '../../../utils/dependency_locator.dart';

abstract class VerifyOtpRepo {
  Future<dynamic> verifyOtp(String number, String otp);
  // Future<dynamic> checkClientExists(String number, String clientId);
}

class VerifyOtpRepoImpl extends VerifyOtpRepo {
  final NetworkService _networkService;

  VerifyOtpRepoImpl({NetworkService? service})
    : _networkService = service ?? getIt<NetworkService>();

  @override
  Future<dynamic> verifyOtp(String number, String otp) async {
    try {
      final String storedClientId = GetStorage().read(LocalStorageKeyStrings.signUpClientId) ?? "38ba8938-a9fc-4659-a606-d3c5a069ea86";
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

  // @override
  // Future<dynamic> checkClientExists(String number, String clientId) async {
  //   try {
  //     final String? publicToken = GetStorage().read('public_token') ?? 
  //                                 GetStorage().read('publicToken') ?? 
  //                                 GetStorage().read(LocalStorageKeyStrings.publicToken);
  //     final response = await _networkService.postRequest(
  //       EndPoint.clientExistsUrl(clientId),
  //       body: {
  //         "phone": number,
  //         "client_id": clientId,
  //       },
  //       headers: {
  //         if (publicToken != null) HttpHeaders.authorizationHeader: "Bearer $publicToken",
  //       },
  //     );
  //     return response;
  //   } catch (e) {
  //     rethrow;
  //   }
  // }
}
