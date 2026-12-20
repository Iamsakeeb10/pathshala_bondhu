import 'package:pathshala_bondhu/features/admin/models/admin_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/constants/user_role.dart';
import 'package:pathshala_bondhu/app/theme/providers/auth_provider.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/core/network/token_storage.dart';
import 'package:pathshala_bondhu/features/admin/data/admin_session_store.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_auth_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_auth_result.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_session.dart';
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

  AdminLoginResult? loginResult;
  Object? loginError;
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
    final error = loginError;
    if (error != null) throw error;
    return loginResult!;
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

AdminSession _session() {
  return const AdminSession(
    user: AdminUser(
      id: '1',
      name: 'School Manager',
      email: 'manager@example.com',
      avatarUrl: 'https://example.test/avatar.png',
      roles: ['school-admin'],
    ),
    school: AdminSchool(id: '1', name: 'Demo School', isActive: true),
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

Future<AuthProvider> _provider(
  _FakeAdminAuthService fake, {
  Future<String?> Function()? deviceTokenProvider,
}) async {
  final prefs = await SharedPreferences.getInstance();
  final provider = AuthProvider(
    prefs,
    adminAuthService: fake,
    deviceTokenProvider: deviceTokenProvider ?? () async => 'fcm-token',
  );
  await Future<void>.delayed(Duration.zero);
  return provider;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('loginAsAdmin stores token, role, user, session cache', () async {
    final fake = _FakeAdminAuthService()
      ..loginResult = AdminLoginResult(
        token: 'admin-token',
        session: _session(),
      );
    final provider = await _provider(fake);

    final success = await provider.loginAsAdmin(
      email: 'manager@example.com',
      password: 'secret',
    );

    expect(success, isTrue);
    expect(provider.isAdmin, isTrue);
    expect(provider.currentUser?.id, '1');
    expect(provider.currentUser?.name, 'School Manager');
    expect(provider.currentUser?.role, UserRole.admin);
    expect(await TokenStorage.getToken(), 'admin-token');
    expect(await TokenStorage.getUserRole(), UserRole.admin);
    expect(await TokenStorage.getUserName(), 'School Manager');
    expect(await TokenStorage.getUserEmail(), 'manager@example.com');
    expect((await AdminSessionStore.read())?.user.name, 'School Manager');
    expect(fake.lastEmail, 'manager@example.com');
    expect(fake.lastPassword, 'secret');
    expect(fake.lastDeviceId, 'fcm-token');
  });

  test('loginAsAdmin exposes server error and keeps session empty', () async {
    final fake = _FakeAdminAuthService()
      ..loginError = const ApiException(
        kind: ApiErrorKind.validation,
        message: 'The email field is required.',
      );
    final provider = await _provider(fake);

    final success = await provider.loginAsAdmin(email: '', password: 'secret');

    expect(success, isFalse);
    expect(provider.isAdmin, isFalse);
    expect(provider.errorMessage, 'The email field is required.');
    expect(await TokenStorage.getToken(), isNull);
    expect(await AdminSessionStore.read(), isNull);
  });

  test('generic admin login delegates to loginAsAdmin', () async {
    final fake = _FakeAdminAuthService()
      ..loginResult = AdminLoginResult(
        token: 'admin-token',
        session: _session(),
      );
    final provider = await _provider(fake);

    final success = await provider.login(
      'manager@example.com',
      'secret',
      UserRole.admin,
    );

    expect(success, isTrue);
    expect(provider.isAdmin, isTrue);
  });

  test('logout clears admin cache and token', () async {
    final fake = _FakeAdminAuthService()
      ..loginResult = AdminLoginResult(
        token: 'admin-token',
        session: _session(),
      );
    final provider = await _provider(fake);
    await provider.loginAsAdmin(
      email: 'manager@example.com',
      password: 'secret',
    );

    await provider.logout();

    expect(provider.currentUser, isNull);
    expect(await TokenStorage.getToken(), isNull);
    expect(await AdminSessionStore.read(), isNull);
  });

  test('forceLogout clears admin cache and token', () async {
    final fake = _FakeAdminAuthService()
      ..loginResult = AdminLoginResult(
        token: 'admin-token',
        session: _session(),
      );
    final provider = await _provider(fake);
    await provider.loginAsAdmin(
      email: 'manager@example.com',
      password: 'secret',
    );

    await provider.forceLogout();

    expect(provider.currentUser, isNull);
    expect(await TokenStorage.getToken(), isNull);
    expect(await AdminSessionStore.read(), isNull);
  });
}
