// lib/features/notifications/screens/notification_screen.dart

import 'package:expandable_text/expandable_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../app/theme/providers/auth_provider.dart';
import '../../../shared/localization/app_localizations.dart';
import '../../../shared/localization/ui_message_localizer.dart';
import '../../../shared/utils/app_colors.dart';
import '../../../shared/widgets/app_refreshable.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../../shared/widgets/dashboard_widgets.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../students/provider/student_provider.dart';
import '../models/notification_model.dart';
import '../providers/notification_provider.dart';
import '../widgets/notification_shimmer.dart';
import '../../../core/constants/app_features.dart';

class NotificationScreen extends StatefulWidget {
  final bool asTab;

  const NotificationScreen({super.key, this.asTab = false});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _waitingForInitialLoad = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<NotificationProvider>();

      // Load notifications
      try {
        await provider.fetchNotifications(refresh: true);
      } finally {
        if (mounted) setState(() => _waitingForInitialLoad = false);
      }
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<NotificationProvider>().loadMore();
    }
  }

  void _openNotification(NotificationModel notification) {
    context.read<NotificationProvider>().markNotificationAsRead(
      notification.id,
    );
    final auth = context.read<AuthProvider>();
    final type = notification.type.toLowerCase();
    final route = notification.data?['route'] as String?;
    if (route != null && route.isNotEmpty) {
      final normalized = route.startsWith('/') ? route : '/$route';
      if (!AppFeatures.chatEnabled &&
          (normalized.startsWith('/conversations') ||
              normalized.startsWith('/chat'))) {
        return;
      }
      if (auth.isAdmin && !normalized.startsWith('/admin')) return;
      context.push(normalized);
      return;
    }
    if (auth.isAdmin) return;
    if (type.contains('fee') ||
        type.contains('attendance') ||
        type.contains('result') ||
        type.contains('exam')) {
      if (!auth.isParent) return;
      if (type.contains('fee')) {
        context.push('/fees');
      } else if (type.contains('attendance')) {
        context.push('/attendance');
      } else {
        context.push('/results');
      }
    } else if (type.contains('diary') || type.contains('homework')) {
      final isTeacher = context.read<AuthProvider>().isTeacher;
      if (isTeacher) {
        context.push('/teacher/diaries');
      } else {
        final studentId =
            context.read<StudentProvider>().selectedStudent?.studentId ?? '';
        context.push(
          Uri(
            path: '/parent/diaries',
            queryParameters: {'studentId': studentId},
          ).toString(),
        );
      }
    } else if (type.contains('progress')) {
      final auth = context.read<AuthProvider>();
      if (auth.isAdmin) return;
      context.push(auth.isTeacher ? '/teacher/progress' : '/parent/progress');
    }
  }

  Future<void> _handleRefresh() async {
    await context.read<NotificationProvider>().fetchNotifications(
      refresh: true,
    );
  }

  Future<void> _markAllAsRead() async {
    final localizations = AppLocalizations.of(context)!;
    try {
      await context.read<NotificationProvider>().markAllAsRead();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizations.translate('all_notices_marked_read')),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.r),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizeUiMessage(context, e.toString())),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.r),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Map<String, List<NotificationModel>> _groupNotificationsByDate(
    List<NotificationModel> notifications,
    BuildContext context,
  ) {
    // Get current local time
    final now = DateTime.now();
    final nowLocal = DateTime(now.year, now.month, now.day);
    final yesterdayLocal = nowLocal.subtract(const Duration(days: 1));

    final localizations = AppLocalizations.of(context)!;
    final Map<String, List<NotificationModel>> grouped = {
      localizations.translate('today'): [],
      localizations.translate('yesterday'): [],
      localizations.translate('this_week'): [],
      localizations.translate('earlier'): [],
    };

    for (var notification in notifications) {
      // Convert notification time to local timezone
      final notificationLocal = notification.createdAt.toLocal();
      final notificationDate = DateTime(
        notificationLocal.year,
        notificationLocal.month,
        notificationLocal.day,
      );

      // Compare dates in local timezone
      if (notificationDate == nowLocal) {
        grouped[localizations.translate('today')]!.add(notification);
      } else if (notificationDate == yesterdayLocal) {
        grouped[localizations.translate('yesterday')]!.add(notification);
      } else if (nowLocal.difference(notificationDate).inDays < 7) {
        grouped[localizations.translate('this_week')]!.add(notification);
      } else {
        grouped[localizations.translate('earlier')]!.add(notification);
      }
    }

    // Remove empty groups
    grouped.removeWhere((key, value) => value.isEmpty);

    return grouped;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          context.go('/dashboard');
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Column(
          children: [
            CustomAppBar(
              title: localizations.translate('notices'),
              subtitle: widget.asTab
                  ? localizations.translate('notices_tab_subtitle')
                  : null,
              showBackButton: !widget.asTab,
              actions: [
                Consumer<NotificationProvider>(
                  builder: (context, provider, child) {
                    if (provider.notifications.any((n) => !n.isRead)) {
                      return AppBarCircleButton(
                        icon: Icons.done_all_rounded,
                        tooltip: localizations.translate('mark_all_read'),
                        onTap: _markAllAsRead,
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),

            Expanded(
              child: Consumer<NotificationProvider>(
                builder: (context, provider, child) {
                  if (provider.notifications.isEmpty &&
                      (_waitingForInitialLoad || provider.isLoading) &&
                      !provider.hasError) {
                    return const NotificationShimmer();
                  }

                  if (provider.hasError && provider.notifications.isEmpty) {
                    return AppRefreshable(
                      onRefresh: _handleRefresh,
                      child: ErrorState(
                        message: provider.errorMessage,
                        onRetry: _handleRefresh,
                      ),
                    );
                  }

                  if (provider.notifications.isEmpty) {
                    return AppRefreshable(
                      onRefresh: _handleRefresh,
                      child: EmptyState(
                        icon: Icons.campaign_outlined,
                        message: localizations.translate('no_notices_yet'),
                        subMessage: localizations.translate(
                          'notices_will_appear',
                        ),
                      ),
                    );
                  }

                  final groupedNotifications = _groupNotificationsByDate(
                    provider.notifications,
                    context,
                  );

                  return Column(
                    children: [
                      if (provider.isLoading)
                        LinearProgressIndicator(
                          minHeight: 2.h,
                          color: AppColors.primary,
                          backgroundColor: AppColors.borderOf(context),
                        ),
                      Expanded(
                        child: AppRefreshable(
                          onRefresh: _handleRefresh,
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            controller: _scrollController,
                            padding: EdgeInsets.only(
                              left: 16.w,
                              top: 12.h,
                              bottom:
                                  12.h + MediaQuery.of(context).padding.bottom,
                              right: 16.w,
                            ),
                            itemCount:
                                groupedNotifications.length +
                                (provider.isLoadingMore ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index == groupedNotifications.length) {
                                return Padding(
                                  padding: EdgeInsets.all(20.h),
                                  child: Center(
                                    child: SizedBox(
                                      width: 30.w,
                                      height: 30.w,
                                      child: CircularProgressIndicator(
                                        color: AppColors.primary,
                                        strokeWidth: 3.w,
                                      ),
                                    ),
                                  ),
                                );
                              }

                              final groupKey = groupedNotifications.keys
                                  .elementAt(index);
                              final notifications =
                                  groupedNotifications[groupKey]!;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Group Header
                                  Padding(
                                    padding: EdgeInsets.only(
                                      left: 4.w,
                                      top: index == 0 ? 0 : 16.h,
                                      bottom: 12.h,
                                    ),
                                    child: Text(
                                      groupKey,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.mutedOf(context),
                                        letterSpacing: 0.1,
                                      ),
                                    ),
                                  ),

                                  // Notifications in this group
                                  ...notifications.map(
                                    (notification) => Padding(
                                      padding: EdgeInsets.only(bottom: 8.h),
                                      child: _NotificationCard(
                                        notification: notification,
                                        onTap: () {
                                          _openNotification(notification);
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const _NotificationCard({required this.notification, required this.onTap});

  Future<void> _markAsRead(BuildContext context) async {
    try {
      await context.read<NotificationProvider>().markNotificationAsRead(
        notification.id,
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizeUiMessage(context, e.toString())),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.r),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  IconData _getCategoryIcon(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'normal':
        return Icons.notifications_rounded;
      case 'urgent':
        return Icons.priority_high_rounded;
      case 'reminder':
        return Icons.access_time_rounded;
      case 'fee_payment':
        return Icons.payment_rounded;
      case 'attendance':
        return Icons.calendar_today_rounded;
      case 'result':
        return Icons.assignment_rounded;
      case 'announcement':
        return Icons.campaign_rounded;
      case 'general':
        return Icons.info_rounded;
      case 'admin_notification':
        return Icons.admin_panel_settings_rounded;
      default:
        return Icons.info_rounded;
    }
  }

  Color _getColorByType(String type) {
    switch (type.toLowerCase()) {
      case 'fee_payment':
      case 'urgent':
        return AppColors.error;
      default:
        return AppColors.primary;
    }
  }

  String _getCategoryName() {
    try {
      if (notification.data != null &&
          notification.data!['category_name'] != null) {
        return notification.data!['category_name'];
      }
    } catch (e) {
      // Fallback if data is not available
    }
    return notification.type.isNotEmpty ? notification.type : 'General';
  }

  /// Shows a localized label for known notification types. API category names stay as sent.
  String _localizedCategoryName(BuildContext context, String raw) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return raw;
    switch (raw.toLowerCase()) {
      case 'normal':
      case 'general':
        return l10n.translate('notif_category_general');
      case 'urgent':
        return l10n.translate('notif_category_urgent');
      case 'reminder':
        return l10n.translate('notif_ch_rem_name');
      case 'fee_payment':
        return l10n.translate('fees');
      case 'attendance':
        return l10n.translate('attendance');
      case 'result':
        return l10n.translate('result');
      case 'announcement':
        return l10n.translate('notif_ch_ann_name');
      case 'admin_notification':
        return l10n.translate('admin_notification');
      default:
        return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColorByType(notification.type);
    final categoryName = _getCategoryName();
    final categoryLabel = _localizedCategoryName(context, categoryName);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Ink(
          decoration: dashboardCardDecoration(context).copyWith(
            color: notification.isRead
                ? AppColors.surfaceOf(context)
                : (isDark ? AppColors.borderDark : AppColors.lightSage),
          ),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon Container with Category
                Container(
                  width: 44.w,
                  height: 44.w,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceDark : AppColors.white,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    _getCategoryIcon(categoryName),
                    color: color,
                    size: 24.sp,
                  ),
                ),

                SizedBox(width: 12.w),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title and Timestamp Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    notification.title,
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      fontWeight: notification.isRead
                                          ? FontWeight.w600
                                          : FontWeight.bold,
                                      color: AppColors.inkOf(context),
                                      letterSpacing: -0.2,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (!notification.isRead) ...[
                                  SizedBox(width: 6.w),
                                  Container(
                                    width: 8.w,
                                    height: 8.w,
                                    decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          SizedBox(width: 8.w),

                          Text(
                            timeago.format(
                              notification.createdAt,
                              locale:
                                  Localizations.localeOf(
                                        context,
                                      ).languageCode ==
                                      'bn'
                                  ? 'bn'
                                  : 'en',
                            ),
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: AppColors.mutedOf(context),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 6.h),

                      ExpandableText(
                        notification.message,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppColors.mutedOf(context),
                          height: 1.4,
                          letterSpacing: -0.1,
                        ),
                        maxLines: 2,
                        expandText: AppLocalizations.of(
                          context,
                        )!.translate('read_more'),
                        collapseText: AppLocalizations.of(
                          context,
                        )!.translate('show_less'),
                        linkColor: AppColors.primary,
                        linkStyle: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.sp,
                        ),
                        expandOnTextTap: true,
                        collapseOnTextTap: true,
                        animation: true,
                      ),

                      SizedBox(height: 8.h),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Category Tag
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: color.withValues(
                                alpha: isDark ? 0.2 : 0.1,
                              ),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              categoryLabel,
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: color,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),

                          // Mark as Read Button
                          if (!notification.isRead)
                            InkWell(
                              onTap: () => _markAsRead(context),
                              borderRadius: BorderRadius.circular(8.r),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: 6.h,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withValues(
                                    alpha: isDark ? 0.2 : 0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(8.r),
                                  border: Border.all(
                                    color: color.withValues(
                                      alpha: isDark ? 0.4 : 0.3,
                                    ),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.check_rounded,
                                      size: 14.sp,
                                      color: color,
                                    ),
                                    SizedBox(width: 4.w),
                                    Text(
                                      AppLocalizations.of(
                                        context,
                                      )!.translate('mark_as_read'),
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        color: color,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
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
