import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/core/network/api_interceptor.dart';
import 'package:pathshala_bondhu/core/network/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.statusCode, this.data);

  final int statusCode;
  final dynamic data;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      data is String ? data : jsonEncode(data),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('403 does not clear the token or admin cache', () async {
    SharedPreferences.setMockInitialValues({
      'auth_token': 'token',
      'admin_session_cache_v1': '{"user":{"id":"1","name":"Manager"}}',
    });
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.interceptors.add(ApiInterceptor());
    dio.httpClientAdapter = _StubAdapter(403, {'message': 'Forbidden'});

    await expectLater(dio.get('/admin/me'), throwsA(isA<DioException>()));
    expect(await TokenStorage.getToken(), 'token');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('admin_session_cache_v1'), isNotNull);
  });

  test('401 clears the token, role, user, and admin cache', () async {
    SharedPreferences.setMockInitialValues({
      'auth_token': 'token',
      'user_role': 'admin',
      'user_name': 'Manager',
      'admin_session_cache_v1': '{"user":{"id":"1","name":"Manager"}}',
    });
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.interceptors.add(ApiInterceptor());
    dio.httpClientAdapter = _StubAdapter(401, {'message': 'Unauthenticated'});

    await expectLater(dio.get('/admin/me'), throwsA(isA<DioException>()));
    expect(await TokenStorage.getToken(), isNull);
    expect(await TokenStorage.getUserRole(), isNull);
    expect(await TokenStorage.getUserName(), isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('admin_session_cache_v1'), isNull);
  });
}
