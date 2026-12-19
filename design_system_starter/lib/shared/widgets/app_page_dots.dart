import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/app_colors.dart';

/// Page indicator for the chart carousel.
///
/// Active index is a navy pill (15×7). Nearby inactive dots are 7×7 circles;
/// farther ones shrink to ~4.67×4.67 (Figma Carousel indicator).
class AppPageDots extends StatelessWidget {
  const AppPageDots({
    super.key,
    required this.count,
    required this.activeIndex,
    this.activeColor = AppColors.primary1,
    this.inactiveColor = const Color(0xFFD5D5DD),
  });

  final int count;
  final int activeIndex;
  final Color activeColor;
  final Color inactiveColor;

  static const double _activeWidth = 15;
  static const double _activeHeight = 7;
  static const double _nearSize = 7;
  static const double _farSize = 4.67;

  @override
  Widget build(BuildContext context) {
    if (count <= 1) {
      return const SizedBox.shrink();
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < count; index++)
          _Dot(
            isActive: index == activeIndex,
            distance: (index - activeIndex).abs(),
            activeColor: activeColor,
            inactiveColor: inactiveColor,
          ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({
    required this.isActive,
    required this.distance,
    required this.activeColor,
    required this.inactiveColor,
  });

  final bool isActive;
  final int distance;
  final Color activeColor;
  final Color inactiveColor;

  @override
  Widget build(BuildContext context) {
    final width = isActive
        ? AppPageDots._activeWidth.w
        : (distance <= 2 ? AppPageDots._nearSize.w : AppPageDots._farSize.w);
    final height = isActive
        ? AppPageDots._activeHeight.h
        : (distance <= 2 ? AppPageDots._nearSize.w : AppPageDots._farSize.w);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: width,
      height: height,
      margin: EdgeInsets.symmetric(horizontal: 2.w),
      decoration: BoxDecoration(
        color: isActive ? activeColor : inactiveColor,
        borderRadius: BorderRadius.circular(100.r),
      ),
    );
  }
}
