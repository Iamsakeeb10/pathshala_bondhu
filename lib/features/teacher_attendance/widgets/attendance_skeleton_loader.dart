import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../shared/widgets/loading_shimmer.dart';

/// Skeleton loader for attendance list
class AttendanceSkeletonLoader extends StatelessWidget {
  final int itemCount;

  const AttendanceSkeletonLoader({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      itemCount: itemCount,
      separatorBuilder: (_, __) => SizedBox(height: 12.h),
      itemBuilder: (_, __) => LoadingShimmer.card(height: 80),
    );
  }
}

/// Skeleton loader for summary cards
class SummarySkeletonLoader extends StatelessWidget {
  const SummarySkeletonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: 5,
        separatorBuilder: (_, __) => SizedBox(width: 12.w),
        itemBuilder: (_, __) => LoadingShimmer(width: 100.w, height: 110.h),
      ),
    );
  }
}
