import 'package:dio/dio.dart';

import '../logging/app_logger.dart';
import '../models/app_models.dart';
import '../storage/token_storage.dart';
import 'api_exception.dart';

class ApiClient {
  static const String _baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080',
  );
  ApiClient({required TokenStorage tokenStorage})
    : _tokenStorage = tokenStorage,
      _dio = Dio(
        BaseOptions(
          baseUrl: _baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          sendTimeout: const Duration(seconds: 15),
          headers: const {'Content-Type': 'application/json'},
        ),
      ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = _tokenStorage.accessToken;
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          AppLogger.info(
            '${options.method} ${options.path}',
            name: 'api.request',
          );
          handler.next(options);
        },
        onError: (error, handler) async {
          if (_shouldRefresh(error)) {
            AppLogger.info(
              'Refreshing access token after 401 for ${error.requestOptions.path}',
              name: 'api.auth',
            );
            try {
              final session = await _refreshSession();
              await _tokenStorage.saveSession(session);
              final retryRequest = await _dio.fetch<dynamic>(
                error.requestOptions.copyWith(
                  headers: {
                    ...error.requestOptions.headers,
                    'Authorization': 'Bearer ${session.accessToken}',
                  },
                  extra: {...error.requestOptions.extra, 'retried': true},
                ),
              );
              AppLogger.info(
                'Retry succeeded for ${error.requestOptions.path}',
                name: 'api.auth',
              );
              return handler.resolve(retryRequest);
            } on ApiException {
              AppLogger.error(
                'Refresh token request failed, clearing session',
                name: 'api.auth',
              );
              await _tokenStorage.clear();
            } catch (_) {
              AppLogger.error(
                'Unexpected refresh failure, clearing session',
                name: 'api.auth',
              );
              await _tokenStorage.clear();
            }
          }
          AppLogger.error(
            'Request failed for ${error.requestOptions.method} ${error.requestOptions.path}',
            name: 'api.error',
            error: error.error ?? error,
            stackTrace: error.stackTrace,
          );
          handler.next(_mapError(error));
        },
      ),
    );
  }

  final Dio _dio;
  final TokenStorage _tokenStorage;

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );
      return _unwrap(response.data);
    } on DioException catch (error) {
      throw _readableException(error);
    }
  }

  Future<dynamic> post(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
      );
      return _unwrap(response.data);
    } on DioException catch (error) {
      throw _readableException(error);
    }
  }

  Future<dynamic> patch(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.patch<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
      );
      return _unwrap(response.data);
    } on DioException catch (error) {
      throw _readableException(error);
    }
  }

  Future<dynamic> put(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.put<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
      );
      return _unwrap(response.data);
    } on DioException catch (error) {
      throw _readableException(error);
    }
  }

  Future<dynamic> delete(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.delete<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
      );
      return _unwrap(response.data);
    } on DioException catch (error) {
      throw _readableException(error);
    }
  }

  bool _shouldRefresh(DioException error) {
    return error.response?.statusCode == 401 &&
        error.requestOptions.extra['retried'] != true &&
        (_tokenStorage.refreshToken?.isNotEmpty ?? false) &&
        !error.requestOptions.path.contains('/auth/refresh');
  }

  Future<AuthSession> _refreshSession() async {
    final refreshToken = _tokenStorage.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) {
      throw const ApiException(message: 'Session expired');
    }
    AppLogger.info('Sending refresh token request', name: 'api.auth');
    final refreshDio = Dio(_dio.options);
    final response = await refreshDio.post<dynamic>(
      '/auth/refresh',
      data: {'refreshToken': refreshToken},
    );
    final data = _unwrap(response.data);
    if (data is! Map<String, dynamic>) {
      throw const ApiException(message: 'Invalid refresh response');
    }
    AppLogger.info('Refresh token request succeeded', name: 'api.auth');
    return AuthSession.fromJson(data);
  }

  dynamic _unwrap(dynamic body) {
    if (body is Map<String, dynamic>) {
      final success = body['success'];
      if (success == false) {
        throw ApiException(
          message: body['message']?.toString() ?? 'Request failed',
          code: body['code']?.toString(),
        );
      }
      if (body.containsKey('data')) {
        return body['data'];
      }
    }
    return body;
  }

  DioException _mapError(DioException error) {
    if (error.error is ApiException) {
      return error;
    }
    final responseData = error.response?.data;
    if (responseData is Map<String, dynamic>) {
      return error.copyWith(
        error: ApiException(
          message: responseData['message']?.toString() ?? 'Request failed',
          code: responseData['code']?.toString(),
          statusCode: error.response?.statusCode,
        ),
      );
    }
    return error.copyWith(
      error: ApiException(
        message: error.message ?? 'Network request failed',
        statusCode: error.response?.statusCode,
      ),
    );
  }

  ApiException _readableException(DioException error) {
    final mappedError = error.error;
    if (mappedError is ApiException) {
      return mappedError;
    }
    final responseData = error.response?.data;
    if (responseData is Map<String, dynamic>) {
      return ApiException(
        message: responseData['message']?.toString() ?? 'Request failed',
        code: responseData['code']?.toString(),
        statusCode: error.response?.statusCode,
      );
    }
    return ApiException(
      message: error.message ?? 'Network request failed',
      statusCode: error.response?.statusCode,
    );
  }
}
