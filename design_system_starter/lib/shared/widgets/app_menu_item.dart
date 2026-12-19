import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'app_svg_icon.dart';

/// Tappable icon + label row for menu lists (e.g. Admin More screen).
class AppMenuItem extends StatelessWidget {
  const AppMenuItem({
    super.key,
    required this.asset,
    required this.label,
    this.onTap,
    this.isDestructive = false,
    this.showDivider = true,
    this.showChevron = false,
  });

  final String asset;
  final String label;
  final VoidCallback? onTap;
  final bool isDestructive;
  final bool showDivider;

  /// When true, shows a trailing chevron (hidden for destructive rows like Logout).
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppColors.error1 : AppColors.ink2;
    final iconColor = isDestructive ? AppColors.error1 : AppColors.ink5;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 2.h),
              child: Row(
                children: [
                  AppSvgIcon(
                    asset: asset,
                    size: 24.w,
                    color: iconColor,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      label,
                      // Figma: Figtree Medium 16 / 22, #28303B (or error for Logout)
                      style: AppTypography.callout.copyWith(
                        color: color,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                  if (showChevron && !isDestructive)
                    AppSvgIcon(
                      asset: AppAssets.arrowRightSettings,
                      size: 24.w,
                      color: AppColors.ink5,
                    ),
                ],
              ),
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1.h,
            thickness: 1.h,
            color: AppColors.ink11,
            indent: 16.w,
            endIndent: 16.w,
          ),
      ],
    );
  }
}
