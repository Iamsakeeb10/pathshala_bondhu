import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../localization/app_localizations.dart';
import '../utils/app_colors.dart';
import 'app_dialog_shell.dart';

enum AlertType { success, warning, error, info }

class ModernAlert {
  static Future<void> show({
    required BuildContext context,
    required AlertType type,
    required String title,
    required String message,
    String? confirmText,
    String? cancelText,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) async {
    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Alert',
      barrierColor: Colors.black.withValues(alpha: 0.5),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, animation1, animation2) => const SizedBox.shrink(),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOut),
            ),
            child: _ModernAlertDialog(
              type: type,
              title: title,
              message: message,
              confirmText: confirmText,
              cancelText: cancelText,
              onConfirm: onConfirm,
              onCancel: onCancel,
            ),
          ),
        );
      },
    );
  }
}

class _ModernAlertDialog extends StatelessWidget {
  final AlertType type;
  final String title;
  final String message;
  final String? confirmText;
  final String? cancelText;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  const _ModernAlertDialog({
    required this.type,
    required this.title,
    required this.message,
    this.confirmText,
    this.cancelText,
    this.onConfirm,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final config = _getAlertConfig(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppDialogShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppDialogIcon(
            icon: config.icon,
            color: config.color,
            backgroundColor: type == AlertType.warning
                ? AppColors.warningContainerOf(context)
                : type == AlertType.error
                ? AppColors.error.withValues(alpha: isDark ? 0.22 : 0.10)
                : null,
          ),
          SizedBox(height: 16.h),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppDialogTitle(title),
                  SizedBox(height: 8.h),
                  AppDialogMessage(message),
                ],
              ),
            ),
          ),
          SizedBox(height: 24.h),
          AppDialogActions(
            confirmText:
                confirmText ??
                (AppLocalizations.of(context)?.translate('ok') ?? 'OK'),
            confirmColor: type == AlertType.error ? AppColors.error : null,
            onConfirm: () {
              Navigator.of(context).pop();
              onConfirm?.call();
            },
            cancelText: cancelText,
            onCancel: cancelText == null
                ? null
                : () {
                    Navigator.of(context).pop();
                    onCancel?.call();
                  },
          ),
        ],
      ),
    );
  }

  _AlertConfig _getAlertConfig(BuildContext context) {
    switch (type) {
      case AlertType.success:
        return _AlertConfig(
          color: AppColors.success,
          icon: Icons.check_circle_outline_rounded,
        );
      case AlertType.warning:
        return _AlertConfig(
          color: AppColors.onWarningContainerOf(context),
          icon: Icons.warning_amber_rounded,
        );
      case AlertType.error:
        return _AlertConfig(
          color: AppColors.error,
          icon: Icons.error_outline_rounded,
        );
      case AlertType.info:
        return _AlertConfig(
          color: AppColors.primary,
          icon: Icons.info_outline_rounded,
        );
    }
  }
}

class _AlertConfig {
  final Color color;
  final IconData icon;
  _AlertConfig({required this.color, required this.icon});
}
