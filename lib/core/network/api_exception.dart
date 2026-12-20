import 'package:dio/dio.dart';

import 'connectivity_interceptor.dart';

enum ApiErrorKind {
  network,
  timeout,
  cancelled,
  unauthorized,
  forbidden,
  validation,
  notFound,
  badRequest,
  server,
  unknown,
}

class ApiException implements Exception {
  final ApiErrorKind kind;
  final int? statusCode;
  final String message;
  final Map<String, List<String>> fieldErrors;
  final String? feature;
  final String? redirectTo;

  const ApiException({
    required this.kind,
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
    this.feature,
    this.redirectTo,
  });

  bool get isUnauthorized => kind == ApiErrorKind.unauthorized;
  bool get isForbidden => kind == ApiErrorKind.forbidden;
  bool get isValidation => kind == ApiErrorKind.validation;
  bool get isNetwork => kind == ApiErrorKind.network;
  bool get isTimeout => kind == ApiErrorKind.timeout;
  bool get isCancelled => kind == ApiErrorKind.cancelled;
  bool get isServerError => kind == ApiErrorKind.server;

  String? firstFieldError(String field) {
    final errors = fieldErrors[field];
    if (errors == null || errors.isEmpty) return null;
    return errors.first;
  }

  factory ApiException.fromDioException(DioException exception) {
    final existingError = exception.error;
    if (existingError is ApiException) return existingError;

    final response = exception.response;
    if (response != null) {
      return ApiException.fromResponse(response.statusCode, response.data);
    }

    if (existingError is NoInternetException ||
        exception.type == DioExceptionType.connectionError) {
      final message = existingError is NoInternetException
          ? existingError.message
          : 'No internet connection. Please check your network.';
      return ApiException(kind: ApiErrorKind.network, message: message);
    }

    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          kind: ApiErrorKind.timeout,
          message: 'The request timed out. Please try again.',
        );
      case DioExceptionType.cancel:
        return const ApiException(
          kind: ApiErrorKind.cancelled,
          message: 'The request was cancelled.',
        );
      case DioExceptionType.badCertificate:
      case DioExceptionType.connectionError:
        return const ApiException(
          kind: ApiErrorKind.network,
          message: 'No internet connection. Please check your network.',
        );
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        return const ApiException(
          kind: ApiErrorKind.unknown,
          message: 'Something went wrong. Please try again.',
        );
    }
  }

  factory ApiException.fromResponse(int? statusCode, dynamic data) {
    final envelope = data is Map ? data : null;
    final rawMessage = envelope?['message']?.toString().trim();
    final fieldErrors = _parseErrors(envelope?['errors']);
    final feature = _nonEmptyString(envelope?['feature']);
    final redirectTo = _nonEmptyString(envelope?['redirect_to']);
    final kind = _kindForStatus(statusCode);

    final message = rawMessage != null && rawMessage.isNotEmpty
        ? rawMessage
        : _defaultMessage(kind, feature: feature);

    return ApiException(
      kind: kind,
      statusCode: statusCode,
      message: message,
      fieldErrors: fieldErrors,
      feature: feature,
      redirectTo: redirectTo,
    );
  }

  static ApiErrorKind _kindForStatus(int? statusCode) {
    if (statusCode == null) return ApiErrorKind.unknown;
    if (statusCode == 401) return ApiErrorKind.unauthorized;
    if (statusCode == 403) return ApiErrorKind.forbidden;
    if (statusCode == 404) return ApiErrorKind.notFound;
    if (statusCode == 422) return ApiErrorKind.validation;
    if (statusCode >= 400 && statusCode < 500) return ApiErrorKind.badRequest;
    if (statusCode >= 500) return ApiErrorKind.server;
    return ApiErrorKind.unknown;
  }

  static String _defaultMessage(ApiErrorKind kind, {String? feature}) {
    switch (kind) {
      case ApiErrorKind.network:
        return 'No internet connection. Please check your network.';
      case ApiErrorKind.timeout:
        return 'The request timed out. Please try again.';
      case ApiErrorKind.cancelled:
        return 'The request was cancelled.';
      case ApiErrorKind.unauthorized:
        return 'Your session has expired. Please sign in again.';
      case ApiErrorKind.forbidden:
        return feature != null
            ? 'This feature is not available for your school.'
            : 'You do not have permission to do this.';
      case ApiErrorKind.validation:
        return 'Please check the highlighted fields.';
      case ApiErrorKind.notFound:
        return 'The requested item was not found.';
      case ApiErrorKind.badRequest:
        return 'The request could not be completed.';
      case ApiErrorKind.server:
        return 'Something went wrong on the server. Please try again.';
      case ApiErrorKind.unknown:
        return 'Something went wrong. Please try again.';
    }
  }

  static Map<String, List<String>> _parseErrors(dynamic value) {
    if (value is! Map) return const {};

    final result = <String, List<String>>{};
    value.forEach((key, rawErrors) {
      final field = key.toString();
      if (rawErrors is Iterable) {
        final messages = rawErrors
            .where((item) => item != null)
            .map((item) => item.toString())
            .where((item) => item.isNotEmpty)
            .toList(growable: false);
        if (messages.isNotEmpty) result[field] = messages;
      } else if (rawErrors != null) {
        final message = rawErrors.toString();
        if (message.isNotEmpty) result[field] = [message];
      }
    });
    return result;
  }

  static String? _nonEmptyString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  @override
  String toString() => message;
}
