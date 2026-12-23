import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../localization/app_localizations.dart';
import '../utils/app_colors.dart';
import 'app_dialog_shell.dart';

/// A beautiful animated responsive reusable dialog widget
class AnimatedDialog extends StatelessWidget {
  final String title;
  final String message;
  final String? confirmText;
  final String? cancelText;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final IconData? icon;
  final Color? iconColor;
  final Color? confirmColor;
  final bool isDestructive;
  final Widget? customContent;

  const AnimatedDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmText,
    this.cancelText,
    this.onConfirm,
    this.onCancel,
    this.icon,
    this.iconColor,
    this.confirmColor,
    this.isDestructive = false,
    this.customContent,
  });

  /// Show the dialog with animation
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required String message,
    String? confirmText,
    String? cancelText,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
    IconData? icon,
    Color? iconColor,
    Color? confirmColor,
    bool isDestructive = false,
    Widget? customContent,
    bool barrierDismissible = true,
  }) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return AnimatedDialog(
          title: title,
          message: message,
          confirmText: confirmText,
          cancelText: cancelText,
          onConfirm: onConfirm,
          onCancel: onCancel,
          icon: icon,
          iconColor: iconColor,
          confirmColor: confirmColor,
          isDestructive: isDestructive,
          customContent: customContent,
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        // Fade animation
        final fadeAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOut,
        );

        // Scale animation
        final scaleAnimation = Tween<double>(
          begin: 0.8,
          end: 1.0,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));

        return FadeTransition(
          opacity: fadeAnimation,
          child: ScaleTransition(scale: scaleAnimation, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final defaultIconColor = isDestructive
        ? AppColors.error
        : (iconColor ?? AppColors.primary);

    return AppDialogShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            AppDialogIcon(icon: icon!, color: defaultIconColor),
            SizedBox(height: 16.h),
          ],
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppDialogTitle(title),
                  SizedBox(height: 8.h),
                  if (customContent != null)
                    customContent!
                  else
                    AppDialogMessage(message),
                ],
              ),
            ),
          ),
          SizedBox(height: 24.h),
          AppDialogActions(
            confirmText:
                confirmText ??
                AppLocalizations.of(context)?.translate('confirm') ??
                'Confirm',
            onConfirm: onConfirm,
            cancelText: cancelText,
            onCancel: onCancel,
            isDestructive: isDestructive,
            confirmColor: confirmColor,
          ),
        ],
      ),
    );
  }
}
