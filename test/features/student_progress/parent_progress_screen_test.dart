import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/app/theme/providers/auth_provider.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_api_helper.dart';
import 'package:pathshala_bondhu/features/auth/data/models/parent_models.dart';
import 'package:pathshala_bondhu/features/auth/data/services/plan_feature_service.dart';
import 'package:pathshala_bondhu/features/leave/data/leave_service.dart';
import 'package:pathshala_bondhu/features/leave/models/leave_models.dart';
import 'package:pathshala_bondhu/features/student_progress/data/progress_service.dart';
import 'package:pathshala_bondhu/features/student_progress/models/progress_models.dart';
import 'package:pathshala_bondhu/features/student_progress/provider/parent_progress_provider.dart';
import 'package:pathshala_bondhu/features/student_progress/ui/parent_progress_screen.dart';
import 'package:pathshala_bondhu/features/students/provider/student_provider.dart';
import 'package:pathshala_bondhu/features/teacher_attendance/data/teacher_qr_service.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';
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

class _SeededProgressProvider extends ParentProgressProvider {
  _SeededProgressProvider(this.child);

  final ParentProgressChild child;

  @override
  bool get isLoading => false;

  @override
  bool get hasData => true;

  @override
  ParentProgressChild? childFor(StudentInfo? selected) => child;

  @override
  Future<void> fetch({
    StudentInfo? student,
    String? period,
    DateTime? date,
    bool includeToppers = true,
  }) async {}
}

class _FakeLeaveService extends LeaveService {
  _FakeLeaveService() : super(api: AdminApiHelper(dio: Dio()));

  @override
  Future<LeaveCollection> getChildLeaves() async => const LeaveCollection();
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
}

StudentInfo _child() {
  return StudentInfo(
    id: 41,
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('parent progress details show the empty progress card', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      'auth_token': 'parent-token',
      'user_role': 'parent',
      'user_id': '3',
      'user_name': 'Rahima Begum',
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

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) => MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            ChangeNotifierProvider<StudentProvider>(
              create: (_) => _SeededStudentProvider(_child()),
            ),
            ChangeNotifierProvider<ParentProgressProvider>(
              create: (_) => _SeededProgressProvider(
                const ParentProgressChild(
                  student: ProgressStudent(id: 41, name: 'Nila Rahman'),
                ),
              ),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            theme: AppTheme.lightTheme(const Locale('en')),
            home: const ParentProgressScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Not rated today'), findsOneWidget);
    expect(
      find.text('Marks appear here when the teacher adds them'),
      findsOneWidget,
    );
    expect(find.text('No progress rating yet.'), findsNothing);
  });

  testWidgets('parent progress details use the updated score card', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      'auth_token': 'parent-token',
      'user_role': 'parent',
      'user_id': '3',
      'user_name': 'Rahima Begum',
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

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) => MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            ChangeNotifierProvider<StudentProvider>(
              create: (_) => _SeededStudentProvider(_child()),
            ),
            ChangeNotifierProvider<ParentProgressProvider>(
              create: (_) => _SeededProgressProvider(
                const ParentProgressChild(
                  student: ProgressStudent(id: 41, name: 'Nila Rahman'),
                  score: 88,
                  daysRated: 1,
                  classRank: 2,
                  notes: [
                    ProgressNote(
                      date: '2026-12-21',
                      teacher: 'Karim',
                      note: 'Good work',
                    ),
                  ],
                ),
              ),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            theme: AppTheme.lightTheme(const Locale('en')),
            home: const ParentProgressScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('88%'), findsWidgets);
    expect(find.text('Good work'), findsWidgets);
    expect(find.text('1 day rated'), findsOneWidget);
    expect(find.text('Merit rank'), findsOneWidget);
    expect(find.text('Out of 100'), findsNothing);
  });
}
