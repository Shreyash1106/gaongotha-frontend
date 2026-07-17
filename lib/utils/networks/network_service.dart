import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:dio/dio.dart';
import '../../core/annotations/verified.dart';
import '../dependency_locator.dart';
import 'app_interceptor.dart';
import 'end_point.dart';
import '../../../../utils/misc/logger_service.dart';

@Verified(
  comments:
      'Network layer verified with base options and interceptor integration.',
  responsibility: Developer.jalindarJagtap,
  veriefiedBy: Developer.jalindarJagtap,
  impediments:
      'Need to handle API key rotation and token injection dynamically.',
  changeLogs: [
    ChangeLog(
      madeBy: Developer.jalindarJagtap,
      reason: 'Initial setup',
      description: 'Implemented base Dio configuration with interceptors.',
    ),
  ],
)
class NetworkService {
  NetworkService() {
    _dio = Dio(_getOptions())..interceptors.addAll({appInterceptor});
  }
  AppInterceptor appInterceptor = getIt();
  late Dio _dio;
  final String _platform = kIsWeb
      ? "web"
      : (Platform.isAndroid ? 'Android' : 'IOS');
  String get _baseUrl => EndPoint.appBaseUrl;

  Uri _buildUri(String url, {String? baseUrl, Map<String, dynamic>? queryParameters}) {
    LoggerService.log("Building URI for: $url (baseUrl: $baseUrl, params: $queryParameters)");
    
    Map<String, dynamic>? sanitizedParams;
    if (queryParameters != null) {
      sanitizedParams = queryParameters.map((key, value) {
        if (value is Iterable) {
          return MapEntry(key, value.map((v) => v.toString()).toList());
        }
        return MapEntry(key, value.toString());
      });
    }

    if (url.startsWith('http')) {
      final uri = Uri.parse(url);
      if (sanitizedParams == null || sanitizedParams.isEmpty) return uri;
      return uri.replace(
        queryParameters: {...uri.queryParameters, ...sanitizedParams},
      );
    }

    final String base = baseUrl ?? _baseUrl;
    if (base.contains('://')) {
      final baseUri = Uri.parse(base);
      String path;
      
      final String basePath = baseUri.path;
      if (url.startsWith('/')) {
        path = basePath.endsWith('/') ? basePath + url.substring(1) : basePath + url;
      } else {
        path = basePath.endsWith('/') ? basePath + url : (basePath.isEmpty ? url : "$basePath/$url");
      }
      
      final finalUri = baseUri.replace(
        path: path,
        queryParameters: sanitizedParams,
      );
      LoggerService.log("Final built URI (from scheme): ${finalUri.toString()}");
      return finalUri;
    }

    final finalUri = Uri.https(base, url, sanitizedParams);
    LoggerService.log("Final built URI (https authority): ${finalUri.toString()}");
    return finalUri;
  }

  void updateAuthToken(String token) {
    if (token.isEmpty) {
      _dio.options.headers.remove(HttpHeaders.authorizationHeader);
      return;
    }
    final cleanToken = token.startsWith('Bearer ') || token.startsWith('bearer ')
        ? token.substring(7).trim()
        : token.trim();
    _dio.options.headers[HttpHeaders.authorizationHeader] = 'Bearer $cleanToken';
  }

  BaseOptions _getOptions() => BaseOptions(
    headers: _getHeaders(),
    connectTimeout: const Duration(seconds: 60),
    receiveTimeout: const Duration(seconds: 60),
    sendTimeout: const Duration(seconds: 60),
  );

  Map<String, String?> _getHeaders() {
    String? apiKey = '';

    Map<String, String?> headers = {
      HttpHeaders.contentTypeHeader: 'application/json',
      HttpHeaders.userAgentHeader: 'dio',
      // 'api-key': apiKey,
      // 'platform': _platform,
    };

    /*  UserLogin? userLogin = _secureStorageNotifier.secureStorage.userLogin;
    String accessToken = userLogin?.accessToken ?? '';

    if (accessToken.isNotEmpty) {
      headers[HttpHeaders.authorizationHeader] = 'Bearer $accessToken';
    } */

    return headers;
  }

  Future<dynamic> getRequest(
    String url, {
    String? baseUrl,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? body,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
  }) async {
    if (!_dio.interceptors.any((i) => i is Logging)) {
      _dio.interceptors.add(Logging(_dio));
    }
    if (!_dio.interceptors.contains(appInterceptor)) {
      _dio.interceptors.add(appInterceptor);
    }

    Uri endpoint = _buildUri(url, baseUrl: baseUrl, queryParameters: queryParameters);

    // Prepare headers (use dio defaults)
    final requestHeaders = {
      ..._dio.options.headers,
      if (headers != null) ...headers,
    };

    // Build cURL for GET
    final curl = StringBuffer('curl -X GET "${endpoint.toString()}"');

    // Add headers
    requestHeaders.forEach((key, value) {
      curl.write(' -H "$key: $value"');
    });

    if (body != null) {
      final bodyJson = jsonEncode(body);
      curl.write(' -d \'$bodyJson\'');
    }

    LoggerService.log("CURL (GET) request: \n$curl\n");

    Response response = await _dio.getUri(
      endpoint,
      data: body,
      options: Options(headers: requestHeaders),
      cancelToken: cancelToken,
    );
    return response.data;
  }

  Future<dynamic> postRequest(
    String url, {
    Map<String, dynamic>? body,
    String? baseUrl,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
  }) async {
    if (!_dio.interceptors.any((i) => i is Logging)) {
      _dio.interceptors.add(Logging(_dio));
    }
    if (!_dio.interceptors.contains(appInterceptor)) {
      _dio.interceptors.add(appInterceptor);
    }

    Uri endpoint = _buildUri(url, baseUrl: baseUrl, queryParameters: queryParameters);

    // Prepare headers (use dio defaults if not set)
    final requestHeaders = {
      ..._dio.options.headers,
      if (headers != null) ...headers,
    };

    // Build cURL command for debugging
    final curlCommand = StringBuffer('curl -X POST "${endpoint.toString()}"');

    // Add headers
    requestHeaders.forEach((key, value) {
      curlCommand.write(' -H "$key: $value"');
    });

    // Add JSON body if available
    if (body != null && body.isNotEmpty) {
      final jsonBody = jsonEncode(body);
      curlCommand.write(" -d '$jsonBody'");
    }

    LoggerService.log("CURL (POST) request: \n$curlCommand\n");

    // Perform actual POST request
    Response response = await _dio.postUri(
      endpoint,
      data: body ?? {},
      options: Options(headers: requestHeaders),
      cancelToken: cancelToken,
    );

    if (response.data?.isNotEmpty ?? false) {
      return response.data;
    }

    return null;
  }

  Future<dynamic> postFormRequest(
    String url, {
    String? baseUrl,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    if (!_dio.interceptors.any((i) => i is Logging)) {
      _dio.interceptors.add(Logging(_dio));
    }
    if (!_dio.interceptors.contains(appInterceptor)) {
      _dio.interceptors.add(appInterceptor);
    }

    Uri endpoint = _buildUri(url, baseUrl: baseUrl, queryParameters: queryParameters);

    final formData = FormData.fromMap({});
    if (body != null) {
      formData.fields.addAll(
        body.entries.map((entry) {
          final value = entry.value;
          String stringValue;
          if (value is Map || value is List) {
            stringValue = jsonEncode(value);
          } else {
            stringValue = value.toString();
          }
          return MapEntry(entry.key, stringValue);
        }),
      );
    }

    LoggerService.log("CURL (POST FORM) request: \n${endpoint.toString()}\n");

    Response response = await _dio.postUri(
      endpoint,
      data: formData,
      cancelToken: cancelToken,
    );

    if (response.data?.isNotEmpty ?? false) {
      return response.data;
    }

    return null;
  }

  Future<dynamic> postFileRequest(
    String url, {
    String? baseUrl,
    String? filePath,
    List<int>? fileBytes,
    String? fileName,
    Function(double progress)? onProgress,
    Map<String, dynamic>? extraBody,
    CancelToken? cancelToken,
  }) async {
    if (!_dio.interceptors.any((i) => i is Logging)) {
      _dio.interceptors.add(Logging(_dio));
    }
    if (!_dio.interceptors.contains(appInterceptor)) {
      _dio.interceptors.add(appInterceptor);
    }

    MultipartFile? multipartFile;

    if (fileBytes != null && fileName != null) {
      multipartFile = MultipartFile.fromBytes(fileBytes, filename: fileName);
    } else if (filePath != null) {
      final file = File(filePath);
      if (!file.existsSync()) {
        throw Exception("File does not exist");
      }
      multipartFile = await MultipartFile.fromFile(
        filePath,
        filename: file.uri.pathSegments.last,
      );
    } else {
      throw Exception("File path or bytes must be provided");
    }

    final formData = FormData.fromMap({'file': multipartFile});
    if (extraBody != null) {
      formData.fields.addAll(
        extraBody.entries.map((entry) {
          final value = entry.value;
          String stringValue;
          if (value is Map || value is List) {
            stringValue = jsonEncode(value);
          } else {
            stringValue = value.toString();
          }
          return MapEntry(entry.key, stringValue);
        }),
      );
    }
    Uri endpoint = _buildUri(url, baseUrl: baseUrl);

    Response response = await _dio.postUri(
      endpoint,
      data: formData,
      cancelToken: cancelToken,
    );

    if (response.data?.isNotEmpty ?? false) {
      return response.data;
    }

    return null;
  }

  Future<dynamic> putRequest(
    String url, {
    Map<String, dynamic>? body,
    CancelToken? cancelToken,
  }) async {
    _dio.interceptors.addAll({Logging(_dio), appInterceptor});
    Uri endpoint = _buildUri(url);
    Response response = await _dio.putUri(
      endpoint,
      data: body ?? {},
      cancelToken: cancelToken,
    );

    return response.data;
  }

  Future<dynamic> patchRequest(
    String url, {
    Map<String, dynamic>? body,
    String? baseUrl,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
  }) async {
    if (!_dio.interceptors.any((i) => i is Logging)) {
      _dio.interceptors.add(Logging(_dio));
    }
    if (!_dio.interceptors.contains(appInterceptor)) {
      _dio.interceptors.add(appInterceptor);
    }

    Uri endpoint = _buildUri(url, baseUrl: baseUrl, queryParameters: queryParameters);

    final requestHeaders = {
      ..._dio.options.headers,
      if (headers != null) ...headers,
    };

    Response response = await _dio.patchUri(
      endpoint,
      data: body ?? {},
      options: Options(headers: requestHeaders),
      cancelToken: cancelToken,
    );

    return response.data;
  }

  Future<dynamic> deleteRequest(String url, {CancelToken? cancelToken}) async {
    _dio.interceptors.addAll({Logging(_dio), appInterceptor});
    Uri endpoint = _buildUri(url);
    Response response = await _dio.deleteUri(
      endpoint,
      cancelToken: cancelToken,
    );
    return response.data;
  }

  Future<Response> downloadFile(
    String url, {
    String? baseUrl,
    Map<String, dynamic>? queryParameters,
  }) async {
    if (!_dio.interceptors.any((i) => i is Logging)) {
      _dio.interceptors.add(Logging(_dio));
    }
    if (!_dio.interceptors.contains(appInterceptor)) {
      _dio.interceptors.add(appInterceptor);
    }

    Uri endpoint = _buildUri(url, baseUrl: baseUrl, queryParameters: queryParameters);

    LoggerService.log("Downloading file from: ${endpoint.toString()}");

    Response response = await _dio.getUri(
      endpoint,
      options: Options(
        responseType: ResponseType.bytes,
        followRedirects: false,
        validateStatus: (status) => status! < 500,
      ),
    );

    return response;
  }
}
