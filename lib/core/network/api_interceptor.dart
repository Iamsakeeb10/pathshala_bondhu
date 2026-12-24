import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/router/root_navigator_key.dart';
import '../../app/theme/providers/auth_provider.dart';
import '../../features/admin/data/admin_session_store.dart';
import '../../features/admin/providers/admin_dashboard_provider.dart';
import '../../features/admin/providers/admin_session_provider.dart';
import '../../features/attendance/provider/attendance_provider.dart';
import '../../features/books/provider/books_provider.dart';
import '../../features/chat/providers/chat_provider.dart';
import '../../features/chat/providers/conversations_provider.dart';
import '../../features/diary/provider/parent_diary_provider.dart';
import '../../features/diary/provider/teacher_diary_provider.dart';
import '../../features/exams/provider/exam_routine_provider.dart';
import '../../features/fees/provider/fees_provider.dart';
import '../../features/notifications/providers/notification_provider.dart';
import '../../features/parents/provider/parents_provider.dart';
import '../../features/profile/providers/profile_provider.dart';
import '../../features/question_bank/presentation/providers/question_bank_auth_provider.dart';
import '../../features/question_bank/presentation/providers/question_bank_form_provider.dart';
import '../../features/question_bank/presentation/providers/question_bank_list_provider.dart';
import '../../features/results/provider/result_provider.dart';
import '../../features/routines/provider/routine_provider.dart';
import '../../features/routines/provider/teacher_routine_provider.dart';
import '../../features/student_progress/provider/parent_progress_provider.dart';
import '../../features/student_progress/provider/teacher_progress_provider.dart';
import '../../features/students/provider/student_provider.dart';
import '../../features/teacher_attendance/provider/teacher_attendance_provider.dart';
import '../../features/teachers/provider/teachers_provider.dart';
import 'api_endpoints.dart';
import 'log_redactor.dart';
import 'token_storage.dart';

class ApiInterceptor extends Interceptor {
  bool _isHandlingUnauthorized = false;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await TokenStorage.getToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    var language = 'bn';
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('selected_language');
      if (saved == 'en' || saved == 'bn') language = saved!;
    } catch (_) {}
    options.headers['Accept-Language'] = language;

    if (kDebugMode) {
      debugPrint('➡️ [REQUEST] ${options.method} ${options.uri}');
      debugPrint('📦 Headers: ${LogRedactor.redact(options.headers)}');
      if (options.data != null) {
        debugPrint('📤 Body: ${LogRedactor.redact(options.data)}');
      }
    }

    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint(
        '✅ [RESPONSE] ${response.statusCode} ${response.requestOptions.uri}',
      );
      debugPrint('📥 Data: ${LogRedactor.redact(response.data)}');
      _logMoneyEnvelope(response.requestOptions.uri, response.data);
    }
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (kDebugMode) {
      debugPrint(
        '❌ [ERROR] ${err.response?.statusCode} ${err.requestOptions.uri}',
      );
      debugPrint('⚠️ Message: ${err.message}');
      if (err.response?.data != null) {
        debugPrint('📝 Data: ${LogRedactor.redact(err.response?.data)}');
      }
    }

    if (err.response?.statusCode == 401) {
      debugPrint('🔒 Unauthorized! Force logout initiated.');
      await _handleForceLogout();
    } else if (_isPlanRestriction(err)) {
      _refreshAdminAccess();
    }

    super.onError(err, handler);
  }

  /// True when the server rejected an admin request because the school's plan
  /// no longer includes that feature.
  bool _isPlanRestriction(DioException err) {
    if (err.response?.statusCode != 403) return false;
    final path = err.requestOptions.uri.path;
    if (!path.contains('/admin/')) return false;
    if (path.endsWith(ApiEndpoints.adminMe)) return false;

    final data = err.response?.data;
    if (data is! Map) return false;
    final feature = data['feature']?.toString().trim() ?? '';
    if (feature.isNotEmpty) return true;
    final message = data['message']?.toString().toLowerCase() ?? '';
    return message.contains('plan does not include');
  }

  /// Reloads the admin session so navigation follows the current plan.
  /// This does not sign the user out.
  void _refreshAdminAccess() {
    final context = rootNavigatorKey.currentContext;
    if (context == null || !context.mounted) return;

    AdminSessionProvider provider;
    try {
      provider = context.read<AdminSessionProvider>();
    } catch (_) {
      return;
    }
    if (provider.session == null) return;

    provider.refreshSession();
  }

  Future<void> _handleForceLogout() async {
    if (_isHandlingUnauthorized) return;
    _isHandlingUnauthorized = true;

    try {
      await TokenStorage.clearAll();
      await AdminSessionStore.clear();

      final context = rootNavigatorKey.currentContext;
      if (context != null && context.mounted) {
        try {
          await context.read<AuthProvider>().forceLogout();
        } catch (_) {}
        try {
          await context.read<AdminSessionProvider>().clear();
        } catch (_) {}
        try {
          await context.read<AdminDashboardProvider>().reset();
        } catch (_) {}
        _resetFeatureProviders(context);
        if (context.mounted) {
          context.go('/login');
          debugPrint('🔓 Redirected to login screen');
        }
      }
    } finally {
      _isHandlingUnauthorized = false;
    }
  }

  void _resetFeatureProviders(BuildContext context) {
    void reset<T>(void Function(T provider) action) {
      try {
        action(context.read<T>());
      } catch (_) {}
    }

    reset<StudentProvider>((p) => p.clearAll());
    reset<ProfileProvider>((p) => p.clear());
    reset<BooksProvider>((p) => p.clearCache());
    reset<RoutineProvider>((p) => p.clearCache());
    reset<ExamRoutineProvider>((p) => p.clearCache());
    reset<AttendanceProvider>((p) => p.reset());
    reset<FeesProvider>((p) => p.reset());
    reset<ResultProvider>((p) => p.clearResults());
    reset<TeacherAttendanceProvider>((p) => p.reset());
    reset<TeacherRoutineProvider>((p) => p.reset());
    reset<TeacherDiaryProvider>((p) => p.reset());
    reset<ParentDiaryProvider>((p) => p.reset());
    reset<TeachersProvider>((p) => p.reset());
    reset<ParentsProvider>((p) => p.reset());
    reset<NotificationProvider>((p) => p.reset());
    reset<ParentProgressProvider>((p) => p.clear());
    reset<TeacherProgressProvider>((p) => p.clear());
    reset<QuestionBankAuthProvider>((p) => p.reset());
    reset<QuestionBankFormProvider>((p) => p.reset());
    reset<QuestionBankListProvider>((p) => p.reset());
    reset<ConversationsProvider>((p) => p.softReset());
    reset<ChatProvider>((p) => p.softReset());
  }

  /// Short money logs that stay readable when long response bodies are cut.
  static void _logMoneyEnvelope(Uri uri, dynamic raw) {
    final path = uri.path;
    final relevant =
        path.contains('/admin/dashboard') ||
        path.contains('/admin/fees/collected') ||
        path.contains('/admin/monthly-fees') ||
        path.contains('/admin/expenses');
    if (!relevant) return;

    final root = raw is Map
        ? raw.map((key, value) => MapEntry(key.toString(), value))
        : const <String, dynamic>{};
    final data = root['data'];
    final nested = data is Map
        ? data.map((key, value) => MapEntry(key.toString(), value))
        : const <String, dynamic>{};
    final stats = nested['stats'] is Map
        ? (nested['stats'] as Map).map(
            (key, value) => MapEntry(key.toString(), value),
          )
        : const <String, dynamic>{};
    final feeSummary = nested['feeSummary'] is Map
        ? (nested['feeSummary'] as Map).map(
            (key, value) => MapEntry(key.toString(), value),
          )
        : nested['fee_summary'] is Map
        ? (nested['fee_summary'] as Map).map(
            (key, value) => MapEntry(key.toString(), value),
          )
        : const <String, dynamic>{};
    debugPrint(
      '[AdminMoney] envelope path=${uri.path} query=${uri.query} '
      'rootKeys=${root.keys.join(',')} '
      'dataType=${data.runtimeType} '
      'dataKeys=${data is Map
          ? nested.keys.join(',')
          : data is List
          ? 'list:${data.length}'
          : ''} '
      'totals=${_moneyTotals(root)} nestedTotals=${_moneyTotals(nested)} '
      'statsTotals=${_moneyTotals(stats)} '
      'feeSummaryKeys=${feeSummary.keys.join(',')} '
      'feeSummaryTotals=${_moneyTotals(feeSummary)} '
      'rowKeys=${_firstMoneyRowKeys(data is List ? data : nested)}',
    );
  }

  static String _moneyTotals(Map<String, dynamic> map) {
    const keys = [
      'total_collected',
      'totalCollected',
      'total_due',
      'totalDue',
      'total_paid',
      'totalPaid',
      'total_amount',
      'totalAmount',
      'amount_total',
      'monthly_fee_collected',
      'monthlyFeeCollected',
      'admission_fees',
      'admissionFees',
      'other_fees',
      'otherFees',
      'total_income',
      'total_expenses',
    ];
    final parts = <String>[];
    for (final key in keys) {
      final value = map[key];
      if (value is num || value is String) {
        parts.add('$key=$value');
      }
    }
    return parts.isEmpty ? '-' : parts.join(',');
  }

  static String _firstMoneyRowKeys(dynamic rowsOrMap) {
    if (rowsOrMap is List && rowsOrMap.isNotEmpty && rowsOrMap.first is Map) {
      return (rowsOrMap.first as Map).keys
          .map((key) => key.toString())
          .join(',');
    }
    if (rowsOrMap is Map) {
      for (final value in rowsOrMap.values) {
        if (value is List && value.isNotEmpty && value.first is Map) {
          return (value.first as Map).keys
              .map((key) => key.toString())
              .join(',');
        }
        if (value is Map) {
          final nestedRows = value['data'];
          if (nestedRows is List &&
              nestedRows.isNotEmpty &&
              nestedRows.first is Map) {
            return (nestedRows.first as Map).keys
                .map((key) => key.toString())
                .join(',');
          }
        }
      }
    }
    return '';
  }
}
