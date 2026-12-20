import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_parents_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_form_models.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_parent.dart';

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

AdminParentsService _service(_RecordingAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.httpClientAdapter = adapter;
  return AdminParentsService(
    dio: dio,
    retryDelays: const [Duration.zero],
    sleep: (_) async {},
  );
}

void main() {
  test('getParents sends page and parses parent cards with children', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {
        'success': true,
        'data': {
          'parents': [
            {
              'id': 9,
              'father_name': 'Karim',
              'mother_name': 'Fatema',
              'phone': '01700000000',
              'email': 'karim@example.com',
              'address': 'Dhaka',
              'father_job': 'Teacher',
              'mother_job': 'Doctor',
              'children': [
                {
                  'id': 1,
                  'name': 'Rahim',
                  'class': {'id': 3, 'name': 'Class Three'},
                  'roll_no': 7,
                },
                {'student_id': 2, 'student_name': 'Salma'},
              ],
            },
          ],
          'meta': {'current_page': 2, 'last_page': 4, 'total': 31},
        },
      }),
    ]);
    final service = _service(adapter);

    final page = await service.getParents(page: 2);

    expect(adapter.requests.single.method, 'GET');
    expect(adapter.requests.single.path, '/admin/parents');
    expect(adapter.requests.single.queryParameters, {'page': 2});
    expect(page.page, 2);
    expect(page.lastPage, 4);
    expect(page.total, 31);
    expect(page.hasMore, isTrue);
    expect(page.items, hasLength(1));

    final parent = page.items.single;
    expect(parent.id, '9');
    expect(parent.displayName, 'Karim');
    expect(parent.motherName, 'Fatema');
    expect(parent.phone, '01700000000');
    expect(parent.email, 'karim@example.com');
    expect(parent.address, 'Dhaka');
    expect(parent.fatherJob, 'Teacher');
    expect(parent.motherJob, 'Doctor');
    expect(parent.children, hasLength(2));
    expect(parent.children.first.id, '1');
    expect(parent.children.first.name, 'Rahim');
    expect(parent.children.first.className, 'Class Three');
    expect(parent.children.first.rollNo, '7');
    expect(parent.children.last.id, '2');
    expect(parent.searchableText, contains('class three'));
  });

  test('getParent parses nested parent and falls back display name', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {
        'success': true,
        'data': {
          'parent': {
            'parent_id': 4,
            'mother_name': 'Fatema',
            'user': {
              'name': 'Fatema User',
              'phone': '01800000000',
              'email': 'fatema@example.com',
            },
          },
        },
      }),
      _StubResponse(200, {
        'success': true,
        'parent': {'id': 5, 'father_name': 'Father'},
      }),
    ]);
    final service = _service(adapter);

    final parent = await service.getParent('4');
    final flat = await service.getParent('5');

    expect(adapter.requests[0].path, '/admin/parents/4');
    expect(parent.id, '4');
    expect(parent.displayName, 'Fatema User');
    expect(parent.phone, '01800000000');
    expect(parent.email, 'fatema@example.com');
    expect(flat.id, '5');
    expect(flat.displayName, 'Father');
  });

  test('getParent rejects a non-map payload', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {'success': true, 'data': []}),
    ]);
    final service = _service(adapter);

    await expectLater(service.getParent('4'), throwsA(isA<ApiException>()));
  });

  test('getParentCreateOptions parses parent options', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {
        'success': true,
        'data': {
          'parents': [
            {'id': 1, 'name': 'Karim'},
            {'id': 2, 'name': 'Fatema'},
          ],
        },
      }),
    ]);
    final service = _service(adapter);

    final options = await service.getParentCreateOptions();

    expect(adapter.requests.single.path, '/admin/parents/create');
    expect(options.parents.map((option) => option.label), ['Karim', 'Fatema']);
  });

  test('createParent cleans blank fields and sends JSON', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(201, {
        'success': true,
        'data': {
          'message': 'Parent created',
          'parent': {'id': 5},
          'credentials': {'parent_id': 'P-5', 'password': 'temp-password'},
        },
      }),
    ]);
    final service = _service(adapter);

    final result = await service.createParent(
      fields: {
        'father_name': '  Karim  ',
        'phone': '01700000000',
        'email': '   ',
        'address': null,
        'password': 'secret',
      },
    );

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/admin/parents');
    expect(request.data, {
      'father_name': 'Karim',
      'phone': '01700000000',
      'password': 'secret',
    });
    expect(result.id, '5');
    expect(result.message, 'Parent created');
    expect(result.hasCredentials, isTrue);
    expect(result.credentials.single.fields['parent_id'], 'P-5');
    expect(result.credentials.single.fields['password'], 'temp-password');
  });

  test('updateParent sends cleaned JSON with PUT', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {'success': true, 'message': 'Parent updated'}),
    ]);
    final service = _service(adapter);

    final result = await service.updateParent(
      '5',
      fields: {
        'father_name': ' Updated ',
        'mother_name': '  ',
        'father_job': 'Engineer',
      },
    );

    final request = adapter.requests.single;
    expect(request.method, 'PUT');
    expect(request.path, '/admin/parents/5');
    expect(request.data, {
      'father_name': 'Updated',
      'mother_name': '',
      'father_job': 'Engineer',
    });
    expect(result.message, 'Parent updated');
  });

  test('surfaces validation errors from server', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(422, {
        'success': false,
        'message': 'Validation failed',
        'errors': {
          'phone': ['The phone field is required.'],
        },
      }),
    ]);
    final service = _service(adapter);

    await expectLater(
      service.createParent(fields: const {}),
      throwsA(
        isA<ApiException>()
            .having((error) => error.kind, 'kind', ApiErrorKind.validation)
            .having(
              (error) => error.firstFieldError('phone'),
              'phone error',
              'The phone field is required.',
            ),
      ),
    );
  });

  test('AdminParent display name falls back to id', () {
    const parent = AdminParent(id: 'P-7');
    expect(parent.displayName, 'P-7');
    expect(
      const AdminParent(id: 'P-8', motherName: 'Mother').displayName,
      'Mother',
    );
  });

  test(
    'AdminMutationResult handles list credentials and remains map tolerant',
    () {
      final result = AdminMutationResult.fromJson({
        'success': true,
        'message': 'Done',
        'credentials': [
          {'account': 'Parent', 'email': 'a@b.com', 'password': 'x'},
          {'account': 'Student', 'email': 'c@d.com', 'password': 'y'},
        ],
      });

      expect(result.hasCredentials, isTrue);
      expect(result.credentials, hasLength(2));
      expect(result.credentialsShareText(), contains('Parent\nEmail: a@b.com'));
      expect(
        result.credentialsShareText(),
        contains('Student\nEmail: c@d.com'),
      );
      expect(AdminMutationResult.fromJson({'success': true}).message, isNull);
    },
  );
}
