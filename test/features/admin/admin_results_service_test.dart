import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_v1_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_result_overview_models.dart';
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

  test('all results keep the same student in different exams', () async {
    final adapter = _Adapter(
      (_) => _page(
        'results',
        [
          {
            'key': '16-5',
            'student_id': 16,
            'exam_id': 5,
            'student_name': 'Rifat Hasan',
            'class_name': 'Class Four',
            'exam_name': 'First exam',
            'total_marks': 488,
            'average_gpa': 5,
          },
          {
            'key': '16-7',
            'student_id': 16,
            'exam_id': 7,
            'student_name': 'Rifat Hasan',
            'class_name': 'Class Four',
            'exam_name': 'Annual exam',
            'total_marks': 430,
            'average_gpa': 4.5,
          },
        ],
        page: 1,
        last: 1,
      ),
    );
    final service = AdminV1Service(
      dio: _dio(adapter),
      retryDelays: const [Duration.zero],
      sleep: (_) async {},
    );

    final result = await service.getResultList(year: 2026);

    expect(result.rows, hasLength(2));
    expect(result.rows.map((row) => row.examId), ['5', '7']);
    expect(result.rows.first.className, 'Class Four');
    expect(result.rows.first.examName, 'First exam');
    expect(
      adapter.requests.single.queryParameters.containsKey('class_id'),
      false,
    );
    expect(
      adapter.requests.single.queryParameters.containsKey('exam_id'),
      false,
    );
  });

  test('publication list reads class and exam groups', () async {
    final adapter = _Adapter(
      (options) => {
        'success': true,
        'data': {
          'results': [
            {
              'key': '9|5',
              'class_id': 9,
              'class_name': 'Class Five',
              'exam_id': 5,
              'exam_name': 'First exam',
              'students_count': 4,
              'status': 'draft',
            },
            {
              'key': '9|7',
              'class_name': 'Class Five',
              'exam_name': 'Annual exam',
              'students_count': 1,
              'status': 'published',
            },
          ],
          'classes': [
            {'id': 9, 'name': 'Class Five'},
          ],
        },
      },
    );
    final service = AdminV1Service(
      dio: _dio(adapter),
      retryDelays: const [Duration.zero],
      sleep: (_) async {},
    );

    final result = await service.getPublishList();

    expect(adapter.requests.single.path, '/admin/results/publish-list');
    expect(result.groups, hasLength(2));
    expect(result.groups.first.publishItem, '9|5');
    expect(result.groups.first.studentsCount, 4);
    expect(result.groups.first.published, isFalse);
    expect(result.groups.last.examId, '7');
    expect(result.groups.last.published, isTrue);
    expect(result.filters.classes.single.label, 'Class Five');
  });

  test('publication list reads the live groups response', () async {
    final adapter = _Adapter(
      (_) => {
        'success': true,
        'data': {
          'groups': [
            {
              'key': '9|5',
              'class_id': 9,
              'exam_id': 5,
              'class_name': 'Class Five',
              'exam_name': '১ম সাময়িক পরীক্ষা',
              'total_students': 4,
              'status': 'draft',
            },
            {
              'key': '9|7',
              'class_id': 9,
              'exam_id': 7,
              'class_name': 'Class Five',
              'exam_name': 'বার্ষিক পরীক্ষা',
              'total_students': 1,
              'status': 'published',
            },
          ],
          'classes': [
            {'id': 9, 'name': 'Class Five'},
            {'id': 10, 'name': 'Class Four'},
          ],
          'exams': [
            {'id': 5, 'name': '১ম সাময়িক পরীক্ষা'},
          ],
        },
      },
    );
    final service = AdminV1Service(
      dio: _dio(adapter),
      retryDelays: const [Duration.zero],
      sleep: (_) async {},
    );

    final result = await service.getPublishList();

    expect(result.groups, hasLength(2));
    expect(result.groups.first.className, 'Class Five');
    expect(result.groups.first.examName, '১ম সাময়িক পরীক্ষা');
    expect(result.groups.first.studentsCount, 4);
    expect(result.groups.first.published, isFalse);
    expect(result.groups.last.published, isTrue);
  });

  test('semester results read the live share and complete fields', () {
    final result = AdminSemesterResults.fromPayload({
      'success': true,
      'data': {
        'semesters': [
          {'id': 1, 'name': '1st Semester', 'share': 40},
          {'id': 2, 'name': '2nd Semester', 'share': 60},
        ],
        'rows': [
          {
            'student_id': 11,
            'name': 'Arafat Hossain',
            'roll_no': 1,
            'semesters': {
              '1': {
                'gpa': 3.50,
                'grade': 'A−',
                'passed': true,
                'percentage': 65.45,
              },
            },
            'annual': {
              'gpa': 3.50,
              'grade': 'A−',
              'passed': true,
              'percentage': 65.45,
              'complete': false,
            },
          },
        ],
      },
    });

    expect(result.semesters.map((item) => item.weight), [40, 60]);
    final student = result.students.single;
    expect(student.scoreFor(result.semesters[0], 0).gpa, 3.5);
    expect(student.scoreFor(result.semesters[1], 1).isEmpty, isTrue);
    expect(student.annual.provisional, isTrue);
  });

  test('semester results read semester columns and annual result', () {
    final result = AdminSemesterResults.fromPayload({
      'success': true,
      'data': {
        'semesters': [
          {'id': 1, 'name': '1st Semester', 'weight': 40},
          {'id': 2, 'name': '2nd Semester', 'weight': 60},
        ],
        'students': [
          {
            'student_id': 1,
            'student_name': 'Arafat Hossain',
            'roll_no': 1,
            'semester_results': [
              {
                'semester_id': 1,
                'gpa': 3.5,
                'grade': 'A-',
                'percentage': 65.45,
              },
            ],
            'annual': {
              'gpa': 3.5,
              'grade': 'A-',
              'percentage': 65.45,
              'provisional': true,
            },
          },
        ],
      },
    });

    expect(result.semesters.map((item) => item.weight), [40, 60]);
    final student = result.students.single;
    expect(student.studentName, 'Arafat Hossain');
    expect(student.scoreFor(result.semesters[0], 0).gpa, 3.5);
    expect(student.scoreFor(result.semesters[0], 0).percentage, 65.45);
    expect(student.scoreFor(result.semesters[1], 1).isEmpty, isTrue);
    expect(student.annual.grade, 'A-');
    expect(student.annual.provisional, isTrue);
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
