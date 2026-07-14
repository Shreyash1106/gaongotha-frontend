import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';

abstract class RegisterRepo {
  Future<dynamic> registerUser({
    required Map<String, dynamic> data,
    required String clientId,
  });
}

class RegisterRepoImpl implements RegisterRepo {
  final NetworkService _service;

  RegisterRepoImpl({NetworkService? service})
    : _service = service ?? getIt<NetworkService>();

  @override
  Future<dynamic> registerUser({
    required Map<String, dynamic> data,
    required String clientId,
  }) async {
    try {
      final response = await _service.postRequest(
        EndPoint.registerUser(clientId),
        baseUrl: EndPoint.appBaseUrl,
        body: data,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }
}
