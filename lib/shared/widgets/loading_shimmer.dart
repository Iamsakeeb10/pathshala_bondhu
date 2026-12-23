import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

import '../utils/app_colors.dart';

/// Reusable shimmer loading widget.
class LoadingShimmer extends StatelessWidget {
  final double? height;
  final double? width;
  final BorderRadius? borderRadius;

  const LoadingShimmer({super.key, this.height, this.width, this.borderRadius});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? AppColors.borderDark : AppColors.grey200,
      highlightColor: isDark ? AppColors.surfaceDark : AppColors.grey50,
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: AppColors.surfaceOf(context),
          borderRadius: borderRadius ?? BorderRadius.circular(16.r),
        ),
      ),
    );
  }

  static Widget list({
    int itemCount = 5,
    double itemHeight = 80,
    double spacing = 12,
    EdgeInsetsGeometry? padding,
  }) {
    return Align(
      alignment: Alignment.topCenter,
      child: ListView.separated(
        padding: padding ?? EdgeInsets.symmetric(horizontal: 16.w),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: itemCount,
        separatorBuilder: (_, __) => SizedBox(height: spacing.h),
        itemBuilder: (_, __) =>
            LoadingShimmer(height: itemHeight.h, width: double.infinity),
      ),
    );
  }

  static Widget card({double height = 120, EdgeInsetsGeometry? margin}) {
    return Container(
      margin: margin,
      child: LoadingShimmer(
        height: height.h,
        width: double.infinity,
        borderRadius: BorderRadius.circular(16.r),
      ),
    );
  }

  /// Top-aligned list shimmer with a single 16.w inset from the screen edge.
  static Widget alignedList({
    int itemCount = 5,
    double itemHeight = 80,
    double spacing = 12,
  }) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
      child: list(
        itemCount: itemCount,
        itemHeight: itemHeight,
        spacing: spacing,
        padding: EdgeInsets.zero,
      ),
    );
  }
}
