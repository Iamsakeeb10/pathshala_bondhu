import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pathshala_bondhu/app/providers/language_provider.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/app/theme/providers/auth_provider.dart';
import 'package:pathshala_bondhu/app/theme/providers/theme_provider.dart';
import 'package:pathshala_bondhu/core/services/logout_service.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_auth_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_auth_result.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_profile.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_session.dart';
import 'package:pathshala_bondhu/features/admin/presentation/screens/admin_shell_screen.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_dashboard_provider.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_session_provider.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAdminAuthService implements AdminAuthService {
  AdminSession? session;
  int logoutCalls = 0;
  Completer<void>? logoutGate;

  @override
  Future<AdminSession> getMe() async => session ?? _session();

  @override
  Future<void> logout() async {
    logoutCalls++;
    await logoutGate?.future;
  }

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

  @override
  Future<AdminDeviceTokenResult> registerDeviceToken(String deviceId) {
    return Future.value(const AdminDeviceTokenResult.skipped());
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

AdminSession _session() {
  return const AdminSession(
    user: AdminUser(
      id: '1',
      name: 'School Manager',
      email: 'manager@example.com',
      roles: ['school-admin'],
    ),
    school: AdminSchool(id: '1', name: 'Demo School', isActive: true),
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

  testWidgets('admin profile logout opens the login screen', (tester) async {
    final fake = _FakeAdminAuthService()..session = _session();
    final prefs = await SharedPreferences.getInstance();
    final auth = AuthProvider(
      prefs,
      adminAuthService: fake,
      deviceTokenProvider: () async => null,
    );
    await auth.authReady;
    final admin = AdminSessionProvider(
      authService: fake,
      deviceTokenLoader: () async => null,
      listenForTokenRefresh: false,
    );
    await admin.applySession(_session());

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

    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(value: admin),
          ChangeNotifierProvider(create: (_) => AdminDashboardProvider()),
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
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('Profile').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final logout = find.text('Logout');
    await tester.ensureVisible(logout.last);
    await tester.tap(logout.last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('Logout').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(fake.logoutCalls, 1);
    expect(find.text('Login Route'), findsOneWidget);
    expect(admin.hasSession, isFalse);
  });

  testWidgets('logout still navigates when the calling context is disposed', (
    tester,
  ) async {
    final fake = _FakeAdminAuthService()..session = _session();
    final admin = AdminSessionProvider(
      authService: fake,
      deviceTokenLoader: () async => null,
      listenForTokenRefresh: false,
    );
    await admin.applySession(_session());

    late BuildContext callerContext;
    final router = GoRouter(
      initialLocation: '/admin',
      routes: [
        GoRoute(
          path: '/admin',
          builder: (context, state) {
            return ListenableBuilder(
              listenable: admin,
              builder: (context, _) {
                if (!admin.hasSession) {
                  return const Scaffold(body: Text('Shimmer'));
                }
                return Builder(
                  builder: (context) {
                    callerContext = context;
                    return Scaffold(
                      body: TextButton(
                        onPressed: () => LogoutService.logout(callerContext),
                        child: const Text('Start logout'),
                      ),
                    );
                  },
                );
              },
            );
          },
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
          ChangeNotifierProvider.value(value: admin),
          ChangeNotifierProvider(create: (_) => AdminDashboardProvider()),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Start logout'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('Login Route'), findsOneWidget);
    expect(find.text('Shimmer'), findsNothing);
  });

  testWidgets('logout shows a loader and hides the admin panel shimmer', (
    tester,
  ) async {
    final gate = Completer<void>();
    final fake = _FakeAdminAuthService()
      ..session = _session()
      ..logoutGate = gate;
    final prefs = await SharedPreferences.getInstance();
    final auth = AuthProvider(
      prefs,
      adminAuthService: fake,
      deviceTokenProvider: () async => null,
    );
    await auth.authReady;
    final admin = AdminSessionProvider(
      authService: fake,
      deviceTokenLoader: () async => null,
      listenForTokenRefresh: false,
    );
    await admin.applySession(_session());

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

    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(value: admin),
          ChangeNotifierProvider(create: (_) => AdminDashboardProvider()),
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
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('Profile').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final logout = find.text('Logout');
    await tester.ensureVisible(logout.last);
    await tester.tap(logout.last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('Logout').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Logging out...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Admin Panel'), findsNothing);

    gate.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump();

    expect(find.text('Login Route'), findsOneWidget);
    expect(find.text('Logging out...'), findsNothing);
    expect(find.text('Admin Panel'), findsNothing);
    expect(LogoutService.isLoggingOut.value, isFalse);
  });
}
