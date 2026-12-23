import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/router/app_router.dart';
import '../../app/router/root_navigator_key.dart';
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
import '../../shared/localization/app_localizations.dart';
import '../../shared/utils/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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

  /// True while logout is clearing the session and opening the login screen.
  static final ValueNotifier<bool> isLoggingOut = ValueNotifier(false);

  static OverlayEntry? _loader;

  /// Performs a complete logout with all data cleanup.
  ///
  /// Clears:
  /// - Auth token and user data from storage
  /// - All provider states
  /// - Notification cache
  ///
  /// Then navigates to login screen preventing back navigation.
  /// Best-effort server sign out so the current token is revoked.
  static Future<void> _revokeServerToken(
    String path, {
    String? deviceId,
  }) async {
    try {
      final normalizedDeviceId = deviceId?.trim();
      await DioClient().dio.post(
        path,
        data: normalizedDeviceId != null && normalizedDeviceId.isNotEmpty
            ? {'device_id': normalizedDeviceId}
            : null,
      );
    } catch (e) {
      debugPrint('⚠️ Server logout failed for $path: $e');
    }
  }

  static Future<void> logout(BuildContext context) async {
    if (isLoggingOut.value) return;
    isLoggingOut.value = true;
    _showLoader(context);

    // Clearing the admin session rebuilds the admin shell and disposes the
    // profile screen that started logout. Keep the providers and router from
    // before that rebuild so cleanup and navigation can still finish.
    final providerContext = _providerContext(context);
    final router = _routerOf(context);
    final auth = _read<AuthProvider>(providerContext);
    final adminSession = _read<AdminSessionProvider>(providerContext);
    final providers = _ProviderSnapshot.capture(providerContext);

    try {
      final role = await TokenStorage.getUserRole();
      final cachedAdmin = await AdminSessionStore.read();
      if ((auth?.isAdmin ?? false) ||
          (adminSession?.hasSession ?? false) ||
          role == UserRole.admin ||
          (role == null && cachedAdmin != null)) {
        if (adminSession != null) {
          await adminSession.signOut();
        } else {
          await _revokeServerToken(ApiEndpoints.adminLogout);
        }
      } else if ((auth?.isTeacher ?? false) || role == UserRole.teacher) {
        final deviceId = await TokenStorage.getFcmToken();
        await _revokeServerToken(
          ApiEndpoints.teacherLogout,
          deviceId: deviceId,
        );
      } else if ((auth?.isParent ?? false) || role == UserRole.parent) {
        final deviceId = await TokenStorage.getFcmToken();
        await _revokeServerToken(ApiEndpoints.parentLogout, deviceId: deviceId);
      }

      // 1. Clear all persistent storage (including chat caches)
      await TokenStorage.clearAll();
      await UserStorage.clearUserData();
      await _clearChatCaches();

      // 2. Reset all feature providers
      await _resetAllProviders(providers, adminSession);

      // 3. Reset auth provider state
      await auth?.logout();

      // 4. Navigate to login with stack replacement (prevents back navigation)
      _goToLogin(router);

      debugPrint('✅ Logout completed successfully');
    } catch (e) {
      debugPrint('❌ Error during logout: $e');
      // Even if something fails, try to navigate to login
      _goToLogin(router);
    } finally {
      // Keep the loader up until the login route has had a frame to build.
      WidgetsBinding.instance.scheduleFrame();
      await WidgetsBinding.instance.endOfFrame;
      _hideLoader();
      isLoggingOut.value = false;
    }
  }

  static void _showLoader(BuildContext context) {
    final overlay =
        rootNavigatorKey.currentState?.overlay ??
        (context.mounted ? Overlay.maybeOf(context, rootOverlay: true) : null);
    if (overlay == null || _loader != null) return;

    final message =
        (context.mounted
            ? AppLocalizations.of(context)?.translate('logging_out')
            : null) ??
        'Logging out...';
    final entry = OverlayEntry(
      builder: (context) => _LogoutLoader(message: message),
    );
    _loader = entry;
    overlay.insert(entry);
  }

  static void _hideLoader() {
    final entry = _loader;
    _loader = null;
    if (entry != null && entry.mounted) {
      entry.remove();
    }
  }

  /// Returns a context that can still read app providers after the caller
  /// is disposed. The root navigator stays mounted across route changes.
  static BuildContext? _providerContext(BuildContext context) {
    final root = rootNavigatorKey.currentContext;
    if (root != null && root.mounted) return root;
    if (context.mounted) return context;
    return null;
  }

  static GoRouter? _routerOf(BuildContext context) {
    if (context.mounted) {
      try {
        return GoRouter.of(context);
      } catch (_) {}
    }
    final root = rootNavigatorKey.currentContext;
    if (root != null && root.mounted) {
      try {
        return GoRouter.of(root);
      } catch (_) {}
    }
    return null;
  }

  static void _goToLogin(GoRouter? router) {
    // Use go() instead of push() to replace the entire navigation stack.
    (router ?? AppRouter.router).go(AppRouter.login);
  }

  static T? _read<T>(BuildContext? context) {
    if (context == null || !context.mounted) return null;
    try {
      return context.read<T>();
    } catch (_) {
      return null;
    }
  }

  /// Resets all feature providers to their initial state.
  ///
  /// This prevents data leakage between different users.
  static Future<void> _resetAllProviders(
    _ProviderSnapshot providers,
    AdminSessionProvider? adminSession,
  ) async {
    try {
      // Student data (parent-specific)
      await providers.students?.clearAll();

      // Notification data
      providers.notifications?.reset();

      await (adminSession ?? providers.adminSession)?.clear();

      try {
        await providers.adminDashboard?.reset();
      } catch (_) {}

      // Books data - uses clearCache()
      providers.books?.clearCache();

      // Routine data - uses clearCache()
      providers.routines?.clearCache();

      // Exam routine data - uses clearCache()
      providers.examRoutines?.clearCache();

      // Attendance data
      providers.attendance?.reset();

      // Fees data
      providers.fees?.reset();

      // Teacher attendance data
      providers.teacherAttendance?.reset();

      // Teacher routine data
      providers.teacherRoutines?.reset();

      // Diary data
      providers.teacherDiary?.reset();
      providers.parentDiary?.reset();

      // Teachers & Parents listing data
      providers.teachers?.reset();
      providers.parents?.reset();

      // Profile data
      providers.profile?.clear();

      // Results data
      providers.results?.clearResults();

      // Chat conversations data - clear all conversation history
      providers.conversations?.softReset();

      // Chat messages data - clear all messages and disconnect
      providers.chat?.softReset();

      // Progress data
      providers.parentProgress?.clear();
      providers.teacherProgress?.clear();

      // Question bank data
      providers.questionBankAuth?.reset();
      providers.questionBankForm?.reset();
      providers.questionBankList?.reset();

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

class _LogoutLoader extends StatelessWidget {
  final String message;

  const _LogoutLoader({required this.message});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const ModalBarrier(dismissible: false, color: Color(0x73000000)),
        Center(
          child: Material(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(16.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 24.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: AppColors.borderOf(context)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 28.w,
                    height: 28.w,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.primary,
                    ),
                  ),
                  SizedBox(height: 14.h),
                  Text(
                    message,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.inkOf(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Provider instances captured before logout awaits, so reset can finish
/// after the screen that started logout has been disposed.
class _ProviderSnapshot {
  final StudentProvider? students;
  final NotificationProvider? notifications;
  final AdminSessionProvider? adminSession;
  final AdminDashboardProvider? adminDashboard;
  final BooksProvider? books;
  final RoutineProvider? routines;
  final ExamRoutineProvider? examRoutines;
  final AttendanceProvider? attendance;
  final FeesProvider? fees;
  final TeacherAttendanceProvider? teacherAttendance;
  final TeacherRoutineProvider? teacherRoutines;
  final TeacherDiaryProvider? teacherDiary;
  final ParentDiaryProvider? parentDiary;
  final TeachersProvider? teachers;
  final ParentsProvider? parents;
  final ProfileProvider? profile;
  final ResultProvider? results;
  final ConversationsProvider? conversations;
  final ChatProvider? chat;
  final ParentProgressProvider? parentProgress;
  final TeacherProgressProvider? teacherProgress;
  final QuestionBankAuthProvider? questionBankAuth;
  final QuestionBankFormProvider? questionBankForm;
  final QuestionBankListProvider? questionBankList;

  const _ProviderSnapshot({
    this.students,
    this.notifications,
    this.adminSession,
    this.adminDashboard,
    this.books,
    this.routines,
    this.examRoutines,
    this.attendance,
    this.fees,
    this.teacherAttendance,
    this.teacherRoutines,
    this.teacherDiary,
    this.parentDiary,
    this.teachers,
    this.parents,
    this.profile,
    this.results,
    this.conversations,
    this.chat,
    this.parentProgress,
    this.teacherProgress,
    this.questionBankAuth,
    this.questionBankForm,
    this.questionBankList,
  });

  factory _ProviderSnapshot.capture(BuildContext? context) {
    return _ProviderSnapshot(
      students: LogoutService._read<StudentProvider>(context),
      notifications: LogoutService._read<NotificationProvider>(context),
      adminSession: LogoutService._read<AdminSessionProvider>(context),
      adminDashboard: LogoutService._read<AdminDashboardProvider>(context),
      books: LogoutService._read<BooksProvider>(context),
      routines: LogoutService._read<RoutineProvider>(context),
      examRoutines: LogoutService._read<ExamRoutineProvider>(context),
      attendance: LogoutService._read<AttendanceProvider>(context),
      fees: LogoutService._read<FeesProvider>(context),
      teacherAttendance: LogoutService._read<TeacherAttendanceProvider>(
        context,
      ),
      teacherRoutines: LogoutService._read<TeacherRoutineProvider>(context),
      teacherDiary: LogoutService._read<TeacherDiaryProvider>(context),
      parentDiary: LogoutService._read<ParentDiaryProvider>(context),
      teachers: LogoutService._read<TeachersProvider>(context),
      parents: LogoutService._read<ParentsProvider>(context),
      profile: LogoutService._read<ProfileProvider>(context),
      results: LogoutService._read<ResultProvider>(context),
      conversations: LogoutService._read<ConversationsProvider>(context),
      chat: LogoutService._read<ChatProvider>(context),
      parentProgress: LogoutService._read<ParentProgressProvider>(context),
      teacherProgress: LogoutService._read<TeacherProgressProvider>(context),
      questionBankAuth: LogoutService._read<QuestionBankAuthProvider>(context),
      questionBankForm: LogoutService._read<QuestionBankFormProvider>(context),
      questionBankList: LogoutService._read<QuestionBankListProvider>(context),
    );
  }
}
