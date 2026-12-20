import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_auth_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_auth_result.dart';

class _StubResponse {
  const _StubResponse(this.statusCode, this.data);

  final int statusCode;
  final dynamic data;
}

class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(List<_StubResponse> responses)
    : _responses = List.of(responses);

  final List<_StubResponse> _responses;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final response = _responses.length > 1
        ? _responses.removeAt(0)
        : _responses.first;
    return ResponseBody.fromString(
      jsonEncode(response.data),
      response.statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> _meData() {
  return {
    'user': {
      'id': 1,
      'name': 'School Manager',
      'email': 'manager@example.com',
      'avatar_url': null,
      'roles': ['school-admin'],
    },
    'school': {
      'id': 1,
      'name': 'Demo School',
      'email': null,
      'phone': '01700000000',
      'address': 'Dhaka',
      'logo_url': null,
      'is_active': true,
    },
    'features': ['student_attendance'],
    'access': null,
    'menu': [
      {
        'type': 'link',
        'label': 'Dashboard',
        'api_path': '/api/v1/admin/dashboard',
      },
    ],
  };
}

AdminAuthService _service(
  _RecordingAdapter adapter, {
  List<Duration> retryDelays = const [Duration.zero, Duration.zero],
}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.httpClientAdapter = adapter;
  return AdminAuthService(
    dio: dio,
    retryDelays: retryDelays,
    sleep: (_) async {},
  );
}

void main() {
  test('login sends credentials and device id and parses session', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {
        'success': true,
        'data': {'token': 'admin-token', 'token_type': 'Bearer', ..._meData()},
      }),
    ]);
    final service = _service(adapter);

    final result = await service.login(
      email: ' manager@example.com ',
      password: 'secret',
      deviceId: 'fcm-token',
    );

    expect(result.token, 'admin-token');
    expect(result.session.user.name, 'School Manager');
    expect(result.session.school.name, 'Demo School');
    expect(result.session.features, {'student_attendance'});
    expect(adapter.requests, hasLength(1));
    expect(adapter.requests.single.path, '/admin/login');
    expect(adapter.requests.single.data, {
      'email': 'manager@example.com',
      'password': 'secret',
      'device_id': 'fcm-token',
    });
  });

  test('login does not retry server errors', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(500, {'success': false, 'message': 'Server failed'}),
    ]);
    final service = _service(adapter);

    await expectLater(
      service.login(email: 'a@example.com', password: 'secret'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.kind,
          'kind',
          ApiErrorKind.server,
        ),
      ),
    );
    expect(adapter.requests, hasLength(1));
  });

  test('login rejects malformed success response', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {
        'success': true,
        'data': {'user': _meData()['user']},
      }),
    ]);
    final service = _service(adapter);

    await expectLater(
      service.login(email: 'a@example.com', password: 'secret'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.message,
          'message',
          'The server returned an unexpected response. Please try again.',
        ),
      ),
    );
  });

  test('getMe retries transient errors and then succeeds', () async {
    final delays = <Duration>[];
    final adapter = _RecordingAdapter([
      _StubResponse(503, {'success': false, 'message': 'Unavailable'}),
      _StubResponse(500, {'success': false, 'message': 'Server error'}),
      _StubResponse(200, {'success': true, 'data': _meData()}),
    ]);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.httpClientAdapter = adapter;
    final service = AdminAuthService(
      dio: dio,
      retryDelays: const [
        Duration(milliseconds: 10),
        Duration(milliseconds: 20),
      ],
      sleep: (duration) async => delays.add(duration),
    );

    final session = await service.getMe();

    expect(session.user.name, 'School Manager');
    expect(adapter.requests, hasLength(3));
    expect(delays, [
      const Duration(milliseconds: 10),
      const Duration(milliseconds: 20),
    ]);
  });

  test('getMe stops after retry budget is exhausted', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(500, {'success': false, 'message': 'Server error'}),
    ]);
    final service = _service(adapter, retryDelays: const [Duration.zero]);

    await expectLater(
      service.getMe(),
      throwsA(
        isA<ApiException>().having(
          (error) => error.kind,
          'kind',
          ApiErrorKind.server,
        ),
      ),
    );
    expect(adapter.requests, hasLength(2));
  });

  test('getMe does not retry forbidden errors', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(403, {
        'success': false,
        'message': 'Access denied',
        'feature': 'students',
      }),
    ]);
    final service = _service(adapter);

    await expectLater(
      service.getMe(),
      throwsA(
        isA<ApiException>().having(
          (error) => error.feature,
          'feature',
          'students',
        ),
      ),
    );
    expect(adapter.requests, hasLength(1));
  });

  test('registerDeviceToken treats 403 as non-fatal limitation', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(403, {
        'success': false,
        'message': 'This action is unauthorized.',
      }),
    ]);
    final service = _service(adapter);

    final result = await service.registerDeviceToken('fcm-token');

    expect(result.status, AdminDeviceTokenStatus.forbidden);
    expect(result.isForbidden, isTrue);
    expect(result.shouldReport, isTrue);
    expect(result.message, 'This action is unauthorized.');
    expect(adapter.requests.single.path, '/admin/device-token');
    expect(adapter.requests.single.data, {'device_id': 'fcm-token'});
  });

  test('registerDeviceToken reports registered and skipped states', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {'success': true, 'message': 'Saved'}),
    ]);
    final service = _service(adapter);

    final registered = await service.registerDeviceToken('fcm-token');
    final skipped = await service.registerDeviceToken('   ');

    expect(registered.isRegistered, isTrue);
    expect(registered.shouldReport, isFalse);
    expect(skipped.status, AdminDeviceTokenStatus.skipped);
    expect(adapter.requests, hasLength(1));
  });

  test('logout calls server endpoint without retry', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {'success': true, 'message': 'Signed out'}),
    ]);
    final service = _service(adapter);

    await service.logout();

    expect(adapter.requests, hasLength(1));
    expect(adapter.requests.single.method, 'POST');
    expect(adapter.requests.single.path, '/admin/logout');
  });
}
