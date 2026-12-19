import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import '../shared/widgets/app_card.dart';
import '../shared/widgets/app_svg_icon.dart';
import '../shared/widgets/employee_app_bar.dart';

/// Simple stand-in for destinations that are out of scope in the starter.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.message,
    required this.asset,
  });

  final String title;
  final String message;
  final String asset;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: EmployeeAppBar(
        title: title,
        backgroundColor: AppColors.background,
        showBottomDivider: false,
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: AppCard(
            borderRadius: AppRadius.md,
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppSvgIcon(asset: asset, size: 48.w),
                SizedBox(height: AppSpacing.md),
                Text(
                  title,
                  style: AppTypography.subtitleSmSemiBold.copyWith(
                    color: AppColors.headingInk,
                  ),
                ),
                SizedBox(height: AppSpacing.xxs),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyLg.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
