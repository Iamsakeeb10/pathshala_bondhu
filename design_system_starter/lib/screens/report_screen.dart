import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../core/constants/app_assets.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import '../data/demo_data.dart';
import '../shared/widgets/app_avatar.dart';
import '../shared/widgets/app_svg_icon.dart';
import '../shared/widgets/employee_app_bar.dart';

/// Attendance report archetype: date strip + column header + white list.
class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: EmployeeAppBar(
        title: 'Attendance Report',
        backgroundColor: AppColors.background,
        showBottomDivider: false,
        onSearch: () {},
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Container(
              height: 44.h,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: AppColors.ink11),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {},
                    icon: AppSvgIcon(
                      asset: AppAssets.arrowLeft,
                      size: 18.w,
                      color: AppColors.ink5,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'December 10, 2026',
                      textAlign: TextAlign.center,
                      style: AppTypography.calloutSm.copyWith(
                        color: AppColors.headingInk,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: AppSvgIcon(
                      asset: AppAssets.arrowRight,
                      size: 18.w,
                      color: AppColors.ink2,
                    ),
                  ),
                ],
              ),
            ),
          ),
          _TableHeader(),
          Expanded(
            child: Container(
              color: AppColors.surface,
              child: ListView.separated(
                padding: EdgeInsets.zero,
                itemCount: demoReportRows.length,
                separatorBuilder: (_, _) =>
                    Divider(height: 1, color: AppColors.reportListDivider),
                itemBuilder: (context, index) =>
                    _ReportRow(row: demoReportRows[index]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final style = AppTypography.captionLg.copyWith(
      color: AppColors.ink5,
      fontWeight: FontWeight.w600,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(child: Text('Employee', style: style)),
          SizedBox(
            width: 52.w,
            child: Text('Entry', textAlign: TextAlign.right, style: style),
          ),
          SizedBox(
            width: 52.w,
            child: Text('Exit', textAlign: TextAlign.right, style: style),
          ),
          SizedBox(
            width: 52.w,
            child: Text('Hours', textAlign: TextAlign.right, style: style),
          ),
        ],
      ),
    );
  }
}

class _ReportRow extends StatelessWidget {
  const _ReportRow({required this.row});

  final DemoReportRow row;

  @override
  Widget build(BuildContext context) {
    final metaStyle = AppTypography.captionLg.copyWith(color: AppColors.ink5);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                AppAvatar(name: row.name, size: 36.w),
                SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        row.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.calloutSm.copyWith(
                          color: AppColors.ink1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (row.status != null)
                        Text(
                          row.status!,
                          style: AppTypography.captionMd.copyWith(
                            color: row.statusColor ?? AppColors.ink5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 52.w,
            child: Text(
              row.entry,
              textAlign: TextAlign.right,
              style: metaStyle,
            ),
          ),
          SizedBox(
            width: 52.w,
            child: Text(
              row.exit,
              textAlign: TextAlign.right,
              style: metaStyle,
            ),
          ),
          SizedBox(
            width: 52.w,
            child: Text(
              row.hours,
              textAlign: TextAlign.right,
              style: metaStyle,
            ),
          ),
        ],
      ),
    );
  }
}
