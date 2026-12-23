import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timeago/timeago.dart' as timeago;

import 'app/providers/language_provider.dart';
import 'app/router/app_router.dart';
import 'app/router/root_navigator_key.dart';
import 'app/theme/app_theme.dart';
import 'app/theme/providers/auth_provider.dart';
import 'app/theme/providers/header_theme_provider.dart';
import 'app/theme/providers/theme_provider.dart';
// 🔹 Network connectivity imports
import 'core/network/token_storage.dart';
// 🔹 Notification permission provider
import 'core/providers/notification_permission_provider.dart';
import 'core/services/connectivity_service.dart';
import 'core/services/notification_service.dart';
import 'core/widgets/no_internet_overlay.dart';
// 🔹 Feature providers
import 'features/admin/data/services/admin_dashboard_class_service.dart';
import 'features/admin/providers/admin_dashboard_provider.dart';
import 'features/admin/providers/admin_session_provider.dart';
import 'features/attendance/provider/attendance_provider.dart';
import 'features/books/provider/books_provider.dart';
import 'features/chat/providers/chat_background_provider.dart';
// 🔹 Chat feature providers
import 'features/chat/providers/chat_provider.dart';
import 'features/chat/providers/conversations_provider.dart';
import 'features/diary/provider/parent_diary_provider.dart';
import 'features/diary/provider/teacher_diary_provider.dart';
import 'features/exams/provider/exam_routine_provider.dart';
import 'features/fees/provider/fees_provider.dart';
import 'features/notifications/providers/notification_provider.dart';
import 'features/parents/provider/parents_provider.dart';
import 'features/profile/providers/profile_provider.dart';
// Question Bank providers
import 'features/question_bank/presentation/providers/question_bank_auth_provider.dart';
import 'features/question_bank/presentation/providers/question_bank_form_provider.dart';
import 'features/question_bank/presentation/providers/question_bank_list_provider.dart';
import 'features/results/provider/result_provider.dart';
import 'features/student_progress/provider/parent_progress_provider.dart';
import 'features/student_progress/provider/teacher_progress_provider.dart';
import 'features/routines/provider/routine_provider.dart';
import 'features/routines/provider/teacher_routine_provider.dart';
import 'features/students/provider/student_provider.dart';
import 'features/teacher_attendance/provider/teacher_attendance_provider.dart';
// Import new teacher attendance list provider
import 'features/teacher_attendance/providers/teacher_attendance_list_provider.dart';
import 'features/teachers/provider/teachers_provider.dart';
import 'firebase_options.dart';
import 'shared/localization/app_localizations.dart';

/// Release builds: silence print() so no logs/PII are written to logcat.
void main() {
  runZoned(
    () => _appMain(),
    zoneSpecification: ZoneSpecification(
      print: (self, parent, zone, line) {
        if (kDebugMode) parent.print(zone, line);
      },
    ),
  );
}

Future<void> _appMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  timeago.setLocaleMessages('bn', timeago.BnMessages());

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final prefs = await SharedPreferences.getInstance();
  await TokenStorage.preload();

  await ConnectivityService().init();

  // Initialize NotificationService
  await NotificationService.init(
    onNotificationTap: (payload) async {
      print('🔔 [Notification Tap Detected]');
      print('📦 Payload: ${payload.toJson()}');
      print('➡️ Route: ${payload.route}');

      // Determine target route from the payload route, or the notification type.
      final role = await TokenStorage.getUserRole();
      final targetRoute = NotificationService.resolveRoute(payload, role: role);

      // Use addPostFrameCallback to ensure router is ready
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final context = rootNavigatorKey.currentContext;
        if (context != null && context.mounted) {
          GoRouter.of(context).push(targetRoute);
        }
      });

      // Refresh notification count
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final context = rootNavigatorKey.currentContext;
        if (context != null) {
          context.read<NotificationProvider>().fetchUnreadCount();

          // ✅ Sync conversations for new_message notifications
          final notifType = payload.data?['type'] as String?;
          if (notifType == 'new_message') {
            try {
              final conversationsProvider = context
                  .read<ConversationsProvider>();
              TokenStorage.getUserId().then((userIdStr) {
                final userId = userIdStr != null
                    ? int.tryParse(userIdStr)
                    : null;
                if (userId != null) {
                  print(
                    '💬 Syncing conversations for new message (Notification Tap)...',
                  );
                  conversationsProvider.fetchConversations(userId);
                }
              });
            } catch (e) {
              print('⚠️ Error syncing conversations on notification tap: $e');
            }
          }
        }
      });
    },
  );

  // Initialize theme and language providers with saved preferences
  final themeProvider = ThemeProvider();
  final headerThemeProvider = HeaderThemeProvider();
  final languageProvider = LanguageProvider();
  final notificationPermissionProvider = NotificationPermissionProvider();

  // Load saved preferences
  await themeProvider.initialize();
  await headerThemeProvider.initialize();
  await languageProvider.initialize();
  await notificationPermissionProvider.initialize(prefs);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: AuthProvider(prefs)),
        // Token refreshes are handled centrally in NotificationService so they
        // can be cached locally and dispatched by role.
        ChangeNotifierProvider(
          create: (_) => AdminSessionProvider(listenForTokenRefresh: false),
        ),
        ChangeNotifierProvider(
          create: (_) {
            final classService = AdminDashboardClassService();
            return AdminDashboardProvider(
              classLoader: classService.getClassSummaries,
            );
          },
        ),
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: headerThemeProvider),
        ChangeNotifierProvider.value(value: languageProvider),
        ChangeNotifierProvider.value(value: notificationPermissionProvider),
        ChangeNotifierProvider(create: (_) => StudentProvider()),
        ChangeNotifierProvider(create: (_) => BooksProvider()),
        ChangeNotifierProvider(create: (_) => RoutineProvider()),
        ChangeNotifierProvider(create: (_) => ExamRoutineProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
        ChangeNotifierProvider(create: (_) => FeesProvider()),
        ChangeNotifierProvider(create: (_) => ResultProvider()),
        ChangeNotifierProvider(create: (_) => ParentProgressProvider()),
        ChangeNotifierProvider(create: (_) => TeacherProgressProvider()),
        ChangeNotifierProvider(create: (_) => TeacherAttendanceProvider()),
        ChangeNotifierProvider(create: (_) => TeacherAttendanceListProvider()),
        ChangeNotifierProvider(create: (_) => TeacherRoutineProvider()),
        ChangeNotifierProvider(create: (_) => TeacherDiaryProvider()),
        ChangeNotifierProvider(create: (_) => ParentDiaryProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        // Teachers & Parents listing providers
        ChangeNotifierProvider(create: (_) => TeachersProvider()),
        ChangeNotifierProvider(create: (_) => ParentsProvider()),
        // 🔹 Chat feature providers
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => ConversationsProvider()),
        ChangeNotifierProvider(create: (_) => ChatBackgroundProvider()),
        // 🔹 Question Bank feature providers
        ChangeNotifierProvider(create: (_) => QuestionBankAuthProvider()),
        ChangeNotifierProvider(create: (_) => QuestionBankListProvider()),
        ChangeNotifierProvider(create: (_) => QuestionBankFormProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        final themeProvider = context.watch<ThemeProvider>();
        final languageProvider = context.watch<LanguageProvider>();

        return MaterialApp.router(
          title: 'Pathshala Bondhu',
          debugShowCheckedModeBanner: false,

          theme: AppTheme.lightTheme(languageProvider.currentLocale),
          darkTheme: AppTheme.darkTheme(languageProvider.currentLocale),
          themeMode: themeProvider.themeMode,

          locale: languageProvider.currentLocale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,

          routerConfig: AppRouter.router,

          builder: (context, routerChild) {
            return NoInternetOverlay(
              child: routerChild ?? const SizedBox.shrink(),
            );
          },
        );
      },
    );
  }
}
