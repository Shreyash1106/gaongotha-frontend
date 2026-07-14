import 'package:flutter/foundation.dart';

class LoggerService {
  const LoggerService._();

  static void log(dynamic message) {
    if (kDebugMode) {
      debugPrint('DEBUG: $message');
    }
  }

  static void error(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      debugPrint('ERROR: $message${error != null ? "\nError: $error" : ""}${stackTrace != null ? "\nStackTrace: $stackTrace" : ""}');
    }
  }

  static void info(dynamic message) {
    if (kDebugMode) {
      debugPrint('INFO: $message');
    }
  }
}
