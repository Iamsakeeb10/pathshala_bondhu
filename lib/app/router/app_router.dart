import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/token_storage.dart';
import '../../shared/localization/app_localizations.dart';
import '../../shared/widgets/custom_appbar.dart';
import '../../shared/widgets/error_state.dart';
import '../../features/admin/presentation/screens/admin_shell_screen.dart';
import '../../features/attendance/ui/attendance_screen.dart';
import '../../features/auth/presentation/pages/login_screen.dart';
import '../../features/auth/presentation/pages/onboarding_screen.dart';
import '../../features/auth/presentation/pages/splash_screen.dart';
import '../../features/books/ui/books_screen.dart';
import '../../core/constants/app_features.dart';
import '../../features/chat/screens/chat_background_selection_screen.dart';
import '../../features/chat/screens/conversations_screen.dart';
import '../../features/dashboard/presentation/pages/dashboard_screen.dart';
import '../../features/diary/data/models/teacher_diary_model.dart';
import '../../features/diary/presentation/screens/create_diary_screen.dart';
import '../../features/diary/presentation/screens/parent_diary_screen.dart';
import '../../features/diary/presentation/screens/teacher_diary_details_screen.dart';
import '../../features/diary/presentation/screens/teacher_diary_list_screen.dart';
import '../../features/exams/ui/exam_routine_screen.dart';
import '../../features/fees/ui/fees_screen.dart';
import '../../features/leave/presentation/leave_requests_screen.dart';
import '../../features/notifications/screens/notification_screen.dart';
import '../../features/parents/ui/parents_screen.dart';
import '../../features/teachers/ui/teachers_screen.dart';
import '../../features/profile/presentation/pages/change_password_screen.dart';
import '../../features/profile/presentation/pages/contact_us_screen.dart';
import '../../features/profile/presentation/pages/edit_profile_screen.dart';
import '../../features/profile/presentation/pages/notification_settings_screen.dart';
import '../../features/profile/presentation/pages/privacy_policy_screen.dart';
import '../../features/profile/presentation/pages/profile_details_screen.dart';
import '../../features/profile/presentation/pages/settings_screen.dart';
import '../../features/profile/presentation/pages/terms_conditions_screen.dart';
// Question Bank imports
import '../../features/question_bank/data/models/question_model.dart';
import '../../features/question_bank/presentation/screens/question_bank_list_screen.dart';
import '../../features/question_bank/presentation/screens/question_detail_screen.dart';
import '../../features/question_bank/presentation/screens/question_form_screen.dart';
import '../../features/results/ui/result_screen.dart';
import '../../features/student_progress/ui/parent_progress_screen.dart';
import '../../features/student_progress/ui/teacher_progress_screen.dart';
import '../../features/routines/presentation/screens/teacher_routine_screen.dart';
import '../../features/routines/ui/class_routine_screen.dart';
// Import new teacher attendance management screens
import '../../features/teacher_attendance/screens/mark_attendance_screen.dart';
import '../../features/teacher_attendance/screens/teacher_qr_screen.dart';
import '../../features/teacher_attendance/screens/teacher_attendance_list_screen.dart';
import '../../features/teacher_attendance/ui/teacher_attendance_screen.dart';
import 'root_navigator_key.dart';
import 'route_guard.dart';

/// Centralized routing configuration using GoRouter
/// Handles all navigation throughout the app
class AppRouter {
  // Route names as constants for type-safe navigation
  static const String splash = RouteGuard.splash;
  static const String onboarding = RouteGuard.onboarding;
  static const String login = RouteGuard.login;
  static const String dashboard = RouteGuard.dashboard;
  static const String admin = RouteGuard.admin;
  static const String settings = '/settings';

  // Private constructor
  AppRouter._();

  /// GoRouter configuration
  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    debugLogDiagnostics: kDebugMode,
    initialLocation: splash,
    routes: [
      // Splash Screen
      GoRoute(
        path: splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // Onboarding Screen
      GoRoute(
        path: onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),

      // Login Screen
      GoRoute(
        path: login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),

      // Dashboard Screen
      GoRoute(
        path: dashboard,
        name: 'dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),

      // Admin Shell
      GoRoute(
        path: admin,
        name: 'admin',
        builder: (context, state) => const AdminShellScreen(),
      ),

      // Settings Screen
      GoRoute(
        path: settings,
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'contact-us',
            name: 'contact-us',
            builder: (context, state) => const ContactUsScreen(),
          ),
          GoRoute(
            path: 'privacy-policy',
            name: 'privacy-policy',
            builder: (context, state) => const PrivacyPolicyScreen(),
          ),
          GoRoute(
            path: 'terms-conditions',
            name: 'terms-conditions',
            builder: (context, state) => const TermsConditionsScreen(),
          ),
        ],
      ),

      // Notification Settings Screen
      GoRoute(
        path: '/notification-settings',
        name: 'notification-settings',
        builder: (context, state) => const NotificationSettingsScreen(),
      ),

      // Profile Detail Routes (Nested under Dashboard -> Profile)
      // Since ProfileScreen is handled inside DashboardScreen tab 4, we don't need a top level route for /profile unless we want deep linking.
      // But we need routes for sub-pages pushed from ProfileScreen.
      GoRoute(
        path: '/profile/details',
        name: 'profile-details',
        builder: (context, state) => const ProfileDetailsScreen(),
        routes: [
          GoRoute(
            path: 'edit',
            name: 'edit-profile',
            builder: (context, state) => const EditProfileScreen(),
          ),
          GoRoute(
            path: 'change-password',
            name: 'change-password',
            builder: (context, state) => const ChangePasswordScreen(),
          ),
        ],
      ),

      // Books Screen
      GoRoute(
        path: '/books',
        name: 'books',
        builder: (context, state) => const BooksScreen(),
      ),

      // Class Routine Screen
      GoRoute(
        path: '/routines',
        name: 'routines',
        builder: (context, state) => const ClassRoutineScreen(),
      ),

      // Exam Routine Screen
      GoRoute(
        path: '/exam-routines',
        name: 'exam-routines',
        builder: (context, state) => const ExamRoutineScreen(),
      ),

      // Attendance Screen
      GoRoute(
        path: '/attendance',
        name: 'attendance',
        builder: (context, state) => const AttendanceScreen(),
      ),

      // Fees Screen
      GoRoute(
        path: '/fees',
        name: 'fees',
        builder: (context, state) => const FeesScreen(),
      ),

      // Results Screen
      GoRoute(
        path: '/results',
        name: 'results',
        builder: (context, state) => const ResultScreen(),
      ),

      // Teacher Attendance Screen
      GoRoute(
        path: '/teacher-attendance',
        name: 'teacher-attendance',
        builder: (context, state) {
          final classId = int.tryParse(
            state.uri.queryParameters['classId'] ?? '',
          );
          final sessionId = int.tryParse(
            state.uri.queryParameters['sessionId'] ?? '',
          );
          final className = state.uri.queryParameters['className'] ?? '';
          final sessionName = state.uri.queryParameters['sessionName'] ?? '';

          if (classId == null ||
              sessionId == null ||
              className.isEmpty ||
              sessionName.isEmpty) {
            return Scaffold(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              body: Column(
                children: [
                  CustomAppBar(
                    title:
                        AppLocalizations.of(
                          context,
                        )?.translate('class_attendance') ??
                        'Attendance',
                  ),
                  Expanded(
                    child: ErrorState(
                      message:
                          AppLocalizations.of(
                            context,
                          )?.translate('invalid_route') ??
                          'This page could not be opened',
                    ),
                  ),
                ],
              ),
            );
          }

          return TeacherAttendanceScreen(
            classId: classId,
            sessionId: sessionId,
            className: className,
            sessionName: sessionName,
          );
        },
      ),

      // Teacher Routines
      GoRoute(
        path: '/teacher/routines',
        name: 'teacher-routines',
        builder: (context, state) => const TeacherRoutineScreen(),
      ),

      // Teacher QR attendance
      GoRoute(
        path: '/teacher/smart-attendance',
        name: 'teacher-smart-attendance',
        builder: (context, state) => const TeacherQrScreen(),
      ),

      // Teacher leave
      GoRoute(
        path: '/teacher/leaves',
        name: 'teacher-leaves',
        builder: (context, state) =>
            const LeaveRequestsScreen(scope: LeaveScope.teacher),
      ),

      // Parent leave for a child
      GoRoute(
        path: '/parent/leaves',
        name: 'parent-leaves',
        builder: (context, state) =>
            const LeaveRequestsScreen(scope: LeaveScope.child),
      ),

      GoRoute(
        path: '/parent/progress',
        name: 'parent-progress',
        builder: (context, state) => const ParentProgressScreen(),
      ),

      GoRoute(
        path: '/teacher/progress',
        name: 'teacher-progress',
        builder: (context, state) {
          final classId = int.tryParse(
            state.uri.queryParameters['classId'] ?? '',
          );
          return TeacherProgressScreen(
            classId: classId,
            className: state.uri.queryParameters['className'],
          );
        },
      ),

      // Teacher Diaries
      GoRoute(
        path: '/teacher/diaries',
        name: 'teacher-diaries',
        builder: (context, state) => const TeacherDiaryListScreen(),
        routes: [
          GoRoute(
            path: 'create',
            name: 'create-diary',
            builder: (context, state) => const CreateDiaryScreen(),
          ),
          GoRoute(
            path: ':id',
            name: 'teacher-diary-details',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '');
              if (id == null) {
                return Scaffold(
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  body: Column(
                    children: [
                      CustomAppBar(
                        title:
                            AppLocalizations.of(
                              context,
                            )?.translate('diary_details') ??
                            'Diary',
                      ),
                      Expanded(
                        child: ErrorState(
                          message:
                              AppLocalizations.of(
                                context,
                              )?.translate('invalid_route') ??
                              'This page could not be opened',
                        ),
                      ),
                    ],
                  ),
                );
              }
              return TeacherDiaryDetailsScreen(diaryId: id);
            },
          ),
          GoRoute(
            path: 'edit/:id',
            name: 'edit-diary',
            builder: (context, state) {
              // We can pass the diary object via extra if available, or just fetch by ID in screen (not implemented in create screen yet, but we'll rely on extra or refetch if we update create screen to support fetch)
              // For now, CreateDiaryScreen expects `diary` object or nothing.
              // If we only have ID, we might need a wrapper or update CreateDiaryScreen to fetch by ID.
              // But usually we go List -> Details -> Edit, so we have the object.
              // Or List -> Edit directly.
              final diary = state.extra is TeacherDiary
                  ? state.extra as TeacherDiary
                  : null;
              final diaryId = int.tryParse(state.pathParameters['id'] ?? '');
              return CreateDiaryScreen(diary: diary, diaryId: diaryId);
            },
          ),
        ],
      ),

      GoRoute(
        path: '/parent/diaries',
        name: 'parent-diaries',
        builder: (context, state) {
          final studentId = state.uri.queryParameters['studentId'] ?? '';
          return ParentDiaryScreen(studentId: studentId);
        },
      ),

      // Notifications Screen
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const NotificationScreen(),
      ),

      GoRoute(
        path: '/teachers',
        name: 'teachers',
        builder: (context, state) => const TeachersScreen(),
      ),

      GoRoute(
        path: '/parents',
        name: 'parents',
        builder: (context, state) => const ParentsScreen(),
      ),

      // Chat Conversations Screen
      GoRoute(
        path: '/conversations',
        name: 'conversations',
        builder: (context, state) => const ConversationsScreen(),
      ),

      // Chat Background Selection Screen
      GoRoute(
        path: '/chat-background',
        name: 'chat-background',
        builder: (context, state) => const ChatBackgroundSelectionScreen(),
      ),

      // Teacher Attendance Management Routes
      GoRoute(
        path: '/teacher-attendance-management',
        name: 'teacher-attendance-management',
        builder: (context, state) => const TeacherAttendanceListScreen(),
      ),

      GoRoute(
        path: '/teacher-attendance/mark',
        name: 'mark-teacher-attendance',
        builder: (context, state) {
          // Parse query parameters for primitive types
          final attendanceIdStr = state.uri.queryParameters['attendanceId'];
          final dateStr = state.uri.queryParameters['date'];

          // Parse date from ISO string or use current date
          DateTime date = DateTime.now();
          if (dateStr != null && dateStr.isNotEmpty) {
            try {
              date = DateTime.parse(dateStr);
            } catch (e) {
              // If parsing fails, use current date
              date = DateTime.now();
            }
          }

          // Parse attendance ID if provided
          int? attendanceId;
          if (attendanceIdStr != null && attendanceIdStr.isNotEmpty) {
            attendanceId = int.tryParse(attendanceIdStr);
          }

          return MarkAttendanceScreen(attendanceId: attendanceId, date: date);
        },
      ),

      // Question Bank Routes
      GoRoute(
        path: '/question-bank',
        name: 'question-bank',
        builder: (context, state) => const QuestionBankListScreen(),
        routes: [
          GoRoute(
            path: 'create',
            name: 'create-question',
            builder: (context, state) {
              // Support duplicate via extra
              final extra = state.extra as Map<String, dynamic>?;
              final duplicateQuestion = extra?['duplicate'] as Question?;
              return QuestionFormScreen(duplicateFrom: duplicateQuestion);
            },
          ),
          GoRoute(
            path: 'edit/:id',
            name: 'edit-question',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              final question = state.extra as Question?;
              return QuestionFormScreen(
                questionId: id,
                existingQuestion: question,
              );
            },
          ),
          GoRoute(
            path: 'detail/:id',
            name: 'question-details',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return QuestionDetailScreen(questionId: id);
            },
          ),
        ],
      ),
    ],

    // Parent Diaries

    // Redirect logic for authentication
    redirect: (context, state) {
      final hasToken = TokenStorage.hasTokenSync;
      final role = hasToken ? TokenStorage.userRoleSync : null;
      final location = state.matchedLocation;

      if (!AppFeatures.chatEnabled &&
          (location.startsWith('/conversations') ||
              location.startsWith('/chat'))) {
        return hasToken ? RouteGuard.homeForRole(role) : RouteGuard.login;
      }

      return RouteGuard.redirect(
        hasToken: hasToken,
        role: role,
        location: location,
      );
    },

    // Error page
    errorBuilder: (context, state) => Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)?.translate('page_not_found') ??
                  'Page not found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              state.uri.toString(),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 200,
              child: ElevatedButton(
                onPressed: () => context.go(splash),
                child: Text(
                  AppLocalizations.of(context)?.translate('go_home') ??
                      'Go Home',
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
