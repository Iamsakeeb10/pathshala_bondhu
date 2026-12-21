import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../localization/app_localizations.dart';
import '../utils/app_colors.dart';

/// App bar used across Pathshala Bondhu.
///
/// Matches the teachers directory header: page canvas, circular back control,
/// headline title, and optional subtitle. [gradientColors] is accepted and
/// ignored so existing call sites keep compiling.
class CustomAppBar extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final Widget? leading;
  final List<Widget>? actions;
  final Widget? titleWidget;
  final Widget? titleLeading;
  final List<Color>? gradientColors;
  final double? height;
  final EdgeInsetsGeometry? contentPadding;

  const CustomAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.showBackButton = true,
    this.onBackPressed,
    this.leading,
    this.actions,
    this.titleWidget,
    this.titleLeading,
    this.gradientColors,
    this.height,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    final statusBarHeight = MediaQuery.of(context).padding.top;
    final hasLeading = leading != null || showBackButton;
    final hasActions = actions != null && actions!.isNotEmpty;
    final subtitleText = subtitle?.trim();

    return Container(
      width: double.infinity,
      constraints: height != null
          ? BoxConstraints(minHeight: height! + statusBarHeight)
          : null,
      padding:
          contentPadding ??
          EdgeInsets.fromLTRB(16.w, statusBarHeight + 16.h, 16.w, 12.h),
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Row(
        children: [
          if (leading != null)
            leading!
          else if (showBackButton)
            AppBarCircleButton(
              icon: Icons.arrow_back_rounded,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onTap: onBackPressed ?? () => _handleBack(context),
            ),
          if (hasLeading) SizedBox(width: 12.w),
          Expanded(
            child:
                titleWidget ??
                Row(
                  children: [
                    if (titleLeading != null) ...[
                      titleLeading!,
                      SizedBox(width: 10.w),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 22.sp,
                              fontWeight: FontWeight.w700,
                              height: 28 / 22,
                              letterSpacing: -0.25,
                              color: AppColors.inkOf(context),
                            ),
                          ),
                          if (subtitleText != null && subtitleText.isNotEmpty)
                            Text(
                              subtitleText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w500,
                                height: 14 / 12,
                                letterSpacing: 0.2,
                                color: AppColors.mutedOf(context),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
          ),
          if (hasActions) ...[
            SizedBox(width: 8.w),
            for (var i = 0; i < actions!.length; i++) ...[
              if (i > 0) SizedBox(width: 8.w),
              actions![i],
            ],
          ],
        ],
      ),
    );
  }

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/dashboard');
    }
  }
}

/// Circular header control used for back and app-bar actions.
class AppBarCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final double? iconSize;

  const AppBarCircleButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: AppColors.surfaceOf(context),
      shape: CircleBorder(side: BorderSide(color: AppColors.borderOf(context))),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40.w,
          height: 40.w,
          child: Icon(
            icon,
            size: iconSize ?? 20.sp,
            color: AppColors.inkOf(context),
          ),
        ),
      ),
    );

    if (tooltip == null || tooltip!.isEmpty) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

/// Mark-all-read action for the notifications screen.
class MarkAllReadAction extends StatelessWidget {
  final VoidCallback onTap;
  final bool show;

  const MarkAllReadAction({super.key, required this.onTap, this.show = true});

  @override
  Widget build(BuildContext context) {
    if (!show) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final label = l10n?.translate('mark_all_read') ?? 'Mark all read';

    return TextButton(
      onPressed: onTap,
      child: Text(
        label,
        style: TextStyle(
          color: AppColors.primary,
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Icon action with a circular 40dp target matching the teachers header.
class IconAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final double? size;

  const IconAction({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    return AppBarCircleButton(
      icon: icon,
      onTap: onTap,
      tooltip: tooltip,
      iconSize: size ?? 20.sp,
    );
  }
}

/// Icon action with an unread badge.
class BadgeAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final int count;
  final String? tooltip;

  const BadgeAction({
    super.key,
    required this.icon,
    required this.onTap,
    required this.count,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AppBarCircleButton(icon: icon, onTap: onTap, tooltip: tooltip),
        if (count > 0)
          Positioned(
            top: 6.h,
            right: 6.w,
            child: Container(
              width: 8.w,
              height: 8.w,
              decoration: BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? AppColors.surfaceDark : AppColors.white,
                  width: 1.5,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
