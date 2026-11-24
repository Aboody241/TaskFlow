import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/errors/exceptions.dart';
import 'package:mobile/core/network/api_client.dart';

void main() {
  group('ApiClient.mapDioException', () {
    test('maps connection timeout to NetworkException', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionTimeout,
      );

      final result = ApiClient.mapDioException(dioException);
      expect(result, isA<NetworkException>());
    });

    test(
      'maps sendTimeout, receiveTimeout, connectionError to NetworkException',
      () {
        final sendTimeout = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.sendTimeout,
        );
        final receiveTimeout = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.receiveTimeout,
        );
        final connError = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.connectionError,
        );

        expect(ApiClient.mapDioException(sendTimeout), isA<NetworkException>());
        expect(
          ApiClient.mapDioException(receiveTimeout),
          isA<NetworkException>(),
        );
        expect(ApiClient.mapDioException(connError), isA<NetworkException>());
      },
    );

    test('maps null response to NetworkException with message', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        message: 'No internet connection',
      );

      final result = ApiClient.mapDioException(dioException);
      expect(result, isA<NetworkException>());
      expect(result.message, 'No internet connection');
    });

    test('maps 401 response to AuthException', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/auth/me'),
        response: Response(
          requestOptions: RequestOptions(path: '/auth/me'),
          statusCode: 401,
          data: {'message': 'Unauthenticated.'},
        ),
      );

      final result = ApiClient.mapDioException(dioException);
      expect(result, isA<AuthException>());
      expect(result.message, 'Unauthenticated.');
    });

    test('maps 403 response to AuthException', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/projects/123'),
        response: Response(
          requestOptions: RequestOptions(path: '/projects/123'),
          statusCode: 403,
          data: {'message': 'This action is unauthorized.'},
        ),
      );

      final result = ApiClient.mapDioException(dioException);
      expect(result, isA<AuthException>());
      expect(result.message, 'This action is unauthorized.');
    });

    test('maps 404 response to NotFoundException', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/tasks/123'),
        response: Response(
          requestOptions: RequestOptions(path: '/tasks/123'),
          statusCode: 404,
          data: {'message': 'Task not found.'},
        ),
      );

      final result = ApiClient.mapDioException(dioException);
      expect(result, isA<NotFoundException>());
    });

    test(
      'maps 422 validation response with field errors to ValidationException',
      () {
        final dioException = DioException(
          requestOptions: RequestOptions(path: '/tasks'),
          response: Response(
            requestOptions: RequestOptions(path: '/tasks'),
            statusCode: 422,
            data: {
              'success': false,
              'message': 'The given data was invalid.',
              'errors': {
                'title': ['The title field is required.'],
                'status': 'Invalid status selected',
              },
            },
          ),
        );

        final result = ApiClient.mapDioException(dioException);
        expect(result, isA<ValidationException>());
        final validationEx = result as ValidationException;
        expect(validationEx.message, 'The given data was invalid.');
        expect(validationEx.fieldErrors['title'], [
          'The title field is required.',
        ]);
        expect(validationEx.fieldErrors['status'], ['Invalid status selected']);
      },
    );

    test('maps 500 response to ServerException', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/tasks'),
        response: Response(
          requestOptions: RequestOptions(path: '/tasks'),
          statusCode: 500,
          data: {'message': 'Internal server error.'},
        ),
      );

      final result = ApiClient.mapDioException(dioException);
      expect(result, isA<ServerException>());
      expect((result as ServerException).statusCode, 500);
    });

    test(
      'maps 502/503 response to ServerException with corresponding code',
      () {
        final dioException = DioException(
          requestOptions: RequestOptions(path: '/tasks'),
          response: Response(
            requestOptions: RequestOptions(path: '/tasks'),
            statusCode: 503,
            data: {'message': 'Service Unavailable.'},
          ),
        );

        final result = ApiClient.mapDioException(dioException);
        expect(result, isA<ServerException>());
        expect((result as ServerException).statusCode, 503);
        expect(result.message, 'Service Unavailable.');
      },
    );
  });
}
