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
import 'package:pathshala_bondhu/features/admin/presentation/widgets/admin_fee_widgets.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_dashboard_provider.dart';
import 'package:pathshala_bondhu/features/admin/utils/admin_navigation.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';
import 'package:provider/provider.dart';

class _FakeDashboardService implements AdminDashboardService {
  AdminDashboard dashboard = const AdminDashboard();
  Object? dashboardError;

  @override
  Future<AdminDashboard> getDashboard({bool refresh = false}) async {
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
  void Function(
    AdminHomeDestination destination, {
    String? month,
    int? year,
    String? status,
    String? accountingTab,
    bool? allPeriods,
  })?
  onOpenDestination,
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
        home: AdminHomeScreen(
          session: session,
          onOpenDestination: onOpenDestination,
        ),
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
    expect(find.textContaining('90.9%'), findsOneWidget);
    expect(find.text('Teacher attendance today'), findsOneWidget);
    expect(find.text('7/8'), findsOneWidget);
    expect(find.text('Collected today'), findsOneWidget);
    expect(find.text('৳5,000'), findsOneWidget);
    expect(find.text('Collected this month'), findsOneWidget);
    expect(find.text('৳120,000'), findsOneWidget);
    expect(find.text('Unpaid fees (Monthly)'), findsOneWidget);
    expect(find.text('12'), findsWidgets);
    expect(find.text('৳18,000'), findsWidgets);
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
    expect(find.text('Your modules'), findsNothing);

    final shortcuts = tester.getTopLeft(find.text('Shortcuts')).dy;
    final today = tester.getTopLeft(find.text('Today at a glance')).dy;
    final attention = tester.getTopLeft(find.text('Needs attention')).dy;
    final recent = tester.getTopLeft(find.text('Recent admissions')).dy;
    expect(today, lessThan(attention));
    expect(attention, lessThan(shortcuts));
    expect(shortcuts, lessThan(recent));

    final nameText = tester.widget<Text>(find.text('School Manager'));
    expect(nameText.maxLines, 1);
  });

  testWidgets('long header name stays on one line', (tester) async {
    setViewport(tester);
    final service = _FakeDashboardService()..dashboard = _dashboard;
    final provider = AdminDashboardProvider(service: service);
    const longName =
        'Mohammad Rashed Islam Chowdhury With A Very Long Family Name';
    final session = AdminSession(
      user: const AdminUser(id: '1', name: longName),
      school: const AdminSchool(
        id: '1',
        name: 'Demo School With A Long Name',
        isActive: true,
      ),
      features: _features,
      menu: _menu,
    );

    await tester.pumpWidget(_app(session: session, provider: provider));
    await tester.pumpAndSettle();

    final nameText = tester.widget<Text>(find.text(longName));
    expect(nameText.maxLines, 1);
    expect(nameText.overflow, TextOverflow.ellipsis);
    expect(tester.takeException(), isNull);
  });

  testWidgets('more overview stays collapsed until it is opened', (
    tester,
  ) async {
    setViewport(tester);
    final service = _FakeDashboardService()
      ..dashboard = const AdminDashboard(
        activeStudents: 120,
        totalClasses: 6,
        totalSubjects: 14,
      );
    final provider = AdminDashboardProvider(service: service);

    await tester.pumpWidget(_app(session: _session(), provider: provider));
    await tester.pumpAndSettle();

    expect(find.text('More overview'), findsOneWidget);
    await tester.ensureVisible(find.text('More overview'));
    expect(find.text('Subjects'), findsNothing);

    await tester.tap(find.text('More overview'));
    await tester.pumpAndSettle();
    expect(find.text('Classes'), findsOneWidget);
    expect(find.text('Subjects'), findsOneWidget);
  });

  testWidgets('attention hides items that have nothing pending', (
    tester,
  ) async {
    setViewport(tester);
    final service = _FakeDashboardService()
      ..dashboard = const AdminDashboard(
        activeStudents: 10,
        todayStudentAttendance: AdminAttendanceSummary(present: 8, total: 10),
        todayTeacherAttendance: AdminAttendanceSummary(present: 2, total: 2),
        unpaidFeesCount: 0,
        unpaidFeesAmount: 0,
        pendingLeaves: 0,
      );
    final provider = AdminDashboardProvider(service: service);

    await tester.pumpWidget(_app(session: _session(), provider: provider));
    await tester.pumpAndSettle();

    expect(find.text('Needs attention'), findsNothing);
    expect(find.text('Attendance not taken'), findsNothing);
  });

  testWidgets('shows enrolled roster when attendance is not taken yet', (
    tester,
  ) async {
    setViewport(tester);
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
          present: 1,
          late: 1,
          total: 5,
          enrolled: 5,
          percentage: 40,
        ),
        unpaidFeesCount: 0,
        unpaidFeesAmount: 0,
        pendingLeaves: 0,
      );
    final provider = AdminDashboardProvider(service: service);

    await tester.pumpWidget(_app(session: _session(), provider: provider));
    await tester.pumpAndSettle();

    expect(find.text('0/28'), findsOneWidget);
    expect(find.text('2/5'), findsOneWidget);
    expect(find.text('Attendance not taken yet'), findsOneWidget);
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
    expect(find.textContaining('Unpaid fees'), findsNothing);
    expect(find.text('Income this month'), findsNothing);
    expect(find.text('Expense this month'), findsNothing);
    expect(find.text('Pending leaves'), findsNothing);
  });

  testWidgets('odd today and month grids gain one more card', (tester) async {
    setViewport(tester);
    final service = _FakeDashboardService()
      ..dashboard = const AdminDashboard(
        activeStudents: 23,
        activeTeachers: 5,
        unpaidFeesCount: 23,
        unpaidFeesAmount: 9900,
        monthIncome: 900,
        monthExpense: 4000,
        pendingLeaves: 0,
        month: '2026-12',
        newAdmissions: 10,
        totalClasses: 2,
        admissionsTrend: [
          AdminAdmissionsTrendPoint(month: 'Nov', count: 0),
          AdminAdmissionsTrendPoint(month: 'Dec', count: 3),
        ],
      );
    final provider = AdminDashboardProvider(service: service);

    await tester.pumpWidget(_app(session: _session(), provider: provider));
    await tester.pumpAndSettle();

    expect(find.text('Active students'), findsOneWidget);
    expect(find.text('Active teachers'), findsOneWidget);
    expect(find.text('Unpaid fees (Monthly)'), findsOneWidget);
    expect(find.text('Due this month'), findsNothing);
    expect(find.text('23 unpaid fees'), findsNothing);
    expect(find.text('Pending leaves'), findsNothing);

    expect(find.text('Income this month'), findsOneWidget);
    expect(find.text('Expense this month'), findsOneWidget);
    expect(find.text('Net balance'), findsOneWidget);
    expect(find.text('New admissions'), findsOneWidget);

    final admissions = tester.getTopLeft(find.text('New admissions')).dy;
    final month = tester.getTopLeft(find.text('This month')).dy;
    expect(admissions, greaterThan(month));

    expect(find.text('Fees overview'), findsNothing);
    final attention = tester.getTopLeft(find.text('Needs attention')).dy;
    final shortcuts = tester.getTopLeft(find.text('Shortcuts')).dy;
    expect(shortcuts, greaterThan(attention));

    await tester.ensureVisible(find.text('More overview'));
    await tester.tap(find.text('More overview'));
    await tester.pumpAndSettle();
    expect(find.text('New admissions'), findsOneWidget);
    expect(find.text('Classes'), findsOneWidget);
  });

  testWidgets('shows all-time total collected breakdown and total due', (
    tester,
  ) async {
    setViewport(tester);
    final service = _FakeDashboardService()
      ..dashboard = const AdminDashboard(
        activeStudents: 23,
        activeTeachers: 5,
        totalCollected: 5000,
        tuitionCollected: 4500,
        admissionCollected: 500,
        otherCollected: 0,
        totalDue: 89700,
        unpaidFeesCount: 23,
        unpaidFeesAmount: 9900,
      );
    final provider = AdminDashboardProvider(service: service);

    await tester.pumpWidget(_app(session: _session(), provider: provider));
    await tester.pumpAndSettle();

    expect(find.text('Fees overview'), findsOneWidget);
    expect(find.text('Total collected'), findsOneWidget);
    expect(find.text('৳5,000'), findsOneWidget);
    expect(
      find.text('Monthly fees: ৳4,500 · Admission fees: ৳500 · Other fees: ৳0'),
      findsOneWidget,
    );
    expect(find.text('Total due'), findsOneWidget);
    expect(find.text('৳89,700'), findsOneWidget);
    expect(find.text('Due this month'), findsNothing);
    expect(find.text('৳9,900'), findsWidgets);
    expect(find.text('23 unpaid fees'), findsNothing);
    expect(find.text('All time'), findsNWidgets(2));
    expect(find.text('Unpaid fees (Monthly)'), findsOneWidget);
  });

  testWidgets('due this month uses only monthly due data', (tester) async {
    setViewport(tester);
    final service = _FakeDashboardService()
      ..dashboard = const AdminDashboard(
        activeStudents: 23,
        activeTeachers: 5,
        monthFeesCollected: 12000,
        monthFeesDue: 2500,
        unpaidFeesCount: 12,
        unpaidFeesAmount: 18000,
      );
    final provider = AdminDashboardProvider(service: service);

    await tester.pumpWidget(_app(session: _session(), provider: provider));
    await tester.pumpAndSettle();

    expect(find.text('Collected this month'), findsOneWidget);
    expect(find.text('৳12,000'), findsOneWidget);
    expect(find.text('Due this month'), findsOneWidget);
    expect(find.text('৳2,500'), findsOneWidget);
    expect(find.text('৳18,000'), findsOneWidget);
    expect(find.text('12 unpaid fees'), findsNothing);
    expect(find.text('Unpaid fees (Monthly)'), findsOneWidget);
  });

  testWidgets('fees overview hides monthly due already shown in attention', (
    tester,
  ) async {
    setViewport(tester);
    final service = _FakeDashboardService()
      ..dashboard = const AdminDashboard(
        activeStudents: 23,
        activeTeachers: 5,
        monthFeesCollected: 12000,
        monthFeesDue: 11600,
        unpaidFeesCount: 27,
        unpaidFeesAmount: 11600,
      );
    final provider = AdminDashboardProvider(service: service);

    await tester.pumpWidget(_app(session: _session(), provider: provider));
    await tester.pumpAndSettle();

    expect(find.text('Unpaid fees (Monthly)'), findsOneWidget);
    expect(find.text('৳11,600'), findsOneWidget);
    expect(find.text('Due this month'), findsNothing);
    expect(find.text('Collected this month'), findsOneWidget);
  });

  testWidgets('this month money cards open the matching December period', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final service = _FakeDashboardService()
      ..dashboard = const AdminDashboard(
        monthFeesCollected: 4300,
        monthIncome: 4300,
        monthExpense: 4000,
        showFinance: true,
      );
    final provider = AdminDashboardProvider(service: service);
    AdminHomeDestination? opened;
    String? openedMonth;
    int? openedYear;
    String? openedTab;
    String? openedStatus;

    await tester.pumpWidget(
      _app(
        session: _session(),
        provider: provider,
        onOpenDestination:
            (destination, {month, year, status, accountingTab, allPeriods}) {
              opened = destination;
              openedMonth = month;
              openedYear = year;
              openedTab = accountingTab;
              openedStatus = status;
            },
      ),
    );
    await tester.pumpAndSettle();

    final now = DateTime.now();
    final currentMonth = adminMonthFromDate(now);

    await tester.tap(find.text('Collected this month'));
    await tester.pump();
    expect(opened, AdminHomeDestination.incomeExpenses);
    expect(openedMonth, currentMonth);
    expect(openedYear, now.year);
    expect(openedTab, 'income');
    expect(openedStatus, isNull);

    opened = null;
    openedMonth = null;
    openedYear = null;
    openedTab = null;
    await tester.scrollUntilVisible(
      find.text('Net balance'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Net balance'));
    await tester.pump();
    expect(opened, AdminHomeDestination.incomeExpenses);
    expect(openedMonth, currentMonth);
    expect(openedYear, now.year);
    expect(openedTab, 'income');
  });

  testWidgets('even metric grids keep their existing cards', (tester) async {
    setViewport(tester);
    final service = _FakeDashboardService()..dashboard = _dashboard;
    final provider = AdminDashboardProvider(service: service);

    await tester.pumpWidget(_app(session: _session(), provider: provider));
    await tester.pumpAndSettle();

    expect(find.text('Pending leaves'), findsOneWidget);
    expect(find.text('New admissions'), findsNothing);
    expect(find.text('Net balance'), findsOneWidget);
  });

  testWidgets('home no longer shows the module list', (tester) async {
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
    expect(find.text('Your modules'), findsNothing);
    expect(find.text('Class Routines'), findsNothing);
    expect(find.text('Class Diary'), findsNothing);
    expect(find.text('Employees'), findsNothing);
  });

  testWidgets('403 dashboard omits access denied and shows shortcuts', (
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

    expect(find.text('Access denied'), findsNothing);
    expect(
      find.text('Dashboard is not available for this staff account.'),
      findsNothing,
    );
    expect(find.text('Your modules'), findsNothing);
    expect(find.text('Dashboard'), findsNothing);
    expect(find.text('Dues'), findsOneWidget);

    expect(find.text('Teachers'), findsNothing);
    expect(find.text('Student attendance'), findsNothing);
    expect(find.text('Leaves'), findsNothing);
    expect(find.text('Notifications'), findsNothing);
  });
}
