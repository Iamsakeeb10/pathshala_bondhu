import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_dashboard_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_dashboard.dart';

class _StubResponse {
  const _StubResponse(this.statusCode, this.data);

  final int statusCode;
  final dynamic data;
}

class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this.responses);

  final List<_StubResponse> responses;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final response = responses.length > 1
        ? responses.removeAt(0)
        : responses.first;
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

AdminDashboardService _service(HttpClientAdapter adapter, {DateTime? now}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.httpClientAdapter = adapter;
  return AdminDashboardService(
    dio: dio,
    retryDelays: const [Duration.zero, Duration.zero],
    sleep: (_) async {},
    now: () => now ?? DateTime(2026, 12, 21),
  );
}

void main() {
  test('parses flat and nested dashboard fields with aliases', () {
    final dashboard = AdminDashboard.fromJson({
      'stats': {
        'active_students': '120',
        'active_teachers': 8,
        'today_student_attendance': {
          'present': 100,
          'total': 110,
          'percentage': 90.9,
        },
      },
      'attendance': {
        'teacher': {'present_count': 6, 'total_teachers': 8},
      },
      'fee_collection': {
        'today': '1,500.50',
        'month': 25000,
        'unpaid_fees': {'count': 12, 'total_amount': '18,000'},
      },
      'income_expense': {'income': 40000, 'expense': 30000},
      'leaves': {'pending': 3},
      'recent_admissions': {
        'data': [
          {
            'student_name': 'Amina',
            'class_name': 'Class 5',
            'admission_date': '2026-12-20',
          },
        ],
      },
    });

    expect(dashboard.activeStudents, 120);
    expect(dashboard.activeTeachers, 8);
    expect(dashboard.todayStudentAttendance?.present, 100);
    expect(dashboard.todayStudentAttendance?.total, 110);
    expect(dashboard.todayStudentAttendance?.percentage, 90.9);
    expect(dashboard.todayTeacherAttendance?.present, 6);
    expect(dashboard.todayTeacherAttendance?.total, 8);
    expect(dashboard.todayFeesCollected, 1500.5);
    expect(dashboard.monthFeesCollected, 25000);
    expect(dashboard.unpaidFeesCount, 12);
    expect(dashboard.unpaidFeesAmount, 18000);
    expect(dashboard.monthIncome, 40000);
    expect(dashboard.monthExpense, 30000);
    expect(dashboard.pendingLeaves, 3);
    expect(dashboard.recentAdmissions, hasLength(1));
    expect(dashboard.recentAdmissions.single.name, 'Amina');
    expect(dashboard.recentAdmissions.single.className, 'Class 5');
    expect(dashboard.hasSummaryData, isTrue);
  });

  test('parses v1 dashboard stats, trends, labels and recent users', () {
    final dashboard = AdminDashboard.fromJson({
      'today': 'Mon, 21 Dec 2026',
      'month': '2026-12',
      'monthLabel': 'December 2026',
      'stats': {
        'total_users': 50,
        'total_schools': 5,
        'total_students': 23,
        'total_teachers': 5,
        'total_classes': 2,
        'total_subjects': 6,
        'upcoming_exams': 0,
        'new_admissions': 10,
        'total_income': 900,
        'total_expenses': 4000,
        'student_attendance_rate': 87.5,
        'teacher_attendance_rate': 20,
        'show_finance': true,
        'is_global': false,
        'financial_trend': [
          {'month': 'Nov', 'income': 500, 'expense': 0},
          {'month': 'Dec', 'income': 900, 'expense': 4000},
        ],
        'admissions_trend': [
          {'month': 'Nov', 'count': 0},
          {'month': 'Dec', 'count': 3},
        ],
      },
      'recentUsers': [
        {
          'id': 90,
          'name': 'Ruma Begum',
          'role': 'Guardian',
          'joined': '1 day ago',
        },
      ],
    });

    expect(dashboard.activeStudents, 23);
    expect(dashboard.activeTeachers, 5);
    expect(dashboard.totalClasses, 2);
    expect(dashboard.totalSubjects, 6);
    expect(dashboard.newAdmissions, 10);
    expect(dashboard.upcomingExams, 0);
    expect(dashboard.studentAttendanceRate, 87.5);
    expect(dashboard.teacherAttendanceRate, 20);
    expect(dashboard.monthIncome, 900);
    expect(dashboard.monthExpense, 4000);
    expect(dashboard.netBalance, -3100);
    expect(dashboard.showFinance, isTrue);
    expect(dashboard.todayLabel, 'Mon, 21 Dec 2026');
    expect(dashboard.monthLabel, 'December 2026');
    expect(dashboard.financialTrend, hasLength(2));
    expect(dashboard.admissionsTrend.last.count, 3);
    expect(dashboard.recentUsers.single.name, 'Ruma Begum');
    expect(dashboard.recentUsers.single.role, 'Guardian');
    expect(dashboard.recentUsers.single.joined, '1 day ago');
  });

  test('parses expanded dashboard summary fields from stats', () {
    final dashboard = AdminDashboard.fromJson({
      'today': 'Thu, 24 Dec 2026',
      'month': '2026-12',
      'stats': {
        'total_students': 28,
        'total_teachers': 5,
        'today_student_attendance': {
          'present': 0,
          'late': 0,
          'absent': 0,
          'leave': 0,
          'total': 0,
          'enrolled': 28,
          'percentage': 0,
        },
        'today_teacher_attendance': {
          'present': 1,
          'late': 1,
          'absent': 3,
          'leave': 0,
          'total': 5,
          'enrolled': 5,
          'percentage': 40,
        },
        'pending_leaves': 0,
        'unpaid_fees_count': 27,
        'unpaid_fees_amount': 11600,
        'classes': [
          {'id': 14, 'name': 'Class Three', 'students_count': 0},
          {'id': 10, 'name': 'Class Four', 'students_count': 19},
          {'id': 9, 'name': 'Class Five', 'students_count': 9},
        ],
      },
    });

    expect(dashboard.todayStudentAttendance?.present, 0);
    expect(dashboard.todayStudentAttendance?.enrolled, 28);
    expect(dashboard.todayStudentAttendance?.expectedTotal, 28);
    expect(dashboard.todayStudentAttendance?.attended, 0);
    expect(dashboard.todayStudentAttendance?.isNotTaken, isTrue);
    expect(dashboard.todayTeacherAttendance?.attended, 2);
    expect(dashboard.todayTeacherAttendance?.expectedTotal, 5);
    expect(dashboard.todayTeacherAttendance?.isNotTaken, isFalse);
    expect(dashboard.pendingLeaves, 0);
    expect(dashboard.unpaidFeesCount, 27);
    expect(dashboard.unpaidFeesAmount, 11600);
    expect(dashboard.classSummaries, hasLength(3));
    expect(dashboard.classSummaries!.last.name, 'Class Five');
    expect(dashboard.classSummaries!.last.studentsCount, 9);
  });

  test('parses all-time fee summary totals and breakdown', () {
    final dashboard = AdminDashboard.fromJson({
      'month': '2026-12',
      'feeSummary': {
        'total_collected': 5000,
        'tuition_collected': 4500,
        'admission_collected': 500,
        'other_collected': 0,
        'total_due': 89700,
        'months': [
          {
            'month': 12,
            'is_current': true,
            'is_future': false,
            'collected': 5000,
            'due': 9900,
          },
        ],
      },
    });

    expect(dashboard.totalCollected, 5000);
    expect(dashboard.tuitionCollected, 4500);
    expect(dashboard.admissionCollected, 500);
    expect(dashboard.otherCollected, 0);
    expect(dashboard.totalDue, 89700);
    expect(dashboard.unpaidFeesAmount, isNull);
    expect(dashboard.monthFeesCollected, 5000);
    expect(dashboard.monthFeesDue, 9900);
  });

  test('live december stats do not treat income as fees collected', () {
    final dashboard = AdminDashboard.fromJson({
      'today': 'Thu, 24 Dec 2026',
      'month': '2026-12',
      'monthLabel': 'December 2026',
      'stats': {
        'total_income': 4300,
        'total_expenses': 4000,
        'financial_trend': [
          {'month': 'Nov', 'income': 500, 'expense': 0},
          {'month': 'Dec', 'income': 4300, 'expense': 4000},
        ],
      },
    });

    expect(dashboard.monthIncome, 4300);
    expect(dashboard.monthExpense, 4000);
    expect(dashboard.monthFeesCollected, isNot(4300));
  });

  test('this month fee cards prefer the current fee summary month', () {
    final dashboard = AdminDashboard.fromJson({
      'month': '2026-12',
      'month_fees_collected': 1200,
      'feeSummary': {
        'total_collected': 9000,
        'total_due': 15000,
        'months': [
          {'month': 12, 'is_current': true, 'collected': 3900, 'due': 11200},
        ],
      },
    });

    expect(dashboard.monthFeesCollected, 3900);
    expect(dashboard.monthFeesDue, 11200);
    expect(dashboard.totalCollected, 9000);
    expect(dashboard.totalDue, 15000);
  });

  test('website december fee summary row uses total collected', () {
    final dashboard = AdminDashboard.fromJson({
      'month': '2026-12',
      'stats': {'total_income': 4300, 'total_expenses': 4000},
      'feeSummary': {
        'total_collected': 8900,
        'monthly_fee_collected': 6300,
        'admission_fees': 2200,
        'other_fees': 400,
        'total_due': 90500,
        'months': [
          {
            'month': 'December',
            'is_current': true,
            'monthly_fee_collected': 1700,
            'admission_fees': 2200,
            'other_fees': 400,
            'total_collected': 4300,
            'due': 11200,
          },
        ],
      },
    });

    expect(dashboard.monthFeesCollected, 4300);
    expect(dashboard.monthFeesDue, 11200);
    expect(dashboard.monthIncome, 4300);
    expect(dashboard.totalCollected, 8900);
    expect(dashboard.tuitionCollected, 6300);
    expect(dashboard.admissionCollected, 2200);
    expect(dashboard.otherCollected, 400);
  });

  test('fetches and unwraps the dashboard envelope', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {
        'success': true,
        'data': {
          'active_students': 42,
          'active_teachers': 5,
          'today_fee_collection': 750,
        },
      }),
    ]);
    final service = _service(adapter);

    final dashboard = await service.getDashboard();

    expect(dashboard.activeStudents, 42);
    expect(dashboard.activeTeachers, 5);
    expect(dashboard.todayFeesCollected, 750);
    expect(adapter.requests, hasLength(1));
    expect(adapter.requests.single.path, '/admin/dashboard');
  });

  test('force refresh asks the dashboard to skip the short cache', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {
        'success': true,
        'data': {'active_students': 42},
      }),
    ]);
    final service = _service(adapter);

    await service.getDashboard(refresh: true);

    expect(adapter.requests.single.queryParameters['refresh'], 1);
  });

  test('does not retry forbidden dashboard responses', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(403, {
        'success': false,
        'message': 'You do not have permission to view the dashboard.',
      }),
    ]);
    final service = _service(adapter);

    await expectLater(
      service.getDashboard(),
      throwsA(
        isA<ApiException>()
            .having((error) => error.isForbidden, 'isForbidden', isTrue)
            .having(
              (error) => error.message,
              'message',
              'You do not have permission to view the dashboard.',
            ),
      ),
    );
    expect(adapter.requests, hasLength(1));
  });

  test('loads fallback summaries with expected paths and queries', () async {
    final adapter = _RecordingAdapter([
      _StubResponse(200, {
        'success': true,
        'data': {
          'attendances': [
            {'id': 1},
            {'id': 2},
          ],
        },
      }),
      _StubResponse(200, {
        'success': true,
        'data': [
          {'id': 1},
          {'id': 2},
          {'id': 3},
        ],
      }),
      _StubResponse(200, {
        'success': true,
        'data': {'total': 5, 'data': <dynamic>[]},
      }),
      _StubResponse(200, {
        'success': true,
        'data': [
          {'amount': 100},
          {'due_amount': '200'},
        ],
      }),
    ]);
    final service = _service(adapter);

    expect(await service.getStudentAttendanceCount(), 2);
    expect(await service.getTeacherAttendanceCount(), 3);
    expect(await service.getPendingLeavesCount(), 5);
    final dues = await service.getUnpaidFeesSummary();
    expect(dues.count, 2);
    expect(dues.amount, 300);

    expect(adapter.requests[0].path, '/admin/student-attendance');
    expect(adapter.requests[0].queryParameters, {'date': '2026-12-21'});
    expect(adapter.requests[1].path, '/admin/teacher-attendance');
    expect(adapter.requests[1].queryParameters, {'date': '2026-12-21'});
    expect(adapter.requests[2].path, '/admin/leaves');
    expect(adapter.requests[2].queryParameters, {'status': 'pending'});
    expect(adapter.requests[3].path, '/admin/monthly-fees/unpaid');
  });
}
