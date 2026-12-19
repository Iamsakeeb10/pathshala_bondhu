import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../localization/app_localizations.dart';
import '../utils/app_colors.dart';

/// Flat app bar used across Pathshala Bondhu.
///
/// Keeps the previous constructor so existing screens keep compiling.
/// [gradientColors] is accepted and ignored; chrome is no longer a gradient.
class CustomAppBar extends StatelessWidget {
  final String title;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final Widget? leading;
  final List<Widget>? actions;
  final Widget? titleWidget;
  final List<Color>? gradientColors;
  final double? height;
  final EdgeInsetsGeometry? contentPadding;

  const CustomAppBar({
    super.key,
    required this.title,
    this.showBackButton = true,
    this.onBackPressed,
    this.leading,
    this.actions,
    this.titleWidget,
    this.gradientColors,
    this.height,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    final statusBarHeight = MediaQuery.of(context).padding.top;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = isDark ? AppColors.textDark : AppColors.textPrimary;
    final page = AppColors.pageOf(context);
    final border = isDark ? AppColors.borderDark : AppColors.border;
    final hasLeading = leading != null || showBackButton;
    final hasActions = actions != null && actions!.isNotEmpty;
    // Tab titles share the 16.w page inset. Back/action IconButtons already
    // carry their own 48dp target, so a smaller edge inset keeps the icon
    // visually aligned with that same 16.w rhythm.
    final leftInset = hasLeading ? 4.w : 16.w;
    final rightInset = hasActions ? 4.w : 16.w;

    return Container(
      padding:
          contentPadding ??
          EdgeInsets.only(
            top: statusBarHeight,
            left: leftInset,
            right: rightInset,
          ),
      height: (height ?? 56.h) + statusBarHeight,
      decoration: BoxDecoration(
        color: page,
        border: Border(bottom: BorderSide(color: border)),
      ),
      child: Row(
        children: [
          if (leading != null)
            leading!
          else if (showBackButton)
            _BackButton(onPressed: onBackPressed ?? () => _handleBack(context)),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: hasLeading ? 4.w : 0),
              child:
                  titleWidget ??
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                  ),
            ),
          ),
          if (actions != null) ...actions!,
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

class _BackButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _BackButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.inkOf(context);
    return IconButton(
      onPressed: onPressed,
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      icon: Icon(Icons.arrow_back_rounded, color: ink, size: 24.sp),
      constraints: BoxConstraints.tightFor(width: 48.w, height: 48.w),
    );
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

/// Icon action with a 48dp tap target.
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
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      icon: Icon(icon, color: AppColors.inkOf(context), size: size ?? 22.sp),
      constraints: BoxConstraints.tightFor(width: 48.w, height: 48.w),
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
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      constraints: BoxConstraints.tightFor(width: 48.w, height: 48.w),
      icon: Badge(
        isLabelVisible: count > 0,
        backgroundColor: AppColors.error,
        label: Text(
          count > 99 ? '99+' : count.toString(),
          style: TextStyle(fontSize: 10.sp, color: AppColors.white),
        ),
        child: Icon(icon, color: AppColors.inkOf(context), size: 22.sp),
      ),
    );
  }
}
