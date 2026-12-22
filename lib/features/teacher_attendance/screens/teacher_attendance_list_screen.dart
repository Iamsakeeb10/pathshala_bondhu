import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../shared/localization/app_localizations.dart';
import '../../../shared/utils/app_colors.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../../shared/widgets/dashboard_widgets.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../models/teacher_attendance_model.dart';
import '../providers/teacher_attendance_list_provider.dart';
import '../widgets/date_selector_widget.dart';
import '../widgets/empty_attendance_widget.dart';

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
              actions: [
                IconAction(
                  icon: Icons.calendar_month,
                  onTap: () => _selectDate(context),
                  tooltip: localizations.translate('select_date'),
                ),
                SizedBox(width: 8.w),
                IconAction(
                  icon: Icons.refresh,
                  onTap: () => _provider.refresh(),
                  tooltip: localizations.translate('refresh'),
                ),
              ],
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => _provider.refresh(),
                color: AppColors.primary,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.all(16.w),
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
    if (_waitingForInitialLoad || provider.isLoadingList) {
      return Padding(
        padding: EdgeInsets.only(top: 8.h),
        child: LoadingShimmer.list(itemCount: 2, itemHeight: 140),
      );
    }

    if (provider.errorMessage != null) {
      return ErrorState(
        message: provider.errorMessage!,
        onRetry: () => provider.refresh(),
      );
    }

    if (provider.filteredAttendances.isEmpty) {
      return Column(
        children: [
          SizedBox(height: 40.h),
          EmptyAttendanceWidget(
            icon: Icons.assignment_outlined,
            title: localizations.translate('attendance_not_marked'),
            subtitle: provider.isPastDate
                ? localizations.translate('no_attendance_for_date')
                : localizations.translate('mark_attendance_today'),
          ),
          if (provider.canMarkAttendance) ...[
            SizedBox(height: 24.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.w),
              child: GradientButton(
                text: localizations.translate('mark_attendance'),
                icon: Icons.add_circle_outline,
                onPressed: () => _navigateToMarkAttendance(),
              ),
            ),
          ],
        ],
      );
    }

    final attendance = provider.filteredAttendances.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildAttendanceCard(attendance, localizations),
        SizedBox(height: 20.h),
        if (provider.isToday)
          GradientButton(
            text: localizations.translate('update_attendance'),
            icon: Icons.update_rounded,
            onPressed: () => _handleAttendanceTap(attendance),
          )
        else
          _buildOutlinedButton(
            text: localizations.translate('view_details'),
            icon: Icons.visibility,
            onPressed: () => _handleAttendanceTap(attendance),
          ),
      ],
    );
  }

  Widget _buildOutlinedButton({
    required String text,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: double.infinity,
      height: 54.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.primary, width: 2),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16.r),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: AppColors.primary, size: 24.sp),
                SizedBox(width: 10.w),
                Flexible(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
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

    if (selected != null) {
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
