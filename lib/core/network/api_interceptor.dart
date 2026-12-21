import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/router/root_navigator_key.dart';
import '../../app/theme/providers/auth_provider.dart';
import '../../features/admin/data/admin_session_store.dart';
import '../../features/admin/providers/admin_dashboard_provider.dart';
import '../../features/admin/providers/admin_session_provider.dart';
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
    }

    super.onError(err, handler);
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
        if (context.mounted) {
          context.go('/login');
          debugPrint('🔓 Redirected to login screen');
        }
      }
    } finally {
      _isHandlingUnauthorized = false;
    }
  }
}
