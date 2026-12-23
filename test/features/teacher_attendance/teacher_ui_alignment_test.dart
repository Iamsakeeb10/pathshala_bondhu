import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/app/theme/providers/auth_provider.dart';
import 'package:pathshala_bondhu/features/diary/presentation/screens/teacher_diary_list_screen.dart';
import 'package:pathshala_bondhu/features/diary/provider/teacher_diary_provider.dart';
import 'package:pathshala_bondhu/features/home/presentation/screens/home_screen.dart';
import 'package:pathshala_bondhu/features/notifications/providers/notification_provider.dart';
import 'package:pathshala_bondhu/features/profile/providers/profile_provider.dart';
import 'package:pathshala_bondhu/features/routines/provider/teacher_routine_provider.dart';
import 'package:pathshala_bondhu/features/teacher_attendance/provider/teacher_attendance_provider.dart';
import 'package:pathshala_bondhu/features/teacher_attendance/ui/teacher_class_tab.dart';
import 'package:pathshala_bondhu/features/teacher_attendance/ui/widgets/mark_attendance_tab.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';
import 'package:pathshala_bondhu/shared/widgets/app_search_field.dart';
import 'package:pathshala_bondhu/shared/widgets/loading_shimmer.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(Widget home, {List<ChangeNotifierProvider>? extra}) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (context, child) => MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TeacherAttendanceProvider()),
        ChangeNotifierProvider(create: (_) => TeacherRoutineProvider()),
        ChangeNotifierProvider(create: (_) => TeacherDiaryProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ...?extra,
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

Future<void> _flushPendingWork(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pump(const Duration(seconds: 21));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('teacher class tab uses admin-style subtitle', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      'auth_token': 'teacher-token',
      'user_role': 'teacher',
      'user_id': '9',
      'user_name': 'Ayesha Rahman',
      'user_email': 'ayesha@example.com',
    });
    final prefs = await SharedPreferences.getInstance();
    final auth = AuthProvider(prefs, deviceTokenProvider: () async => null);
    await auth.authReady;

    await tester.pumpWidget(
      _app(
        const TeacherClassTab(),
        extra: [ChangeNotifierProvider<AuthProvider>.value(value: auth)],
      ),
    );
    await tester.pump();

    expect(find.text('Class'), findsOneWidget);
    expect(find.text('Attendance, routine, and records'), findsOneWidget);
    await _flushPendingWork(tester);
  });

  testWidgets(
    'teacher diary search stays hidden until the AppBar icon is tapped',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_app(const TeacherDiaryListScreen(asTab: true)));
      await tester.pump();

      expect(find.byType(AppSearchField), findsNothing);

      await tester.tap(
        find.byKey(const ValueKey('teacher_diary_search_button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.byType(AppSearchField), findsOneWidget);
      await _flushPendingWork(tester);
    },
  );

  testWidgets(
    'take class attendance shows aligned shimmer before the sheet loads',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _app(const MarkAttendanceTab(classId: 1, sessionId: 1)),
      );
      await tester.pump();

      expect(find.byType(LoadingShimmer), findsWidgets);
      expect(find.text('No students found for this class'), findsNothing);
    },
  );

  testWidgets('teacher home header matches admin greeting and name layout', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      'auth_token': 'teacher-token',
      'user_role': 'teacher',
      'user_id': '9',
      'user_name': 'Ayesha Rahman',
      'user_email': 'ayesha@example.com',
    });
    final prefs = await SharedPreferences.getInstance();
    final auth = AuthProvider(prefs, deviceTokenProvider: () async => null);
    await auth.authReady;

    await tester.pumpWidget(
      _app(
        const HomeScreen(),
        extra: [ChangeNotifierProvider<AuthProvider>.value(value: auth)],
      ),
    );
    await tester.pump();

    expect(find.text('Ayesha Rahman'), findsOneWidget);
    expect(find.text('Teacher home'), findsOneWidget);
    expect(find.byIcon(Icons.notifications_outlined), findsOneWidget);
    expect(find.byType(LoadingShimmer), findsWidgets);
    await _flushPendingWork(tester);
  });
}
