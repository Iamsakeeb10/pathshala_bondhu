import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../shared/utils/app_colors.dart';
import '../../../shared/widgets/loading_shimmer.dart';

class NotificationShimmer extends StatelessWidget {
  const NotificationShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
      itemCount: 6,
      separatorBuilder: (_, __) => SizedBox(height: 8.h),
      itemBuilder: (context, index) {
        return Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.borderDark
                  : AppColors.border,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LoadingShimmer(
                width: 48.w,
                height: 48.w,
                borderRadius: BorderRadius.circular(10.r),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LoadingShimmer(height: 16.h),
                    SizedBox(height: 8.h),
                    LoadingShimmer(height: 12.h),
                    SizedBox(height: 4.h),
                    LoadingShimmer(width: 180.w, height: 12.h),
                    SizedBox(height: 10.h),
                    LoadingShimmer(width: 80.w, height: 12.h),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
