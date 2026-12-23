import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/app/theme/providers/auth_provider.dart';
import 'package:pathshala_bondhu/features/attendance/data/models/attendance_models.dart';
import 'package:pathshala_bondhu/features/attendance/provider/attendance_provider.dart';
import 'package:pathshala_bondhu/features/attendance/ui/attendance_screen.dart';
import 'package:pathshala_bondhu/features/auth/data/models/parent_models.dart';
import 'package:pathshala_bondhu/features/diary/provider/parent_diary_provider.dart';
import 'package:pathshala_bondhu/features/fees/provider/fees_provider.dart';
import 'package:pathshala_bondhu/features/home/presentation/screens/home_screen.dart';
import 'package:pathshala_bondhu/features/notifications/providers/notification_provider.dart';
import 'package:pathshala_bondhu/features/profile/providers/profile_provider.dart';
import 'package:pathshala_bondhu/features/results/provider/result_provider.dart';
import 'package:pathshala_bondhu/features/student_progress/provider/parent_progress_provider.dart';
import 'package:pathshala_bondhu/features/students/provider/student_provider.dart';
import 'package:pathshala_bondhu/features/students/ui/students_screen.dart';
import 'package:pathshala_bondhu/features/teachers/provider/teachers_provider.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';
import 'package:pathshala_bondhu/shared/widgets/dashboard_widgets.dart';
import 'package:pathshala_bondhu/shared/widgets/loading_shimmer.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SeededStudentProvider extends StudentProvider {
  _SeededStudentProvider(this.child);

  final StudentInfo child;

  @override
  List<StudentInfo> get students => [child];

  @override
  StudentInfo? get selectedStudent => child;

  @override
  bool get isLoading => false;

  @override
  bool get hasNoStudents => false;

  @override
  Future<void> fetchStudents() async {}
}

class _SeededAttendanceProvider extends AttendanceProvider {
  _SeededAttendanceProvider(this.response);

  final AttendanceResponse response;

  @override
  AttendanceResponse? get data => response;

  @override
  bool get hasData => true;

  @override
  bool get isLoading => false;

  @override
  bool get isEmpty => false;

  @override
  Future<void> fetchAttendance() async {}
}

StudentInfo _child() {
  return StudentInfo(
    id: 1,
    schoolId: '1',
    userId: '2',
    parentId: '3',
    studentId: 'ST-1',
    classId: '4',
    academicSessionId: '5',
    rollNo: '12',
    createdAt: '2026-01-01',
    updatedAt: '2026-01-01',
    classInfo: ClassInfo(
      id: 4,
      schoolId: '1',
      name: 'Class 5',
      numericValue: '5',
      createdAt: '2026-01-01',
      updatedAt: '2026-01-01',
    ),
    academicSession: AcademicSession(
      id: 5,
      schoolId: '1',
      title: '2026',
      isCurrent: '1',
      createdAt: '2026-01-01',
      updatedAt: '2026-01-01',
    ),
    user: StudentUser(
      id: 2,
      schoolId: '1',
      name: 'Nila Rahman',
      email: 'nila@example.com',
    ),
  );
}

AttendanceResponse _attendance() {
  return AttendanceResponse(
    parentName: 'Rahima Begum',
    schoolName: 'Demo School',
    totalStudents: 1,
    monthName: 'December',
    year: 2026,
    childrenAttendance: [
      ChildAttendance(
        studentName: 'Nila Rahman',
        studentId: 'ST-1',
        classInfo: 'Class 5',
        summary: AttendanceSummary(
          totalRecords: 20,
          present: 19,
          absent: 1,
          late: 0,
          attendanceRate: '95%',
        ),
        attendanceLog: [
          AttendanceLog(date: '2026-12-01', status: 'present', remarks: ''),
        ],
      ),
    ],
  );
}

Widget _app(
  Widget home, {
  required AuthProvider auth,
  StudentProvider? students,
  AttendanceProvider? attendance,
}) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (context, child) => MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: auth),
        ChangeNotifierProvider<StudentProvider>(
          create: (_) => students ?? StudentProvider(),
        ),
        ChangeNotifierProvider<AttendanceProvider>(
          create: (_) => attendance ?? AttendanceProvider(),
        ),
        ChangeNotifierProvider(create: (_) => FeesProvider()),
        ChangeNotifierProvider(create: (_) => ResultProvider()),
        ChangeNotifierProvider(create: (_) => ParentDiaryProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => TeachersProvider()),
        ChangeNotifierProvider(create: (_) => ParentProgressProvider()),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        theme: AppTheme.lightTheme(const Locale('en')),
        home: home,
      ),
    ),
  );
}

Future<AuthProvider> _parentAuth() async {
  SharedPreferences.setMockInitialValues({
    'auth_token': 'parent-token',
    'user_role': 'parent',
    'user_id': '3',
    'user_name': 'Rahima Begum',
    'user_email': 'rahima@example.com',
  });
  final prefs = await SharedPreferences.getInstance();
  final auth = AuthProvider(prefs, deviceTokenProvider: () async => null);
  await auth.authReady;
  return auth;
}

Future<void> _flushPendingWork(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pump(const Duration(seconds: 21));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('parent home header matches admin greeting and name layout', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = await _parentAuth();
    await tester.pumpWidget(_app(const HomeScreen(), auth: auth));
    await tester.pump();

    expect(find.text('Rahima Begum'), findsOneWidget);
    expect(find.text('Parent home'), findsOneWidget);
    expect(find.byIcon(Icons.notifications_outlined), findsOneWidget);
    expect(find.byType(LoadingShimmer), findsWidgets);
    await _flushPendingWork(tester);
  });

  testWidgets('parent home today cards use a 2x2 metric grid', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = await _parentAuth();
    await tester.pumpWidget(
      _app(
        const HomeScreen(),
        auth: auth,
        students: _SeededStudentProvider(_child()),
      ),
    );
    await tester.pump();

    expect(find.text('Today at a glance'), findsOneWidget);
    expect(find.byType(AppHomeMetricCard), findsNWidgets(4));
    expect(find.text('Attendance'), findsWidgets);
    expect(find.text('Fees due'), findsOneWidget);
    expect(find.text('Latest result'), findsOneWidget);
    expect(find.text('Diaries'), findsOneWidget);
    await _flushPendingWork(tester);
  });

  testWidgets('children tab shimmer stays inset at 16', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = await _parentAuth();
    await tester.pumpWidget(_app(const StudentsScreen(), auth: auth));
    await tester.pump();

    expect(find.text('My children'), findsOneWidget);
    expect(find.text('Children and records'), findsOneWidget);
    expect(find.byType(LoadingShimmer), findsWidgets);

    final shimmer = tester.getRect(find.byType(LoadingShimmer).first);
    expect(shimmer.left, closeTo(16, 1));
    await _flushPendingWork(tester);
  });

  testWidgets('attendance keeps filters while the first shimmer loads', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = await _parentAuth();
    await tester.pumpWidget(_app(const AttendanceScreen(), auth: auth));
    await tester.pump();

    expect(find.byType(LoadingShimmer), findsWidgets);
    expect(find.text('January'), findsNothing);
    expect(find.text('December'), findsWidgets);
    final shimmer = tester.getRect(find.byType(LoadingShimmer).first);
    expect(shimmer.left, closeTo(16, 1));
    await _flushPendingWork(tester);
  });

  testWidgets('attendance keeps the month list instead of replacing it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = await _parentAuth();
    await tester.pumpWidget(
      _app(
        const AttendanceScreen(),
        auth: auth,
        students: _SeededStudentProvider(_child()),
        attendance: _SeededAttendanceProvider(_attendance()),
      ),
    );
    await tester.pump();

    expect(find.text('95%'), findsOneWidget);
    expect(find.byType(LoadingShimmer), findsNothing);
    expect(find.text('December'), findsWidgets);
    await _flushPendingWork(tester);
  });
}
