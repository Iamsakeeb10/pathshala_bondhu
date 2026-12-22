import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_fees_service.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_v1_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_admission.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_daily_work.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_fees.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_parent.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_student.dart';
import 'package:pathshala_bondhu/features/admin/presentation/widgets/admin_list_ui.dart';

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

Map<String, dynamic> _paginator(
  List<Map<String, dynamic>> data, {
  required int page,
  required int last,
}) => {
  'current_page': page,
  'data': data,
  'last_page': last,
  'next_page_url': page < last ? 'https://example.test?page=${page + 1}' : null,
  'total': data.length,
};

Map<String, dynamic> _envelope(String key, Map<String, dynamic> page) => {
  'success': true,
  'data': {key: page},
};

int _requestedPage(RequestOptions options) {
  return int.tryParse('${options.queryParameters['page'] ?? 1}') ?? 1;
}

void main() {
  test('student, admission, and parent pages read nested pagination', () {
    final students = AdminStudentPage.fromPayload({
      'students': _paginator(
        [
          {'id': 1, 'name': 'Student'},
        ],
        page: 1,
        last: 2,
      ),
    });
    final admissions = AdminAdmissionPage.fromPayload({
      'admissions': _paginator(
        [
          {'id': 1, 'student_name': 'Student'},
        ],
        page: 1,
        last: 3,
      ),
    });
    final parents = AdminParentPage.fromPayload({
      'parents': _paginator(
        [
          {'id': 1, 'father_name': 'Parent'},
        ],
        page: 1,
        last: 2,
      ),
    });

    expect(students.hasMore, isTrue);
    expect(students.lastPage, 2);
    expect(admissions.hasMore, isTrue);
    expect(admissions.lastPage, 3);
    expect(parents.hasMore, isTrue);
    expect(parents.lastPage, 2);
  });

  test('other fee and income pages read pagination inside finances', () {
    final page = AdminFinancePage.fromPayload({
      'finances': _paginator(
        [
          {'id': 1, 'amount': 100},
        ],
        page: 1,
        last: 2,
      ),
    });

    expect(page.items, hasLength(1));
    expect(page.hasMore, isTrue);
    expect(page.lastPage, 2);
  });

  test('attendance, leave, and notice pages read nested pagination', () {
    final attendance = AdminAttendanceRecordPage.fromPayload({
      'attendances': _paginator(
        [
          {'id': 1, 'student': 'Student', 'status': 'present'},
        ],
        page: 1,
        last: 2,
      ),
    }, teacher: false);
    final leaves = AdminLeavePage.fromPayload({
      'leaves': _paginator(
        [
          {'id': 1, 'status': 'pending'},
        ],
        page: 1,
        last: 2,
      ),
    });
    final notices = AdminSentNoticePage.fromPayload({
      'notifications': _paginator(
        [
          {'id': 1, 'title': 'Notice'},
        ],
        page: 1,
        last: 2,
      ),
    });

    expect(attendance.info.hasMore, isTrue);
    expect(leaves.info.hasMore, isTrue);
    expect(notices.info.hasMore, isTrue);
  });

  test('fee types load every page', () async {
    final adapter = _Adapter((options) {
      final page = _requestedPage(options);
      return _envelope(
        'feeTypes',
        _paginator(
          [
            {'id': page, 'name': 'Type $page', 'is_active': true},
          ],
          page: page,
          last: 2,
        ),
      );
    });
    final service = AdminFeesService(
      dio: _dio(adapter),
      retryDelays: const [Duration.zero],
      sleep: (_) async {},
    );

    final types = await service.getFeeTypes();

    expect(types.map((item) => item.name), ['Type 1', 'Type 2']);
    expect(adapter.requests.map((request) => _requestedPage(request)), [1, 2]);
  });

  test('class fees load every page', () async {
    final adapter = _Adapter((options) {
      final page = _requestedPage(options);
      return _envelope(
        'feeAmounts',
        _paginator(
          [
            {'id': page, 'class': 'Class $page', 'amount': 100 * page},
          ],
          page: page,
          last: 2,
        ),
      );
    });
    final service = AdminFeesService(
      dio: _dio(adapter),
      retryDelays: const [Duration.zero],
      sleep: (_) async {},
    );

    final amounts = await service.getMonthlyFeeAmounts();

    expect(amounts.map((item) => item.id), ['1', '2']);
    expect(adapter.requests, hasLength(2));
  });

  test('class batches load every page', () async {
    final adapter = _Adapter((options) {
      final page = _requestedPage(options);
      return _envelope(
        'classes',
        _paginator(
          [
            {'id': page, 'name': 'Class $page'},
          ],
          page: page,
          last: 2,
        ),
      );
    });
    final service = AdminV1Service(
      dio: _dio(adapter),
      retryDelays: const [Duration.zero],
      sleep: (_) async {},
    );

    final classes = await service.getClassBatches();

    expect(classes.map((item) => item.name), ['Class 1', 'Class 2']);
    expect(adapter.requests, hasLength(2));
  });

  test(
    'fee type loading stops when the server repeats the same page',
    () async {
      final adapter = _Adapter(
        (_) => _envelope(
          'feeTypes',
          _paginator(
            [
              {'id': 1, 'name': 'Session Fee', 'is_active': true},
            ],
            page: 1,
            last: 5,
          ),
        ),
      );
      final service = AdminFeesService(
        dio: _dio(adapter),
        retryDelays: const [Duration.zero],
        sleep: (_) async {},
      );

      final types = await service.getFeeTypes();

      expect(types, hasLength(1));
      expect(adapter.requests, hasLength(2));
    },
  );

  testWidgets('a second bottom sheet is ignored while one is open', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, child) => MaterialApp(
          home: Builder(
            builder: (builderContext) {
              context = builderContext;
              return const Scaffold(body: SizedBox());
            },
          ),
        ),
      ),
    );

    final first = showAdminFilterSheet<void>(
      context: context,
      builder: (_) => const Text('first sheet'),
    );
    final second = showAdminFilterSheet<void>(
      context: context,
      builder: (_) => const Text('second sheet'),
    );
    await tester.pumpAndSettle();

    expect(find.text('first sheet'), findsOneWidget);
    expect(find.text('second sheet'), findsNothing);
    await expectLater(second, completes);

    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    await first;

    final third = showAdminFilterSheet<void>(
      context: context,
      builder: (_) => const Text('third sheet'),
    );
    await tester.pumpAndSettle();
    expect(find.text('third sheet'), findsOneWidget);
    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    await third;
  });

  testWidgets('an async sheet shows loading before its content', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AdminAsyncSheet<String>(
          load: () async {
            await Future<void>.delayed(const Duration(milliseconds: 50));
            return 'loaded';
          },
          builder: (_, data) => Text(data),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('loaded'), findsNothing);

    await tester.pumpAndSettle();
    expect(find.text('loaded'), findsOneWidget);
  });
}
