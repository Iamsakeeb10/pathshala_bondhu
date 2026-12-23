import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/app/theme/providers/auth_provider.dart';
import 'package:pathshala_bondhu/features/auth/data/services/plan_feature_service.dart';
import 'package:pathshala_bondhu/features/leave/data/leave_service.dart';
import 'package:pathshala_bondhu/features/leave/models/leave_models.dart';
import 'package:pathshala_bondhu/features/student_progress/data/progress_service.dart';
import 'package:pathshala_bondhu/features/student_progress/models/progress_models.dart';
import 'package:pathshala_bondhu/features/student_progress/provider/teacher_progress_provider.dart';
import 'package:pathshala_bondhu/features/student_progress/ui/teacher_progress_screen.dart';
import 'package:pathshala_bondhu/features/teacher_attendance/data/teacher_qr_service.dart';
import 'package:pathshala_bondhu/features/teacher_attendance/provider/teacher_attendance_provider.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_api_helper.dart';

class _SeededTeacherProgressProvider extends TeacherProgressProvider {
  _SeededTeacherProgressProvider({this.rated = true});

  final bool rated;

  bool saved = false;

  @override
  TeacherProgressSheet? get sheet => TeacherProgressSheet(
    date: '2026-12-21',
    criteria: const [
      ProgressCriterion(key: 'homework', label: 'Homework', max: 10),
    ],
    students: [
      TeacherProgressRow(
        student: const ProgressStudent(id: 41, name: 'Rahim', rollNo: '12'),
        scores: rated ? const {'homework': 8} : const {},
        score: rated ? 80 : null,
      ),
    ],
  );

  @override
  bool get isLoading => false;

  @override
  bool get hasUnsavedChanges => saved ? false : _dirty;

  bool _dirty = false;

  @override
  Future<void> load({required int classId, DateTime? date}) async {}

  @override
  void updateDraft(int studentId, TeacherProgressDraft draft) {
    _dirty = true;
    notifyListeners();
  }

  @override
  Future<bool> save() async {
    saved = true;
    _dirty = false;
    notifyListeners();
    return true;
  }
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AuthProvider> teacherAuth() async {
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
    return auth;
  }

  testWidgets('teacher progress save shows success after a rating change', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = await teacherAuth();
    final progress = _SeededTeacherProgressProvider();

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) => MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            ChangeNotifierProvider<TeacherProgressProvider>.value(
              value: progress,
            ),
            ChangeNotifierProvider(create: (_) => TeacherAttendanceProvider()),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            theme: AppTheme.lightTheme(const Locale('en')),
            home: const TeacherProgressScreen(classId: 4, className: 'Class 5'),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Rahim'), findsOneWidget);
    await tester.tap(find.text('Rahim'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add_circle_outline).first);
    await tester.pump();
    await tester.tap(find.text('Save').last);
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('teacher_progress_save_button')),
    );
    await tester.pump();

    expect(find.text('Progress saved.'), findsOneWidget);
  });

  testWidgets('teacher progress asks to discard unsaved ratings', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = await teacherAuth();
    final progress = _SeededTeacherProgressProvider();

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) => MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            ChangeNotifierProvider<TeacherProgressProvider>.value(
              value: progress,
            ),
            ChangeNotifierProvider(create: (_) => TeacherAttendanceProvider()),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            theme: AppTheme.lightTheme(const Locale('en')),
            home: const TeacherProgressScreen(classId: 4, className: 'Class 5'),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    await tester.tap(find.text('Rahim'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add_circle_outline).first);
    await tester.pump();
    await tester.tap(find.text('Save').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsNothing);
  });

  testWidgets('teacher progress shows the empty card when nobody is rated', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = await teacherAuth();
    final progress = _SeededTeacherProgressProvider(rated: false);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) => MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            ChangeNotifierProvider<TeacherProgressProvider>.value(
              value: progress,
            ),
            ChangeNotifierProvider(create: (_) => TeacherAttendanceProvider()),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            theme: AppTheme.lightTheme(const Locale('en')),
            home: const TeacherProgressScreen(classId: 4, className: 'Class 5'),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Not rated today'), findsOneWidget);
    expect(find.text('Rate today\'s class'), findsOneWidget);
    expect(find.text('Rahim'), findsOneWidget);
  });
}
