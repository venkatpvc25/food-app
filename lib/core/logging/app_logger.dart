import 'dart:developer' as developer;

import 'package:dio/dio.dart';

import '../network/api_exception.dart';

class AppLogger {
  static void info(String message, {String name = 'app'}) {
    developer.log(message, name: name);
  }

  static void error(
    String message, {
    String name = 'app',
    Object? error,
    StackTrace? stackTrace,
  }) {
    final errorMessage = _errorMessage(error);
    developer.log(
      errorMessage == null ? message : '$message: $errorMessage',
      name: name,
      level: 1000,
    );
  }

  static String? _errorMessage(Object? error) {
    if (error == null) {
      return null;
    }
    if (error is ApiException) {
      return error.message;
    }
    if (error is DioException) {
      final innerError = error.error;
      if (innerError is ApiException) {
        return innerError.message;
      }
      final responseData = error.response?.data;
      if (responseData is Map<String, dynamic>) {
        return responseData['message']?.toString() ?? 'Request failed';
      }
      return error.message ?? 'Network request failed';
    }
    return error.toString();
  }
}
