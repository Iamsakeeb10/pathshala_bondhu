import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/services/admin_dashboard_service.dart';
import '../models/admin_dashboard.dart';
import '../models/admin_session.dart';
import '../utils/admin_access_policy.dart';
import '../utils/admin_v1_access.dart';

typedef AdminDashboardClassLoader = Future<List<AdminClassSummary>> Function();

class AdminDashboardProvider extends ChangeNotifier {
  final AdminDashboardService _service;
  final AdminDashboardClassLoader? _classLoader;

  AdminDashboard? _dashboard;
  AdminAttendanceSummary? _fallbackStudentAttendance;
  AdminAttendanceSummary? _fallbackTeacherAttendance;
  int? _fallbackPendingLeaves;
  int? _fallbackUnpaidFeesCount;
  num? _fallbackUnpaidFeesAmount;
  List<AdminClassSummary>? _classSummaries;
  bool _isLoading = false;
  bool _isForbidden = false;
  bool _isInitialized = false;
  String? _errorMessage;
  String? _sessionKey;
  String? _accountKey;
  int _generation = 0;
  AdminSession? _queuedSession;
  bool _queuedForce = false;

  AdminDashboardProvider({
    AdminDashboardService? service,
    AdminDashboardClassLoader? classLoader,
  }) : _service = service ?? AdminDashboardService(),
       _classLoader = classLoader;

  bool get isLoading => _isLoading;
  bool get isForbidden => _isForbidden;
  bool get isInitialized => _isInitialized;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  AdminDashboard? get dashboard => _dashboard;
  bool get hasDashboard => _dashboard != null;

  int? get activeStudents => _dashboard?.activeStudents;
  int? get activeTeachers => _dashboard?.activeTeachers;

  AdminAttendanceSummary? get todayStudentAttendance {
    final value = _dashboard?.todayStudentAttendance;
    if (value != null && value.hasValue) return value;
    return _fallbackStudentAttendance;
  }

  AdminAttendanceSummary? get todayTeacherAttendance {
    final value = _dashboard?.todayTeacherAttendance;
    if (value != null && value.hasValue) return value;
    return _fallbackTeacherAttendance;
  }

  num? get todayFeesCollected => _dashboard?.todayFeesCollected;
  num? get monthFeesCollected => _dashboard?.monthFeesCollected;
  num? get unpaidFeesAmount =>
      _dashboard?.unpaidFeesAmount ?? _fallbackUnpaidFeesAmount;
  num? get monthIncome => _dashboard?.monthIncome;
  num? get monthExpense => _dashboard?.monthExpense;
  int? get pendingLeaves => _dashboard?.pendingLeaves ?? _fallbackPendingLeaves;
  int? get unpaidFeesCount =>
      _dashboard?.unpaidFeesCount ?? _fallbackUnpaidFeesCount;
  List<AdminRecentAdmission> get recentAdmissions =>
      _dashboard?.recentAdmissions ?? const [];
  List<AdminClassSummary> get classSummaries =>
      _classSummaries ?? const <AdminClassSummary>[];
  num? get netBalance => _dashboard?.netBalance;

  Future<void> load({required AdminSession session, bool force = false}) async {
    final key = jsonEncode(session.toJson());
    final accountKey = '${session.user.id}|${session.school.id}';
    if (!force &&
        _isInitialized &&
        !_isLoading &&
        _dashboard != null &&
        _accountKey == accountKey) {
      _sessionKey = key;
      return;
    }
    if (!force && key == _sessionKey && _isInitialized && !_isLoading) return;
    if (_isLoading) {
      if (force) {
        _queuedSession = session;
        _queuedForce = true;
      }
      return;
    }

    if (_sessionKey != key || _accountKey != accountKey) {
      _clearData();
    }
    _sessionKey = key;
    _accountKey = accountKey;
    _isLoading = true;
    _errorMessage = null;
    _isForbidden = false;
    final generation = ++_generation;
    notifyListeners();

    try {
      final dashboard = await _service.getDashboard();
      if (generation != _generation) return;

      final policy = AdminAccessPolicy(session);

      final missingStudentAttendance =
          dashboard.todayStudentAttendance == null ||
          !dashboard.todayStudentAttendance!.hasValue;
      final missingTeacherAttendance =
          dashboard.todayTeacherAttendance == null ||
          !dashboard.todayTeacherAttendance!.hasValue;

      final studentFuture =
          missingStudentAttendance && policy.canViewStudentAttendance
          ? _service.getStudentAttendanceCount()
          : null;
      final teacherFuture =
          missingTeacherAttendance && policy.canViewTeacherAttendance
          ? _service.getTeacherAttendanceCount()
          : null;
      final leavesFuture =
          dashboard.pendingLeaves == null && policy.canViewLeaves
          ? _service.getPendingLeavesCount()
          : null;
      final duesFuture =
          (dashboard.unpaidFeesCount == null ||
                  dashboard.unpaidFeesAmount == null) &&
              policy.canViewFees
          ? _service.getUnpaidFeesSummary()
          : null;
      final classesFuture =
          _classLoader != null && canViewAdminClasses(policy, AdminAction.view)
          ? _safeClasses(_classLoader())
          : null;

      final studentCount = await _safeInt(studentFuture);
      final teacherCount = await _safeInt(teacherFuture);
      final pendingLeaves = await _safeInt(leavesFuture);
      final dues = await _safeDues(duesFuture);
      final classes = await classesFuture;
      if (generation != _generation) return;

      _dashboard = dashboard;
      _fallbackStudentAttendance = studentCount == null
          ? null
          : AdminAttendanceSummary.fromCount(studentCount);
      _fallbackTeacherAttendance = teacherCount == null
          ? null
          : AdminAttendanceSummary.fromCount(teacherCount);
      _fallbackPendingLeaves = pendingLeaves;
      _fallbackUnpaidFeesCount = dues?.count;
      _fallbackUnpaidFeesAmount = dues?.amount;
      if (classes != null) _classSummaries = classes;
      _isLoading = false;
      _isForbidden = false;
      _isInitialized = true;
      _errorMessage = null;
      notifyListeners();
      await _runQueuedLoad();
    } on ApiException catch (error) {
      if (generation != _generation) return;
      _handleFailure(error, keepData: !error.isForbidden);
      await _runQueuedLoad();
    } catch (_) {
      if (generation != _generation) return;
      _handleFailure(
        const ApiException(
          kind: ApiErrorKind.unknown,
          message: 'Something went wrong. Please try again.',
        ),
        keepData: true,
      );
      await _runQueuedLoad();
    }
  }

  Future<void> _runQueuedLoad() async {
    final queued = _queuedSession;
    if (queued == null) return;
    final force = _queuedForce;
    _queuedSession = null;
    _queuedForce = false;
    await load(session: queued, force: force);
  }

  Future<void> reset() async {
    _generation++;
    _queuedSession = null;
    _queuedForce = false;
    _sessionKey = null;
    _accountKey = null;
    _clearData();
    _isLoading = false;
    _isForbidden = false;
    _isInitialized = false;
    _errorMessage = null;
    notifyListeners();
  }

  void _handleFailure(ApiException error, {required bool keepData}) {
    _isLoading = false;
    _isInitialized = true;
    _errorMessage = error.message;
    _isForbidden = error.isForbidden;
    if (!keepData) {
      _dashboard = null;
      _fallbackStudentAttendance = null;
      _fallbackTeacherAttendance = null;
      _fallbackPendingLeaves = null;
      _fallbackUnpaidFeesCount = null;
      _fallbackUnpaidFeesAmount = null;
      _classSummaries = null;
    }
    notifyListeners();
  }

  void _clearData() {
    _dashboard = null;
    _fallbackStudentAttendance = null;
    _fallbackTeacherAttendance = null;
    _fallbackPendingLeaves = null;
    _fallbackUnpaidFeesCount = null;
    _fallbackUnpaidFeesAmount = null;
    _classSummaries = null;
  }

  static Future<List<AdminClassSummary>?> _safeClasses(
    Future<List<AdminClassSummary>> future,
  ) async {
    try {
      return await future;
    } catch (_) {
      return null;
    }
  }

  static Future<int?> _safeInt(Future<int?>? future) async {
    if (future == null) return null;
    try {
      return await future;
    } catch (_) {
      return null;
    }
  }

  static Future<AdminDuesSummary?> _safeDues(
    Future<AdminDuesSummary>? future,
  ) async {
    if (future == null) return null;
    try {
      return await future;
    } catch (_) {
      return null;
    }
  }
}
