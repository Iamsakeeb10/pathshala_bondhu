import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_dashboard_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_dashboard.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_session.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_home_screen.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_dashboard_provider.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';
import 'package:provider/provider.dart';

class _FakeDashboardService implements AdminDashboardService {
  AdminDashboard dashboard = const AdminDashboard();
  Object? dashboardError;

  @override
  Future<AdminDashboard> getDashboard() async {
    final error = dashboardError;
    if (error != null) throw error;
    return dashboard;
  }

  @override
  Future<int?> getStudentAttendanceCount() async => null;

  @override
  Future<int?> getTeacherAttendanceCount() async => null;

  @override
  Future<int?> getPendingLeavesCount() async => null;

  @override
  Future<AdminDuesSummary> getUnpaidFeesSummary() async {
    return const AdminDuesSummary();
  }
}

const _features = {
  'student_attendance',
  'teacher_attendance',
  'fee_collection',
  'expenses_finance',
  'leave_management',
  'sms_notifications',
};

const _menu = [
  AdminMenuItem(
    type: 'link',
    label: 'Dashboard',
    apiPath: '/api/v1/admin/dashboard',
  ),
  AdminMenuItem(
    type: 'link',
    label: 'Students',
    apiPath: '/api/v1/admin/students',
  ),
  AdminMenuItem(
    type: 'link',
    label: 'Teachers',
    apiPath: '/api/v1/admin/teachers',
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
  AdminMenuItem(type: 'link', label: 'Leaves', apiPath: '/api/v1/admin/leaves'),
  AdminMenuItem(
    type: 'link',
    label: 'Notifications',
    apiPath: '/api/v1/admin/notifications',
  ),
];

AdminSession _session({AdminAccess? access}) {
  return AdminSession(
    user: const AdminUser(
      id: '1',
      name: 'School Manager',
      email: 'manager@example.com',
      roles: ['school-admin'],
    ),
    school: const AdminSchool(
      id: '1',
      name: 'Demo School',
      phone: '01700000000',
      address: 'Dhaka',
      isActive: true,
    ),
    features: _features,
    access: access,
    menu: _menu,
  );
}

const _dashboard = AdminDashboard(
  activeStudents: 120,
  activeTeachers: 8,
  todayStudentAttendance: AdminAttendanceSummary(
    present: 100,
    total: 110,
    percentage: 90.9,
  ),
  todayTeacherAttendance: AdminAttendanceSummary(present: 7, total: 8),
  todayFeesCollected: 5000,
  monthFeesCollected: 120000,
  unpaidFeesCount: 12,
  unpaidFeesAmount: 18000,
  monthIncome: 150000,
  monthExpense: 90000,
  pendingLeaves: 3,
  recentAdmissions: [
    AdminRecentAdmission(
      name: 'Amina',
      className: 'Class 5',
      date: '2026-12-20',
    ),
  ],
);

Widget _app({
  required AdminSession session,
  required AdminDashboardProvider provider,
}) {
  return ChangeNotifierProvider.value(
    value: provider,
    child: ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) => MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        theme: AppTheme.lightTheme(const Locale('en')),
        home: AdminHomeScreen(session: session),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  void setViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('admin home shows dashboard metrics and recent admissions', (
    tester,
  ) async {
    setViewport(tester);
    final service = _FakeDashboardService()..dashboard = _dashboard;
    final provider = AdminDashboardProvider(service: service);

    await tester.pumpWidget(_app(session: _session(), provider: provider));
    await tester.pumpAndSettle();

    expect(find.textContaining('School Manager'), findsWidgets);
    expect(find.textContaining('Demo School'), findsWidgets);
    expect(find.text('Active students'), findsOneWidget);
    expect(find.text('120'), findsOneWidget);
    expect(find.text('Active teachers'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('Student attendance today'), findsOneWidget);
    expect(find.text('100/110'), findsOneWidget);
    expect(find.textContaining('90.9% present'), findsOneWidget);
    expect(find.text('Teacher attendance today'), findsOneWidget);
    expect(find.text('7/8'), findsOneWidget);
    expect(find.text('Collected today'), findsOneWidget);
    expect(find.text('৳5,000'), findsOneWidget);
    expect(find.text('Collected this month'), findsOneWidget);
    expect(find.text('৳120,000'), findsOneWidget);
    expect(find.text('Unpaid fees'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('৳18,000'), findsOneWidget);
    expect(find.text('Income this month'), findsOneWidget);
    expect(find.text('৳150,000'), findsOneWidget);
    expect(find.text('Expense this month'), findsOneWidget);
    expect(find.text('৳90,000'), findsOneWidget);
    expect(find.text('Pending leaves'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Recent admissions'), findsOneWidget);
    expect(find.text('Amina'), findsOneWidget);
    expect(find.text('Collect fee'), findsOneWidget);
    expect(find.text('Dues'), findsOneWidget);
    expect(find.text('Admit student'), findsOneWidget);
    expect(find.text('Your modules'), findsOneWidget);

    final attendance = tester.getTopLeft(find.text('Student attendance')).dy;
    final students = tester.getTopLeft(find.text('Students').last).dy;
    expect(attendance, lessThan(students));
  });

  testWidgets('staff home hides finance and denied modules', (tester) async {
    setViewport(tester);
    final service = _FakeDashboardService()..dashboard = _dashboard;
    final provider = AdminDashboardProvider(service: service);
    final session = _session(
      access: const AdminAccess(
        role: 'Office assistant',
        permissions: {
          'students': {'view'},
          'student_attendance': {'view'},
          'fee_collection': {'view'},
          'leave_management': {'view'},
        },
        seeFinance: false,
        deniedRoutes: ['/api/v1/admin/leaves'],
      ),
    );

    await tester.pumpWidget(_app(session: session, provider: provider));
    await tester.pumpAndSettle();

    expect(find.text('Active students'), findsOneWidget);
    expect(find.text('Student attendance today'), findsOneWidget);
    expect(find.text('Recent admissions'), findsOneWidget);
    expect(find.text('Amina'), findsOneWidget);

    expect(find.text('Active teachers'), findsNothing);
    expect(find.text('Teacher attendance today'), findsNothing);
    expect(find.text('Collected today'), findsNothing);
    expect(find.text('Collected this month'), findsNothing);
    expect(find.text('Unpaid fees'), findsNothing);
    expect(find.text('Income this month'), findsNothing);
    expect(find.text('Expense this month'), findsNothing);
    expect(find.text('Pending leaves'), findsNothing);
  });

  testWidgets(
    'home modules keep v1 order and hide website or postponed entries',
    (tester) async {
      setViewport(tester);
      final service = _FakeDashboardService()..dashboard = _dashboard;
      final provider = AdminDashboardProvider(service: service);
      const session = AdminSession(
        user: AdminUser(id: '1', name: 'School Manager'),
        school: AdminSchool(id: '1', name: 'Demo School', isActive: true),
        features: {
          'student_attendance',
          'leave_management',
          'sms_notifications',
          'Employees',
          'Exams & grading',
          'Class routine',
          'Class diary',
        },
        menu: [
          AdminMenuItem(
            type: 'link',
            label: 'Classes',
            apiPath: '/api/v1/admin/classes',
          ),
          AdminMenuItem(
            type: 'link',
            label: 'Online Exams',
            apiPath: '/api/v1/admin/online-exams',
          ),
          AdminMenuItem(
            type: 'link',
            label: 'Class Diary',
            apiPath: '/api/v1/admin/diaries',
          ),
          AdminMenuItem(
            type: 'link',
            label: 'Question Papers',
            apiPath: '/api/v1/admin/question-papers',
          ),
          AdminMenuItem(
            type: 'link',
            label: 'Exams',
            apiPath: '/api/v1/admin/exams',
          ),
          AdminMenuItem(
            type: 'link',
            label: 'Employees',
            apiPath: '/api/v1/admin/employees',
          ),
          AdminMenuItem(
            type: 'link',
            label: 'Notifications',
            apiPath: '/api/v1/admin/notifications',
          ),
          AdminMenuItem(
            type: 'link',
            label: 'Class Routines',
            apiPath: '/api/v1/admin/routines/class',
          ),
          AdminMenuItem(
            type: 'link',
            label: 'Teachers',
            apiPath: '/api/v1/admin/teachers',
          ),
          AdminMenuItem(
            type: 'link',
            label: 'Leaves',
            apiPath: '/api/v1/admin/leaves',
          ),
          AdminMenuItem(
            type: 'link',
            label: 'Student attendance',
            apiPath: '/api/v1/admin/student-attendance',
          ),
          AdminMenuItem(
            type: 'link',
            label: 'Transfer Certificates',
            apiPath: '/api/v1/admin/transfer-certificates',
          ),
        ],
      );

      await tester.pumpWidget(_app(session: session, provider: provider));
      await tester.pumpAndSettle();

      expect(find.text('Online Exams'), findsNothing);
      expect(find.text('Question Papers'), findsNothing);
      expect(find.text('Transfer Certificates'), findsNothing);

      final ordered = [
        'Student attendance',
        'Leaves',
        'Teachers',
        'Employees',
        'Notifications',
        'Exams',
        'Class Routines',
        'Class Diary',
        'Classes',
      ];
      for (final label in ordered) {
        expect(find.text(label), findsWidgets, reason: label);
      }
      final positions = [
        for (final label in ordered)
          tester.getTopLeft(find.text(label).last).dy,
      ];
      for (var index = 1; index < positions.length; index++) {
        expect(positions[index - 1], lessThan(positions[index]));
      }
    },
  );

  testWidgets('403 dashboard shows access denied and filtered module list', (
    tester,
  ) async {
    setViewport(tester);
    final service = _FakeDashboardService()
      ..dashboardError = const ApiException(
        kind: ApiErrorKind.forbidden,
        message: 'Dashboard is not available for this staff account.',
      );
    final provider = AdminDashboardProvider(service: service);
    final session = _session(
      access: const AdminAccess(
        role: 'Office assistant',
        permissions: {
          'students': {'view'},
          'fee_collection': {'view'},
        },
        seeFinance: false,
        deniedRoutes: ['/api/v1/admin/teachers'],
      ),
    );

    await tester.pumpWidget(_app(session: session, provider: provider));
    await tester.pumpAndSettle();

    expect(find.text('Access denied'), findsOneWidget);
    expect(
      find.text('Dashboard is not available for this staff account.'),
      findsOneWidget,
    );
    expect(find.text('Your modules'), findsOneWidget);
    expect(find.text('Students'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);

    expect(find.text('Teachers'), findsNothing);
    expect(find.text('Student attendance'), findsNothing);
    expect(find.text('Fees'), findsOneWidget);
    expect(find.text('Leaves'), findsNothing);
    expect(find.text('Notifications'), findsNothing);
  });
}
