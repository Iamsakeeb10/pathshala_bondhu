import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_typography.dart';
import 'app_svg_icon.dart';

/// Tappable icon + label card for profile (and similar) action grids.
class AppActionCard extends StatelessWidget {
  const AppActionCard({
    super.key,
    required this.asset,
    required this.label,
    this.onTap,
    this.labelStyle,
  });

  final String asset;
  final String label;
  final VoidCallback? onTap;

  /// When set, used instead of the default caption style (e.g. More sheet
  /// cards matching [AppMenuItem] size and weight).
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.md);

    return Material(
      color: Colors.white,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 18.h, horizontal: 8.w),
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                offset: Offset(0, 4.h),
                blurRadius: 10.r,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              AppSvgIcon(asset: asset, size: 28.w),
              SizedBox(height: 10.h),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: labelStyle ??
                    AppTypography.captionLg.copyWith(
                      color: AppColors.ink2,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
