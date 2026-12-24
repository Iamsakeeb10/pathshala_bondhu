import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_dashboard_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_dashboard.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_session.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_dashboard_provider.dart';

class _FakeDashboardService implements AdminDashboardService {
  AdminDashboard dashboard = const AdminDashboard();
  Object? dashboardError;
  int? studentCount;
  int? teacherCount;
  int? leavesCount;
  AdminDuesSummary dues = const AdminDuesSummary();

  int dashboardCalls = 0;
  int studentCalls = 0;
  int teacherCalls = 0;
  int leavesCalls = 0;
  int duesCalls = 0;

  @override
  Future<AdminDashboard> getDashboard({bool refresh = false}) async {
    dashboardCalls++;
    final error = dashboardError;
    if (error != null) throw error;
    return dashboard;
  }

  @override
  Future<int?> getStudentAttendanceCount() async {
    studentCalls++;
    return studentCount;
  }

  @override
  Future<int?> getTeacherAttendanceCount() async {
    teacherCalls++;
    return teacherCount;
  }

  @override
  Future<int?> getPendingLeavesCount() async {
    leavesCalls++;
    return leavesCount;
  }

  @override
  Future<AdminDuesSummary> getUnpaidFeesSummary() async {
    duesCalls++;
    return dues;
  }
}

AdminSession _session({
  Set<String> features = const {
    'student_attendance',
    'teacher_attendance',
    'fee_collection',
    'expenses_finance',
    'leave_management',
  },
  List<AdminMenuItem> menu = const [
    AdminMenuItem(
      type: 'link',
      label: 'Students',
      apiPath: '/api/v1/admin/students',
    ),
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
      label: 'Fees',
      apiPath: '/api/v1/admin/monthly-fees/unpaid',
    ),
    AdminMenuItem(
      type: 'link',
      label: 'Expenses',
      apiPath: '/api/v1/admin/expenses',
    ),
    AdminMenuItem(
      type: 'link',
      label: 'Leaves',
      apiPath: '/api/v1/admin/leaves',
    ),
  ],
}) {
  return AdminSession(
    user: const AdminUser(id: '1', name: 'Admin'),
    school: const AdminSchool(id: '1', name: 'School', isActive: true),
    features: features,
    menu: menu,
  );
}

void main() {
  test(
    'loads dashboard and skips fallbacks when all counts are present',
    () async {
      final service = _FakeDashboardService()
        ..dashboard = const AdminDashboard(
          activeStudents: 120,
          activeTeachers: 8,
          todayStudentAttendance: AdminAttendanceSummary(
            present: 100,
            total: 110,
          ),
          todayTeacherAttendance: AdminAttendanceSummary(present: 7, total: 8),
          todayFeesCollected: 5000,
          monthFeesCollected: 120000,
          unpaidFeesCount: 12,
          unpaidFeesAmount: 18000,
          monthIncome: 150000,
          monthExpense: 90000,
          pendingLeaves: 3,
          classSummaries: [
            AdminClassSummary(id: '1', name: 'Class Five', studentsCount: 9),
          ],
        );
      var classCalls = 0;
      final provider = AdminDashboardProvider(
        service: service,
        classLoader: () async {
          classCalls++;
          return const [];
        },
      );

      await provider.load(session: _session());

      expect(service.dashboardCalls, 1);
      expect(service.studentCalls, 0);
      expect(service.teacherCalls, 0);
      expect(service.leavesCalls, 0);
      expect(service.duesCalls, 0);
      expect(classCalls, 0);
      expect(provider.classSummaries, hasLength(1));
      expect(provider.studentAttendanceNotTaken, isFalse);
      expect(provider.activeStudents, 120);
      expect(provider.todayFeesCollected, 5000);
      expect(provider.pendingLeaves, 3);
      expect(provider.isLoading, isFalse);
      expect(provider.hasError, isFalse);
    },
  );

  test('loads missing summaries only where the user has access', () async {
    final service = _FakeDashboardService()
      ..dashboard = const AdminDashboard(activeStudents: 80)
      ..studentCount = 25
      ..teacherCount = 5
      ..leavesCount = 4
      ..dues = const AdminDuesSummary(count: 7, amount: 900);
    final session = _session(
      features: const {
        'student_attendance',
        'fee_collection',
        'leave_management',
      },
      menu: const [
        AdminMenuItem(
          type: 'link',
          label: 'Students',
          apiPath: '/api/v1/admin/students',
        ),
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
          label: 'Fees',
          apiPath: '/api/v1/admin/monthly-fees/unpaid',
        ),
        AdminMenuItem(
          type: 'link',
          label: 'Leaves',
          apiPath: '/api/v1/admin/leaves',
        ),
      ],
    );
    var classCalls = 0;
    final provider = AdminDashboardProvider(
      service: service,
      classLoader: () async {
        classCalls++;
        return const [
          AdminClassSummary(id: '9', name: 'Class Five', studentsCount: 9),
        ];
      },
    );

    await provider.load(session: session);

    expect(classCalls, 1);
    expect(provider.classSummaries.single.name, 'Class Five');

    expect(service.studentCalls, 1);
    expect(service.teacherCalls, 0);
    expect(service.leavesCalls, 1);
    expect(service.duesCalls, 1);
    expect(provider.todayStudentAttendance?.count, 25);
    expect(provider.todayTeacherAttendance, isNull);
    expect(provider.pendingLeaves, 4);
    expect(provider.unpaidFeesCount, 7);
    expect(provider.unpaidFeesAmount, 900);
    expect(provider.monthFeesDue, isNull);
  });

  test(
    '403 dashboard marks forbidden without logging out or fallbacks',
    () async {
      final service = _FakeDashboardService()
        ..dashboardError = const ApiException(
          kind: ApiErrorKind.forbidden,
          message: 'Dashboard is not available for this staff account.',
        );
      final provider = AdminDashboardProvider(service: service);

      await provider.load(session: _session());

      expect(provider.isForbidden, isTrue);
      expect(provider.hasDashboard, isFalse);
      expect(
        provider.errorMessage,
        'Dashboard is not available for this staff account.',
      );
      expect(service.studentCalls, 0);
      expect(service.teacherCalls, 0);
      expect(service.leavesCalls, 0);
      expect(service.duesCalls, 0);
    },
  );

  test('refresh failure keeps the last successful dashboard visible', () async {
    final service = _FakeDashboardService()
      ..dashboard = const AdminDashboard(activeStudents: 55);
    final provider = AdminDashboardProvider(service: service);
    final session = _session();
    await provider.load(session: session);

    service.dashboardError = const ApiException(
      kind: ApiErrorKind.network,
      message: 'No internet connection.',
    );
    await provider.load(session: session, force: true);

    expect(provider.hasDashboard, isTrue);
    expect(provider.activeStudents, 55);
    expect(provider.hasError, isTrue);
    expect(provider.errorMessage, 'No internet connection.');
    expect(provider.isForbidden, isFalse);
  });

  test('fallback failures do not fail the dashboard load', () async {
    final service = _FakeDashboardService()
      ..dashboard = const AdminDashboard(activeStudents: 80);
    final broken = _FallingBackService(service);
    final provider = AdminDashboardProvider(service: broken);

    await provider.load(session: _session());

    expect(provider.hasDashboard, isTrue);
    expect(provider.hasError, isFalse);
    expect(provider.todayStudentAttendance, isNull);
    expect(provider.pendingLeaves, isNull);
  });

  test(
    'zero marked attendance with enrolled roster is treated as not taken',
    () async {
      final service = _FakeDashboardService()
        ..dashboard = const AdminDashboard(
          activeStudents: 28,
          todayStudentAttendance: AdminAttendanceSummary(
            present: 0,
            late: 0,
            absent: 0,
            leave: 0,
            total: 0,
            enrolled: 28,
            percentage: 0,
          ),
          todayTeacherAttendance: AdminAttendanceSummary(
            present: 0,
            late: 0,
            absent: 0,
            leave: 0,
            total: 0,
            enrolled: 5,
            percentage: 0,
          ),
          pendingLeaves: 0,
          unpaidFeesCount: 0,
          unpaidFeesAmount: 0,
        );
      final provider = AdminDashboardProvider(service: service);

      await provider.load(session: _session());

      expect(service.studentCalls, 0);
      expect(service.teacherCalls, 0);
      expect(provider.todayStudentAttendance?.expectedTotal, 28);
      expect(provider.todayStudentAttendance?.attended, 0);
      expect(provider.studentAttendanceNotTaken, isTrue);
      expect(provider.teacherAttendanceNotTaken, isTrue);
    },
  );
}

class _FallingBackService implements AdminDashboardService {
  final _FakeDashboardService inner;

  _FallingBackService(this.inner);

  @override
  Future<AdminDashboard> getDashboard({bool refresh = false}) =>
      inner.getDashboard(refresh: refresh);

  @override
  Future<int?> getStudentAttendanceCount() async =>
      throw const ApiException(kind: ApiErrorKind.network, message: 'offline');

  @override
  Future<int?> getTeacherAttendanceCount() async =>
      throw const ApiException(kind: ApiErrorKind.network, message: 'offline');

  @override
  Future<int?> getPendingLeavesCount() async =>
      throw const ApiException(kind: ApiErrorKind.network, message: 'offline');

  @override
  Future<AdminDuesSummary> getUnpaidFeesSummary() async =>
      throw const ApiException(kind: ApiErrorKind.network, message: 'offline');
}
