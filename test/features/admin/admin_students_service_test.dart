import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_students_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_admission.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_form_models.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_student.dart';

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

AdminStudentsService _service(_RecordingAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.httpClientAdapter = adapter;
  return AdminStudentsService(
    dio: dio,
    retryDelays: const [Duration.zero],
    sleep: (_) async {},
  );
}

Map<String, dynamic> _studentJson({
  int id = 1,
  String name = 'Rahim',
  String? status = 'active',
}) {
  return {
    'id': id,
    'name': name,
    'status': status,
    'roll_no': 7,
    'gender': 'male',
    'date_of_birth': '2015-04-10',
    'class_id': 3,
    'class': {'id': 3, 'name': 'Class Three'},
    'academic_session': {'id': 2, 'name': '2026'},
    'parent': {
      'id': 9,
      'father_name': 'Karim',
      'phone': '01700000000',
      'email': 'karim@example.com',
      'address': 'Dhaka',
    },
  };
}

Map<String, dynamic> _admissionJson({int id = 21, int totalAmount = 1500}) {
  return {
    'id': id,
    'student_id': 1,
    'student': {'id': 1, 'name': 'Rahim', 'class_name': 'Class Three'},
    'admission_date': '2026-01-02',
    'notes': 'Paid in cash',
    'fee_items': [
      {
        'fee_type_id': 5,
        'fee_type': {'id': 5, 'name': 'Admission Fee'},
        'amount': 1000,
      },
      {'fee_type_id': 6, 'fee_type_name': 'Monthly Fee', 'amount': 500},
    ],
    'total_amount': totalAmount,
  };
}

void main() {
  test('getStudents sends filters and parses paginated students', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {
        'success': true,
        'data': {
          'data': [_studentJson()],
          'current_page': 2,
          'last_page': 3,
          'total': 11,
        },
      }),
    ]);
    final service = _service(adapter);

    final page = await service.getStudents(
      search: ' Rahim ',
      classId: ' 3 ',
      status: 'current',
      page: 2,
    );

    final request = adapter.requests.single;
    expect(request.method, 'GET');
    expect(request.path, '/admin/students');
    expect(request.queryParameters, {
      'page': 2,
      'search': 'Rahim',
      'class_id': '3',
      'status': 'current',
    });
    expect(page.page, 2);
    expect(page.lastPage, 3);
    expect(page.total, 11);
    expect(page.hasMore, isTrue);
    expect(page.items, hasLength(1));

    final student = page.items.single;
    expect(student.id, '1');
    expect(student.name, 'Rahim');
    expect(student.classId, '3');
    expect(student.className, 'Class Three');
    expect(student.academicSessionId, '2');
    expect(student.sessionName, '2026');
    expect(student.rollNo, '7');
    expect(student.parentId, '9');
    expect(student.parentName, 'Karim');
    expect(student.parentPhone, '01700000000');
    expect(student.parentEmail, 'karim@example.com');
    expect(student.address, 'Dhaka');
    expect(student.isLeft, isFalse);
  });

  test('getClasses unwraps paginated class responses', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {
        'success': true,
        'data': {
          'classes': {
            'current_page': 1,
            'data': [
              {'id': 10, 'name': 'Class Four', 'numeric_value': 4},
              {'id': 9, 'name': 'Class Five', 'numeric_value': 5},
            ],
            'first_page_url':
                'https://example.test/api/v1/admin/classes?page=1',
            'from': 1,
            'last_page': 1,
            'links': <dynamic>[],
            'per_page': 15,
            'to': 2,
            'total': 2,
          },
          'filters': {'search': ''},
        },
      }),
    ]);
    final service = _service(adapter);

    final classes = await service.getClasses();

    expect(adapter.requests.single.path, '/admin/classes');
    expect(classes.map((option) => option.id), ['10', '9']);
    expect(classes.map((option) => option.label), ['Class Four', 'Class Five']);
  });

  test('getStudent parses nested student payload and left status', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {
        'success': true,
        'data': {'student': _studentJson(status: 'left')},
      }),
    ]);
    final service = _service(adapter);

    final student = await service.getStudent('1');

    expect(adapter.requests.single.path, '/admin/students/1');
    expect(student.id, '1');
    expect(student.isLeft, isTrue);
    expect(student.contactPhone, '01700000000');
  });

  test('getStudent rejects a malformed success payload', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {'success': true, 'data': 'invalid'}),
    ]);
    final service = _service(adapter);

    await expectLater(service.getStudent('1'), throwsA(isA<ApiException>()));
  });

  test('parses camelCase admission options used by the website', () {
    final options = AdminFormOptions.fromJson({
      'classes': [
        {'id': 1, 'name': 'Class One'},
      ],
      'academicSessions': [
        {'id': 4, 'title': '2026', 'is_current': true},
        {'id': 5, 'title': '2027', 'is_current': false},
      ],
      'currentSessionId': 4,
      'feeTypes': [
        {'id': 7, 'name': 'Admission Fee'},
      ],
    });

    expect(options.sessions.map((option) => option.id), ['4', '5']);
    expect(options.sessions.map((option) => option.label), ['2026', '2027']);
    expect(options.currentValues['currentSessionId'], 4);
    expect(options.feeTypes.single.label, 'Admission Fee');
    expect(options.classes.single.label, 'Class One');
  });

  test(
    'searchParents falls back to the parent directory and filters it',
    () async {
      final adapter = _RecordingAdapter([
        _StubResponse(200, {'success': true, 'data': []}),
        _StubResponse(200, {
          'success': true,
          'data': {
            'parents': [
              {'id': 9, 'father_name': 'Karim', 'parent_phone': '01700000000'},
              {'id': 10, 'father_name': 'Rahim', 'parent_phone': '01811111111'},
            ],
          },
        }),
      ]);
      final service = _service(adapter);

      final parents = await service.searchParents('0170');

      expect(adapter.requests[0].path, '/admin/students/search-parents');
      expect(adapter.requests[1].path, '/admin/parents');
      expect(parents, hasLength(1));
      expect(parents.single.id, '9');
      expect(parents.single.displayName, 'Karim');
    },
  );

  test('parses student create options and merges current values', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {
        'success': true,
        'data': {
          'classes': [
            {'id': 1, 'name': 'Class One'},
            {'id': 2, 'label': 'Class Two'},
          ],
          'academic_sessions': [
            {'id': 4, 'name': '2026'},
          ],
          'fee_types': [
            {'id': 7, 'name': 'Admission Fee'},
          ],
          'parents': [
            {'id': 9, 'name': 'Karim'},
          ],
          'students': [
            {'id': 11, 'name': 'Rahim'},
          ],
          'current': {'name': 'Current Student', 'class_id': 1},
        },
      }),
    ]);
    final service = _service(adapter);

    final options = await service.getStudentCreateOptions();

    expect(adapter.requests.single.path, '/admin/students/create');
    expect(options.classes.map((option) => option.label), [
      'Class One',
      'Class Two',
    ]);
    expect(options.sessions.single.label, '2026');
    expect(options.feeTypes.single.label, 'Admission Fee');
    expect(options.parents.single.label, 'Karim');
    expect(options.students.single.label, 'Rahim');
    expect(options.currentValues['name'], 'Current Student');
    expect(options.currentValues['class_id'], 1);

    final merged = options.merge(
      const AdminFormOptions(
        classes: [AdminOption(id: '1', label: 'Duplicate')],
        feeTypes: [AdminOption(id: '8', label: 'Tuition Fee')],
        currentValues: {'class_id': 2, 'roll_no': 7},
      ),
    );
    expect(merged.classes.map((option) => option.label), [
      'Class One',
      'Class Two',
    ]);
    expect(merged.feeTypes.map((option) => option.label), [
      'Admission Fee',
      'Tuition Fee',
    ]);
    expect(merged.currentValues['class_id'], 1);
    expect(merged.currentValues['roll_no'], 7);
  });

  test(
    'createStudent sends multipart fields, avatar, and credentials',
    () async {
      final adapter = _RecordingAdapter([
        _StubResponse(200, {
          'success': true,
          'data': {
            'message': 'Student admitted',
            'student': {'id': 42},
            'credentials': {
              'email': 'rahim@example.com',
              'password': 'temp-password',
            },
          },
        }),
      ]);
      final service = _service(adapter);

      final result = await service.createStudent(
        fields: const {'name': 'Rahim', 'class_id': 3},
        avatar: MultipartFile.fromBytes([1, 2], filename: 'avatar.png'),
      );

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/admin/students');
      final form = request.data as FormData;
      final fields = {for (final entry in form.fields) entry.key: entry.value};
      expect(fields['name'], 'Rahim');
      expect(fields['class_id'], '3');
      expect(fields.containsKey('_method'), isFalse);
      expect(form.files.map((file) => file.key), ['avatar']);
      expect(form.files.single.value.filename, 'avatar.png');

      expect(result.id, '42');
      expect(result.message, 'Student admitted');
      expect(result.hasCredentials, isTrue);
      expect(result.credentials.single.fields, {
        'email': 'rahim@example.com',
        'password': 'temp-password',
      });
      expect(
        result.credentialsShareText(),
        'Email: rahim@example.com\nPassword: temp-password',
      );
    },
  );

  test('updateStudent posts multipart with PUT override', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {'success': true, 'message': 'Student updated'}),
    ]);
    final service = _service(adapter);

    final result = await service.updateStudent(
      '42',
      fields: const {'name': 'Updated', 'empty': '   '},
    );

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/admin/students/42');
    final form = request.data as FormData;
    final fields = {for (final entry in form.fields) entry.key: entry.value};
    expect(fields['name'], 'Updated');
    expect(fields['_method'], 'PUT');
    expect(fields['empty'], '   ');
    expect(form.files, isEmpty);
    expect(result.message, 'Student updated');
    expect(result.hasCredentials, isFalse);
  });

  test('createAdmission sends fee line multipart fields', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(201, {
        'success': true,
        'data': {
          'message': 'Admission created',
          'admission': {'id': 21},
        },
      }),
    ]);
    final service = _service(adapter);

    final result = await service.createAdmission(
      fields: const {
        'student_mode': 'new',
        'name': 'Rahim',
        'admission_date': '2026-01-02',
      },
      feeItems: const [
        {'fee_type_id': '5', 'amount': 1000},
        {'fee_type_id': '6', 'amount': 500},
      ],
      avatar: MultipartFile.fromBytes([1], filename: 'avatar.png'),
    );

    final request = adapter.requests.single;
    expect(request.path, '/admin/admissions');
    final form = request.data as FormData;
    final fields = {for (final entry in form.fields) entry.key: entry.value};
    expect(fields['student_mode'], 'new');
    expect(fields['admission_date'], '2026-01-02');
    expect(fields['fee_items[0][fee_type_id]'], '5');
    expect(fields['fee_items[0][amount]'], '1000');
    expect(fields['fee_items[1][fee_type_id]'], '6');
    expect(fields['fee_items[1][amount]'], '500');
    expect(form.files.single.key, 'avatar');
    expect(result.id, '21');
  });

  test('updateAdmission sends JSON with fee_items', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {'success': true, 'message': 'Admission updated'}),
    ]);
    final service = _service(adapter);

    final result = await service.updateAdmission(
      '21',
      fields: const {'student_id': '1', 'admission_date': '2026-01-03'},
      feeItems: const [
        {'fee_type_id': '5', 'amount': 1200},
      ],
    );

    final request = adapter.requests.single;
    expect(request.method, 'PUT');
    expect(request.path, '/admin/admissions/21');
    expect(request.data, {
      'student_id': '1',
      'admission_date': '2026-01-03',
      'fee_items': [
        {'fee_type_id': '5', 'amount': 1200},
      ],
    });
    expect(request.data, isNot(isA<FormData>()));
    expect(result.message, 'Admission updated');
  });

  test('getAdmissions and getAdmission parse fee items and totals', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {
        'success': true,
        'data': {
          'admissions': [_admissionJson()],
          'meta': {'current_page': 1, 'last_page': 2, 'total': 14},
        },
      }),
      _StubResponse(200, {
        'success': true,
        'data': {'admission': _admissionJson(totalAmount: 1800)},
      }),
    ]);
    final service = _service(adapter);

    final page = await service.getAdmissions(page: 1);
    final admission = await service.getAdmission('21');

    expect(adapter.requests[0].path, '/admin/admissions');
    expect(adapter.requests[0].queryParameters, {'page': 1});
    expect(page.page, 1);
    expect(page.total, 14);
    expect(page.hasMore, isTrue);
    expect(page.items.single.studentName, 'Rahim');
    expect(page.items.single.className, 'Class Three');
    expect(page.items.single.totalAmount, 1500);
    expect(page.items.single.feeItems, hasLength(2));
    expect(page.items.single.feeItems.first.feeTypeName, 'Admission Fee');
    expect(page.items.single.feeItems.last.amount, 500);

    expect(adapter.requests[1].path, '/admin/admissions/21');
    expect(admission.id, '21');
    expect(admission.studentId, '1');
    expect(admission.admissionDate, '2026-01-02');
    expect(admission.notes, 'Paid in cash');
    expect(admission.totalAmount, 1800);
  });

  test('admission totals use fee line amounts when reported total is zero', () {
    final admission = AdminAdmission.fromJson({
      'id': 3,
      'student': {'id': 1, 'name': 'Rahim'},
      'total_amount': 0,
      'fee_items': [
        {
          'fee_type_id': 5,
          'fee_type_name': 'Admission Fee',
          'amount': '400.00',
        },
      ],
    });

    expect(admission.feeItems.single.amount, 400);
    expect(admission.totalAmount, 400);
  });

  test('admission fees are read from relation and pivot shapes', () {
    final relation = AdminAdmission.fromJson({
      'id': 4,
      'admission_fee_items': [
        {'fee_type_id': 5, 'amount': 500},
      ],
    });
    final pivot = AdminAdmission.fromJson({
      'id': 5,
      'fee_types': [
        {
          'id': 5,
          'name': 'Admission Fee',
          'pivot': {'fee_type_id': 5, 'amount': '400.00'},
        },
      ],
    });
    final aggregate = AdminAdmission.fromJson({
      'id': 6,
      'fee_items_sum_amount': '500.00',
    });
    final keyed = AdminAdmission.fromJson({
      'id': 7,
      'fee_items': {'5': '400'},
    });

    expect(relation.totalAmount, 500);
    expect(pivot.totalAmount, 400);
    expect(pivot.feeItems.single.feeTypeName, 'Admission Fee');
    expect(aggregate.totalAmount, 500);
    expect(keyed.totalAmount, 400);
    expect(keyed.feeItems.single.feeTypeId, '5');
  });

  test('admission with no charged fees keeps a zero total', () {
    final admission = AdminAdmission.fromJson({
      'id': 8,
      'total_amount': 0,
      'fee_items': [],
    });

    expect(admission.totalAmount, 0);
    expect(admission.feeItems, isEmpty);
  });

  test(
    'searchParents sends optional search and tolerates list shapes',
    () async {
      final adapter = _RecordingAdapter([
        _StubResponse(200, {
          'success': true,
          'data': {
            'parents': [
              {
                'id': 9,
                'father_name': 'Karim',
                'phone': '01700000000',
                'children': [
                  {'id': 1, 'name': 'Rahim', 'class_name': 'Class Three'},
                ],
              },
            ],
          },
        }),
        _StubResponse(200, {'success': true, 'data': []}),
      ]);
      final service = _service(adapter);

      final parents = await service.searchParents(' Karim ');
      final empty = await service.searchParents('   ');

      expect(adapter.requests[0].path, '/admin/students/search-parents');
      expect(adapter.requests[0].queryParameters, {
        'search': 'Karim',
        'phone': 'Karim',
      });
      expect(parents, hasLength(1));
      expect(parents.single.id, '9');
      expect(parents.single.displayName, 'Karim');
      expect(parents.single.children.single.name, 'Rahim');
      expect(parents.single.children.single.className, 'Class Three');
      expect(adapter.requests[1].path, '/admin/students/search-parents');
      expect(adapter.requests[1].queryParameters, isEmpty);
      expect(adapter.requests[2].path, '/admin/parents');
      expect(empty, isEmpty);
    },
  );

  test('getStudents stops on forbidden errors without retrying', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(403, {
        'success': false,
        'message': 'You do not have access to students.',
      }),
    ]);
    final service = _service(adapter);

    await expectLater(
      service.getStudents(),
      throwsA(
        isA<ApiException>()
            .having((error) => error.kind, 'kind', ApiErrorKind.forbidden)
            .having(
              (error) => error.message,
              'message',
              'You do not have access to students.',
            ),
      ),
    );
    expect(adapter.requests, hasLength(1));
  });

  test('parses nested student fields without a wrapper', () {
    final student = AdminStudent.fromJson({
      'student': {
        'student_id': 5,
        'student_name': 'Nested Student',
        'class': 'Class Five',
        'academic_session': {'id': 7, 'name': '2027'},
        'user': {'name': 'Ignored Since Name Exists', 'email': 'a@b.com'},
      },
    });

    expect(student.id, '5');
    expect(student.name, 'Nested Student');
    expect(student.className, 'Class Five');
    expect(student.classId, isNull);
    expect(student.academicSessionId, '7');
    expect(student.sessionName, '2027');
    expect(student.email, 'a@b.com');
  });
}
