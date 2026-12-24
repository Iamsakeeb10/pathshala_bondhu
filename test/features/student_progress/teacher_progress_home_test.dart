import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/app/theme/providers/auth_provider.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_api_helper.dart';
import 'package:pathshala_bondhu/features/auth/data/services/plan_feature_service.dart';
import 'package:pathshala_bondhu/features/diary/provider/teacher_diary_provider.dart';
import 'package:pathshala_bondhu/features/home/presentation/screens/home_screen.dart';
import 'package:pathshala_bondhu/features/leave/data/leave_service.dart';
import 'package:pathshala_bondhu/features/leave/models/leave_models.dart';
import 'package:pathshala_bondhu/features/notifications/providers/notification_provider.dart';
import 'package:pathshala_bondhu/features/profile/providers/profile_provider.dart';
import 'package:pathshala_bondhu/features/routines/provider/teacher_routine_provider.dart';
import 'package:pathshala_bondhu/features/student_progress/data/progress_service.dart';
import 'package:pathshala_bondhu/features/student_progress/models/progress_models.dart';
import 'package:pathshala_bondhu/features/teacher_attendance/data/models/teacher_attendance_models.dart';
import 'package:pathshala_bondhu/features/teacher_attendance/data/teacher_qr_service.dart';
import 'package:pathshala_bondhu/features/teacher_attendance/provider/teacher_attendance_provider.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';
import 'package:pathshala_bondhu/shared/widgets/loading_shimmer.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SeededAttendanceProvider extends TeacherAttendanceProvider {
  _SeededAttendanceProvider({required this.seededClasses});

  final List<TeacherClass> seededClasses;
  final TeacherAcademicSession session = TeacherAcademicSession(
    id: 5,
    title: '2026',
    isCurrent: '1',
  );

  @override
  List<TeacherClass> get classes => seededClasses;

  @override
  List<TeacherAcademicSession> get sessions => [session];

  @override
  TeacherAcademicSession? get selectedSession => session;

  @override
  TeacherClass? get selectedClass =>
      seededClasses.isEmpty ? null : seededClasses.first;

  @override
  Future<void> fetchInitialData({bool force = false}) async {}
}

class _IdleRoutineProvider extends TeacherRoutineProvider {
  @override
  Future<void> fetchRoutines() async {}
}

class _IdleDiaryProvider extends TeacherDiaryProvider {
  @override
  Future<void> fetchDiaries({bool refresh = false}) async {}
}

class _IdleNotificationProvider extends NotificationProvider {
  @override
  Future<void> fetchUnreadCount() async {}
}

class _FakeLeaveService extends LeaveService {
  _FakeLeaveService() : super(api: AdminApiHelper(dio: Dio()));

  @override
  Future<LeaveCollection> getTeacherLeaves() async => const LeaveCollection();
}

class _FakeProgressService extends ProgressService {
  _FakeProgressService() : super(api: AdminApiHelper(dio: Dio()));

  @override
  Future<ProgressToppersResponse> getToppers({
    String? period,
    String? date,
    int? classId,
  }) async {
    return const ProgressToppersResponse(
      period: 'day',
      from: '',
      to: '',
      toppers: [],
    );
  }
}

class _FakeQrService extends TeacherQrService {
  _FakeQrService() : super(api: AdminApiHelper(dio: Dio()));

  @override
  Future<TeacherQrToday> getToday({bool mine = false}) async {
    return const TeacherQrToday(total: 0, scans: []);
  }
}

List<TeacherClass> _twoClasses() {
  return [
    TeacherClass(id: 4, name: 'Class 5', numericValue: '5'),
    TeacherClass(id: 6, name: 'Class 6', numericValue: '6'),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'teacher home student progress shortcut shows class sheet on home',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({
        'auth_token': 'teacher-token',
        'user_role': 'teacher',
        'user_id': '9',
        'user_name': 'Ayesha Rahman',
      });
      final prefs = await SharedPreferences.getInstance();
      final auth = AuthProvider(
        prefs,
        deviceTokenProvider: () async => null,
        planFeatureService: PlanFeatureService(
          qrService: _FakeQrService(),
          leaveService: _FakeLeaveService(),
          progressService: _FakeProgressService(),
        ),
      );
      await auth.authReady;
      await auth.refreshPlanFeatures();

      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
          GoRoute(
            path: '/teacher/progress',
            builder: (context, state) =>
                Text('Progress ${state.uri.queryParameters['classId']}'),
          ),
        ],
      );

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (context, child) => MultiProvider(
            providers: [
              ChangeNotifierProvider<AuthProvider>.value(value: auth),
              ChangeNotifierProvider<TeacherAttendanceProvider>(
                create: (_) =>
                    _SeededAttendanceProvider(seededClasses: _twoClasses()),
              ),
              ChangeNotifierProvider<TeacherRoutineProvider>(
                create: (_) => _IdleRoutineProvider(),
              ),
              ChangeNotifierProvider<TeacherDiaryProvider>(
                create: (_) => _IdleDiaryProvider(),
              ),
              ChangeNotifierProvider(create: (_) => ProfileProvider()),
              ChangeNotifierProvider<NotificationProvider>(
                create: (_) => _IdleNotificationProvider(),
              ),
            ],
            child: MaterialApp.router(
              locale: const Locale('en'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              theme: AppTheme.lightTheme(const Locale('en')),
              routerConfig: router,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Student progress'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Student progress'),
        240,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.tap(find.text('Student progress'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Teacher home'), findsOneWidget);
      expect(find.text('Select class and session'), findsOneWidget);
      expect(find.text('Progress 4'), findsNothing);
      expect(find.byType(LoadingShimmer), findsNothing);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('Progress 4'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 21));
    },
  );
}
