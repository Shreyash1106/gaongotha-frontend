import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import '../../core/annotations/verified.dart';
import '../constants/local_storage_key_strings.dart';
import 'api_logger.dart';
import 'end_point.dart';

@Verified(
  comments: 'Interceptor verified for request, response, and token refresh flow.',
  responsibility: Developer.jalindarJagtap,
  veriefiedBy: Developer.jalindarJagtap,
  impediments: 'Refresh token renewal logic pending integration with secure storage.',
  changeLogs: [
    ChangeLog(
      madeBy: Developer.jalindarJagtap,
      reason: 'Initial interceptor setup',
      description: 'Added request, response, and error handling for 401 refresh token logic.',
    ),
    ChangeLog(
      madeBy: Developer.jalindarJagtap,
      reason: 'Error handling improvement',
      description: 'Enhanced DioException management with retry logic scaffold.',
    ),
  ],
)
enum RefreshTokenStatus { active, expired, fail, pending }
 
enum ErrorCheckResults { end, retry, next, renewSession }
 
class AppInterceptor extends Interceptor {
  AppInterceptor(
    this._baseUrl,
  );
 
  final String _baseUrl;
 
  /*final Dio _retryDio = Dio();
  Dio? _dioWithCookies;
  bool _isRefreshAccessTokenPending = false; */
 
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final urlStr = options.uri.toString().toLowerCase();
    if (!urlStr.contains('amazonaws.com') && !urlStr.contains('storage.googleapis.com')) {
      final storage = GetStorage();
      final bool isGuest = storage.read(LocalStorageKeyStrings.userType) == 'guest';
      String? rawToken;
      if (isGuest) {
        rawToken = storage.read('public_token')?.toString() ?? 
                   storage.read('publicToken')?.toString() ?? 
                   storage.read(LocalStorageKeyStrings.publicToken)?.toString();
      }
      rawToken ??= storage.read(LocalStorageKeyStrings.accessToken)?.toString() ??
                   storage.read('access_token')?.toString() ??
                   storage.read('accessToken')?.toString();

      final existingHeader = options.headers[HttpHeaders.authorizationHeader]?.toString() ??
                             options.headers['authorization']?.toString() ??
                             options.headers['Authorization']?.toString();
      if (existingHeader != null && existingHeader.isNotEmpty) {
        rawToken ??= existingHeader;
      }

      if (rawToken != null && rawToken.isNotEmpty) {
        final cleanToken = (rawToken.startsWith('Bearer ') || rawToken.startsWith('bearer '))
            ? rawToken.substring(7).trim()
            : rawToken.trim();
        if (cleanToken.isNotEmpty) {
          options.headers[HttpHeaders.authorizationHeader] = 'Bearer $cleanToken';
          options.headers['Authorization'] = 'Bearer $cleanToken';
        }
      }
    }
    handler.next(options);
  }
 
  @override
  Future<void> onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    // _updateLocalRefreshToken(response: response);
    return handler.next(response);
  }
 
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Skip global 401/logout logic for OTP verification
    if (err.requestOptions.path.contains(EndPoint.verifyOtpUrl) ||
        err.requestOptions.path.contains(EndPoint.loginUrl) ||
        err.requestOptions.path
            .contains(EndPoint.verifyPasswordResetOtpUrl())) {
      return handler.next(err);
    }

    Response? response = err.response;
    if (err.response?.statusCode == 401) {
      String? newAccessToken;
 
      // Fetch login response from storage
      // Map<String, dynamic> loginResp = GetStorage().read(LocalStorageKeyStrings.loginResp)??{};
      // if (loginResp.isEmpty) {
      //   logout();
      //   return;
      // }
 
      // final loginResponse = LoginResponse.fromJson(loginResp);
      // final loginTime = DateTime.parse(loginResponse.response?.loginTime ?? '${DateTime.now()}');
      // final refreshExpiresIn = loginResponse.response?.refreshExpiresIn ?? 0;
 
      // Check if refresh token is expired
      // if (DateTime.now().difference(loginTime).inMinutes > refreshExpiresIn) {
      //   logout();
      //   return;
      // }
      final refreshToken = GetStorage().read<String>(LocalStorageKeyStrings.refreshToken);
      
      if (refreshToken == null) {
        logout();
        return;
      }

      newAccessToken = await onRequireRefreshAccessToken(refreshToken);
      if (newAccessToken == null){
        logout();
        return;
      }
      try {
        // Prepare refreshed request
        final requestOptions = err.response!.requestOptions;
        requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
 
        final dioRefresh = Dio(
          BaseOptions(
            baseUrl: requestOptions.baseUrl,
            headers: <String, String>{'accept': 'application/json'},
          ),
        );
 
        final response = await dioRefresh.request<dynamic>(
          requestOptions.path,
          data: requestOptions.data,
          queryParameters: requestOptions.queryParameters,
          options: Options(
            method: requestOptions.method,
            headers: requestOptions.headers,
          ),
        );
 
        return handler.resolve(response);
      } on DioException catch (e) {
        if (e.response?.statusCode == 401) {
          logout();
        }
      }
    }
 
    // if(err.type)
    handler.next(err);
  }
 //NetworkService _networkService = NetworkService(); 
   Future<String?> onRequireRefreshAccessToken( String refreshToken) async {
    try {
      const refreshTokenUrl = EndPoint.refreshTokenUrl;
      Uri uri;
      if (_baseUrl.contains('://')) {
        final baseUri = Uri.parse(_baseUrl);
        uri = baseUri.replace(path: refreshTokenUrl);
      } else {
        uri = Uri.https(_baseUrl, refreshTokenUrl);
      }
      final refreshDio = Dio(BaseOptions(
        validateStatus: (status) {
          return status != null && (status == 200 || status == 500);
        },
      ));
     
      final resp = await refreshDio.postUri(uri, data: {'refresh_token': refreshToken});
      if (resp.data != null && resp.data is Map<String, dynamic>) {
        final responseData = resp.data['response'] ?? resp.data;
        final accessToken = responseData['access_token'] ?? responseData['assess_token'] ?? responseData['accessToken'];
        final newRefreshToken = responseData['refresh_token'] ?? responseData['refreshToken'];

        if (responseData != null &&
            accessToken != null &&
            newRefreshToken != null) {
          final expiresIn = responseData['expires_in'];
          final refreshExpiresIn = responseData['refresh_expires_in'];
          final storage = GetStorage();
          storage.remove(LocalStorageKeyStrings.accessToken);
          storage.remove(LocalStorageKeyStrings.refreshToken);
          storage.write(LocalStorageKeyStrings.accessToken, "Bearer $accessToken");
          storage.write('access_token', accessToken);
          storage.write(LocalStorageKeyStrings.refreshToken, newRefreshToken);
          storage.write('refresh_token', newRefreshToken);
          final minimalLoginResponse = {
            "message": resp.data['message'] ?? "Token refreshed successfully",
            "response": {
              "access_token": accessToken,
              "refresh_token": newRefreshToken,
              "expires_in": expiresIn,
              "refresh_expires_in": refreshExpiresIn,
              "token_type": responseData['token_type'] ?? "Bearer",
              "loginTime": DateTime.now().toString(),
            }
          };
          // storage.write(LocalStorageKeyStrings.loginResp, minimalLoginResponse);
                  return accessToken;
        } else {
          log("Invalid response data structure: missing access_token or refresh_token");
        }
      } else {
        log("Invalid response format: ${resp.data}");
      }
      return null;
    } catch (e) {
      log('Error refreshing token: $e');
      return null;
    }
  }
}
 
 
logout() async {
  await GetStorage().erase();
  LocalStorageKeyStrings.appNavKey.currentContext!.go('/');
}
 
class Logging extends Interceptor {
  final Dio dio;
 
  Logging(this.dio);
 
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    ApiLogger.logDioRequest(options);
    return super.onRequest(options, handler);
  }
 
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    ApiLogger.logDioResponse(response);
    return super.onResponse(response, handler);
  }
 
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    ApiLogger.logDioError(err);
    return super.onError(err, handler);
  }
}
