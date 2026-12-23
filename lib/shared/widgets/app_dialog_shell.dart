import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../localization/app_localizations.dart';
import '../utils/app_colors.dart';

/// Shared dialog frame matching the app's detail dialogs.
///
/// Uses a 24 logical-pixel side inset, a maximum width of 400, radius 16,
/// the surface color, a hairline border, and a light shadow.
class AppDialogShell extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const AppDialogShell({super.key, required this.child, this.padding});

  /// Side inset shared by every dialog in the app.
  static EdgeInsets insetPadding() =>
      EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: insetPadding(),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 400.w,
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: AppColors.borderOf(context)),
            boxShadow: [
              if (!isDark)
                BoxShadow(
                  color: const Color(0xFF054825).withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16.r),
            child: Padding(
              padding: padding ?? EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 20.h),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact circular icon used at the top of dialogs.
class AppDialogIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color? backgroundColor;

  const AppDialogIcon({
    super.key,
    required this.icon,
    required this.color,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background =
        backgroundColor ??
        (color == AppColors.error
            ? AppColors.error.withValues(alpha: isDark ? 0.22 : 0.10)
            : (isDark
                  ? AppColors.primary.withValues(alpha: 0.22)
                  : AppColors.lightSage));

    return Container(
      width: 52.w,
      height: 52.w,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Icon(icon, size: 26.sp, color: color),
    );
  }
}

/// Dialog title styled like the rest of the app.
class AppDialogTitle extends StatelessWidget {
  final String text;
  final TextAlign textAlign;

  const AppDialogTitle(
    this.text, {
    super.key,
    this.textAlign = TextAlign.center,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      style: TextStyle(
        fontSize: 18.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.inkOf(context),
      ),
    );
  }
}

/// Dialog body copy in the muted text color.
class AppDialogMessage extends StatelessWidget {
  final String text;
  final TextAlign textAlign;

  const AppDialogMessage(
    this.text, {
    super.key,
    this.textAlign = TextAlign.center,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      style: TextStyle(
        fontSize: 14.sp,
        height: 1.5,
        color: AppColors.mutedOf(context),
      ),
    );
  }
}

/// Cancel and confirm actions for dialogs.
class AppDialogActions extends StatelessWidget {
  final String confirmText;
  final VoidCallback? onConfirm;
  final String? cancelText;
  final VoidCallback? onCancel;
  final bool isDestructive;
  final Color? confirmColor;

  const AppDialogActions({
    super.key,
    required this.confirmText,
    this.onConfirm,
    this.cancelText,
    this.onCancel,
    this.isDestructive = false,
    this.confirmColor,
  });

  @override
  Widget build(BuildContext context) {
    final fill =
        confirmColor ?? (isDestructive ? AppColors.error : AppColors.primary);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10.r),
    );
    final l10n = AppLocalizations.of(context);
    final showCancel = cancelText != null || onCancel != null;

    return Row(
      children: [
        if (showCancel) ...[
          Expanded(
            child: SizedBox(
              height: 48.h,
              child: OutlinedButton(
                onPressed: onCancel ?? () => Navigator.of(context).pop(false),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.mutedOf(context),
                  minimumSize: Size(0, 48.h),
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  side: BorderSide(color: AppColors.borderOf(context)),
                  shape: shape,
                ),
                child: Text(
                  cancelText ?? l10n?.translate('cancel') ?? 'Cancel',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.sp,
                    height: 1.15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
        ],
        Expanded(
          child: SizedBox(
            height: 48.h,
            child: ElevatedButton(
              onPressed: onConfirm ?? () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: fill,
                foregroundColor: AppColors.onPrimary,
                disabledBackgroundColor: fill.withValues(alpha: 0.5),
                minimumSize: Size(0, 48.h),
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                elevation: 0,
                shape: shape,
              ),
              child: Text(
                confirmText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15.sp,
                  height: 1.15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
