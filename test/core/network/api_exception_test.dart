import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/core/network/connectivity_interceptor.dart';

DioException _dioResponse(int statusCode, dynamic data) {
  final requestOptions = RequestOptions(path: '/admin/me');
  return DioException(
    requestOptions: requestOptions,
    response: Response<dynamic>(
      requestOptions: requestOptions,
      statusCode: statusCode,
      data: data,
    ),
  );
}

void main() {
  group('ApiException.fromResponse', () {
    test('parses forbidden feature error from envelope', () {
      final exception = ApiException.fromResponse(403, {
        'success': false,
        'message': 'This plan does not include the requested feature.',
        'feature': 'smart_attendance',
      });

      expect(exception.kind, ApiErrorKind.forbidden);
      expect(exception.isForbidden, isTrue);
      expect(exception.statusCode, 403);
      expect(exception.feature, 'smart_attendance');
      expect(
        exception.message,
        'This plan does not include the requested feature.',
      );
    });

    test('uses feature fallback when forbidden message is missing', () {
      final exception = ApiException.fromResponse(403, {
        'success': false,
        'feature': 'fees',
      });

      expect(exception.isForbidden, isTrue);
      expect(
        exception.message,
        'This feature is not available for your school.',
      );
    });

    test('parses validation errors and first field error', () {
      final exception = ApiException.fromResponse(422, {
        'success': false,
        'message': 'The email field is required.',
        'errors': {
          'email': ['The email field is required.'],
          'password': 'The password field is required.',
        },
      });

      expect(exception.kind, ApiErrorKind.validation);
      expect(exception.isValidation, isTrue);
      expect(
        exception.firstFieldError('email'),
        'The email field is required.',
      );
      expect(
        exception.firstFieldError('password'),
        'The password field is required.',
      );
      expect(exception.firstFieldError('missing'), isNull);
    });

    test('maps unauthorized and server responses safely', () {
      final unauthorized = ApiException.fromResponse(401, {
        'message': 'Unauthenticated.',
      });
      final server = ApiException.fromResponse(500, '<html>error</html>');

      expect(unauthorized.isUnauthorized, isTrue);
      expect(unauthorized.message, 'Unauthenticated.');
      expect(server.kind, ApiErrorKind.server);
      expect(
        server.message,
        'Something went wrong on the server. Please try again.',
      );
    });
  });

  group('ApiException.fromDioException', () {
    test('maps no internet errors', () {
      final exception = ApiException.fromDioException(
        DioException(
          requestOptions: RequestOptions(path: '/admin/me'),
          type: DioExceptionType.connectionError,
          error: NoInternetException(),
        ),
      );

      expect(exception.isNetwork, isTrue);
      expect(exception.message, 'No internet connection');
    });

    test('maps timeout errors', () {
      final exception = ApiException.fromDioException(
        DioException(
          requestOptions: RequestOptions(path: '/admin/me'),
          type: DioExceptionType.receiveTimeout,
        ),
      );

      expect(exception.isTimeout, isTrue);
      expect(exception.message, 'The request timed out. Please try again.');
    });

    test('maps response errors', () {
      final exception = ApiException.fromDioException(
        _dioResponse(404, {'message': 'Not found.'}),
      );

      expect(exception.kind, ApiErrorKind.notFound);
      expect(exception.message, 'Not found.');
    });
  });
}
