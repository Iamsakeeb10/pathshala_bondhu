import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_v1_service.dart';

class _RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final isCreateOptions = options.path.contains('/create');
    return ResponseBody.fromString(
      jsonEncode(
        isCreateOptions
            ? {
                'success': true,
                'data': {
                  'certificate': null,
                  'classes': [
                    {'id': 9, 'name': 'Class Five'},
                    {'id': 10, 'name': 'Class Four'},
                  ],
                  'classId': 10,
                  'students': [
                    {'id': 11, 'name': 'Arafat Hossain', 'roll_no': 1},
                    {'id': 41, 'name': 'Dummy', 'roll_no': 44},
                  ],
                  'studentId': 41,
                  'issued': null,
                },
              }
            : {'success': true, 'message': 'Issued'},
      ),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test(
    'student left sends the certificate fields required by the server',
    () async {
      final adapter = _RecordingAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = adapter;
      final service = AdminV1Service(dio: dio, retryDelays: const []);

      final prefilled = await service.getTransferCertificateOptions('41');
      await service.issueTransferCertificate(
        studentId: '41',
        leavingDate: '2026-12-22',
        prefilled: prefilled,
        studentDetails: {
          'student': {
            'id': 41,
            'name': 'Dummy',
            'roll_no': 44,
            'class': 'Class Four',
            'session': '2026',
            'admission_date': '22 Dec 2026',
            'date_of_birth': '2008-12-21',
          },
          'parent': {'father_name': 'Nur Alam'},
          'idCard': {
            'student': {'address': 'Debipur, Ghoraghat, Dinajpur'},
          },
          'student_name': 'Dummy',
          'class_name': 'Class Four',
        },
      );

      final post = adapter.requests.singleWhere(
        (request) => request.method == 'POST',
      );
      final body = Map<String, dynamic>.from(post.data as Map);

      expect(body['student_id'], 41);
      expect(body['leaving_date'], '2026-12-22');
      expect(body['accept_dues'], false);
      expect(body['student_name'], 'Dummy');
      expect(body['class_name'], 'Class Four');
      expect(body['roll_no'], '44');
      expect(body['session_title'], '2026');
      expect(body['father_name'], 'Nur Alam');
      expect(body['address'], 'Debipur, Ghoraghat, Dinajpur');
      expect(body['date_of_birth'], '2008-12-21');
      expect(body['admission_date'], '2026-12-22');
      expect(body['conduct'], 'Good');
      expect(body['reason'], 'Student left');
      expect(body['issue_date'], '2026-12-22');
    },
  );

  test(
    'student left keeps certificate values returned by the server',
    () async {
      final adapter = _RecordingAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = adapter;
      final service = AdminV1Service(dio: dio, retryDelays: const []);

      await service.issueTransferCertificate(
        studentId: '41',
        leavingDate: '2026-12-22',
        acceptDues: true,
        prefilled: {
          'draft': {
            'student_name': 'Dummy',
            'class_name': 'Class Four',
            'conduct': 'Excellent',
            'reason': 'Family moved',
            'issue_date': '2026-12-21',
          },
        },
      );

      final body = Map<String, dynamic>.from(
        adapter.requests.single.data as Map,
      );
      expect(body['accept_dues'], true);
      expect(body['conduct'], 'Excellent');
      expect(body['reason'], 'Family moved');
      expect(body['issue_date'], '2026-12-21');
    },
  );
}
