import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/token_storage.dart';
import '../../models/admin_auth_result.dart';
import '../../models/admin_profile.dart';
import '../../models/admin_session.dart';

typedef AdminAuthSleep = Future<void> Function(Duration duration);

class AdminAuthService {
  static const List<Duration> _defaultRetryDelays = [
    Duration(milliseconds: 400),
    Duration(milliseconds: 900),
  ];

  final Dio _dio;
  final List<Duration> _retryDelays;
  final AdminAuthSleep _sleep;

  AdminAuthService({
    Dio? dio,
    List<Duration> retryDelays = _defaultRetryDelays,
    AdminAuthSleep? sleep,
  }) : _dio = dio ?? DioClient().dio,
       _retryDelays = List.unmodifiable(retryDelays),
       _sleep = sleep ?? _defaultSleep;

  static Future<void> _defaultSleep(Duration duration) =>
      Future<void>.delayed(duration);

  Future<AdminLoginResult> login({
    required String email,
    required String password,
    String? deviceId,
  }) async {
    try {
      final payload = <String, dynamic>{
        'email': email.trim(),
        'password': password,
      };
      final normalizedDeviceId = deviceId?.trim();
      if (normalizedDeviceId != null && normalizedDeviceId.isNotEmpty) {
        payload['device_id'] = normalizedDeviceId;
      }

      final response = await _dio.post(ApiEndpoints.adminLogin, data: payload);
      final data = _unwrapEnvelope(response.data);
      final token = data['token']?.toString().trim() ?? '';
      final session = AdminSession.tryParse(data);

      if (token.isEmpty) {
        throw _invalidResponse();
      }

      if (session != null) {
        return AdminLoginResult(token: token, session: session);
      }

      // The login response may contain only the token. Load the session from /me.
      final previousToken = await TokenStorage.getToken();
      await TokenStorage.saveToken(token);
      try {
        final loaded = await getMe();
        return AdminLoginResult(token: token, session: loaded);
      } catch (_) {
        if (previousToken == null || previousToken.isEmpty) {
          await TokenStorage.clearToken();
        } else {
          await TokenStorage.saveToken(previousToken);
        }
        rethrow;
      }
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw _unexpectedError();
    }
  }

  Future<AdminSession> getMe() async {
    var attempt = 0;

    while (true) {
      try {
        final response = await _dio.get(ApiEndpoints.adminMe);
        final data = _unwrapEnvelope(response.data);
        final session = AdminSession.tryParse(data);

        if (session == null) {
          throw _invalidResponse();
        }

        return session;
      } on DioException catch (error) {
        final apiError = ApiException.fromDioException(error);
        if (!_shouldRetry(apiError) || attempt >= _retryDelays.length) {
          throw apiError;
        }

        final delay = _retryDelays[attempt];
        attempt++;
        await _sleep(delay);
      } on ApiException {
        rethrow;
      } catch (_) {
        throw _unexpectedError();
      }
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post(ApiEndpoints.adminLogout);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw _unexpectedError();
    }
  }

  Future<AdminDeviceTokenResult> registerDeviceToken(String deviceId) async {
    final normalizedDeviceId = deviceId.trim();
    if (normalizedDeviceId.isEmpty) {
      return const AdminDeviceTokenResult.skipped();
    }

    try {
      await _dio.post(
        ApiEndpoints.adminDeviceToken,
        data: {'device_id': normalizedDeviceId},
      );
      return const AdminDeviceTokenResult.registered();
    } on DioException catch (error) {
      final apiError = ApiException.fromDioException(error);
      if (apiError.isForbidden) {
        return AdminDeviceTokenResult(
          status: AdminDeviceTokenStatus.forbidden,
          message: apiError.message,
          feature: apiError.feature,
        );
      }
      throw apiError;
    } on ApiException {
      rethrow;
    } catch (_) {
      throw _unexpectedError();
    }
  }

  Future<AdminProfile> getProfile() async {
    try {
      final response = await _dio.get(ApiEndpoints.adminProfile);
      final data = _unwrapEnvelope(response.data);
      return AdminProfile.fromJson(data);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw _unexpectedError();
    }
  }

  Future<AdminProfile> updateProfile({
    required String name,
    required String email,
  }) async {
    try {
      final response = await _dio.patch(
        ApiEndpoints.adminProfileUpdate,
        data: {'name': name.trim(), 'email': email.trim().toLowerCase()},
      );
      final raw = response.data;
      if (raw is! Map) throw _invalidResponse();
      final map = raw.map((key, value) => MapEntry(key.toString(), value));
      if (map['success'] == false) {
        throw ApiException.fromResponse(null, map);
      }
      final nested = map['data'];
      final data = nested is Map
          ? nested.map((key, value) => MapEntry(key.toString(), value))
          : map;
      if (data['success'] == false) {
        throw ApiException.fromResponse(null, data);
      }
      return AdminProfile.fromJson(
        data,
        fallbackName: name,
        fallbackEmail: email,
      );
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw _unexpectedError();
    }
  }

  Future<String?> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await _dio.put(
        ApiEndpoints.adminPassword,
        data: {
          'current_password': currentPassword,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );
      final data = response.data;
      if (data is Map) {
        final message = data['message']?.toString().trim();
        if (message != null && message.isNotEmpty) return message;
      }
      return null;
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw _unexpectedError();
    }
  }

  static Map<String, dynamic> _unwrapEnvelope(dynamic raw) {
    if (raw is! Map) throw _invalidResponse();

    final map = raw.map((key, value) => MapEntry(key.toString(), value));
    if (map['success'] == false) {
      throw ApiException.fromResponse(null, map);
    }

    final data = map['data'];
    if (data is Map) {
      final unwrapped = data.map(
        (key, value) => MapEntry(key.toString(), value),
      );
      if (unwrapped['success'] == false) {
        throw ApiException.fromResponse(null, unwrapped);
      }
      return unwrapped;
    }

    if (map['success'] == true) {
      throw _invalidResponse();
    }

    return map;
  }

  static bool _shouldRetry(ApiException error) {
    return error.isNetwork || error.isTimeout || error.isServerError;
  }

  static ApiException _invalidResponse() {
    return const ApiException(
      kind: ApiErrorKind.unknown,
      message: 'The server returned an unexpected response. Please try again.',
    );
  }

  static ApiException _unexpectedError() {
    return const ApiException(
      kind: ApiErrorKind.unknown,
      message: 'Something went wrong. Please try again.',
    );
  }
}
