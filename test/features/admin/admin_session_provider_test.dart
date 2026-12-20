import 'package:pathshala_bondhu/features/admin/models/admin_profile.dart';
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/core/network/api_exception.dart';
import 'package:pathshala_bondhu/features/admin/data/admin_session_store.dart';
import 'package:pathshala_bondhu/features/admin/data/services/admin_auth_service.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_auth_result.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_session.dart';
import 'package:pathshala_bondhu/features/admin/providers/admin_session_provider.dart';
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

  Future<AdminSession> Function()? onGetMe;
  Future<AdminDeviceTokenResult> Function(String deviceId)? onRegisterDevice;
  Future<void> Function()? onLogout;

  AdminSession? me;
  AdminDeviceTokenResult registerResult =
      const AdminDeviceTokenResult.registered();
  int getMeCalls = 0;
  int registerCalls = 0;
  int logoutCalls = 0;
  String? lastDeviceId;

  @override
  Future<AdminSession> getMe() {
    getMeCalls++;
    final handler = onGetMe;
    if (handler != null) return handler();
    return Future.value(me!);
  }

  @override
  Future<AdminDeviceTokenResult> registerDeviceToken(String deviceId) {
    registerCalls++;
    lastDeviceId = deviceId;
    final handler = onRegisterDevice;
    if (handler != null) return handler(deviceId);
    return Future.value(registerResult);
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
  Future<void> logout() async {
    logoutCalls++;
    final handler = onLogout;
    if (handler != null) await handler();
  }
}

AdminSession _session({String name = 'School Manager'}) {
  return AdminSession(
    user: AdminUser(
      id: '1',
      name: name,
      email: 'manager@example.com',
      roles: const ['school-admin'],
    ),
    school: const AdminSchool(id: '1', name: 'Demo School', isActive: true),
    features: const {'student_attendance'},
    menu: const [
      AdminMenuItem(
        type: 'link',
        label: 'Dashboard',
        apiPath: '/api/v1/admin/dashboard',
      ),
    ],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('restores cache without network when refresh is disabled', () async {
    await AdminSessionStore.save(_session());
    final fake = _FakeAdminAuthService();
    final provider = AdminSessionProvider(authService: fake);

    await provider.initialize(refresh: false);

    expect(provider.hasSession, isTrue);
    expect(provider.isUsingCachedSession, isTrue);
    expect(provider.isInitialized, isTrue);
    expect(fake.getMeCalls, 0);
  });

  test('keeps cached session when refresh fails offline', () async {
    await AdminSessionStore.save(_session());
    final fake = _FakeAdminAuthService()
      ..onGetMe = () => Future.error(
        const ApiException(
          kind: ApiErrorKind.network,
          message: 'No internet connection. Please check your network.',
        ),
      );
    final provider = AdminSessionProvider(authService: fake);

    final refreshed = await provider.initialize();

    expect(refreshed, isFalse);
    expect(provider.hasSession, isTrue);
    expect(provider.isUsingCachedSession, isTrue);
    expect(provider.isLoading, isFalse);
    expect(
      provider.errorMessage,
      'No internet connection. Please check your network.',
    );
    expect(await AdminSessionStore.read(), isNotNull);
  });

  test('refreshes session and updates cache on success', () async {
    await AdminSessionStore.save(_session(name: 'Cached Name'));
    final fresh = _session(name: 'Fresh Name');
    final fake = _FakeAdminAuthService()..me = fresh;
    final provider = AdminSessionProvider(authService: fake);

    final refreshed = await provider.initialize();

    expect(refreshed, isTrue);
    expect(provider.session?.user.name, 'Fresh Name');
    expect(provider.isUsingCachedSession, isFalse);
    expect(provider.errorMessage, isNull);
    expect(fake.getMeCalls, 1);
    expect((await AdminSessionStore.read())?.user.name, 'Fresh Name');
  });

  test('unauthorized refresh clears session and cache', () async {
    await AdminSessionStore.save(_session());
    final fake = _FakeAdminAuthService()
      ..onGetMe = () => Future.error(
        const ApiException(
          kind: ApiErrorKind.unauthorized,
          message: 'Unauthenticated.',
        ),
      );
    final provider = AdminSessionProvider(authService: fake);

    final refreshed = await provider.initialize();

    expect(refreshed, isFalse);
    expect(provider.session, isNull);
    expect(provider.isUsingCachedSession, isFalse);
    expect(provider.isSessionExpired, isTrue);
    expect(provider.errorMessage, 'Unauthenticated.');
    expect(await AdminSessionStore.read(), isNull);
  });

  test('non-unauthorized failures do not mark the session expired', () async {
    final fake = _FakeAdminAuthService()
      ..onGetMe = () => Future.error(
        const ApiException(kind: ApiErrorKind.timeout, message: 'Timed out.'),
      );
    final provider = AdminSessionProvider(authService: fake);

    await provider.initialize();

    expect(provider.isSessionExpired, isFalse);
    expect(provider.errorMessage, 'Timed out.');
  });

  test('forbidden refresh keeps cached session without logging out', () async {
    await AdminSessionStore.save(_session());
    final fake = _FakeAdminAuthService()
      ..onGetMe = () => Future.error(
        const ApiException(
          kind: ApiErrorKind.forbidden,
          message: 'Feature is not in your plan.',
          feature: 'fees',
        ),
      );
    final provider = AdminSessionProvider(authService: fake);

    final refreshed = await provider.initialize();

    expect(refreshed, isFalse);
    expect(provider.hasSession, isTrue);
    expect(provider.isUsingCachedSession, isTrue);
    expect(provider.errorMessage, 'Feature is not in your plan.');
    expect(await AdminSessionStore.read(), isNotNull);
  });

  test('device token 403 is reported without throwing', () async {
    final fake = _FakeAdminAuthService()
      ..onRegisterDevice = (_) async => const AdminDeviceTokenResult(
        status: AdminDeviceTokenStatus.forbidden,
        message: 'This action is unauthorized.',
      );
    final provider = AdminSessionProvider(authService: fake);
    await provider.applySession(_session());

    final result = await provider.syncDeviceToken(deviceId: 'fcm-token');

    expect(result.isForbidden, isTrue);
    expect(provider.deviceTokenResult?.isForbidden, isTrue);
    expect(provider.deviceTokenWarning, 'This action is unauthorized.');
    expect(fake.lastDeviceId, 'fcm-token');
  });

  test('device token sync loads FCM token and handles missing cases', () async {
    final fake = _FakeAdminAuthService();
    var loaderToken = 'loaded-token';
    final provider = AdminSessionProvider(
      authService: fake,
      deviceTokenLoader: () async => loaderToken,
    );

    final withoutSession = await provider.syncDeviceToken();
    expect(withoutSession.status, AdminDeviceTokenStatus.skipped);
    expect(fake.registerCalls, 0);

    await provider.applySession(_session());
    final synced = await provider.syncDeviceToken();
    expect(synced.isRegistered, isTrue);
    expect(fake.lastDeviceId, 'loaded-token');
    expect(provider.deviceTokenWarning, isNull);

    loaderToken = '';
    final skipped = await provider.syncDeviceToken();
    expect(skipped.status, AdminDeviceTokenStatus.skipped);
  });

  test('device token generic failures are non-fatal', () async {
    final fake = _FakeAdminAuthService()
      ..onRegisterDevice = (_) => Future.error(
        const ApiException(
          kind: ApiErrorKind.server,
          message: 'Server unavailable.',
        ),
      );
    final provider = AdminSessionProvider(authService: fake);
    await provider.applySession(_session());

    final result = await provider.syncDeviceToken(deviceId: 'fcm-token');

    expect(result.status, AdminDeviceTokenStatus.failed);
    expect(result.shouldReport, isTrue);
    expect(provider.deviceTokenWarning, 'Server unavailable.');
  });

  test(
    'restore cache replaces stale session or clears it when missing',
    () async {
      final provider = AdminSessionProvider(
        authService: _FakeAdminAuthService(),
      );
      await provider.applySession(_session(name: 'Old Name'));

      await AdminSessionStore.save(_session(name: 'Cached Name'));
      await provider.restoreCachedSession();
      expect(provider.session?.user.name, 'Cached Name');
      expect(provider.isUsingCachedSession, isTrue);

      await AdminSessionStore.clear();
      await provider.restoreCachedSession();
      expect(provider.session, isNull);
      expect(provider.isUsingCachedSession, isFalse);
      expect(provider.isInitialized, isTrue);
    },
  );

  test('signOut revokes the server token and clears local session', () async {
    final fake = _FakeAdminAuthService();
    final provider = AdminSessionProvider(authService: fake);
    await provider.applySession(_session());
    expect(await AdminSessionStore.read(), isNotNull);

    await provider.signOut();

    expect(fake.logoutCalls, 1);
    expect(provider.session, isNull);
    expect(await AdminSessionStore.read(), isNull);
  });

  test('signOut still clears local session if server logout fails', () async {
    final fake = _FakeAdminAuthService()
      ..onLogout = () => Future.error(
        const ApiException(kind: ApiErrorKind.network, message: 'Offline.'),
      );
    final provider = AdminSessionProvider(authService: fake);
    await provider.applySession(_session());

    await provider.signOut();

    expect(fake.logoutCalls, 1);
    expect(provider.session, isNull);
    expect(await AdminSessionStore.read(), isNull);
  });

  test('clear removes cache and ignores in-flight refresh', () async {
    final completer = Completer<AdminSession>();
    final fake = _FakeAdminAuthService()..onGetMe = () => completer.future;
    final provider = AdminSessionProvider(authService: fake);

    final refreshFuture = provider.refreshSession();
    await Future<void>.delayed(Duration.zero);
    await provider.clear();
    completer.complete(_session());

    expect(await refreshFuture, isFalse);
    expect(provider.session, isNull);
    expect(await AdminSessionStore.read(), isNull);
  });
}
