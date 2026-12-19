import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/child_chip.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../shared/widgets/custom_appbar.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RoutineProvider>().fetchRoutines();
    });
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
            showBackButton: true,
          ),
          Expanded(
            child: Consumer<RoutineProvider>(
              builder: (context, provider, child) {
                return Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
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
    if (provider.isLoading) {
      return Padding(
        padding: EdgeInsets.all(16.w),
        child: LoadingShimmer.list(itemCount: 5),
      );
    }

    if (provider.errorMessage != null) {
      return ErrorState(
        message: provider.errorMessage!,
        onRetry: provider.retry,
      );
    }

    if (provider.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async {
          await context.read<RoutineProvider>().fetchRoutines();
        },
        color: AppColors.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: EmptyState(
              icon: Icons.calendar_today_outlined,
              message: l10n.translate('no_routines_found'),
              subMessage: l10n.translate('no_routines_assigned'),
            ),
          ),
        ),
      );
    }

    if (provider.hasData) {
      return _buildRoutineList(provider.data!, l10n);
    }

    return const SizedBox.shrink();
  }

  Widget _buildRoutineList(RoutineResponse data, AppLocalizations l10n) {
    final studentProvider = context.watch<StudentProvider>();
    final selectedStudent = studentProvider.selectedStudent;

    List<ChildRoutine> routinesToShow = data.childrenRoutines;
    if (selectedStudent != null) {
      final filtered = data.childrenRoutines
          .where((r) => r.studentId == selectedStudent.studentId)
          .toList();
      if (filtered.isNotEmpty) {
        routinesToShow = filtered;
      }
    }

    return RefreshIndicator(
      onRefresh: () async {
        await context.read<RoutineProvider>().fetchRoutines();
      },
      color: AppColors.primary,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
        children: [
          Text(
            data.schoolName,
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.mutedOf(context),
            ),
          ),
          SizedBox(height: 12.h),
          ...routinesToShow.map((child) => _buildStudentRoutine(child, l10n)),
        ],
      ),
    );
  }

  List<String> _orderedDays() {
    final today = DateFormat('EEEE').format(DateTime.now());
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

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            child.studentName,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.inkOf(context),
            ),
          ),
          Text(
            child.classInfo,
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.mutedOf(context),
            ),
          ),
          SizedBox(height: 12.h),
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
    final today = DateFormat('EEEE').format(DateTime.now());
    final isToday = englishDay == today;
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                l10n.translate(englishDay.toLowerCase()),
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: isToday
                      ? AppColors.primary
                      : AppColors.inkOf(context),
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
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.borderDark
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${routine.startTime} – ${routine.endTime}',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            routine.subject,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.inkOf(context),
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            routine.teacherName,
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.mutedOf(context),
            ),
          ),
          if (routine.roomNumber != '---')
            Text(
              '${l10n.translate('room')}: ${routine.roomNumber}',
              style: TextStyle(
                fontSize: 13.sp,
                color: AppColors.mutedOf(context),
              ),
            ),
        ],
      ),
    );
  }
}
