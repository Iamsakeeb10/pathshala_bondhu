import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_v1_service.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.payload);

  final Map<String, dynamic> payload;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(payload),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

AdminV1Service _service(Map<String, dynamic> payload, _Adapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'));
  dio.httpClientAdapter = adapter;
  return AdminV1Service(
    dio: dio,
    retryDelays: const [Duration.zero],
    sleep: (_) async {},
  );
}

void main() {
  test('exam routines flatten grouped entries', () async {
    final adapter = _Adapter({
      'success': true,
      'data': {
        'groups': [
          {
            'exam_id': 5,
            'exam': '১ম সাময়িক পরীক্ষা',
            'class_id': 10,
            'class': 'Class Four',
            'entries': [
              {
                'id': 2,
                'date': '2026-02-11',
                'subject': 'English',
                'subject_code': 'ENG',
                'start_time': '09:00',
                'end_time': '12:00',
                'room_number': 100,
              },
            ],
          },
        ],
      },
    });
    final service = _service(adapter.payload, adapter);

    final routines = await service.getExamRoutines(classId: '10');

    expect(routines, hasLength(1));
    expect(routines.single.id, '2');
    expect(routines.single.classId, '10');
    expect(routines.single.className, 'Class Four');
    expect(routines.single.subjectName, 'English');
    expect(routines.single.day, '2026-02-11');
    expect(routines.single.startTime, '09:00');
    expect(routines.single.roomNumber, '100');
    expect(adapter.requests.single.queryParameters['class_id'], '10');
  });

  test('exam routine list sends the selected academic session', () async {
    final adapter = _Adapter({
      'success': true,
      'data': {
        'groups': [],
        'filters': {'academic_session_id': 8, 'exam_id': '', 'class_id': 14},
        'sessions': [
          {'id': 8, 'title': '2027', 'is_current': true},
        ],
        'exams': [
          {'id': 5, 'name': 'First term'},
        ],
      },
    });
    final service = _service(adapter.payload, adapter);

    final index = await service.getExamRoutineIndex(
      classId: '14',
      academicSessionId: '4',
    );

    expect(index.periods, isEmpty);
    expect(index.sessions.single.label, '2027');
    expect(index.exams.single.label, 'First term');
    expect(adapter.requests.single.queryParameters['academic_session_id'], '4');
  });

  test('class routines read string class and subject names', () async {
    final adapter = _Adapter({
      'success': true,
      'data': {
        'routines': [
          {
            'id': 3,
            'class_id': 10,
            'class': 'Class Four',
            'subject': 'Bangla',
            'teacher': 'Abdul Karim',
            'day': 'Sunday',
            'start_time': '09:00',
            'end_time': '09:45',
            'room_number': 101,
          },
        ],
      },
    });
    final service = _service(adapter.payload, adapter);

    final routines = await service.getClassRoutines(classId: '10');

    expect(routines.single.subjectName, 'Bangla');
    expect(routines.single.className, 'Class Four');
    expect(routines.single.teacherName, 'Abdul Karim');
    expect(routines.single.roomNumber, '101');
  });

  test('diaries parse a nested paginated list', () async {
    final adapter = _Adapter({
      'success': true,
      'data': {
        'diaries': {
          'current_page': 1,
          'last_page': 1,
          'total': 1,
          'data': [
            {
              'id': 8,
              'class': {'id': 10, 'name': 'Class Four'},
              'subject': {'id': 3, 'name': 'English'},
              'title': 'Homework: Chapter 3',
              'description': 'Solve exercise 3.1',
              'diary_date': '2026-12-20',
            },
          ],
        },
      },
    });
    final service = _service(adapter.payload, adapter);

    final page = await service.getDiaries(classId: '10');

    expect(page.items, hasLength(1));
    expect(page.items.single.id, '8');
    expect(page.items.single.className, 'Class Four');
    expect(page.items.single.subjectName, 'English');
    expect(page.items.single.title, 'Homework: Chapter 3');
  });

  test('diary detail reads the nested diary object and string names', () async {
    final adapter = _Adapter({
      'success': true,
      'data': {
        'diary': {
          'id': 6,
          'class': 'Class Four',
          'subject': 'Bangla',
          'session': 2026,
          'teacher': 'Abdul Karim',
          'diary_date': '2026-12-22',
          'submission_date': '2026-12-22',
          'title': 'kfjdkfjd',
          'description': 'fdkfjdkf',
          'attachment_url': null,
          'status': 'active',
        },
      },
    });
    final service = _service(adapter.payload, adapter);

    final detail = await service.getDiary('6');

    expect(detail.id, '6');
    expect(detail.title, 'kfjdkfjd');
    expect(detail.description, 'fdkfjdkf');
    expect(detail.className, 'Class Four');
    expect(detail.subjectName, 'Bangla');
    expect(detail.diaryDate, '2026-12-22');
  });
}
