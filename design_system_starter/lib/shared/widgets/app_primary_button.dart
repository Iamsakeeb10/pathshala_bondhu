import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'app_loading_indicator.dart';

/// Full-width pill primary button with enabled / disabled / loading states.
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.enabled = true,
    this.labelStyle,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool enabled;

  /// Overrides the default subtitle style for the label.
  final TextStyle? labelStyle;

  bool get _isInteractive => enabled && !isLoading && onPressed != null;

  @override
  Widget build(BuildContext context) {
    final background = isLoading
        ? AppColors.primary4
        : _isInteractive
            ? AppColors.primary1
            : AppColors.primary5;

    return SizedBox(
      width: double.infinity,
      height: 48.h,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(100.r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _isInteractive ? onPressed : null,
          borderRadius: BorderRadius.circular(100.r),
          child: Center(
            child: isLoading
                ? SizedBox(
                    width: 22.w,
                    height: 22.w,
                    child: AppLoadingIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.ink12,
                      size: 22.w,
                    ),
                  )
                : Text(
                    label,
                    textAlign: TextAlign.center,
                    style: labelStyle ??
                        AppTypography.subtitleSmSemiBold.copyWith(
                          color: AppColors.ink12,
                          height: 1.0,
                        ),
                  ),
          ),
        ),
      ),
    );
  }
}
