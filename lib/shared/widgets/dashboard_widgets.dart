import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app/theme/app_radius.dart';
import '../utils/app_colors.dart';

/// Quiet elevated card used across dashboards.
BoxDecoration dashboardCardDecoration(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return BoxDecoration(
    color: AppColors.surfaceOf(context),
    borderRadius: BorderRadius.circular(AppRadius.xl),
    border: Border.all(color: AppColors.borderOf(context)),
    boxShadow: [
      if (!isDark)
        BoxShadow(
          color: const Color(0xFF054825).withValues(alpha: 0.04),
          blurRadius: 3,
          offset: const Offset(0, 1),
        ),
    ],
  );
}

/// Section title with a trailing summary label.
class AppSectionHeader extends StatelessWidget {
  final String title;
  final String? trailing;

  const AppSectionHeader({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 3.5.w,
          height: 16.h,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(2.r),
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.inkOf(context),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.borderOf(context),
                  AppColors.borderOf(context).withValues(alpha: 0.25),
                ],
              ),
            ),
          ),
        ),
        if (trailing != null) ...[
          SizedBox(width: 8.w),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 160.w),
            child: Text(
              trailing!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.mutedOf(context),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Ribbon label for a metric's time scope, inset from the card's top-right edge.
class DashboardScopeBadge extends StatelessWidget {
  final String label;

  const DashboardScopeBadge({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 96.w),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(999),
            bottomLeft: Radius.circular(999),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(10.w, 4.h, 8.w, 4.h),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.onPrimary,
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

/// Tappable summary tile for dashboard metrics.
class AppMetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? caption;
  final String? badge;
  final bool warning;
  final VoidCallback? onTap;

  const AppMetricCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.caption,
    this.badge,
    this.warning = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _DashboardMetricCard(
      icon: icon,
      label: label,
      value: value,
      caption: caption,
      badge: badge,
      warning: warning,
      onTap: onTap,
    );
  }
}

/// Admin-style metric card that grows with two-line labels.
class AppHomeMetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? caption;
  final String? badge;
  final bool warning;
  final VoidCallback? onTap;

  const AppHomeMetricCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.caption,
    this.badge,
    this.warning = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _DashboardMetricCard(
      icon: icon,
      label: label,
      value: value,
      caption: caption,
      badge: badge,
      warning: warning,
      onTap: onTap,
    );
  }
}

class _DashboardMetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? caption;
  final String? badge;
  final bool warning;
  final VoidCallback? onTap;

  const _DashboardMetricCard({
    required this.icon,
    required this.label,
    required this.value,
    this.caption,
    this.badge,
    this.warning = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconBg = warning
        ? (isDark ? AppColors.borderDark : AppColors.warningContainer)
        : (isDark ? AppColors.borderDark : AppColors.lightSage);
    final iconColor = warning
        ? (isDark ? AppColors.warmWhite : AppColors.onWarningContainer)
        : AppColors.primary;
    final tint = warning ? const Color(0xFFF59E0B) : AppColors.primary;
    final watermark = warning
        ? tint.withValues(alpha: isDark ? 0.08 : 0.12)
        : (isDark
              ? Colors.white.withValues(alpha: 0.05)
              : AppColors.primary.withValues(alpha: 0.07));

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Ink(
          decoration: dashboardCardDecoration(context),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: 112.h),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.transparent,
                            tint.withValues(alpha: isDark ? 0.05 : 0.06),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: -8.w,
                    bottom: -10.h,
                    child: Icon(icon, size: 82.sp, color: watermark),
                  ),
                  Padding(
                    padding: EdgeInsets.all(11.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            width: 36.w,
                            height: 36.w,
                            decoration: BoxDecoration(
                              color: iconBg,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(icon, size: 19.sp, color: iconColor),
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.inkOf(context),
                            height: 1.1,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.mutedOf(context),
                            height: 1.25,
                          ),
                        ),
                        if (caption != null) ...[
                          SizedBox(height: 2.h),
                          Text(
                            caption!,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5.sp,
                              color: warning
                                  ? AppColors.onWarningContainerOf(context)
                                  : AppColors.mutedOf(context),
                              height: 1.25,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (badge != null)
                    Positioned(
                      top: 10.h,
                      right: 0,
                      child: DashboardScopeBadge(label: badge!),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two-column metric grid matching the admin home dashboard.
class AppHomeMetricGrid extends StatelessWidget {
  final List<Widget> cards;

  const AppHomeMetricGrid({super.key, required this.cards});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < cards.length; i += 2) {
      final hasSecond = i + 1 < cards.length;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: cards[i]),
              SizedBox(width: 10.w),
              Expanded(
                child: hasSecond ? cards[i + 1] : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
      if (i + 2 < cards.length) rows.add(SizedBox(height: 10.h));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}

/// Admin-style shortcut tile whose label can use two lines.
class AppShortcutTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const AppShortcutTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Ink(
          decoration: dashboardCardDecoration(context),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: 84.h),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 11.h),
              child: Row(
                children: [
                  Container(
                    width: 38.w,
                    height: 38.w,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.borderDark
                          : AppColors.lightSage,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 19.sp, color: AppColors.primary),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkOf(context),
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two-column shortcut grid matching the admin home shortcuts.
class AppShortcutGrid extends StatelessWidget {
  final List<AppShortcutTile> tiles;

  const AppShortcutGrid({super.key, required this.tiles});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < tiles.length; i += 2) {
      final hasSecond = i + 1 < tiles.length;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: tiles[i]),
              SizedBox(width: 12.w),
              Expanded(
                child: hasSecond ? tiles[i + 1] : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
      if (i + 2 < tiles.length) rows.add(SizedBox(height: 12.h));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}

/// Compact destination tile used on dashboards.
class AppActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback onTap;

  const AppActionTile({
    super.key,
    required this.icon,
    required this.label,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Ink(
          decoration: dashboardCardDecoration(context),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            child: Row(
              children: [
                Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.borderDark : AppColors.lightSage,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(icon, size: 20.sp, color: AppColors.primary),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.inkOf(context),
                          height: 1.2,
                        ),
                      ),
                      if (subtitle != null) ...[
                        SizedBox(height: 2.h),
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.mutedOf(context),
                            height: 1.2,
                          ),
                        ),
                      ],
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

/// Two-column grid of [AppActionTile]s.
class AppActionGrid extends StatelessWidget {
  final List<AppActionTile> tiles;

  const AppActionGrid({super.key, required this.tiles});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      primary: false,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12.h,
      crossAxisSpacing: 12.w,
      mainAxisExtent: 84.h,
      children: tiles,
    );
  }
}

/// Large primary work card used on teacher home and class.
class AppPrimaryActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onPressed;

  const AppPrimaryActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: dashboardCardDecoration(context),
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.borderDark : AppColors.lightSage,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, color: AppColors.primary, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkOf(context),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: AppColors.mutedOf(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton(
              onPressed: onPressed,
              child: Text(
                actionLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Next-class action card matching the teacher dashboard mockup.
class AppNextClassCard extends StatelessWidget {
  final String avatarLabel;
  final String title;
  final String subtitle;
  final String? badge;
  final String actionLabel;
  final VoidCallback onPressed;

  const AppNextClassCard({
    super.key,
    required this.avatarLabel,
    required this.title,
    required this.subtitle,
    this.badge,
    required this.actionLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: dashboardCardDecoration(context),
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.borderDark
                      : AppColors.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  avatarLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.warmWhite
                        : AppColors.onSecondaryContainer,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkOf(context),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: AppColors.mutedOf(context),
                      ),
                    ),
                  ],
                ),
              ),
              if (badge != null) ...[
                SizedBox(width: 8.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.borderDark
                        : AppColors.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badge!,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? AppColors.warmWhite
                          : AppColors.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onPressed,
              child: Text(
                actionLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
