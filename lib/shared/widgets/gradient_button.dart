import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../utils/app_colors.dart';

/// Primary action button.
///
/// Kept as [GradientButton] so existing call sites compile. Fill is solid
/// primary green; gradient parameters are ignored.
class GradientButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? startColor;
  final Color? endColor;
  final Color? textColor;
  final IconData? icon;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final double? fontSize;
  final FontWeight? fontWeight;
  final double? iconSize;
  final double? iconSpacing;
  final AlignmentGeometry? gradientBegin;
  final AlignmentGeometry? gradientEnd;
  final bool enableShadow;
  final double? shadowBlurRadius;
  final Offset? shadowOffset;
  final double? shadowOpacity;

  const GradientButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.startColor,
    this.endColor,
    this.textColor,
    this.icon,
    this.width,
    this.height,
    this.borderRadius,
    this.fontSize,
    this.fontWeight,
    this.iconSize,
    this.iconSpacing,
    this.gradientBegin,
    this.gradientEnd,
    this.enableShadow = true,
    this.shadowBlurRadius,
    this.shadowOffset,
    this.shadowOpacity,
  });

  @override
  Widget build(BuildContext context) {
    final fill = startColor ?? AppColors.primary;
    final labelColor = textColor ?? AppColors.onPrimary;
    final radius = borderRadius ?? BorderRadius.circular(16.r);

    return SizedBox(
      width: width ?? double.infinity,
      height: height ?? 52.h,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: fill,
          foregroundColor: labelColor,
          disabledBackgroundColor: AppColors.grey300,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: radius),
        ),
        child: isLoading
            ? SizedBox(
                width: 22.w,
                height: 22.w,
                child: CircularProgressIndicator(
                  color: labelColor,
                  strokeWidth: 2.5,
                ),
              )
            : _content(labelColor),
      ),
    );
  }

  Widget _content(Color labelColor) {
    final label = Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: fontSize ?? 16.sp,
        fontWeight: fontWeight ?? FontWeight.w600,
        color: labelColor,
      ),
    );

    if (icon == null) return label;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: labelColor, size: iconSize ?? 20.sp),
        SizedBox(width: iconSpacing ?? 8.w),
        Flexible(child: label),
      ],
    );
  }
}
