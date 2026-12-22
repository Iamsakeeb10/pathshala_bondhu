import 'package:flutter/foundation.dart';

import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/token_storage.dart';
import '../../../core/services/notification_service.dart';
import '../data/admin_session_store.dart';
import '../data/services/admin_auth_service.dart';
import '../models/admin_auth_result.dart';
import '../models/admin_profile.dart';
import '../models/admin_session.dart';
import '../utils/admin_access_policy.dart';

typedef DeviceTokenLoader = Future<String?> Function();

class AdminSessionProvider extends ChangeNotifier {
  final AdminAuthService _authService;
  final DeviceTokenLoader _deviceTokenLoader;

  AdminSession? _session;
  bool _isLoading = false;
  bool _isInitialized = false;
  bool _isUsingCachedSession = false;
  bool _sessionExpired = false;
  String? _errorMessage;
  AdminDeviceTokenResult? _deviceTokenResult;
  int _generation = 0;
  bool _deviceTokenWarningShown = false;
  bool _refreshAfterCurrent = false;
  Future<bool>? _activeRefresh;
  StreamSubscription<String>? _tokenRefreshSubscription;
  final Stream<String>? _tokenRefreshStream;
  final bool _listenForTokenRefresh;

  AdminSessionProvider({
    AdminAuthService? authService,
    DeviceTokenLoader? deviceTokenLoader,
    Stream<String>? tokenRefreshStream,
    bool listenForTokenRefresh = true,
  }) : _authService = authService ?? AdminAuthService(),
       _deviceTokenLoader =
           deviceTokenLoader ?? NotificationService.getDeviceToken,
       _tokenRefreshStream = tokenRefreshStream,
       _listenForTokenRefresh = listenForTokenRefresh;

  AdminSession? get session => _session;
  bool get hasSession => _session != null;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isUsingCachedSession => _isUsingCachedSession;
  bool get isSessionExpired => _sessionExpired;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  AdminAccessPolicy? get accessPolicy =>
      _session == null ? null : AdminAccessPolicy(_session!);
  AdminDeviceTokenResult? get deviceTokenResult => _deviceTokenResult;
  String? get deviceTokenWarning => _deviceTokenResult?.shouldReport == true
      ? _deviceTokenResult!.message
      : null;

  /// Returns the push-token limitation once, so the UI can report it a single time.
  String? takeDeviceTokenWarning() {
    if (_deviceTokenWarningShown) return null;
    final warning = deviceTokenWarning;
    if (warning == null && _deviceTokenResult?.shouldReport != true) {
      return null;
    }
    _deviceTokenWarningShown = true;
    return warning ?? '';
  }

  void _startTokenRefreshListener() {
    if (!_listenForTokenRefresh || _tokenRefreshSubscription != null) return;
    try {
      final stream =
          _tokenRefreshStream ?? FirebaseMessaging.instance.onTokenRefresh;
      _tokenRefreshSubscription = stream.listen((token) {
        if (_session == null) return;
        syncDeviceToken(deviceId: token);
      });
    } catch (_) {
      // Firebase may be unavailable in tests or before initialization.
    }
  }

  @override
  void dispose() {
    _tokenRefreshSubscription?.cancel();
    super.dispose();
  }

  Future<void> restoreCachedSession() async {
    final generation = ++_generation;
    final cached = await AdminSessionStore.read();
    if (generation != _generation) return;

    _session = cached;
    _isUsingCachedSession = cached != null;
    if (cached != null) {
      _startTokenRefreshListener();
      unawaited(syncDeviceToken());
    }
    _isLoading = false;
    _isInitialized = true;
    _sessionExpired = false;
    _errorMessage = null;
    _deviceTokenResult = null;
    notifyListeners();
  }

  Future<bool> initialize({bool refresh = true}) async {
    if (!_isInitialized) {
      await restoreCachedSession();
    }
    if (!refresh) return _session != null;
    return refreshSession();
  }

  /// Reloads `/admin/me` so plan features and permissions match the server.
  ///
  /// A request made while another refresh is running waits for that refresh
  /// and then loads the session again, so a feature change reported during
  /// the earlier request is still applied. The user stays signed in.
  Future<bool> refreshSession() {
    final active = _activeRefresh;
    if (active != null) {
      _refreshAfterCurrent = true;
      return active;
    }

    final refresh = _refreshUntilCurrent();
    _activeRefresh = refresh;
    return refresh.whenComplete(() {
      if (identical(_activeRefresh, refresh)) _activeRefresh = null;
    });
  }

  Future<bool> _refreshUntilCurrent() async {
    var result = await _refreshSession();
    while (_refreshAfterCurrent) {
      _refreshAfterCurrent = false;
      if (_session == null) break;
      result = await _refreshSession();
    }
    return result;
  }

  Future<bool> _refreshSession() async {
    _isLoading = true;
    _errorMessage = null;
    final generation = ++_generation;
    notifyListeners();

    try {
      final session = await _authService.getMe();
      if (generation != _generation) return false;

      await AdminSessionStore.save(session);
      if (generation != _generation) {
        await AdminSessionStore.clear();
        return false;
      }

      _session = session;
      _isUsingCachedSession = false;
      _isInitialized = true;
      _sessionExpired = false;
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
      _startTokenRefreshListener();
      unawaited(syncDeviceToken());
      return true;
    } on ApiException catch (error) {
      if (generation != _generation) return false;
      await _handleRefreshFailure(error);
      return false;
    } catch (_) {
      if (generation != _generation) return false;
      await _handleRefreshFailure(
        const ApiException(
          kind: ApiErrorKind.unknown,
          message: 'Something went wrong. Please try again.',
        ),
      );
      return false;
    }
  }

  Future<void> applySession(AdminSession session, {bool cache = true}) async {
    final generation = ++_generation;
    _session = session;
    _isUsingCachedSession = false;
    _isInitialized = true;
    _sessionExpired = false;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();

    _startTokenRefreshListener();
    unawaited(syncDeviceToken());

    if (cache) {
      await AdminSessionStore.save(session);
      if (generation != _generation) {
        await AdminSessionStore.clear();
      }
    }
  }

  final Map<String, Future<AdminDeviceTokenResult>> _deviceTokenRequests = {};
  Future<AdminDeviceTokenResult> syncDeviceToken({String? deviceId}) {
    final key = deviceId?.trim() ?? '';
    final pending = _deviceTokenRequests[key];
    if (pending != null) return pending;
    final request = _syncDeviceToken(deviceId: deviceId);
    _deviceTokenRequests[key] = request;
    return request.whenComplete(() => _deviceTokenRequests.remove(key));
  }

  Future<AdminDeviceTokenResult> _syncDeviceToken({String? deviceId}) async {
    if (_session == null) {
      const result = AdminDeviceTokenResult.skipped();
      _deviceTokenResult = result;
      notifyListeners();
      return result;
    }

    var token = deviceId?.trim();
    if (token == null || token.isEmpty) {
      try {
        token = (await _deviceTokenLoader())?.trim();
      } catch (_) {
        token = null;
      }
    }

    if (token == null || token.isEmpty) {
      const result = AdminDeviceTokenResult.skipped();
      _deviceTokenResult = result;
      notifyListeners();
      return result;
    }

    final generation = _generation;
    try {
      final result = await _authService.registerDeviceToken(token);
      if (generation != _generation) return result;
      _deviceTokenResult = result;
      notifyListeners();
      return result;
    } on ApiException catch (error) {
      final result = AdminDeviceTokenResult(
        status: AdminDeviceTokenStatus.failed,
        message: error.message,
        feature: error.feature,
      );
      if (generation != _generation) return result;
      _deviceTokenResult = result;
      notifyListeners();
      return result;
    } catch (_) {
      const result = AdminDeviceTokenResult(
        status: AdminDeviceTokenStatus.failed,
        message: 'Push notifications could not be enabled.',
      );
      if (generation != _generation) return result;
      _deviceTokenResult = result;
      notifyListeners();
      return result;
    }
  }

  Future<void> signOut() async {
    final role = await TokenStorage.getUserRole();
    final cachedSession = await AdminSessionStore.read();
    final hasAdminToken =
        await TokenStorage.hasToken() &&
        (role?.name == 'admin' || (role == null && cachedSession != null));
    if (_session != null || hasAdminToken) {
      try {
        await _authService.logout();
      } catch (_) {}
    }
    await clear();
  }

  Future<AdminProfile> loadProfile() => _authService.getProfile();

  Future<AdminProfile> updateProfile({
    required String name,
    required String email,
  }) async {
    final profile = await _authService.updateProfile(name: name, email: email);
    await refreshSession();
    return profile;
  }

  Future<String?> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) {
    return _authService.changePassword(
      currentPassword: currentPassword,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
  }

  Future<void> clear() async {
    _generation++;
    _deviceTokenRequests.clear();
    _session = null;
    _isLoading = false;
    _isInitialized = false;
    _isUsingCachedSession = false;
    _sessionExpired = false;
    _errorMessage = null;
    _deviceTokenResult = null;
    await AdminSessionStore.clear();
    notifyListeners();
  }

  Future<void> _handleRefreshFailure(ApiException error) async {
    if (error.isUnauthorized) {
      _session = null;
      _isUsingCachedSession = false;
      _isInitialized = true;
      _sessionExpired = true;
      _deviceTokenResult = null;
      await AdminSessionStore.clear();
    } else {
      _sessionExpired = false;
      _isUsingCachedSession = _session != null;
      if (_session != null) {
        _startTokenRefreshListener();
        unawaited(syncDeviceToken());
      }
    }

    _isInitialized = true;
    _isLoading = false;
    _errorMessage = error.message;
    notifyListeners();
  }
}
