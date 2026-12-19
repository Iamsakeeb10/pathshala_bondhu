import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import '../data/demo_data.dart';
import '../features/dashboard/presentation/widgets/dashboard_navy_app_bar.dart';
import '../shared/widgets/app_avatar.dart';
import '../shared/widgets/app_card.dart';
import '../shared/widgets/app_donut_chart.dart';
import '../shared/widgets/app_hexagon_avatar.dart';
import '../shared/widgets/app_metric_legend.dart';
import '../shared/widgets/app_page_dots.dart';
import '../shared/widgets/app_primary_button.dart';
import '../shared/widgets/app_section_header.dart';
import '../shared/widgets/app_svg_icon.dart';

/// Signature dashboard: navy header, floating summary card with donut +
/// 2×3 legend, then the attendance feed.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AppColors.profileHeaderBackground,
      body: Column(
        children: [
          DashboardNavyAppBar(
            organisationName: 'MONICO Technologies',
            topInset: topInset,
            onAvatarTap: () => _showProfileSheet(context),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppRadius.lg),
              ),
              child: Container(
                color: AppColors.searchResultsBackground,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.lg,
                  ),
                  children: [
                    const _SummaryCard(),
                    SizedBox(height: AppSpacing.lg),
                    AppSectionHeader(
                      title: 'Attendance Feed',
                      trailing: Text(
                        'Live',
                        style: AppTypography.captionLg.copyWith(
                          color: AppColors.statusPresentIndicator,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacing.sm),
                    for (final item in demoFeedItems)
                      AttendanceFeedTile(item: item),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showProfileSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.lg),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppHexagonAvatar(width: 72.w, showBorder: false),
                SizedBox(height: AppSpacing.md),
                Text(
                  'Ayesha Rahman',
                  style: AppTypography.subtitleSmSemiBold.copyWith(
                    color: AppColors.headingInk,
                  ),
                ),
                SizedBox(height: AppSpacing.xxs),
                Text(
                  'Product Designer · MONICO Technologies',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyLg.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: AppSpacing.lg),
                AppPrimaryButton(
                  label: 'Close',
                  onPressed: () => Navigator.of(sheetContext).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderRadius: AppRadius.md,
      padding: EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          AppDonutChart(
            size: 188.w,
            centerValue: DemoAttendanceSummary.total,
            centerLabel: 'Total',
            segments: const [
              DonutSegment(
                value: 12,
                color: AppColors.statusPresentIndicator,
                label: 'Present',
                featured: true,
              ),
              DonutSegment(
                value: 3,
                color: AppColors.statusLateEntry,
                label: 'Late Entry',
              ),
              DonutSegment(
                value: 2,
                color: AppColors.statusAbsent,
                label: 'Absent',
              ),
              DonutSegment(
                value: 1,
                color: AppColors.statusOnLeave,
                label: 'On Leave',
              ),
              DonutSegment(
                value: 1,
                color: AppColors.statusEarlyExit,
                label: 'Early Exit',
              ),
              DonutSegment(
                value: 1,
                color: AppColors.statusOffDay,
                label: 'Day Off',
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xs),
          const AppPageDots(count: 2, activeIndex: 0),
          SizedBox(height: AppSpacing.md),
          Text(
            'Overall',
            style: AppTypography.subtitleSmSemiBold.copyWith(
              color: AppColors.headingInk,
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          const AppMetricLegend(
            maxColumns: 3,
            entries: [
              AppMetricLegendEntry(
                color: AppColors.statusPresentIndicator,
                value: '12',
                label: 'Present',
              ),
              AppMetricLegendEntry(
                color: AppColors.statusLateEntry,
                value: '3',
                label: 'Late Entry',
              ),
              AppMetricLegendEntry(
                color: AppColors.statusAbsent,
                value: '2',
                label: 'Absent',
              ),
              AppMetricLegendEntry(
                color: AppColors.statusOnLeave,
                value: '1',
                label: 'On Leave',
              ),
              AppMetricLegendEntry(
                color: AppColors.statusEarlyExit,
                value: '1',
                label: 'Early Exit',
              ),
              AppMetricLegendEntry(
                color: AppColors.statusOffDay,
                value: '1',
                label: 'Day Off',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One attendance-feed row: avatar, name, punch method, place and time.
class AttendanceFeedTile extends StatelessWidget {
  const AttendanceFeedTile({super.key, required this.item});

  final DemoFeedItem item;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderRadius: AppRadius.sm,
      padding: EdgeInsets.all(AppSpacing.sm),
      margin: EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          AppAvatar(name: item.name, size: 44.w),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.calloutSm.copyWith(
                          color: AppColors.ink1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (item.badge != null) _Badge(label: item.badge!),
                  ],
                ),
                SizedBox(height: 2.h),
                Row(
                  children: [
                    AppSvgIcon(
                      asset: item.method,
                      size: 14.w,
                      color: AppColors.ink5,
                    ),
                    SizedBox(width: 4.w),
                    Flexible(
                      child: Text(
                        '${item.time} · ${item.location ?? '—'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.captionLg.copyWith(
                          color: AppColors.ink5,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  item.relative,
                  style: AppTypography.captionMd.copyWith(
                    color: AppColors.ink6,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, size: 20.w, color: AppColors.ink9),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 2.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.statusLateEntry.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: AppTypography.captionMd.copyWith(
          color: AppColors.statusLateEntry,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
