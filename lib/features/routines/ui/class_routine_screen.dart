import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/utils/selected_child.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/child_chip.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../students/provider/student_provider.dart';
import '../data/models/routine_models.dart';
import '../provider/routine_provider.dart';

/// Parent class routine grouped by day, today first.
class ClassRoutineScreen extends StatefulWidget {
  const ClassRoutineScreen({super.key});

  @override
  State<ClassRoutineScreen> createState() => _ClassRoutineScreenState();
}

class _ClassRoutineScreenState extends State<ClassRoutineScreen> {
  static const _days = [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Saturday',
  ];

  static const _englishWeekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  bool _waitingForInitialLoad = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await context.read<RoutineProvider>().fetchRoutines();
      } finally {
        if (mounted) setState(() => _waitingForInitialLoad = false);
      }
    });
  }

  Future<void> _refresh() {
    return context.read<RoutineProvider>().fetchRoutines(forceRefresh: true);
  }

  String _englishToday() {
    return _englishWeekdays[DateTime.now().weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('class_routine'),
            subtitle: selectedChildName(context),
            showBackButton: true,
          ),
          Expanded(
            child: Consumer<RoutineProvider>(
              builder: (context, provider, child) {
                return Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                      child: const ChildChip(),
                    ),
                    Expanded(child: _body(provider, l10n)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(RoutineProvider provider, AppLocalizations l10n) {
    if (!provider.hasData &&
        (_waitingForInitialLoad || provider.isLoading) &&
        provider.errorMessage == null) {
      return LoadingShimmer.alignedList(itemCount: 5);
    }

    if (provider.errorMessage != null && !provider.hasData) {
      return AppRefreshable(
        onRefresh: _refresh,
        child: ErrorState(
          message: provider.errorMessage!,
          onRetry: provider.retry,
        ),
      );
    }

    if (provider.isEmpty) {
      return AppRefreshable(
        onRefresh: _refresh,
        child: EmptyState(
          icon: Icons.calendar_today_outlined,
          message: l10n.translate('no_routines_found'),
          subMessage: l10n.translate('no_routines_assigned'),
        ),
      );
    }

    if (provider.hasData) {
      return Column(
        children: [
          if (provider.isLoading)
            LinearProgressIndicator(
              minHeight: 2.h,
              color: AppColors.primary,
              backgroundColor: AppColors.borderOf(context),
            ),
          Expanded(child: _buildRoutineList(provider.data!, l10n)),
        ],
      );
    }

    return AppRefreshable(
      onRefresh: _refresh,
      child: EmptyState(
        icon: Icons.calendar_today_outlined,
        message: l10n.translate('no_routines_found'),
      ),
    );
  }

  Widget _buildRoutineList(RoutineResponse data, AppLocalizations l10n) {
    final studentProvider = context.watch<StudentProvider>();
    final selectedStudent = studentProvider.selectedStudent;

    List<ChildRoutine> routinesToShow = data.childrenRoutines;
    if (selectedStudent != null) {
      routinesToShow = data.childrenRoutines
          .where((r) => r.studentId == selectedStudent.studentId)
          .toList();
    }

    if (routinesToShow.isEmpty) {
      return AppRefreshable(
        onRefresh: _refresh,
        child: EmptyState(
          icon: Icons.calendar_today_outlined,
          message: l10n.translate('no_child_records'),
        ),
      );
    }

    return AppRefreshable(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
        children: [
          if (data.schoolName.trim().isNotEmpty) ...[
            Text(
              data.schoolName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.mutedOf(context),
              ),
            ),
            SizedBox(height: 12.h),
          ],
          ...routinesToShow.map((child) => _buildStudentRoutine(child, l10n)),
        ],
      ),
    );
  }

  List<String> _orderedDays() {
    final today = _englishToday();
    if (!_days.contains(today)) {
      return _days;
    }
    final start = _days.indexOf(today);
    return [..._days.sublist(start), ..._days.sublist(0, start)];
  }

  Widget _buildStudentRoutine(ChildRoutine child, AppLocalizations l10n) {
    final routinesByDay = <String, List<RoutineEntry>>{};
    for (final routine in child.routines) {
      routinesByDay.putIfAbsent(routine.day, () => []).add(routine);
    }
    final hasAnyDay = _orderedDays().any(
      (day) => (routinesByDay[day] ?? []).isNotEmpty,
    );

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: dashboardCardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            child.studentName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.inkOf(context),
            ),
          ),
          Text(
            child.classInfo,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.mutedOf(context),
            ),
          ),
          SizedBox(height: 12.h),
          if (!hasAnyDay)
            Text(
              l10n.translate('no_routines_found'),
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.mutedOf(context),
              ),
            )
          else
            ..._orderedDays().map((day) {
              final dayRoutines = routinesByDay[day] ?? [];
              if (dayRoutines.isEmpty) return const SizedBox.shrink();
              return _buildDaySection(day, dayRoutines, l10n);
            }),
        ],
      ),
    );
  }

  Widget _buildDaySection(
    String englishDay,
    List<RoutineEntry> routines,
    AppLocalizations l10n,
  ) {
    final isToday = englishDay == _englishToday();
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  l10n.translate(englishDay.toLowerCase()),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: isToday
                        ? AppColors.primary
                        : AppColors.inkOf(context),
                  ),
                ),
              ),
              if (isToday) ...[
                SizedBox(width: 8.w),
                Text(
                  l10n.translate('today'),
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: 8.h),
          ...routines.map((routine) => _buildRoutineRow(routine, l10n)),
        ],
      ),
    );
  }

  Widget _buildRoutineRow(RoutineEntry routine, AppLocalizations l10n) {
    final room = routine.roomNumber.trim();
    final showRoom = room.isNotEmpty && room != '---';
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_displayTime(routine.startTime)} – ${_displayTime(routine.endTime)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            routine.subject,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.inkOf(context),
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            routine.teacherName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.mutedOf(context),
            ),
          ),
          if (showRoom)
            Text(
              '${l10n.translate('room')}: $room',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.sp,
                color: AppColors.mutedOf(context),
              ),
            ),
        ],
      ),
    );
  }

  /// Shows a routine time on the 12-hour clock, for example `5:58 PM`.
  String _displayTime(String time) {
    final value = time.trim();
    if (value.isEmpty) return value;
    for (final pattern in ['HH:mm:ss', 'HH:mm', 'h:mm a', 'hh:mm a']) {
      try {
        final parsed = DateFormat(pattern).parseStrict(value);
        return DateFormat('h:mm a').format(parsed);
      } catch (_) {}
    }
    return value;
  }
}
