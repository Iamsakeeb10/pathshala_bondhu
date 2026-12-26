import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/providers/auth_provider.dart';
import '../../../../core/providers/notification_permission_provider.dart';
import '../../../../core/services/app_update_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../admin/providers/admin_session_provider.dart';
import '../../../chat/providers/chat_provider.dart';
import '../../../chat/providers/conversations_provider.dart';

/// Static brand splash shown while auth and onboarding state are resolved.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const String _hasSeenOnboardingKey = 'has_seen_onboarding';

  @override
  void initState() {
    super.initState();
    _checkAuthAndOnboarding();
  }

  Future<void> _checkAuthAndOnboarding() async {
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final hasSeenOnboarding = prefs.getBool(_hasSeenOnboardingKey) ?? false;
    final authProvider = context.read<AuthProvider>();
    await authProvider.authReady;
    if (!mounted) return;

    if (authProvider.isAuthenticated) {
      try {
        final wasUpdated = await AppUpdateService().checkIfAppRecentlyUpdated();
        if (wasUpdated && mounted) {
          context.read<ChatProvider>().softReset();
          context.read<ConversationsProvider>().softReset();
        }
      } catch (e) {
        debugPrint('Error during update check/reset: $e');
      }

      if (!mounted) return;
      if (authProvider.isAdmin) {
        await context.read<AdminSessionProvider>().restoreCachedSession();
        if (!mounted) return;
      }

      if (mounted) {
        NotificationPermissionProvider? notificationPermissionProvider;
        try {
          notificationPermissionProvider = context
              .read<NotificationPermissionProvider>();
        } on ProviderNotFoundException {
          notificationPermissionProvider = null;
        }
        context.go(
          authProvider.isAdmin ? AppRouter.admin : AppRouter.dashboard,
        );
        unawaited(NotificationService.consumePendingRoute(context));
        if (notificationPermissionProvider != null) {
          unawaited(
            notificationPermissionProvider.maybeRequestInitialPermission(),
          );
        }
      }
    } else if (hasSeenOnboarding) {
      NotificationService.pendingRoute = null;
      NotificationService.isAppReady = true;
      if (mounted) {
        context.go(AppRouter.login);
      }
    } else {
      NotificationService.pendingRoute = null;
      NotificationService.isAppReady = true;
      if (mounted) {
        context.go(AppRouter.onboarding);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final ink = isDark ? AppColors.warmWhite : AppColors.darkGreen;
    final muted = isDark
        ? AppColors.textDarkSecondary
        : AppColors.mutedGreenGray;
    final page = isDark ? AppColors.darkGreen : AppColors.pageLight;

    return Scaffold(
      backgroundColor: page,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 32.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/main_logo.png',
                  width: 120.w,
                  height: 120.w,
                  fit: BoxFit.contain,
                ),
                Text(
                  l10n?.translate('app_brand_name') ?? 'Pathshala Bondhu',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28.sp,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                    color: ink,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  l10n?.translate('splash_tagline') ??
                      'All information in one place',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                    color: muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
