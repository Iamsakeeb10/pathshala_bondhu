import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../utils/app_colors.dart';

/// Pill used for All / department / status filters.
class AppFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surfaceOf(context),
      shape: StadiumBorder(
        side: selected
            ? BorderSide.none
            : BorderSide(color: AppColors.borderOf(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: SizedBox(
          height: 32.h,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                strutStyle: StrutStyle(
                  fontSize: 12.sp,
                  height: 1,
                  forceStrutHeight: true,
                ),
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  height: 1,
                  letterSpacing: 0.2,
                  color: selected
                      ? AppColors.onPrimary
                      : AppColors.mutedOf(context),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Horizontal row of [AppFilterChip]s.
class AppFilterChipRow extends StatelessWidget {
  final List<Widget> children;

  const AppFilterChipRow({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32.h,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(width: 8.w),
            children[i],
          ],
        ],
      ),
    );
  }
}
