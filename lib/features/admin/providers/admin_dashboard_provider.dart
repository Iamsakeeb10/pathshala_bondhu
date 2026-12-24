import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/services/admin_dashboard_service.dart';
import '../models/admin_dashboard.dart';
import '../models/admin_session.dart';
import '../utils/admin_access_policy.dart';
import '../utils/admin_v1_access.dart';

typedef AdminDashboardClassLoader = Future<List<AdminClassSummary>> Function();

class _AttendanceLookup {
  final int? count;
  final bool succeeded;

  const _AttendanceLookup({required this.count, required this.succeeded});
}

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
  bool _studentAttendanceEmpty = false;
  bool _teacherAttendanceEmpty = false;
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
  num? get monthFeesDue => _dashboard?.monthFeesDue;
  num? get totalCollected => _dashboard?.totalCollected;
  num? get tuitionCollected => _dashboard?.tuitionCollected;
  num? get admissionCollected => _dashboard?.admissionCollected;
  num? get otherCollected => _dashboard?.otherCollected;
  num? get unpaidFeesAmount =>
      _dashboard?.unpaidFeesAmount ?? _fallbackUnpaidFeesAmount;
  num? get totalDue => _dashboard?.totalDue;
  num? get monthIncome => _dashboard?.monthIncome;
  num? get monthExpense => _dashboard?.monthExpense;
  int? get pendingLeaves => _dashboard?.pendingLeaves ?? _fallbackPendingLeaves;
  int? get unpaidFeesCount =>
      _dashboard?.unpaidFeesCount ?? _fallbackUnpaidFeesCount;
  List<AdminRecentAdmission> get recentAdmissions =>
      _dashboard?.recentAdmissions ?? const [];
  List<AdminClassSummary> get classSummaries =>
      _classSummaries ??
      _dashboard?.classSummaries ??
      const <AdminClassSummary>[];

  /// True when today's student attendance has no marked records.
  bool get studentAttendanceNotTaken {
    final dashboardValue = _dashboard?.todayStudentAttendance;
    if (dashboardValue != null && dashboardValue.hasValue) {
      return dashboardValue.isNotTaken;
    }
    return _studentAttendanceEmpty && todayStudentAttendance == null;
  }

  /// True when today's teacher attendance has no marked records.
  bool get teacherAttendanceNotTaken {
    final dashboardValue = _dashboard?.todayTeacherAttendance;
    if (dashboardValue != null && dashboardValue.hasValue) {
      return dashboardValue.isNotTaken;
    }
    return _teacherAttendanceEmpty && todayTeacherAttendance == null;
  }

  num? get netBalance => _dashboard?.netBalance;

  static void _log(String message) {
    if (kDebugMode) debugPrint('[AdminDashboard] $message');
  }

  static String _parsedSummary(AdminDashboard dashboard) {
    String attendance(AdminAttendanceSummary? value) {
      if (value == null) return 'null';
      return 'attended=${value.attended}/${value.expectedTotal}'
          ' present=${value.present} late=${value.late}'
          ' enrolled=${value.enrolled} total=${value.total}'
          ' notTaken=${value.isNotTaken}';
    }

    return 'parsed '
        'student={${attendance(dashboard.todayStudentAttendance)}} '
        'teacher={${attendance(dashboard.todayTeacherAttendance)}} '
        'leaves=${dashboard.pendingLeaves} '
        'dues=${dashboard.unpaidFeesCount}/${dashboard.unpaidFeesAmount} '
        'totalCollected=${dashboard.totalCollected} '
        'totalDue=${dashboard.totalDue} '
        'monthFees=${dashboard.monthFeesCollected}/${dashboard.monthFeesDue} '
        'monthIncome=${dashboard.monthIncome} '
        'monthExpense=${dashboard.monthExpense} '
        'classes=${dashboard.classSummaries?.length}';
  }

  Future<void> load({required AdminSession session, bool force = false}) async {
    final key = jsonEncode(session.toJson());
    final accountKey = '${session.user.id}|${session.school.id}';
    if (!force &&
        _isInitialized &&
        !_isLoading &&
        _dashboard != null &&
        _accountKey == accountKey) {
      _sessionKey = key;
      _log('load skipped (cached, force=false)');
      return;
    }
    if (!force && key == _sessionKey && _isInitialized && !_isLoading) {
      _log('load skipped (same session, force=false)');
      return;
    }
    if (_isLoading) {
      _log('load queued while in flight (force=$force)');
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
    final stopwatch = Stopwatch()..start();
    _log('load start (force=$force)');

    try {
      final dashboard = await _service.getDashboard(refresh: force);
      if (generation != _generation) return;
      _log('dashboard ready in ${stopwatch.elapsedMilliseconds}ms');

      // Show the main dashboard right away; fallback summaries update below.
      _dashboard = dashboard;
      if (dashboard.classSummaries != null) {
        _classSummaries = dashboard.classSummaries;
      }
      notifyListeners();
      _log(_parsedSummary(dashboard));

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
      // Attach handlers immediately so a plan 403 is not reported as an
      // unhandled exception while the other dashboard requests are pending.
      final studentRequest = _safeAttendance(studentFuture);
      final teacherRequest = _safeAttendance(teacherFuture);
      final leavesRequest = _safeInt(leavesFuture);
      final duesLookup = _safeDues(duesFuture);
      final classesFuture =
          dashboard.classSummaries == null &&
              _classLoader != null &&
              canViewAdminClasses(policy, AdminAction.view)
          ? _safeClasses(_classLoader())
          : null;
      _log(
        'fallbacks started: '
        'studentAttendance=${studentFuture != null}, '
        'teacherAttendance=${teacherFuture != null}, '
        'leaves=${leavesFuture != null}, '
        'dues=${duesFuture != null}, '
        'classes=${classesFuture != null}',
      );

      final studentUpdate = studentRequest.then((studentLookup) {
        if (generation != _generation) return;
        final studentCount = studentLookup?.count;
        _fallbackStudentAttendance = studentCount == null
            ? null
            : AdminAttendanceSummary.fromCount(studentCount);
        _studentAttendanceEmpty =
            studentLookup != null &&
            studentLookup.succeeded &&
            studentLookup.count == null;
        _log(
          'studentAttendance ready in ${stopwatch.elapsedMilliseconds}ms '
          '(count=$studentCount, ok=${studentLookup?.succeeded})',
        );
        notifyListeners();
      });

      final teacherUpdate = teacherRequest.then((teacherLookup) {
        if (generation != _generation) return;
        final teacherCount = teacherLookup?.count;
        _fallbackTeacherAttendance = teacherCount == null
            ? null
            : AdminAttendanceSummary.fromCount(teacherCount);
        _teacherAttendanceEmpty =
            teacherLookup != null &&
            teacherLookup.succeeded &&
            teacherLookup.count == null;
        _log(
          'teacherAttendance ready in ${stopwatch.elapsedMilliseconds}ms '
          '(count=$teacherCount, ok=${teacherLookup?.succeeded})',
        );
        notifyListeners();
      });

      final leavesUpdate = leavesRequest.then((pendingLeaves) {
        if (generation != _generation) return;
        _fallbackPendingLeaves = pendingLeaves;
        _log(
          'leaves ready in ${stopwatch.elapsedMilliseconds}ms '
          '(count=$pendingLeaves)',
        );
        notifyListeners();
      });

      final duesUpdate = duesLookup.then((dues) {
        if (generation != _generation) return;
        _fallbackUnpaidFeesCount = dues?.count;
        _fallbackUnpaidFeesAmount = dues?.amount;
        _log(
          'dues ready in ${stopwatch.elapsedMilliseconds}ms '
          '(count=${dues?.count}, amount=${dues?.amount})',
        );
        notifyListeners();
      });

      final classesUpdate = classesFuture == null
          ? Future<void>.value()
          : classesFuture.then((classes) {
              if (generation != _generation) return;
              if (classes != null) _classSummaries = classes;
              _log(
                'classes ready in ${stopwatch.elapsedMilliseconds}ms '
                '(count=${classes?.length})',
              );
            });

      await Future.wait([
        studentUpdate,
        teacherUpdate,
        leavesUpdate,
        duesUpdate,
        classesUpdate,
      ]);
      if (generation != _generation) return;

      _isLoading = false;
      _isForbidden = false;
      _isInitialized = true;
      _errorMessage = null;
      _log('load finished in ${stopwatch.elapsedMilliseconds}ms');
      notifyListeners();
      await _runQueuedLoad();
    } on ApiException catch (error) {
      if (generation != _generation) return;
      _log(
        'load failed in ${stopwatch.elapsedMilliseconds}ms: '
        '${error.kind.name} ${error.message}',
      );
      _handleFailure(error, keepData: !error.isForbidden);
      await _runQueuedLoad();
    } catch (error) {
      if (generation != _generation) return;
      _log(
        'load failed in ${stopwatch.elapsedMilliseconds}ms: '
        '$error',
      );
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
      _studentAttendanceEmpty = false;
      _teacherAttendanceEmpty = false;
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
    _studentAttendanceEmpty = false;
    _teacherAttendanceEmpty = false;
  }

  static Future<_AttendanceLookup?> _safeAttendance(
    Future<int?>? future,
  ) async {
    if (future == null) return null;
    try {
      return _AttendanceLookup(count: await future, succeeded: true);
    } catch (_) {
      return const _AttendanceLookup(count: null, succeeded: false);
    }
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
