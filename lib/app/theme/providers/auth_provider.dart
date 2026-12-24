import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/token_storage.dart';
import '../../../core/services/notification_service.dart';
import '../../../features/admin/data/admin_session_store.dart';
import '../../../features/admin/data/services/admin_auth_service.dart';
import '../../../features/auth/data/models/parent_models.dart';
import '../../../features/auth/data/services/auth_service.dart';
import '../../../features/auth/data/services/plan_feature_service.dart';
import '../../constants/user_role.dart';

/// User model - unified for both parent and teacher
class User {
  final String id;
  final String name;
  final String? email;
  final UserRole role;
  final String? avatarUrl;
  final String? designation; // Job title for parents, etc.

  User({
    required this.id,
    required this.name,
    this.email,
    required this.role,
    this.avatarUrl,
    this.designation,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String?,
      role: UserRole.values.firstWhere(
        (e) => e.name == json['role'],
        orElse: () => UserRole.parent,
      ),
      avatarUrl: json['avatarUrl'] as String?,
      designation: json['designation'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role.name,
      'avatarUrl': avatarUrl,
      'designation': designation,
    };
  }
}

/// Provider for managing authentication state
class AuthProvider extends ChangeNotifier {
  final SharedPreferences _prefs;
  final AuthService _authService;
  final AdminAuthService _adminAuthService;
  final PlanFeatureService _planFeatureService;
  final Future<String?> Function() _deviceTokenProvider;
  late final Future<void> _authReady;

  bool _isLoading = false;
  String? _errorMessage;
  Map<String, List<String>> _fieldErrors = const {};
  List<ParentLoginAccount> _parentLoginAccounts = const [];

  Map<String, List<String>> get fieldErrors => _fieldErrors;
  List<ParentLoginAccount> get parentLoginAccounts => _parentLoginAccounts;
  User? _currentUser;
  final Map<PlanFeature, bool> _planFeatureAvailability = {};
  final Map<PlanFeature, String?> _planFeatureMessages = {};
  Future<void>? _planFeatureRefresh;

  AuthProvider(
    this._prefs, {
    AuthService? authService,
    AdminAuthService? adminAuthService,
    PlanFeatureService? planFeatureService,
    Future<String?> Function()? deviceTokenProvider,
  }) : _authService = authService ?? AuthService(),
       _adminAuthService = adminAuthService ?? AdminAuthService(),
       _planFeatureService = planFeatureService ?? PlanFeatureService(),
       _deviceTokenProvider =
           deviceTokenProvider ?? NotificationService.getDeviceToken {
    _authReady = _checkAuthStatus();
  }

  // Getters
  Future<void> get authReady => _authReady;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  User? get currentUser => _currentUser;
  UserRole? get currentUserRole => _currentUser?.role;
  bool get isAuthenticated => _currentUser != null;
  bool get isParent => _currentUser?.role == UserRole.parent;
  bool get isTeacher => _currentUser?.role == UserRole.teacher;
  bool get isAdmin => _currentUser?.role == UserRole.admin;

  bool isPlanFeatureAvailable(PlanFeature feature) =>
      _planFeatureAvailability[feature] ?? false;

  String? planFeatureMessage(PlanFeature feature) =>
      _planFeatureMessages[feature];

  Future<void> refreshPlanFeatures() async {
    final pending = _planFeatureRefresh;
    if (pending != null) return pending;
    final request = _refreshPlanFeatures();
    _planFeatureRefresh = request;
    try {
      await request;
    } finally {
      if (identical(_planFeatureRefresh, request)) {
        _planFeatureRefresh = null;
      }
    }
  }

  Future<void> _refreshPlanFeatures() async {
    final teacher = isTeacher;
    final parent = isParent;
    if (!teacher && !parent) return;

    if (teacher) {
      final results = await Future.wait([
        _planFeatureService.checkSmartAttendance(),
        _planFeatureService.checkTeacherLeave(),
        _planFeatureService.checkStudentProgress(),
      ]);
      if (!isTeacher) return;
      _applyPlanFeature(PlanFeature.smartAttendance, results[0]);
      _applyPlanFeature(PlanFeature.leaveManagement, results[1]);
      _applyPlanFeature(PlanFeature.studentProgress, results[2]);
    } else {
      final results = await Future.wait([
        _planFeatureService.checkChildLeave(),
        _planFeatureService.checkStudentProgress(),
      ]);
      if (!isParent) return;
      _applyPlanFeature(PlanFeature.leaveManagement, results[0]);
      _applyPlanFeature(PlanFeature.studentProgress, results[1]);
    }
    notifyListeners();
  }

  void _applyPlanFeature(PlanFeature feature, PlanFeatureStatus status) {
    _planFeatureAvailability[feature] = status.available;
    if (status.available) {
      _planFeatureMessages.remove(feature);
    } else {
      _planFeatureMessages[feature] = status.message;
    }
  }

  void _clearPlanFeatures() {
    _planFeatureAvailability.clear();
    _planFeatureMessages.clear();
  }

  /// Check authentication status on app launch
  Future<void> _checkAuthStatus() async {
    final hasToken = await TokenStorage.hasToken();

    if (!hasToken) {
      // No token, user is not authenticated
      _currentUser = null;
      notifyListeners();
      return;
    }

    // Token exists, load user info from storage
    final role = await TokenStorage.getUserRole();
    final id = await TokenStorage.getUserId();
    final name = await TokenStorage.getUserName();
    final email = await TokenStorage.getUserEmail();
    final avatar = await TokenStorage.getUserAvatar();

    if (role != null && id != null && name != null) {
      _currentUser = User(
        id: id,
        name: name,
        email: email,
        role: role,
        avatarUrl: avatar,
      );
      notifyListeners();
    } else {
      // Incomplete data, clear everything
      await TokenStorage.clearAll();
      _currentUser = null;
      notifyListeners();
    }
  }

  /// Parent login
  ///
  /// Fetches FCM token and includes it in login request for push notification registration.
  /// When the phone and password match several accounts, [parentLoginAccounts]
  /// is filled and the screen lets the user pick one, then calls this again
  /// with [parentId].
  Future<bool> loginAsParent({
    required String phone,
    required String password,
    String? parentId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _fieldErrors = const {};
    _parentLoginAccounts = const [];
    notifyListeners();

    try {
      // Get FCM token for push notifications
      String? fcmToken;
      try {
        fcmToken = await _getFcmToken();
        if (fcmToken != null && fcmToken.isNotEmpty) {
          debugPrint('📱 FCM token available for login');
        }
      } catch (e) {
        debugPrint('⚠️ Failed to get FCM token: $e');
        // Continue without FCM token - login should still work
      }

      // Call API with FCM token
      final response = await _authService.parentLogin(
        phone: phone.trim(),
        password: password,
        parentId: parentId,
        deviceId: fcmToken,
      );

      // Save token
      await TokenStorage.saveToken(response.token);

      // Save user role
      await TokenStorage.saveUserRole(UserRole.parent);

      // Save user info
      await TokenStorage.saveUserInfo(
        id: response.parent.id.toString(),
        name: response.parent.fatherName,
        email: null, // Parents don't have email in this API
      );

      // Set current user
      _currentUser = User(
        id: response.parent.id.toString(),
        name: response.parent.fatherName,
        email: null,
        role: UserRole.parent,
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } on ParentLoginAmbiguousException catch (error) {
      _parentLoginAccounts = List.unmodifiable(error.accounts);
      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
      return false;
    } on ApiException catch (error) {
      _errorMessage = _parentLoginErrorMessage(error);
      _fieldErrors = error.fieldErrors;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  String _parentLoginErrorMessage(ApiException error) {
    if (error.statusCode == 401) {
      return 'Invalid phone number or password.';
    }
    if (error.statusCode == 429) {
      return 'Too many attempts. Please wait a moment and try again.';
    }
    return error.message;
  }

  /// Teacher login
  ///
  /// Fetches FCM token and includes it in login request for push notification registration.
  Future<bool> loginAsTeacher({
    required String email,
    required String password,
    bool finishLoading = true,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Get FCM token for push notifications
      String? fcmToken;
      try {
        fcmToken = await _getFcmToken();
        if (fcmToken != null && fcmToken.isNotEmpty) {
          debugPrint('📱 FCM token available for login');
        }
      } catch (e) {
        debugPrint('⚠️ Failed to get FCM token: $e');
        // Continue without FCM token - login should still work
      }

      // Call API with FCM token
      final response = await _authService.teacherLogin(
        email: email,
        password: password,
        deviceId: fcmToken,
      );

      // Save token
      await TokenStorage.saveToken(response.token);

      // Save user role
      await TokenStorage.saveUserRole(UserRole.teacher);

      // Save user info
      await TokenStorage.saveUserInfo(
        id: response.user.id.toString(),
        name: response.user.name,
        email: response.user.email,
        avatar: response.user.avatar,
      );

      // Set current user
      _currentUser = User(
        id: response.user.id.toString(),
        name: response.user.name,
        email: response.user.email,
        role: UserRole.teacher,
        avatarUrl: response.user.avatar,
      );

      _isLoading = !finishLoading;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = !finishLoading;
      notifyListeners();
      return false;
    }
  }

  /// Signs in a teacher, admin, accountant, or staff account from one form.
  ///
  /// Teacher login is tried first. When that account is rejected, the same
  /// email and password are tried on admin login, which accepts school admins,
  /// accountants, and staff who were given access.
  Future<bool> loginAsTeacherOrAdmin({
    required String email,
    required String password,
  }) async {
    _fieldErrors = const {};
    final teacherSuccess = await loginAsTeacher(
      email: email,
      password: password,
      finishLoading: false,
    );
    if (teacherSuccess) {
      _isLoading = false;
      notifyListeners();
      return true;
    }

    if (_isConnectionFailure(_errorMessage)) {
      _isLoading = false;
      notifyListeners();
      return false;
    }

    return loginAsAdmin(email: email, password: password);
  }

  bool _isConnectionFailure(String? message) {
    if (message == null) return false;
    final text = message.toLowerCase();
    return text.contains('internet') ||
        text.contains('timeout') ||
        text.contains('too long') ||
        text.contains('connection');
  }

  /// Admin login
  ///
  /// Fetches FCM token and includes it in the login request.
  Future<bool> loginAsAdmin({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _fieldErrors = const {};
    notifyListeners();

    try {
      String? fcmToken;
      try {
        fcmToken = await _getFcmToken();
        if (fcmToken != null && fcmToken.isNotEmpty) {
          debugPrint('📱 FCM token available for admin login');
        }
      } catch (e) {
        debugPrint('⚠️ Failed to get FCM token: $e');
      }

      final response = await _adminAuthService.login(
        email: email,
        password: password,
        deviceId: fcmToken,
      );
      final adminUser = response.session.user;

      await TokenStorage.saveToken(response.token);
      await TokenStorage.saveUserRole(UserRole.admin);
      await TokenStorage.saveUserInfo(
        id: adminUser.id,
        name: adminUser.name,
        email: adminUser.email,
        avatar: adminUser.avatarUrl,
      );
      await AdminSessionStore.save(response.session);

      _currentUser = User(
        id: adminUser.id,
        name: adminUser.name,
        email: adminUser.email,
        role: UserRole.admin,
        avatarUrl: adminUser.avatarUrl,
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      _fieldErrors = error.fieldErrors;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Generic login method (for backward compatibility with login screen)
  Future<bool> login(String identifier, String password, UserRole role) async {
    if (role == UserRole.parent) {
      return loginAsParent(phone: identifier, password: password);
    }
    if (role == UserRole.teacher) {
      return loginAsTeacher(email: identifier, password: password);
    }
    return loginAsAdmin(email: identifier, password: password);
  }

  /// Logout user
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    await TokenStorage.clearAll();
    await AdminSessionStore.clear();
    _currentUser = null;
    _errorMessage = null;
    _clearPlanFeatures();

    _isLoading = false;
    notifyListeners();
  }

  /// Force logout (called by API interceptor on 401)
  /// Does NOT set loading state to avoid UI flicker
  Future<void> forceLogout() async {
    await TokenStorage.clearAll();
    await AdminSessionStore.clear();
    _currentUser = null;
    _errorMessage = 'Session expired. Please login again.';
    _clearPlanFeatures();
    notifyListeners();
  }

  /// Update current user details (called after profile update)
  Future<void> updateCurrentUser({
    String? name,
    String? email,
    String? avatarUrl,
  }) async {
    if (_currentUser == null) return;

    // Update in storage
    if (name != null) await TokenStorage.saveUserName(name);
    if (email != null) await TokenStorage.saveUserEmail(email);
    if (avatarUrl != null) await TokenStorage.saveUserAvatar(avatarUrl);

    // Update local state
    _currentUser = User(
      id: _currentUser!.id,
      name: name ?? _currentUser!.name,
      email: email ?? _currentUser!.email,
      role: _currentUser!.role,
      avatarUrl: avatarUrl ?? _currentUser!.avatarUrl,
    );
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    _fieldErrors = const {};
    _parentLoginAccounts = const [];
    notifyListeners();
  }

  /// Clear the account picker after the user cancels it.
  void clearParentLoginAccounts() {
    if (_parentLoginAccounts.isEmpty) return;
    _parentLoginAccounts = const [];
    notifyListeners();
  }

  /// Get FCM device token for push notifications
  ///
  /// Returns null if token cannot be obtained (no permission, not initialized, etc.)
  Future<String?> _getFcmToken() async {
    return _deviceTokenProvider();
  }

  /// Fetch extended profile information (e.g. parent job, teacher details)
  ///
  /// Updates the current user with additional details from the API.
  Future<void> fetchExtendedProfile() async {
    if (_currentUser == null) return;

    try {
      if (isParent) {
        final parentProfile = await _authService.getParentProfile();

        // Update current user with latest info including designation (father's job)
        // Note: Using father_name as primary name as before
        _currentUser = User(
          id: _currentUser!.id,
          name: parentProfile.fatherName,
          email: _currentUser!.email,
          role: _currentUser!.role,
          avatarUrl: _currentUser!.avatarUrl,
          designation: parentProfile.fatherJob,
        );
        notifyListeners();

        // Also update stored name if changed
        await TokenStorage.saveUserName(parentProfile.fatherName);
      }
      // Can add teacher logic here later if needed
    } catch (e) {
      debugPrint('⚠️ Failed to fetch extended profile: $e');
      // Fail silently as this is just UI enhancement
    }
  }
}
