import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/router/app_router.dart';
import '../../app/theme/providers/auth_provider.dart';
import '../../features/admin/providers/admin_dashboard_provider.dart';
import '../../features/admin/providers/admin_session_provider.dart';
import '../../features/admin/data/admin_session_store.dart';
import '../../app/constants/user_role.dart';
import '../../features/attendance/provider/attendance_provider.dart';
import '../../features/books/provider/books_provider.dart';
import '../../features/chat/providers/chat_provider.dart';
import '../../features/chat/providers/conversations_provider.dart';
import '../../features/chat/services/user_lookup_service.dart';
import '../../features/diary/provider/parent_diary_provider.dart';
import '../../features/diary/provider/teacher_diary_provider.dart';
import '../../features/exams/provider/exam_routine_provider.dart';
import '../../features/fees/provider/fees_provider.dart';
import '../../features/notifications/providers/notification_provider.dart';
import '../../features/parents/provider/parents_provider.dart';
import '../../features/profile/providers/profile_provider.dart';
import '../../features/results/provider/result_provider.dart';
import '../../features/routines/provider/routine_provider.dart';
import '../../features/routines/provider/teacher_routine_provider.dart';
import '../../features/students/provider/student_provider.dart';
import '../../features/teacher_attendance/provider/teacher_attendance_provider.dart';
import '../../features/teachers/provider/teachers_provider.dart';
import '../network/api_endpoints.dart';
import '../network/dio_client.dart';
import '../network/token_storage.dart';
import '../network/user_storage.dart';

/// Centralized logout service for handling complete user session cleanup.
///
/// This service ensures all local data is cleared and all providers are reset
/// to their initial state when a user logs out. It also handles navigation
/// to the login screen with back-prevention.
class LogoutService {
  LogoutService._();

  /// Performs a complete logout with all data cleanup.
  ///
  /// Clears:
  /// - Auth token and user data from storage
  /// - All provider states
  /// - Notification cache
  ///
  /// Then navigates to login screen preventing back navigation.
  /// Best-effort server sign out so the current token is revoked.
  static Future<void> _revokeServerToken(String path) async {
    try {
      await DioClient().dio.post(path);
    } catch (e) {
      debugPrint('⚠️ Server logout failed for $path: $e');
    }
  }

  static Future<void> logout(BuildContext context) async {
    try {
      if (context.mounted) {
        final auth = context.read<AuthProvider>();
        final role = await TokenStorage.getUserRole();
        final cachedAdmin = await AdminSessionStore.read();
        final adminSession = context.read<AdminSessionProvider>();
        if (auth.isAdmin ||
            adminSession.hasSession ||
            role == UserRole.admin ||
            (role == null && cachedAdmin != null)) {
          await adminSession.signOut();
        } else if (auth.isTeacher || role == UserRole.teacher) {
          await _revokeServerToken(ApiEndpoints.teacherLogout);
        } else if (auth.isParent || role == UserRole.parent) {
          await _revokeServerToken(ApiEndpoints.parentLogout);
        }
      }

      // 1. Clear all persistent storage (including chat caches)
      await TokenStorage.clearAll();
      await UserStorage.clearUserData();
      await _clearChatCaches();

      // 2. Reset all feature providers
      if (context.mounted) {
        await _resetAllProviders(context);
      }

      // 3. Reset auth provider state
      if (context.mounted) {
        await context.read<AuthProvider>().logout();
      }

      // 4. Navigate to login with stack replacement (prevents back navigation)
      if (context.mounted) {
        // Use go() instead of push() to replace the entire navigation stack
        GoRouter.of(context).go(AppRouter.login);
      }

      debugPrint('✅ Logout completed successfully');
    } catch (e) {
      debugPrint('❌ Error during logout: $e');
      // Even if something fails, try to navigate to login
      if (context.mounted) {
        GoRouter.of(context).go(AppRouter.login);
      }
    }
  }

  /// Resets all feature providers to their initial state.
  ///
  /// This prevents data leakage between different users.
  static Future<void> _resetAllProviders(BuildContext context) async {
    try {
      // Student data (parent-specific)
      await context.read<StudentProvider>().clearAll();

      // Notification data
      context.read<NotificationProvider>().reset();

      await context.read<AdminSessionProvider>().clear();

      try {
        await context.read<AdminDashboardProvider>().reset();
      } catch (_) {}

      // Books data - uses clearCache()
      context.read<BooksProvider>().clearCache();

      // Routine data - uses clearCache()
      context.read<RoutineProvider>().clearCache();

      // Exam routine data - uses clearCache()
      context.read<ExamRoutineProvider>().clearCache();

      // Attendance data
      context.read<AttendanceProvider>().reset();

      // Fees data
      context.read<FeesProvider>().reset();

      // Teacher attendance data
      context.read<TeacherAttendanceProvider>().reset();

      // Teacher routine data
      context.read<TeacherRoutineProvider>().reset();

      // Diary data
      context.read<TeacherDiaryProvider>().reset();
      context.read<ParentDiaryProvider>().reset();

      // Teachers & Parents listing data
      context.read<TeachersProvider>().reset();
      context.read<ParentsProvider>().reset();

      // Profile data
      context.read<ProfileProvider>().clear();

      // Results data
      context.read<ResultProvider>().clearResults();

      // Chat conversations data - clear all conversation history
      context.read<ConversationsProvider>().softReset();

      // Chat messages data - clear all messages and disconnect
      context.read<ChatProvider>().softReset();

      // Clear user lookup cache to prevent showing old user data
      await UserLookupService().clearCache();

      debugPrint('✅ All providers reset successfully');
    } catch (e) {
      debugPrint('⚠️ Error resetting some providers: $e');
      // Continue even if some providers fail to reset
    }
  }

  /// Clears all chat-related cached data from SharedPreferences.
  ///
  /// This includes:
  /// - Cached chat messages (chat_messages_*)
  /// - Cached user information (user_cache_*)
  static Future<void> _clearChatCaches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();

      // Remove all chat-related cache keys
      final chatKeys = keys.where(
        (key) =>
            key.startsWith('chat_messages_') || key.startsWith('user_cache_'),
      );

      for (final key in chatKeys) {
        await prefs.remove(key);
      }

      debugPrint('✅ Cleared ${chatKeys.length} chat cache entries');
    } catch (e) {
      debugPrint('⚠️ Error clearing chat caches: $e');
      // Continue even if cache clearing fails
    }
  }
}
