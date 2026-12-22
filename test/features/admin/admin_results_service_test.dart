import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_v1_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_v1_models.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);

  final Map<String, dynamic> Function(RequestOptions options) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(handler(options)),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _dio(_Adapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'));
  dio.httpClientAdapter = adapter;
  return dio;
}

Map<String, dynamic> _page(
  String key,
  List<Map<String, dynamic>> rows, {
  required int page,
  required int last,
}) => {
  'success': true,
  'data': {
    key: {
      'current_page': page,
      'data': rows,
      'last_page': last,
      'next_page_url': page < last
          ? 'https://example.test?page=${page + 1}'
          : null,
      'total': rows.length,
    },
  },
};

void main() {
  test('result rows read average GPA and key-based student ids', () {
    final row = AdminResultRow.fromJson({
      'key': '13|8',
      'student_name': 'Rakib Hasan',
      'roll_no': 3,
      'total_marks': 345,
      'average_gpa': 3.67,
      'grade': 'A−',
      'status': 'PASSED',
      'is_public': false,
    });

    expect(row.studentId, '13');
    expect(row.gpa, 3.67);
    expect(row.total, 345);
    expect(row.status, 'PASSED');
    expect(row.isPublic, isFalse);
  });

  test('results load every page with the selected year', () async {
    final adapter = _Adapter((options) {
      final page = int.tryParse('${options.queryParameters['page'] ?? 1}') ?? 1;
      return _page(
        'results',
        [
          {
            'key': '$page-7',
            'student_id': page,
            'student_name': 'Student $page',
            'total_marks': 400,
            'average_gpa': 4.5,
            'grade': 'A',
            'status': 'PASSED',
          },
        ],
        page: page,
        last: 2,
      );
    });
    final service = AdminV1Service(
      dio: _dio(adapter),
      retryDelays: const [Duration.zero],
      sleep: (_) async {},
    );

    final rows = await service.getResults(
      classId: '10',
      examId: '7',
      year: 2025,
    );

    expect(rows.map((row) => row.studentId), ['1', '2']);
    expect(adapter.requests, hasLength(2));
    expect(adapter.requests.first.queryParameters['year'], 2025);
    expect(adapter.requests.first.queryParameters['class_id'], '10');
    expect(adapter.requests.first.queryParameters['exam_id'], '7');
  });

  test('publish details parse student ids from the publish key', () async {
    final adapter = _Adapter(
      (_) => {
        'success': true,
        'data': {
          'schoolClass': {'id': 9, 'name': 'Class Five'},
          'exam': {'id': 8, 'name': 'Exam'},
          'students': [
            {
              'key': '13|8',
              'student_name': 'Rakib Hasan',
              'roll_no': 3,
              'total_marks': 345,
              'average_gpa': 3.67,
              'grade': 'A−',
              'status': 'PASSED',
              'is_public': true,
            },
          ],
        },
      },
    );
    final service = AdminV1Service(
      dio: _dio(adapter),
      retryDelays: const [Duration.zero],
      sleep: (_) async {},
    );

    final rows = await service.getPublishDetails(classId: '9', examId: '8');

    expect(rows, hasLength(1));
    expect(rows.first.studentId, '13');
    expect(rows.first.isPublic, isTrue);
    expect(rows.first.gpa, 3.67);
  });

  test('exams load every page', () async {
    final adapter = _Adapter((options) {
      final page = int.tryParse('${options.queryParameters['page'] ?? 1}') ?? 1;
      return _page(
        'exams',
        [
          {'id': page, 'name': 'Exam $page', 'is_active': true},
        ],
        page: page,
        last: 2,
      );
    });
    final service = AdminV1Service(
      dio: _dio(adapter),
      retryDelays: const [Duration.zero],
      sleep: (_) async {},
    );

    final exams = await service.getExams();

    expect(exams.map((exam) => exam.name), ['Exam 1', 'Exam 2']);
    expect(adapter.requests, hasLength(2));
  });

  test('student result details parse summary and subjects', () {
    final result = AdminStudentResult.fromPayload({
      'success': true,
      'data': {
        'student': {'name': 'Shakib Ahmed', 'roll': 66, 'class': 'Class Four'},
        'exam': 'Annual Exam',
        'subjects': [
          {'name': 'Bangla', 'marks': 75.0, 'grade': 'A', 'gpa': 4.0},
        ],
        'total_marks': 435,
        'gpa': 4.83,
        'total_grade': 'A',
        'status': 'PASSED',
      },
    });

    expect(result.studentName, 'Shakib Ahmed');
    expect(result.rollNo, '66');
    expect(result.examName, 'Annual Exam');
    expect(result.total, 435);
    expect(result.gpa, 4.83);
    expect(result.grade, 'A');
    expect(result.status, 'PASSED');
    expect(result.subjects.single.subjectName, 'Bangla');
    expect(result.subjects.single.marks, 75);
  });
}
