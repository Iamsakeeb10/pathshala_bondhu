import 'package:pathshala_bondhu/features/admin/models/admin_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pathshala_bondhu/app/providers/language_provider.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/app/theme/providers/auth_provider.dart';
import 'package:pathshala_bondhu/app/theme/providers/theme_provider.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/features/admin/data/admin_session_store.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_auth_service.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_dashboard_service.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_fees_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_dashboard.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_fees.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_auth_result.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_session.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_shell_screen.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_dashboard_provider.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_session_provider.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeDashboardService implements AdminDashboardService {
  AdminDashboard dashboard = const AdminDashboard(
    activeStudents: 120,
    activeTeachers: 8,
  );
  Object? dashboardError;
  int getDashboardCalls = 0;

  @override
  Future<AdminDashboard> getDashboard({bool refresh = false}) async {
    getDashboardCalls++;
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

class _FakeAdminAuthService implements AdminAuthService {
  @override
  Future<AdminProfile> getProfile() async => const AdminProfile();

  @override
  Future<AdminProfile> updateProfile({
    required String name,
    required String email,
  }) async => AdminProfile(name: name, email: email);

  @override
  Future<String?> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async => null;

  AdminSession? session;
  Object? getMeError;
  int getMeCalls = 0;

  @override
  Future<AdminSession> getMe() async {
    getMeCalls++;
    final error = getMeError;
    if (error != null) throw error;
    return session!;
  }

  @override
  Future<AdminLoginResult> login({
    required String email,
    required String password,
    String? deviceId,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> logout() async {}

  @override
  Future<AdminDeviceTokenResult> registerDeviceToken(String deviceId) {
    throw UnimplementedError();
  }
}

class _FakeFeesService implements AdminFeesService {
  @override
  Future<AdminMonthlyFeePage> getMonthlyFees({
    String? classId,
    String? month,
    int? year,
    String? status,
    String? search,
    int page = 1,
  }) async {
    return const AdminMonthlyFeePage(items: [], total: 0, page: 1);
  }

  @override
  Future<AdminMonthlyFeeOptions> getMonthlyFeeCreateOptions() async {
    return const AdminMonthlyFeeOptions();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

AdminSession _session() {
  return const AdminSession(
    user: AdminUser(
      id: '1',
      name: 'School Manager',
      email: 'manager@example.com',
      roles: ['school-admin'],
    ),
    school: AdminSchool(
      id: '1',
      name: 'Demo School',
      phone: '01700000000',
      address: 'Dhaka',
      isActive: true,
    ),
    features: {'student_attendance'},
    menu: [
      AdminMenuItem(
        type: 'link',
        label: 'Dashboard',
        apiPath: '/api/v1/admin/dashboard',
      ),
    ],
  );
}

Future<AuthProvider> _authProvider(_FakeAdminAuthService fake) async {
  final prefs = await SharedPreferences.getInstance();
  final auth = AuthProvider(
    prefs,
    adminAuthService: fake,
    deviceTokenProvider: () async => null,
  );
  await auth.authReady;
  return auth;
}

Widget _app({
  required AuthProvider auth,
  required AdminSessionProvider admin,
  AdminDashboardProvider? dashboard,
  Widget home = const AdminShellScreen(),
  AdminFeesService? feesService,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: auth),
      ChangeNotifierProvider.value(value: admin),
      ChangeNotifierProvider.value(
        value:
            dashboard ??
            AdminDashboardProvider(service: _FakeDashboardService()),
      ),
      ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ChangeNotifierProvider(create: (_) => ThemeProvider()),
    ],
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
        home: home,
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'auth_token': 'admin-token',
      'user_role': 'admin',
      'user_id': '1',
      'user_name': 'School Manager',
      'user_email': 'manager@example.com',
    });
  });

  testWidgets('admin shell shows implemented tabs and hides pending ones', (
    tester,
  ) async {
    final fake = _FakeAdminAuthService()..session = _session();
    final auth = await _authProvider(fake);
    final admin = AdminSessionProvider(authService: fake);
    await admin.applySession(_session());

    await tester.pumpWidget(_app(auth: auth, admin: admin));
    await tester.pumpAndSettle();

    expect(fake.getMeCalls, 1);
    expect(find.textContaining('School Manager'), findsWidgets);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Profile'), findsWidgets);
    expect(find.textContaining('Demo School'), findsWidgets);
    expect(find.text('Students'), findsNothing);
    expect(find.text('Fees'), findsNothing);
  });

  testWidgets('admin shell shows Fees tab when fee access is allowed', (
    tester,
  ) async {
    final session = const AdminSession(
      user: AdminUser(
        id: '1',
        name: 'School Manager',
        email: 'manager@example.com',
        roles: ['school-admin'],
      ),
      school: AdminSchool(id: '1', name: 'Demo School', isActive: true),
      features: {'fee_collection'},
    );
    final fake = _FakeAdminAuthService()..session = session;
    final auth = await _authProvider(fake);
    final admin = AdminSessionProvider(authService: fake);
    await admin.applySession(session);

    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        auth: auth,
        admin: admin,
        home: AdminShellScreen(feesService: _FakeFeesService()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Fees'), findsOneWidget);

    await tester.tap(find.text('Fees'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Monthly fees'), findsWidgets);
  });

  testWidgets(
    'fees tab hides when refreshed session no longer includes fee collection',
    (tester) async {
      const allowed = AdminSession(
        user: AdminUser(
          id: '1',
          name: 'School Manager',
          email: 'manager@example.com',
          roles: ['school-admin'],
        ),
        school: AdminSchool(id: '1', name: 'Demo School', isActive: true),
        features: {'fee_collection'},
      );
      const restricted = AdminSession(
        user: AdminUser(
          id: '1',
          name: 'School Manager',
          email: 'manager@example.com',
          roles: ['school-admin'],
        ),
        school: AdminSchool(id: '1', name: 'Demo School', isActive: true),
        features: {'student_attendance'},
      );
      final fake = _FakeAdminAuthService()..session = allowed;
      final auth = await _authProvider(fake);
      final admin = AdminSessionProvider(authService: fake);
      await admin.applySession(allowed);

      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          auth: auth,
          admin: admin,
          home: AdminShellScreen(feesService: _FakeFeesService()),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Fees'), findsOneWidget);

      await tester.tap(find.text('Fees'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      fake.session = restricted;
      await admin.refreshSession();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(admin.hasSession, isTrue);
      expect(find.text('Fees'), findsNothing);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Monthly fees'), findsNothing);
    },
  );

  testWidgets('cached admin session remains visible when refresh is offline', (
    tester,
  ) async {
    await AdminSessionStore.save(_session());
    final fake = _FakeAdminAuthService()
      ..getMeError = const ApiException(
        kind: ApiErrorKind.network,
        message: 'No internet connection.',
      );
    final auth = await _authProvider(fake);
    final admin = AdminSessionProvider(authService: fake);

    await tester.pumpWidget(_app(auth: auth, admin: admin));
    await tester.pumpAndSettle();

    expect(admin.hasSession, isTrue);
    expect(admin.isUsingCachedSession, isTrue);
    expect(find.textContaining('School Manager'), findsWidgets);
    expect(find.textContaining('Showing saved data.'), findsOneWidget);
    expect(find.textContaining('No internet connection.'), findsOneWidget);
  });

  testWidgets('session load error offers retry and recovers', (tester) async {
    final fake = _FakeAdminAuthService()
      ..getMeError = const ApiException(
        kind: ApiErrorKind.server,
        message: 'Server unavailable.',
      );
    final auth = await _authProvider(fake);
    final admin = AdminSessionProvider(authService: fake);

    await tester.pumpWidget(_app(auth: auth, admin: admin));
    await tester.pumpAndSettle();

    expect(find.text('Server unavailable.'), findsOneWidget);
    expect(find.text('Try Again'), findsOneWidget);

    fake
      ..getMeError = null
      ..session = _session();
    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();

    expect(find.textContaining('School Manager'), findsWidgets);
    expect(find.textContaining('Demo School'), findsWidgets);
  });

  testWidgets('expired admin session redirects to login', (tester) async {
    final fake = _FakeAdminAuthService()
      ..getMeError = const ApiException(
        kind: ApiErrorKind.unauthorized,
        message: 'Unauthenticated.',
      );
    final auth = await _authProvider(fake);
    final admin = AdminSessionProvider(authService: fake);
    final router = GoRouter(
      initialLocation: '/admin',
      routes: [
        GoRoute(
          path: '/admin',
          builder: (context, state) => const AdminShellScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) =>
              const Scaffold(body: Text('Login Route')),
        ),
      ],
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(value: admin),
          ChangeNotifierProvider(
            create: (_) =>
                AdminDashboardProvider(service: _FakeDashboardService()),
          ),
          ChangeNotifierProvider(create: (_) => LanguageProvider()),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) => MaterialApp.router(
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
    await tester.pumpAndSettle();

    expect(find.text('Login Route'), findsOneWidget);
    expect(auth.currentUser, isNull);
    expect(admin.hasSession, isFalse);
    expect(await AdminSessionStore.read(), isNull);
  });
}
