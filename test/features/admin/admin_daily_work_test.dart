import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_attendance_service.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_leave_service.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_notification_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_daily_work.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_form_models.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_session.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_attendance_screen.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_leave_detail_screen.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_leave_screen.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_notices_screen.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_attendance_providers.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_leave_providers.dart';
import 'package:pathshala_bondhu/features/admin/utils/admin_navigation.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';
import 'package:pathshala_bondhu/shared/widgets/error_state.dart';
import 'package:pathshala_bondhu/shared/widgets/loading_shimmer.dart';

class _DelayedStudentRecordsService extends _FakeAttendanceService {
  final Completer<void> classesGate = Completer<void>();
  final Completer<void> recordsGate = Completer<void>();

  @override
  Future<List<AdminOption>> getClasses() async {
    await classesGate.future;
    return super.getClasses();
  }

  @override
  Future<AdminAttendanceRecordPage> getStudentRecords({
    String? classId,
    String? date,
    String? studentId,
    int page = 1,
  }) async {
    await recordsGate.future;
    return const AdminAttendanceRecordPage(
      items: [
        AdminAttendanceEntry(
          id: 'record-1',
          personId: '1',
          name: 'Rahim',
          status: 'present',
        ),
      ],
    );
  }
}

class _StubResponse {
  const _StubResponse(this.statusCode, this.data);

  final int statusCode;
  final dynamic data;
}

class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this.handler);

  final Future<_StubResponse> Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final response = await handler(options);
    if (response.statusCode == 0) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );
    }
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

Dio _dio(_RecordingAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.httpClientAdapter = adapter;
  return dio;
}

const _features = {
  'student_attendance',
  'teacher_attendance',
  'leave_management',
  'sms_notifications',
};

AdminSession _session({AdminAccess? access, Set<String> features = _features}) {
  return AdminSession(
    user: const AdminUser(id: '1', name: 'Manager', roles: ['school-admin']),
    school: const AdminSchool(id: '1', name: 'Demo School', isActive: true),
    features: features,
    access: access,
    menu: const [
      AdminMenuItem(
        type: 'link',
        label: 'Student attendance',
        apiPath: '/api/v1/admin/student-attendance',
      ),
      AdminMenuItem(
        type: 'link',
        label: 'Teacher attendance',
        apiPath: '/api/v1/admin/teacher-attendance',
      ),
      AdminMenuItem(
        type: 'link',
        label: 'Leaves',
        apiPath: '/api/v1/admin/leaves',
      ),
      AdminMenuItem(
        type: 'link',
        label: 'Notifications',
        apiPath: '/api/v1/admin/notifications',
      ),
    ],
  );
}

Widget _app(Widget home) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (context, child) => MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: AppTheme.lightTheme(const Locale('en')),
      home: home,
    ),
  );
}

void _viewport(WidgetTester tester, {double height = 812}) {
  tester.view.physicalSize = Size(375, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

class _FakeAttendanceService implements AdminAttendanceService {
  Object? sheetError;
  Object? saveError;
  List<AdminAttendanceEntry> sheet = const [
    AdminAttendanceEntry(id: '1', personId: '1', name: 'Rahim'),
    AdminAttendanceEntry(
      id: '2',
      personId: '2',
      name: 'Karim',
      status: 'absent',
      notificationUserId: '55',
    ),
  ];
  int saveCalls = 0;
  Completer<void>? saveGate;
  List<AdminAttendanceEntry> saved = const [];

  @override
  Future<List<AdminOption>> getClasses() async => const [
    AdminOption(id: '3', label: 'Class Three'),
  ];

  @override
  Future<AdminAttendanceSheet> getStudentSheet({
    required String classId,
    required String date,
    String? sectionId,
  }) async {
    if (sheetError != null) throw sheetError!;
    return AdminAttendanceSheet(entries: sheet);
  }

  @override
  Future<AdminAttendanceSheet> getTeacherSheet({required String date}) async {
    if (sheetError != null) throw sheetError!;
    return AdminAttendanceSheet(entries: sheet);
  }

  @override
  Future<AdminMutationResult> saveStudentSheet({
    required String classId,
    required String date,
    String? sectionId,
    required List<AdminAttendanceEntry> entries,
  }) async {
    saveCalls++;
    saved = entries;
    if (saveGate != null) await saveGate!.future;
    if (saveError != null) throw saveError!;
    return const AdminMutationResult(message: 'Saved');
  }

  @override
  Future<AdminMutationResult> saveTeacherSheet({
    required String date,
    required List<AdminAttendanceEntry> entries,
  }) async {
    saveCalls++;
    if (saveError != null) throw saveError!;
    return const AdminMutationResult();
  }

  @override
  Future<AdminAttendanceRecordPage> getStudentRecords({
    String? classId,
    String? date,
    String? studentId,
    int page = 1,
  }) async => const AdminAttendanceRecordPage();

  @override
  Future<AdminAttendanceRecordPage> getTeacherRecords({
    String? date,
    int page = 1,
  }) async => const AdminAttendanceRecordPage();

  @override
  Future<List<AdminReportRow>> getStudentMonthlyReport({
    required String classId,
    required int month,
    required int year,
  }) async => const [];

  @override
  Future<List<AdminReportRow>> getTeacherMonthlyReport({
    required int month,
    required int year,
  }) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeLeaveService implements AdminLeaveService {
  Object? listError;
  List<AdminLeave> leaves = const [
    AdminLeave(
      id: '7',
      personName: 'Rahim',
      who: 'student',
      status: 'pending',
      startDate: '2026-12-21',
      endDate: '2026-12-22',
      reason: 'Fever',
    ),
  ];
  final List<String> decisions = [];
  int decideCalls = 0;

  @override
  Future<AdminLeavePage> getLeaves({
    String? status,
    String? who,
    String? studentId,
    int page = 1,
  }) async {
    if (listError != null) throw listError!;
    return AdminLeavePage(items: leaves);
  }

  @override
  Future<List<AdminLeaveBalance>> getBalances() async => const [];

  @override
  Future<AdminMutationResult> decide(
    String id, {
    required String action,
    String? note,
  }) async {
    decideCalls++;
    decisions.add(action);
    return const AdminMutationResult(message: 'Done');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeNoticeService implements AdminNotificationService {
  int sendCalls = 0;
  Object? sendError;
  Map<String, Object?>? lastSend;
  Object? historyError;
  List<AdminSentNotice> history = const [];

  @override
  Future<List<AdminOption>> getClasses() async => const [
    AdminOption(id: '3', label: 'Class Three'),
  ];

  @override
  Future<List<AdminNoticeRecipient>> getStudents({String? classId}) async =>
      const [];

  @override
  Future<List<AdminNoticeRecipient>> getTeachers() async => const [];

  @override
  Future<AdminSentNoticePage> getHistory({int page = 1}) async {
    if (historyError != null) throw historyError!;
    return AdminSentNoticePage(items: history);
  }

  @override
  Future<AdminMutationResult> send({
    required String title,
    required String message,
    required String audience,
    required String deliveryChannel,
    String? classId,
    List<String>? userIds,
    String? notificationType,
  }) async {
    sendCalls++;
    lastSend = {
      'title': title,
      'audience': audience,
      'channel': deliveryChannel,
      'classId': classId,
      'userIds': userIds,
    };
    if (sendError != null) throw sendError!;
    return const AdminMutationResult(message: 'Notice sent.');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('parsing', () {
    test(
      'student sheet reads students, saved status, and guardian user id',
      () {
        final sheet = AdminAttendanceSheet.fromPayload({
          'success': true,
          'classes': [
            {'id': 3, 'name': 'Class Three'},
          ],
          'students': [
            {
              'id': 1,
              'name': 'Rahim',
              'roll_no': 4,
              'attendance': {'id': 90, 'status': 'late', 'remarks': 'Bus'},
              'parent': {'user_id': 55},
            },
            {'student_id': 2, 'student_name': 'Karim', 'status': 'none'},
          ],
        }, teacher: false);

        expect(sheet.classes.single.label, 'Class Three');
        expect(sheet.entries, hasLength(2));
        expect(sheet.entries.first.personId, '1');
        expect(sheet.entries.first.status, 'late');
        expect(sheet.entries.first.remarks, 'Bus');
        expect(sheet.entries.first.notificationUserId, '55');
        expect(sheet.entries.last.status, '');
      },
    );

    test('paginated attendance records expose record ids and next page', () {
      final page = AdminAttendanceRecordPage.fromPayload({
        'data': [
          {
            'id': 90,
            'student_id': 1,
            'date': '2026-12-20',
            'status': 'absent',
            'student': {
              'id': 1,
              'user': {'name': 'Rahim'},
              'class': {'id': 3, 'name': 'Class Three'},
            },
          },
        ],
        'meta': {'current_page': 1, 'last_page': 2, 'total': 3},
      }, teacher: false);

      expect(page.items.single.id, '90');
      expect(page.items.single.personId, '1');
      expect(page.items.single.name, 'Rahim');
      expect(page.items.single.className, 'Class Three');
      expect(page.info.hasMore, isTrue);
    });

    test('attendance records read student and teacher names sent as text', () {
      final students = AdminAttendanceRecordPage.fromPayload({
        'attendances': {
          'current_page': 1,
          'data': [
            {
              'id': 66,
              'date': '2026-12-22',
              'student': 'Shakib Ahmed',
              'class': 'Class Four',
              'status': 'present',
            },
          ],
        },
      }, teacher: false);
      expect(students.items.single.name, 'Shakib Ahmed');
      expect(students.items.single.className, 'Class Four');

      final teachers = AdminAttendanceRecordPage.fromPayload({
        'attendances': {
          'current_page': 1,
          'data': [
            {
              'id': 7,
              'date': '2026-12-16',
              'teacher': 'Abdul Karim',
              'department': 'Social Science Department',
              'check_in_time': '00:13',
              'check_out_time': '03:13',
              'status': 'present',
            },
          ],
        },
      }, teacher: true);
      expect(teachers.items.single.name, 'Abdul Karim');
      expect(teachers.items.single.className, 'Social Science Department');
      expect(teachers.items.single.checkIn, '00:13');
    });

    test('leave list and balances parse nested people', () {
      final page = AdminLeavePage.fromPayload({
        'leaves': [
          {
            'id': 7,
            'status': 'Pending',
            'student': {'id': 4, 'name': 'Rahim'},
            'leave_type': {'id': 1, 'name': 'Sick Leave'},
            'start_date': '2026-12-21',
            'end_date': '2026-12-22',
            'reason': 'Fever',
          },
        ],
      });
      expect(page.items.single.status, 'pending');
      expect(page.items.single.who, 'student');
      expect(page.items.single.personId, '4');
      expect(page.items.single.typeName, 'Sick Leave');
      expect(page.items.single.isPending, isTrue);

      final balances = parseAdminLeaveBalances({
        'teachers': [
          {
            'name': 'Karim Sir',
            'types': [
              {
                'name': 'Casual',
                'used': 2,
                'remaining': 8,
                'days_per_year': 10,
              },
            ],
          },
        ],
      });
      expect(balances.single.name, 'Karim Sir');
      expect(balances.single.remaining, '8');
      expect(balances.single.who, 'teacher');
    });

    test('sent history reads audience and channel', () {
      final page = AdminSentNoticePage.fromPayload({
        'data': {
          'data': [
            {
              'id': 1,
              'title': 'Holiday',
              'message': 'Closed tomorrow',
              'type': 'class',
              'delivery_channel': 'sms',
              'created_at': '2026-12-20T10:00:00',
            },
          ],
          'current_page': 1,
          'last_page': 1,
        },
      });
      expect(page.items.single.title, 'Holiday');
      expect(page.items.single.audience, 'class');
      expect(page.items.single.channel, 'sms');
      expect(page.info.hasMore, isFalse);
    });

    test('sent history collapses recipient rows into one sent record', () {
      final page = AdminSentNoticePage.fromPayload({
        'notifications': {
          'data': [
            for (var i = 1; i <= 3; i++)
              {
                'id': i,
                'title': 'hhg',
                'message': 'fffg',
                'type': 'announcement',
                'date': '23 Dec 2026',
                'time': '00:29',
                'user': {'name': 'Parent $i'},
              },
            {
              'id': 4,
              'title': 'Sent: hhg',
              'message':
                  'You sent a notification to 3 users.\n\nType: students\nChannel: push',
              'type': 'notification_sent',
              'user': {'name': 'Admin'},
              'date': '23 Dec 2026',
              'time': '00:29',
            },
          ],
          'current_page': 1,
          'last_page': 1,
        },
      });
      expect(page.items, hasLength(1));
      expect(page.items.single.title, 'hhg');
      expect(page.items.single.audience, 'students');
      expect(page.items.single.channel, 'push');
    });

    test('sent history groups recipient copies when no sent record exists', () {
      final page = AdminSentNoticePage.fromPayload({
        'notifications': {
          'data': [
            for (var i = 1; i <= 4; i++)
              {
                'id': i,
                'title': 'Holiday',
                'message': 'Closed tomorrow',
                'type': 'announcement',
                'date': '23 Dec 2026',
                'time': '00:29',
                'user': {'name': 'Parent $i'},
              },
          ],
          'current_page': 1,
          'last_page': 1,
        },
      });
      expect(page.items, hasLength(1));
      expect(page.items.single.title, 'Holiday');
    });

    test(
      'absence notice falls back to the class when a user id is missing',
      () {
        const withIds = AdminAbsenceNotice(
          classId: '3',
          date: '2026-12-21',
          absentStudents: [
            AdminAttendanceEntry(
              id: '1',
              personId: '1',
              name: 'Rahim',
              notificationUserId: '55',
            ),
          ],
        );
        expect(withIds.audience, 'individual');
        expect(withIds.userIds, ['55']);

        const missing = AdminAbsenceNotice(
          classId: '3',
          date: '2026-12-21',
          absentStudents: [
            AdminAttendanceEntry(id: '1', personId: '1', name: 'Rahim'),
          ],
        );
        expect(missing.audience, 'class');
      },
    );

    test('menu paths map to attendance, leave, and notice screens', () {
      expect(
        adminDestinationForPath('/admin/student-attendance'),
        AdminHomeDestination.studentAttendance,
      );
      expect(
        adminDestinationForPath('/admin/teacher-attendance/report/monthly'),
        AdminHomeDestination.teacherAttendance,
      );
      expect(
        adminDestinationForPath('/admin/leaves'),
        AdminHomeDestination.leaves,
      );
      expect(
        adminDestinationForPath('/admin/notifications/history'),
        AdminHomeDestination.sentHistory,
      );
      expect(
        adminDestinationForPath('/admin/notifications'),
        AdminHomeDestination.sendNotice,
      );
      expect(
        adminDestinationForPath('/admin/smart-attendance/scan'),
        AdminHomeDestination.qr,
      );
      expect(
        adminDestinationForPath('/admin/expenses'),
        AdminHomeDestination.incomeExpenses,
      );
      expect(
        adminDestinationForPath('/admin/finances'),
        AdminHomeDestination.incomeExpenses,
      );
      expect(
        adminDestinationForPath('/admin/fee-collections'),
        AdminHomeDestination.otherFees,
      );
      expect(
        adminDestinationForPath('/admin/classes'),
        AdminHomeDestination.classes,
      );
      expect(
        adminDestinationForPath('/admin/exams'),
        AdminHomeDestination.exams,
      );
      expect(
        adminDestinationForPath('/admin/routines/class'),
        AdminHomeDestination.routines,
      );
      expect(
        adminDestinationForPath('/admin/routines/exam'),
        AdminHomeDestination.examRoutine,
      );
      expect(
        adminDestinationForPath('/admin/diaries'),
        AdminHomeDestination.diary,
      );
      expect(
        adminDestinationForPath('/admin/questions'),
        AdminHomeDestination.questions,
      );
      expect(
        adminDestinationForPath('/admin/teachers'),
        AdminHomeDestination.teachers,
      );
      expect(adminDestinationForPath('/admin/leaves/types'), isNull);
    });
  });

  group('requests', () {
    test('student attendance save sends the sheet and section', () async {
      final adapter = _RecordingAdapter(
        (_) async =>
            const _StubResponse(200, {'success': true, 'message': 'Saved'}),
      );
      final service = AdminAttendanceService(dio: _dio(adapter));
      await service.saveStudentSheet(
        classId: '3',
        date: '2026-12-20',
        sectionId: '2',
        entries: const [
          AdminAttendanceEntry(
            id: '1',
            personId: '1',
            name: 'Rahim',
            status: 'absent',
            remarks: 'Sick',
          ),
        ],
      );
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/admin/student-attendance');
      final body = request.data as Map;
      expect(body['class_id'], 3);
      expect(body['section_id'], 2);
      expect((body['attendances'] as List).single, {
        'student_id': 1,
        'status': 'absent',
        'remarks': 'Sick',
      });
    });

    test('leave decision and notice send use documented bodies', () async {
      final adapter = _RecordingAdapter(
        (_) async => const _StubResponse(200, {'success': true}),
      );
      await AdminLeaveService(
        dio: _dio(adapter),
      ).decide('7', action: 'approve', note: 'Get well');
      await AdminNotificationService(dio: _dio(adapter)).send(
        title: 'Holiday',
        message: 'Closed',
        audience: 'individual',
        deliveryChannel: 'both',
        userIds: const ['55'],
      );
      expect(adapter.requests[0].path, '/admin/leaves/7/decide');
      expect(adapter.requests[0].data, {
        'action': 'approve',
        'note': 'Get well',
      });
      expect(adapter.requests[1].path, '/admin/notifications/send');
      expect((adapter.requests[1].data as Map)['user_ids'], [55]);
      expect((adapter.requests[1].data as Map)['delivery_channel'], 'both');
    });

    test('GET requests retry network failures', () async {
      var calls = 0;
      final adapter = _RecordingAdapter((_) async {
        calls++;
        if (calls < 3) return const _StubResponse(0, null);
        return const _StubResponse(200, {'leaves': []});
      });
      final service = AdminLeaveService(
        dio: _dio(adapter),
        retryDelays: const [Duration.zero, Duration.zero],
        sleep: (_) async {},
      );
      final page = await service.getLeaves();
      expect(page.items, isEmpty);
      expect(calls, 3);
    });

    test('write requests are not retried automatically', () async {
      var calls = 0;
      final adapter = _RecordingAdapter((_) async {
        calls++;
        return const _StubResponse(0, null);
      });
      final service = AdminNotificationService(dio: _dio(adapter));
      await expectLater(
        service.send(
          title: 'A',
          message: 'B',
          audience: 'all',
          deliveryChannel: 'push',
        ),
        throwsA(
          isA<ApiException>().having((e) => e.isNetwork, 'network', true),
        ),
      );
      expect(calls, 1);
    });
  });

  group('providers', () {
    test(
      'unmarked students start as present and changes are tracked',
      () async {
        final service = _FakeAttendanceService();
        final provider = AdminAttendanceSheetProvider(
          service: service,
          teacher: false,
        );
        await provider.loadClasses();
        await provider.loadSheet();
        expect(provider.entries.first.status, 'present');
        expect(provider.isDirty, isFalse);
        provider.updateEntry('1', (entry) => entry.copyWith(status: 'late'));
        expect(provider.isDirty, isTrue);
        expect(provider.absentEntries.single.name, 'Karim');
        provider.dispose();
      },
    );

    test(
      'unmarked teachers stay unmarked and only marked teachers save',
      () async {
        final service = _FakeAttendanceService()
          ..sheet = const [
            AdminAttendanceEntry(id: '12', personId: '12', name: 'Abdul Karim'),
            AdminAttendanceEntry(id: '10', personId: '10', name: 'Abdullah'),
            AdminAttendanceEntry(id: '13', personId: '13', name: 'Jasim Uddin'),
            AdminAttendanceEntry(
              id: '11',
              personId: '11',
              name: 'Kamal Hossain',
            ),
            AdminAttendanceEntry(id: '14', personId: '14', name: 'Mir Ali'),
          ];
        final provider = AdminAttendanceSheetProvider(
          service: service,
          teacher: true,
        );
        await provider.loadSheet();
        expect(provider.entries.every((entry) => entry.status.isEmpty), isTrue);
        expect(provider.teacherEntriesToSave, isEmpty);

        provider.updateEntry(
          '12',
          (entry) => entry.copyWith(
            status: 'present',
            checkIn: '08:00',
            checkOut: '20:00',
          ),
        );
        expect(provider.teacherEntriesToSave, hasLength(1));
        expect(provider.teacherEntriesToSave.single.personId, '12');
        expect((await provider.save()).success, isTrue);
        expect(service.saveCalls, 1);
        provider.dispose();
      },
    );

    test('attendance times keep PM and display one period', () {
      expect(adminTimeTo24Hour('08:00 PM'), '20:00');
      expect(adminTimeTo24Hour('20:00 PM'), '20:00');
      expect(adminTimeTo24Hour('08:00 AM'), '08:00');
      expect(adminTimeTo24Hour('12:00 AM'), '00:00');
      expect(adminTimeDisplay('20:00'), '8:00 PM');
      expect(adminTimeDisplay('08:00'), '8:00 AM');
      expect(adminTimeDisplay('20:00 PM'), '8:00 PM');
      expect(adminTimeDisplay('08:00 PM PM'), '8:00 PM');

      final entry = AdminAttendanceEntry.fromJson({
        'id': 12,
        'name': 'Abdul Karim',
        'check_in_time': '08:00 AM',
        'check_out_time': '08:00 PM',
      }, teacher: true);
      expect(entry.checkIn, '08:00');
      expect(entry.checkOut, '20:00');
    });

    test('duplicate attendance saves are ignored while saving', () async {
      final service = _FakeAttendanceService()..saveGate = Completer<void>();
      final provider = AdminAttendanceSheetProvider(
        service: service,
        teacher: false,
      );
      await provider.loadClasses();
      await provider.loadSheet();
      final first = provider.save();
      final second = await provider.save();
      expect(second.success, isFalse);
      expect(service.saveCalls, 1);
      service.saveGate!.complete();
      expect((await first).success, isTrue);
      expect(provider.isDirty, isFalse);
      provider.dispose();
    });

    test(
      'network failure during save is marked uncertain and keeps entries',
      () async {
        final service = _FakeAttendanceService()
          ..saveError = const ApiException(
            kind: ApiErrorKind.network,
            message: 'No internet connection. Please check your network.',
          );
        final provider = AdminAttendanceSheetProvider(
          service: service,
          teacher: false,
        );
        await provider.loadClasses();
        await provider.loadSheet();
        provider.updateEntry('1', (entry) => entry.copyWith(status: 'absent'));
        final result = await provider.save();
        expect(result.success, isFalse);
        expect(result.uncertain, isTrue);
        expect(provider.saveUncertain, isTrue);
        expect(provider.entries.first.status, 'absent');
        provider.dispose();
      },
    );

    test('leave list keeps loaded rows when a refresh fails', () async {
      final service = _FakeLeaveService();
      final provider = AdminLeaveListProvider(service: service);
      await provider.load();
      expect(provider.items, hasLength(1));
      service.listError = const ApiException(
        kind: ApiErrorKind.timeout,
        message: 'The request timed out. Please try again.',
      );
      await provider.load();
      expect(provider.items, hasLength(1));
      expect(provider.errorMessage, 'The request timed out. Please try again.');
      provider.dispose();
    });

    test('forbidden leave response is marked forbidden', () async {
      final service = _FakeLeaveService()
        ..listError = const ApiException(
          kind: ApiErrorKind.forbidden,
          statusCode: 403,
          message: 'Your plan does not include Leave management.',
        );
      final provider = AdminLeaveListProvider(service: service);
      await provider.load();
      expect(provider.isForbidden, isTrue);
      provider.dispose();
    });
  });

  group('screens', () {
    testWidgets('attendance sheet shows students and saves statuses', (
      tester,
    ) async {
      _viewport(tester);
      final service = _FakeAttendanceService();
      await tester.pumpWidget(
        _app(
          AdminAttendanceScreen(
            session: _session(),
            initialKind: AdminAttendanceKind.student,
            service: service,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Rahim'), findsOneWidget);
      expect(find.text('Karim'), findsOneWidget);
      await tester.tap(find.text('Late').first);
      await tester.pump();
      await tester.tap(find.text('Update attendance'));
      await tester.pump();
      expect(service.saveCalls, 1);
      expect(service.saved.first.status, 'late');
      await tester.pumpAndSettle();
      expect(find.text('Notify guardians?'), findsOneWidget);
    });

    testWidgets('attendance load failure shows retry and offline message', (
      tester,
    ) async {
      _viewport(tester);
      final service = _FakeAttendanceService()
        ..sheetError = const ApiException(
          kind: ApiErrorKind.network,
          message: 'No internet connection. Please check your network.',
        );
      await tester.pumpWidget(
        _app(
          AdminAttendanceScreen(
            session: _session(),
            initialKind: AdminAttendanceKind.teacher,
            service: service,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ErrorState), findsOneWidget);
      expect(
        find.text('No internet connection. Please check your network.'),
        findsOneWidget,
      );
      expect(find.text('Try Again'), findsOneWidget);

      service.sheetError = null;
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();
      expect(find.text('Rahim'), findsOneWidget);
    });

    testWidgets('view-only staff do not see the attendance save button', (
      tester,
    ) async {
      _viewport(tester);
      final session = _session(
        access: const AdminAccess(
          permissions: {
            'student_attendance': {'view'},
          },
        ),
      );
      await tester.pumpWidget(
        _app(
          AdminAttendanceScreen(
            session: session,
            initialKind: AdminAttendanceKind.student,
            service: _FakeAttendanceService(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Save attendance'), findsNothing);
      expect(find.text('Mark'), findsNothing);
    });

    testWidgets(
      'student attendance records show loading until the first request finishes',
      (tester) async {
        _viewport(tester);
        final service = _DelayedStudentRecordsService();
        await tester.pumpWidget(
          _app(
            AdminAttendanceScreen(
              session: _session(),
              initialKind: AdminAttendanceKind.student,
              initialSection: 'records',
              initialStudentId: '1',
              initialStudentName: 'Rahim',
              initialClassId: '3',
              service: service,
            ),
          ),
        );
        await tester.pump();

        expect(find.text('No attendance records found.'), findsNothing);
        expect(find.byType(LoadingShimmer), findsWidgets);

        service.classesGate.complete();
        await tester.pump();
        await tester.pump();

        expect(find.text('No attendance records found.'), findsNothing);
        expect(find.byType(LoadingShimmer), findsWidgets);

        service.recordsGate.complete();
        await tester.pumpAndSettle();

        expect(find.text('No attendance records found.'), findsNothing);
        expect(find.text('Rahim'), findsWidgets);
        expect(find.byType(LoadingShimmer), findsNothing);
      },
    );

    testWidgets('attendance filter sheet opens and applies section', (
      tester,
    ) async {
      _viewport(tester);
      await tester.pumpWidget(
        _app(
          AdminAttendanceScreen(
            session: _session(),
            initialKind: AdminAttendanceKind.student,
            service: _FakeAttendanceService(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('admin_attendance_filter_button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Filters'), findsOneWidget);
      expect(find.text('Student attendance'), findsWidgets);
      await tester.tap(find.text('Records'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply filters'));
      await tester.pumpAndSettle();
    });

    testWidgets('leave filter sheet opens', (tester) async {
      _viewport(tester);
      await tester.pumpWidget(
        _app(
          AdminLeaveScreen(session: _session(), service: _FakeLeaveService()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('admin_leave_filter_button')));
      await tester.pumpAndSettle();
      expect(find.text('Filters'), findsOneWidget);
      expect(find.text('Pending'), findsWidgets);
    });

    testWidgets('leave list shows empty state for no requests', (tester) async {
      _viewport(tester);
      final service = _FakeLeaveService()..leaves = const [];
      await tester.pumpWidget(
        _app(AdminLeaveScreen(session: _session(), service: service)),
      );
      await tester.pumpAndSettle();
      expect(find.text('No results match these filters.'), findsOneWidget);
    });

    testWidgets('approving leave asks for confirmation before sending', (
      tester,
    ) async {
      _viewport(tester);
      final service = _FakeLeaveService();
      await tester.pumpWidget(
        _app(
          AdminLeaveDetailScreen(
            leave: service.leaves.single,
            service: service,
            canDecide: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Approve'));
      await tester.pumpAndSettle();
      expect(find.text('Approve this leave?'), findsOneWidget);
      expect(service.decideCalls, 0);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(service.decideCalls, 0);

      await tester.tap(find.text('Approve'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Approve').last);
      await tester.pumpAndSettle();
      expect(service.decisions, ['approve']);
      expect(find.text('Approved'), findsOneWidget);
    });

    testWidgets('notice form validates required fields', (tester) async {
      _viewport(tester, height: 2400);
      final service = _FakeNoticeService();
      await tester.pumpWidget(
        _app(AdminNoticesScreen(session: _session(), service: service)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Send notice'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a title.'), findsOneWidget);
      expect(service.sendCalls, 0);
    });

    testWidgets('uncertain notice send points to sent history', (tester) async {
      _viewport(tester, height: 2400);
      final service = _FakeNoticeService()
        ..sendError = const ApiException(
          kind: ApiErrorKind.timeout,
          message: 'The request timed out. Please try again.',
        );
      await tester.pumpWidget(
        _app(AdminNoticesScreen(session: _session(), service: service)),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'Holiday');
      await tester.enterText(find.byType(TextField).at(1), 'Closed tomorrow');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Send notice'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Check Sent history before sending again'),
        findsOneWidget,
      );
      expect(find.text('Holiday'), findsOneWidget);
    });

    testWidgets('sent history shows an empty state', (tester) async {
      _viewport(tester);
      await tester.pumpWidget(
        _app(
          AdminNoticesScreen(
            session: _session(),
            historyOnly: true,
            service: _FakeNoticeService(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No sent notices yet.'), findsOneWidget);
    });

    testWidgets('absence notice targets guardians individually', (
      tester,
    ) async {
      _viewport(tester, height: 2400);
      final service = _FakeNoticeService();
      await tester.pumpWidget(
        _app(
          AdminNoticesScreen(
            session: _session(),
            service: service,
            absenceNotice: const AdminAbsenceNotice(
              classId: '3',
              className: 'Class Three',
              date: '2026-12-21',
              absentStudents: [
                AdminAttendanceEntry(
                  id: '2',
                  personId: '2',
                  name: 'Karim',
                  status: 'absent',
                  notificationUserId: '55',
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Karim'), findsOneWidget);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Send notice'));
      await tester.pumpAndSettle();
      expect(service.lastSend?['audience'], 'individual');
      expect(service.lastSend?['userIds'], ['55']);
    });
  });
}
