import 'package:dio/dio.dart';
import 'package:mobile/core/config/app_config.dart';
import 'package:mobile/core/errors/exceptions.dart';
import 'package:mobile/core/storage/secure_storage_service.dart';
import 'package:mobile/core/utils/app_logger.dart';

/// Central API client wrapping [Dio] with base configuration,
/// Sanctum authentication interceptor, and contract-aligned error handling.
class ApiClient {
  ApiClient({required AppConfig config, required this.tokenStorage, Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: config.apiBaseUrl,
              connectTimeout: config.connectTimeout,
              receiveTimeout: config.receiveTimeout,
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
            ),
          ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Attach Sanctum Bearer token if present
          final token = await tokenStorage.readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          AppLogger.debug('HTTP [${options.method}] -> ${options.uri.path}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          AppLogger.debug(
            'HTTP [${response.statusCode}] <- ${response.requestOptions.uri.path}',
          );
          return handler.next(response);
        },
        onError: (DioException error, handler) {
          AppLogger.warning(
            'HTTP Error [${error.response?.statusCode}] on ${error.requestOptions.uri.path}',
          );
          return handler.next(error);
        },
      ),
    );
  }

  final Dio _dio;
  final TokenStorage tokenStorage;

  Dio get client => _dio;

  /// Helper to execute network calls and map [DioException] to domain-ready [AppException].
  Future<Response<T>> send<T>(
    Future<Response<T>> Function(Dio dio) request,
  ) async {
    try {
      return await request(_dio);
    } on DioException catch (e) {
      throw mapDioException(e);
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(e.toString());
    }
  }

  /// Maps [DioException] to standard [AppException] according to the API contract.
  static AppException mapDioException(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return const NetworkException(
        'Connection timed out or network is unavailable.',
      );
    }

    final response = error.response;
    if (response == null) {
      return NetworkException(error.message ?? 'Network connection failed.');
    }

    final statusCode = response.statusCode ?? 500;
    final data = response.data;

    String message = 'A server error occurred.';
    Map<String, List<String>> fieldErrors = {};

    if (data is Map<String, dynamic>) {
      if (data['message'] is String) {
        message = data['message'] as String;
      }

      if (data['errors'] is Map) {
        final rawErrors = data['errors'] as Map<dynamic, dynamic>;
        fieldErrors = rawErrors.map((key, value) {
          if (value is List) {
            return MapEntry(
              key.toString(),
              value.map((e) => e.toString()).toList(),
            );
          }
          return MapEntry(key.toString(), [value.toString()]);
        });
      }
    }

    switch (statusCode) {
      case 401:
      case 403:
        return AuthException(message);
      case 404:
        return NotFoundException(message);
      case 422:
        return ValidationException(message, fieldErrors: fieldErrors);
      default:
        return ServerException(message, statusCode: statusCode);
    }
  }
}
