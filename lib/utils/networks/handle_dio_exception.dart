import 'package:dio/dio.dart';

import 'toast_services/toast_services.dart';

class DioExceptionHandler {
  DioExceptionHandler._();

  static final DioExceptionHandler _instance = DioExceptionHandler._();

  static DioExceptionHandler get instance => _instance;

  // 🔹 Method to handle exceptions and show toast
  void handle(DioException e) {
    String message = getErrorMessage(e);
    ToastServices.error('Error', message);
  }

  String getErrorMessage(dynamic e) {
    if (e is DioException) {
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
          return 'Connection timeout with API server';
        case DioExceptionType.sendTimeout:
          return 'Send timeout in connection with API server';
        case DioExceptionType.receiveTimeout:
          return 'Receive timeout in connection with API server';
        case DioExceptionType.badCertificate:
          return 'Bad certificate';
        case DioExceptionType.badResponse:
          return _handleBadResponse(e.response);
        case DioExceptionType.cancel:
          return 'Request to API server was cancelled';
        case DioExceptionType.connectionError:
          return 'Network error: No internet connection';
        case DioExceptionType.unknown:
          return 'Unexpected error occurred';
        default:
          return 'Unexpected error occurred';
      }
    }
    return e.toString();
  }

  String _handleBadResponse(Response? response) {
    if (response == null) return 'Unexpected error occurred';

    final statusCode = response.statusCode;
    final data = response.data;

    if (statusCode == 404) {
      return 'Data not found';
    }

    // Try to extract server message for other errors
    if (data is Map) {
      final String? serverMsg = data['message'] ?? data['error'];
      if (serverMsg != null && serverMsg.isNotEmpty) {
        if (serverMsg.toLowerCase().contains('route') && serverMsg.toLowerCase().contains('not found')) {
          return 'Resource not found';
        }
        return serverMsg;
      }
    }

    switch (statusCode) {
      case 400:
        return 'Bad request';
      case 401:
        return 'Unauthorized';
      case 403:
        return 'Forbidden';
      case 500:
        return 'Internal server error';
      case 502:
        return 'Bad gateway';
      default:
        return 'Error occurred with status code: $statusCode';
    }
  }
}

