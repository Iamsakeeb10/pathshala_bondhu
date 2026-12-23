import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../shared/localization/app_localizations.dart';
import '../../../shared/utils/app_colors.dart';
import '../../../shared/widgets/app_refreshable.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/dashboard_widgets.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../models/teacher_attendance_model.dart';
import '../providers/teacher_attendance_list_provider.dart';
import '../widgets/date_selector_widget.dart';

/// Teacher Attendance List Screen
/// Shows teacher's own attendance record for selected dates
class TeacherAttendanceListScreen extends StatefulWidget {
  const TeacherAttendanceListScreen({super.key});

  @override
  State<TeacherAttendanceListScreen> createState() =>
      _TeacherAttendanceListScreenState();
}

class _TeacherAttendanceListScreenState
    extends State<TeacherAttendanceListScreen> {
  late TeacherAttendanceListProvider _provider;
  bool _waitingForInitialLoad = true;

  @override
  void initState() {
    super.initState();
    _provider = TeacherAttendanceListProvider();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await _provider.loadAttendanceData();
      } finally {
        if (mounted) setState(() => _waitingForInitialLoad = false);
      }
    });
  }

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  // Convert 24-hour format to 12-hour format with AM/PM
  String _formatAttendanceDate(DateTime date) {
    try {
      return DateFormat.yMMMMd(
        Localizations.localeOf(context).toString(),
      ).format(date);
    } catch (_) {
      return DateFormat('dd MMMM yyyy').format(date);
    }
  }

  String _formatTime(String? time24) {
    if (time24 == null || time24.isEmpty) return '';
    try {
      final match = RegExp(
        r'(\d{1,2})[:.](\d{2})(?:[:.]\d{2})?(?:\s*([ap])\.?\s*m\.?)?',
        caseSensitive: false,
      ).firstMatch(time24.trim());
      if (match == null) return time24;

      var hour = int.parse(match.group(1)!);
      final minute = match.group(2)!;
      final givenPeriod = match.group(3)?.toLowerCase();
      if (givenPeriod == 'p' && hour < 12) hour += 12;
      if (givenPeriod == 'a' && hour == 12) hour = 0;
      final period = hour >= 12 ? 'PM' : 'AM';

      if (hour > 12) {
        hour -= 12;
      } else if (hour == 0) {
        hour = 12;
      }

      return '$hour:$minute $period';
    } catch (e) {
      return time24;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return ChangeNotifierProvider.value(
      value: _provider,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Column(
          children: [
            CustomAppBar(
              title: localizations.translate('my_attendance'),
              subtitle: localizations.translate('view_records'),
              actions: [
                AppBarCircleButton(
                  icon: Icons.calendar_month,
                  onTap: () => _selectDate(context),
                  tooltip: localizations.translate('select_date'),
                ),
              ],
            ),
            Expanded(
              child: AppRefreshable(
                onRefresh: () => _provider.refresh(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
                  child: Consumer<TeacherAttendanceListProvider>(
                    builder: (context, provider, _) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDateSelector(provider, localizations),
                          SizedBox(height: 16.h),
                          if (provider.isPastDate)
                            _buildPastDateWarning(localizations),
                          if (provider.isPastDate) SizedBox(height: 16.h),
                          _buildAttendanceContent(provider, localizations),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSelector(
    TeacherAttendanceListProvider provider,
    AppLocalizations localizations,
  ) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: dashboardCardDecoration(context),
      child: DateSelectorWidget(
        selectedDate: provider.selectedDate,
        onPreviousDay: provider.previousDay,
        onNextDay: provider.nextDay,
        onDateTap: () => _selectDate(context),
        canGoForward: !provider.isToday,
      ),
    );
  }

  Widget _buildPastDateWarning(AppLocalizations localizations) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.softRed.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: AppColors.error, size: 20.sp),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              localizations.translate('past_record_warning'),
              style: TextStyle(
                fontSize: 13.sp,
                color: AppColors.inkOf(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceContent(
    TeacherAttendanceListProvider provider,
    AppLocalizations localizations,
  ) {
    if ((_waitingForInitialLoad || provider.isLoadingList) &&
        provider.filteredAttendances.isEmpty) {
      return LoadingShimmer.alignedList(itemCount: 2, itemHeight: 140);
    }

    if (provider.errorMessage != null && provider.filteredAttendances.isEmpty) {
      return ErrorState(
        message: provider.errorMessage!,
        onRetry: () => provider.refresh(),
        icon: Icons.wifi_off_rounded,
      );
    }

    if (provider.filteredAttendances.isEmpty) {
      return Column(
        children: [
          if (provider.isLoadingList)
            LinearProgressIndicator(
              minHeight: 2.h,
              color: AppColors.primary,
              backgroundColor: AppColors.borderOf(context),
            ),
          EmptyState(
            icon: Icons.assignment_outlined,
            message: localizations.translate('attendance_not_marked'),
            subMessage: provider.isPastDate
                ? localizations.translate('no_attendance_for_date')
                : localizations.translate('mark_attendance_today'),
            actionLabel: provider.canMarkAttendance
                ? localizations.translate('mark_attendance')
                : null,
            onAction: provider.canMarkAttendance
                ? () => _navigateToMarkAttendance()
                : null,
          ),
        ],
      );
    }

    final attendance = provider.filteredAttendances.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (provider.isLoadingList)
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: LinearProgressIndicator(
              minHeight: 2.h,
              color: AppColors.primary,
              backgroundColor: AppColors.borderOf(context),
            ),
          ),
        _buildAttendanceCard(attendance, localizations),
        SizedBox(height: 20.h),
        if (provider.isToday)
          CustomButton(
            text: localizations.translate('update_attendance'),
            icon: Icons.update_rounded,
            onPressed: () => _handleAttendanceTap(attendance),
          )
        else
          CustomButton(
            text: localizations.translate('view_details'),
            icon: Icons.visibility,
            isOutlined: true,
            onPressed: () => _handleAttendanceTap(attendance),
          ),
      ],
    );
  }

  Widget _buildAttendanceCard(
    TeacherAttendanceModel attendance,
    AppLocalizations localizations,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: dashboardCardDecoration(context),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.borderDark
                  : AppColors.lightSage,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    attendance.teacher.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.inkOf(context),
                    ),
                  ),
                ),
                _buildStatusBadge(attendance, localizations),
              ],
            ),
          ),

          // Body
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow(
                  Icons.calendar_today,
                  localizations.translate('date'),
                  _formatAttendanceDate(attendance.date),
                  isDark,
                ),
                if (attendance.checkInTime != null) ...[
                  SizedBox(height: 12.h),
                  _buildInfoRow(
                    Icons.login,
                    localizations.translate('check_in'),
                    _formatTime(attendance.checkInTime),
                    isDark,
                  ),
                ],
                if (attendance.checkOutTime != null) ...[
                  SizedBox(height: 12.h),
                  _buildInfoRow(
                    Icons.logout,
                    localizations.translate('check_out'),
                    _formatTime(attendance.checkOutTime),
                    isDark,
                  ),
                ],
                if (attendance.remarks != null &&
                    attendance.remarks!.isNotEmpty) ...[
                  SizedBox(height: 12.h),
                  _buildInfoRow(
                    Icons.note,
                    localizations.translate('remarks'),
                    attendance.remarks!,
                    isDark,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, bool isDark) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18.sp, color: AppColors.primary),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.mutedOf(context),
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                value,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkOf(context),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(
    TeacherAttendanceModel attendance,
    AppLocalizations localizations,
  ) {
    String statusText;

    if (attendance.isPresent) {
      statusText = localizations.translate('present');
    } else if (attendance.isAbsent) {
      statusText = localizations.translate('absent');
    } else if (attendance.isLeave) {
      statusText = localizations.translate('leave');
    } else {
      statusText = localizations.translate('pending');
    }

    final positive = attendance.isPresent;
    final color = attendance.isAbsent ? AppColors.error : AppColors.primary;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          color: positive ? AppColors.primary : color,
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final localizations = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _provider.selectedDate,
      firstDate: DateTime(now.year - 1),
      lastDate: now,
      helpText: localizations.translate('select_date'),
    );

    if (selected != null && mounted) {
      _provider.changeDate(selected);
    }
  }

  void _handleAttendanceTap(TeacherAttendanceModel attendance) async {
    // Navigate to mark/update screen using query parameters
    final dateStr = attendance.date.toIso8601String();
    final result = await context.push(
      '/teacher-attendance/mark?attendanceId=${attendance.id}&date=$dateStr',
    );

    // Refresh if attendance was updated
    if (result == true && mounted) {
      _provider.refresh();
    }
  }

  void _navigateToMarkAttendance() async {
    // Navigate to mark/update screen using query parameters
    final dateStr = _provider.selectedDate.toIso8601String();
    final result = await context.push('/teacher-attendance/mark?date=$dateStr');

    // Refresh if attendance was marked
    if (result == true && mounted) {
      _provider.refresh();
    }
  }
}
