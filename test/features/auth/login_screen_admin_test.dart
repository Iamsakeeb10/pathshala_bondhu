import 'package:pathshala_bondhu/features/admin/models/admin_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pathshala_bondhu/app/theme/app_theme.dart';
import 'package:pathshala_bondhu/app/theme/providers/auth_provider.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_auth_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_auth_result.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_session.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_session_provider.dart';
import 'package:pathshala_bondhu/features/auth/data/models/teacher_models.dart';
import 'package:pathshala_bondhu/features/auth/data/services/auth_service.dart';
import 'package:pathshala_bondhu/features/auth/presentation/pages/login_screen.dart';
import 'package:pathshala_bondhu/shared/localization/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  String? lastEmail;
  String? lastPassword;
  String? lastDeviceId;

  @override
  Future<AdminLoginResult> login({
    required String email,
    required String password,
    String? deviceId,
  }) async {
    lastEmail = email;
    lastPassword = password;
    lastDeviceId = deviceId;
    return const AdminLoginResult(
      token: 'admin-token',
      session: AdminSession(
        user: AdminUser(
          id: '1',
          name: 'School Manager',
          email: 'manager@example.com',
          roles: ['school-admin'],
        ),
        school: AdminSchool(id: '1', name: 'Demo School', isActive: true),
      ),
    );
  }

  @override
  Future<AdminSession> getMe() {
    throw UnimplementedError();
  }

  @override
  Future<void> logout() async {}

  @override
  Future<AdminDeviceTokenResult> registerDeviceToken(String deviceId) {
    throw UnimplementedError();
  }
}

class _RejectingTeacherAuthService extends AuthService {
  int teacherLoginCalls = 0;

  @override
  Future<TeacherLoginResponse> teacherLogin({
    required String email,
    required String password,
    String? deviceId,
  }) async {
    teacherLoginCalls++;
    throw Exception('Access denied. You do not have permission.');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('admin login accepts long passwords and opens admin route', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final fake = _FakeAdminAuthService();
    final teacherAuth = _RejectingTeacherAuthService();
    final prefs = await SharedPreferences.getInstance();
    final auth = AuthProvider(
      prefs,
      authService: teacherAuth,
      adminAuthService: fake,
      deviceTokenProvider: () async => null,
    );
    await auth.authReady;
    final admin = AdminSessionProvider(authService: fake);
    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/admin',
          builder: (context, state) =>
              const Scaffold(body: Text('Admin Route')),
        ),
      ],
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(value: admin),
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

    expect(find.text('Parent'), findsOneWidget);
    expect(find.text('Teacher / Admin'), findsOneWidget);
    expect(find.text('Teacher'), findsNothing);
    expect(find.text('Admin'), findsNothing);
    expect(find.text('Phone Number'), findsOneWidget);

    await tester.tap(find.text('Teacher / Admin'));
    await tester.pumpAndSettle();

    expect(find.text('Phone Number'), findsNothing);
    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.at(0), 'manager@example.com');
    await tester.enterText(fields.at(1), 'this-is-a-long-admin-password');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(teacherAuth.teacherLoginCalls, 1);
    expect(fake.lastEmail, 'manager@example.com');
    expect(fake.lastPassword, 'this-is-a-long-admin-password');
    expect(admin.hasSession, isTrue);
    expect(find.text('Admin Route'), findsOneWidget);
  });
}
