import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/features/auth/data/models/parent_models.dart';
import 'package:pathshala_bondhu/features/auth/data/services/auth_service.dart';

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
    final response = _responses.removeAt(0);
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

AuthService _service(_RecordingAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'));
  dio.httpClientAdapter = adapter;
  return AuthService(dio: dio);
}

Map<String, dynamic> _loginData() {
  return {
    'token': 'parent-token',
    'parent': {
      'id': 31,
      'parent_unique_id': '11110001',
      'father_name': 'Karim Rahman',
      'parent_phone': '01711000000',
      'created_at': '2026-01-01',
      'updated_at': '2026-01-01',
    },
  };
}

void main() {
  test('parent login sends phone and device id without parent id', () async {
    final adapter = _RecordingAdapter([_StubResponse(200, _loginData())]);
    final service = _service(adapter);

    final response = await service.parentLogin(
      phone: ' 01711000000 ',
      password: 'secret123',
      deviceId: 'fcm-token',
    );

    expect(response.token, 'parent-token');
    expect(response.parent.fatherName, 'Karim Rahman');
    expect(adapter.requests.single.path, '/parent/login');
    expect(adapter.requests.single.data, {
      'phone': '01711000000',
      'password': 'secret123',
      'device_id': 'fcm-token',
    });
  });

  test('parent login includes parent id for the chosen account', () async {
    final adapter = _RecordingAdapter([_StubResponse(200, _loginData())]);
    final service = _service(adapter);

    await service.parentLogin(
      phone: '01711000000',
      password: 'secret123',
      parentId: '11110001',
    );

    expect(adapter.requests.single.data, {
      'phone': '01711000000',
      'password': 'secret123',
      'parent_id': '11110001',
    });
  });

  test('parent login exposes accounts when 409 has multiple matches', () async {
    final adapter = _RecordingAdapter([
      const _StubResponse(409, {
        'message': 'This number has more than one account. Choose one.',
        'accounts': [
          {
            'parent_id': '11110001',
            'school': 'School A',
            'students': ['Rahim'],
          },
          {
            'parent_id': '22220002',
            'school': 'School B',
            'students': ['Karim'],
          },
        ],
      }),
    ]);
    final service = _service(adapter);

    await expectLater(
      service.parentLogin(phone: '01711000000', password: 'secret123'),
      throwsA(
        isA<ParentLoginAmbiguousException>()
            .having((error) => error.accounts, 'accounts', hasLength(2))
            .having(
              (error) => error.accounts.first.parentId,
              'parentId',
              '11110001',
            )
            .having(
              (error) => error.accounts.first.school,
              'school',
              'School A',
            )
            .having((error) => error.accounts.first.students, 'students', [
              'Rahim',
            ]),
      ),
    );
  });

  test('parent login surfaces rate limit errors', () async {
    final adapter = _RecordingAdapter([
      const _StubResponse(429, {'message': 'Too Many Attempts.'}),
    ]);
    final service = _service(adapter);

    await expectLater(
      service.parentLogin(phone: '01711000000', password: 'secret123'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.statusCode,
          'statusCode',
          429,
        ),
      ),
    );
  });
}
