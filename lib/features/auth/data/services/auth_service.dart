import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/parent_models.dart';
import '../models/teacher_models.dart';

/// Authentication service for API calls
/// Handles parent and teacher login, profile fetching
class AuthService {
  final Dio _dio;

  AuthService({Dio? dio}) : _dio = dio ?? DioClient().dio;

  /// Parent login
  /// Returns ParentLoginResponse with token and parent info
  ///
  /// [parentId] is only sent after the API reports several accounts for the
  /// same [phone] and [password] (`409`).
  /// [deviceId] - Optional FCM device token for push notifications
  Future<ParentLoginResponse> parentLogin({
    required String phone,
    required String password,
    String? parentId,
    String? deviceId,
  }) async {
    try {
      final request = ParentLoginRequest(
        phone: phone,
        parentId: parentId,
        password: password,
        deviceId: deviceId,
      );

      final response = await _dio.post(
        ApiEndpoints.parentLogin,
        data: request.toJson(),
      );

      final data = response.data;
      if (data is! Map) {
        throw const ApiException(
          kind: ApiErrorKind.unknown,
          message:
              'The server returned an unexpected response. Please try again.',
        );
      }

      return ParentLoginResponse.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        final data = e.response?.data;
        if (data is Map) {
          final map = Map<String, dynamic>.from(data);
          final accounts = ParentLoginAccount.listFromJson(map['accounts']);
          if (accounts.isNotEmpty) {
            final message = map['message']?.toString().trim() ?? '';
            throw ParentLoginAmbiguousException(
              message: message.isNotEmpty
                  ? message
                  : 'This number has more than one account. Choose one.',
              accounts: accounts,
            );
          }
        }
      }
      throw ApiException.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw Exception('Unexpected error during parent login: $e');
    }
  }

  /// Teacher login
  /// Returns TeacherLoginResponse with token and teacher info
  ///
  /// [deviceId] - Optional FCM device token for push notifications
  Future<TeacherLoginResponse> teacherLogin({
    required String email,
    required String password,
    String? deviceId,
  }) async {
    try {
      final request = TeacherLoginRequest(
        email: email,
        password: password,
        deviceId: deviceId,
      );

      final response = await _dio.post(
        ApiEndpoints.teacherLogin,
        data: request.toJson(),
      );

      return TeacherLoginResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('Unexpected error during teacher login: $e');
    }
  }

  /// Register a refreshed FCM token for the signed-in teacher.
  Future<void> registerTeacherDeviceToken(String deviceId) async {
    await _registerDeviceToken(ApiEndpoints.teacherDeviceToken, deviceId);
  }

  /// Register a refreshed FCM token for the signed-in parent.
  Future<void> registerParentDeviceToken(String deviceId) async {
    await _registerDeviceToken(ApiEndpoints.parentDeviceToken, deviceId);
  }

  Future<void> _registerDeviceToken(String path, String deviceId) async {
    final normalized = deviceId.trim();
    if (normalized.isEmpty) return;

    try {
      await _dio.post(path, data: {'device_id': normalized});
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('Unexpected error registering device token: $e');
    }
  }

  /// Get parent profile
  /// Requires authentication token (handled by interceptor)
  Future<ParentUser> getParentProfile() async {
    try {
      final response = await _dio.get(ApiEndpoints.parentMe);

      final data = response.data as Map<String, dynamic>;
      return ParentUser.fromJson(data['parent'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('Unexpected error fetching parent profile: $e');
    }
  }

  /// Get teacher profile
  /// Requires authentication token (handled by interceptor)
  Future<TeacherUserWithDetails> getTeacherProfile() async {
    try {
      final response = await _dio.get(ApiEndpoints.teacherMe);

      final data = response.data as Map<String, dynamic>;
      // API response structure: { "user": { ... } }
      return TeacherUserWithDetails.fromJson(
        data['user'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('Unexpected error fetching teacher profile: $e');
    }
  }

  /// Update parent profile
  Future<void> updateParentProfile(Map<String, dynamic> data) async {
    try {
      await _dio.put(ApiEndpoints.parentProfileUpdate, data: data);
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('Unexpected error updating parent profile: $e');
    }
  }

  /// Update teacher profile
  Future<void> updateTeacherProfile(Map<String, dynamic> data) async {
    try {
      await _dio.put(ApiEndpoints.teacherProfileUpdate, data: data);
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('Unexpected error updating teacher profile: $e');
    }
  }

  /// Get parent's students list
  /// Requires authentication token (handled by interceptor)
  Future<GetStudentsResponse> getParentStudents() async {
    try {
      final response = await _dio.get(ApiEndpoints.parentStudents);

      return GetStudentsResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('Unexpected error fetching students: $e');
    }
  }

  /// Handle Dio exceptions and return user-friendly error messages
  String _handleDioException(DioException e) {
    if (e.response != null) {
      final statusCode = e.response!.statusCode;
      final data = e.response!.data;

      switch (statusCode) {
        case 400:
          return 'Invalid request. Please check your input.';
        case 401:
          return 'Invalid credentials. Please try again.';
        case 403:
          return 'Access denied. You do not have permission.';
        case 404:
          return 'Service not found. Please contact support.';
        case 422:
          // Extract validation errors if available
          if (data is Map && data.containsKey('message')) {
            return data['message'] as String;
          }
          return 'Validation error. Please check your input.';
        case 500:
          return 'Server error. Please try again later.';
        case 503:
          return 'Service unavailable. Please try again later.';
        default:
          return 'An error occurred. Please try again.';
      }
    } else if (e.type == DioExceptionType.connectionTimeout) {
      return 'Connection timeout. Please check your internet.';
    } else if (e.type == DioExceptionType.receiveTimeout) {
      return 'Server is taking too long to respond.';
    } else if (e.type == DioExceptionType.connectionError) {
      return 'No internet connection. Please check your network.';
    } else {
      return 'Network error. Please check your connection.';
    }
  }
}
