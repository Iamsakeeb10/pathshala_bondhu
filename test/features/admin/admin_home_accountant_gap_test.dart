import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_dashboard_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_dashboard.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_session.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_home_screen.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_dashboard_provider.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeDashboardService implements AdminDashboardService {
  @override
  Future<AdminDashboard> getDashboard({bool refresh = false}) async =>
      const AdminDashboard(
        activeStudents: 23,
        activeTeachers: 5,
        totalClasses: 2,
        totalSubjects: 6,
        upcomingExams: 0,
        newAdmissions: 10,
        monthIncome: 900,
        monthExpense: 4000,
        studentAttendanceRate: 87.5,
        teacherAttendanceRate: 20,
        showFinance: true,
        month: '2026-12',
        admissionsTrend: [AdminAdmissionsTrendPoint(month: 'Dec', count: 3)],
      );

  @override
  Future<int?> getStudentAttendanceCount() async => null;

  @override
  Future<int?> getTeacherAttendanceCount() async => null;

  @override
  Future<int?> getPendingLeavesCount() async => null;

  @override
  Future<AdminDuesSummary> getUnpaidFeesSummary() async =>
      const AdminDuesSummary();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'accountant without finance has no large gap before more overview',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final provider = AdminDashboardProvider(service: _FakeDashboardService());
      const session = AdminSession(
        user: AdminUser(id: '93', name: 'Demo Accountant', roles: ['staff']),
        school: AdminSchool(id: '3', name: 'Demo School', isActive: true),
        features: {
          'student_attendance',
          'fee_collection',
          'expenses',
          'leave_management',
        },
        access: AdminAccess(
          role: 'Accountant',
          permissions: {
            'students': {'view'},
            'classes': {'view'},
          },
          seeFinance: false,
        ),
        menu: [
          AdminMenuItem(
            type: 'link',
            label: 'Students',
            apiPath: '/api/v1/admin/students',
          ),
          AdminMenuItem(
            type: 'link',
            label: 'Classes',
            apiPath: '/api/v1/admin/classes',
          ),
          AdminMenuItem(
            type: 'link',
            label: 'Fees',
            apiPath: '/api/v1/admin/monthly-fees',
          ),
        ],
      );

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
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
              home: const AdminHomeScreen(session: session),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Measure the card edge: the label now sits near the top of the card,
      // so the label's bottom no longer marks the bottom of the card.
      final classesCard = find
          .ancestor(of: find.text('Classes'), matching: find.byType(Ink))
          .first;
      final cardsBottom = tester.getRect(classesCard).bottom;
      final overviewTop = tester.getTopLeft(find.text('More overview')).dy;
      expect(find.text('Active students'), findsOneWidget);
      expect(find.text('Classes'), findsOneWidget);
      expect(find.text('Income this month'), findsNothing);
      expect(overviewTop - cardsBottom, lessThan(32));
      expect(find.text('Subjects'), findsOneWidget);

      await tester.tap(find.text('More overview'));
      await tester.pumpAndSettle();
      expect(find.text('Subjects'), findsNothing);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('admin_more_overview_open_93_3'), isFalse);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: AdminDashboardProvider(service: _FakeDashboardService()),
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
              home: const AdminHomeScreen(session: session),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('More overview'), findsOneWidget);
      expect(find.text('Subjects'), findsNothing);
    },
  );
}
