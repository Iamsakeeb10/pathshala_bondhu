import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/utils/image_url_helper.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../provider/teacher_attendance_provider.dart';

class AttendanceHistoryTab extends StatefulWidget {
  const AttendanceHistoryTab({super.key});

  @override
  State<AttendanceHistoryTab> createState() => _AttendanceHistoryTabState();
}

class _AttendanceHistoryTabState extends State<AttendanceHistoryTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<TeacherAttendanceProvider>().fetchHistory(
        DateTime.now(),
      );
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final provider = context.read<TeacherAttendanceProvider>();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: provider.selectedHistoryDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != provider.selectedHistoryDate) {
      provider.fetchHistory(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Consumer<TeacherAttendanceProvider>(
      builder: (context, provider, child) {
        return Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
              child: InkWell(
                onTap: () => _selectDate(context),
                borderRadius: BorderRadius.circular(16.r),
                child: Container(
                  height: 48.h,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  decoration: dashboardCardDecoration(context),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 20.sp,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 12.w),
                      Text(
                        DateFormat.yMMMd(
                          Localizations.localeOf(context).toString(),
                        ).format(provider.selectedHistoryDate),
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.inkOf(context),
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.arrow_drop_down,
                        color: AppColors.mutedOf(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (provider.isLoadingHistory && provider.historyRecords.isNotEmpty)
              LinearProgressIndicator(
                minHeight: 2.h,
                color: AppColors.primary,
                backgroundColor: AppColors.borderOf(context),
              ),
            Expanded(
              child:
                  (provider.isLoadingHistory ||
                          !provider.isHistoryInitialized) &&
                      provider.historyRecords.isEmpty
                  ? LoadingShimmer.alignedList(itemCount: 6, itemHeight: 72)
                  : provider.historyErrorMessage != null &&
                        provider.historyRecords.isEmpty
                  ? AppRefreshable(
                      onRefresh: () =>
                          provider.fetchHistory(provider.selectedHistoryDate),
                      child: ErrorState(
                        message: provider.historyErrorMessage!,
                        onRetry: () =>
                            provider.fetchHistory(provider.selectedHistoryDate),
                        icon: Icons.wifi_off_rounded,
                      ),
                    )
                  : provider.historyRecords.isEmpty
                  ? AppRefreshable(
                      onRefresh: () =>
                          provider.fetchHistory(provider.selectedHistoryDate),
                      child: EmptyState(
                        icon: Icons.history_rounded,
                        message: l10n.translate('no_attendance_records'),
                      ),
                    )
                  : AppRefreshable(
                      onRefresh: () =>
                          provider.fetchHistory(provider.selectedHistoryDate),
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                        itemCount: provider.historyRecords.length,
                        separatorBuilder: (c, i) => SizedBox(height: 8.h),
                        itemBuilder: (context, index) {
                          final record = provider.historyRecords[index];
                          final status = record.status.toLowerCase();
                          final isPresent = status == 'present';
                          final initial = record.student.user.name.isNotEmpty
                              ? record.student.user.name
                                    .substring(0, 1)
                                    .toUpperCase()
                              : '?';

                          return Container(
                            padding: EdgeInsets.all(12.w),
                            decoration: dashboardCardDecoration(context),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 20.r,
                                  backgroundColor: AppColors.lightSage,
                                  child:
                                      ImageUrlHelper.resolveAvatarUrl(
                                        record.student.user.avatar,
                                      ).isNotEmpty
                                      ? ClipOval(
                                          child: CachedNetworkImage(
                                            imageUrl:
                                                ImageUrlHelper.resolveAvatarUrl(
                                                  record.student.user.avatar,
                                                ),
                                            width: 40.w,
                                            height: 40.w,
                                            fit: BoxFit.cover,
                                            errorWidget:
                                                (context, url, error) => Text(
                                                  initial,
                                                  style: TextStyle(
                                                    color: AppColors.primary,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                          ),
                                        )
                                      : Text(
                                          initial,
                                          style: TextStyle(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        record.student.user.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.inkOf(context),
                                        ),
                                      ),
                                      Text(
                                        '${l10n.translate('roll')}: ${record.student.rollNo}',
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          color: AppColors.mutedOf(context),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Flexible(
                                  child: AppStatusChip(
                                    label: switch (status) {
                                      'present' => l10n.translate('present'),
                                      'absent' => l10n.translate('absent'),
                                      'late' => l10n.translate('late'),
                                      'leave' => l10n.translate('leave'),
                                      'excused' => l10n.translate('excused'),
                                      _ => record.status,
                                    },
                                    positive: isPresent,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}
