import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../data/models/teacher_routine_model.dart';
import '../../provider/teacher_routine_provider.dart';
import '../../../admin/presentation/widgets/admin_list_ui.dart';

class TeacherRoutineScreen extends StatefulWidget {
  const TeacherRoutineScreen({super.key});

  @override
  State<TeacherRoutineScreen> createState() => _TeacherRoutineScreenState();
}

class _TeacherRoutineScreenState extends State<TeacherRoutineScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _waitingForInitialLoad = true;

  List<String> _getDays(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return [
      localizations.translate('sunday'),
      localizations.translate('monday'),
      localizations.translate('tuesday'),
      localizations.translate('wednesday'),
      localizations.translate('thursday'),
      localizations.translate('saturday'),
    ];
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await context.read<TeacherRoutineProvider>().fetchRoutines();
      } finally {
        if (mounted) setState(() => _waitingForInitialLoad = false);
      }
    });
  }

  void _setInitialDay(List<String> days) {
    final today = DateFormat('EEEE').format(DateTime.now());
    final dayMap = {
      'Sunday': days[0],
      'Monday': days[1],
      'Tuesday': days[2],
      'Wednesday': days[3],
      'Thursday': days[4],
      'Saturday': days[5],
    };
    final index = days.indexWhere((d) => d == dayMap[today]);
    if (index != -1) {
      _tabController.index = index;
    } else if (today == 'Friday') {
      _tabController.index = 0;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  bool _isCurrentClass(TeacherRoutine routine) {
    final now = DateTime.now();
    try {
      final start = DateFormat("HH:mm:ss").parse(routine.startTime);
      final end = DateFormat("HH:mm:ss").parse(routine.endTime);
      final currentTime = DateTime(
        now.year,
        now.month,
        now.day,
        now.hour,
        now.minute,
      );
      final startTime = DateTime(
        now.year,
        now.month,
        now.day,
        start.hour,
        start.minute,
      );
      final endTime = DateTime(
        now.year,
        now.month,
        now.day,
        end.hour,
        end.minute,
      );

      return currentTime.isAfter(
            startTime.subtract(const Duration(minutes: 1)),
          ) &&
          currentTime.isBefore(endTime);
    } catch (e) {
      return false;
    }
  }

  bool _isUpcomingClass(TeacherRoutine routine) {
    final now = DateTime.now();
    try {
      final start = DateFormat("HH:mm:ss").parse(routine.startTime);
      final startTime = DateTime(
        now.year,
        now.month,
        now.day,
        start.hour,
        start.minute,
      );
      final currentTime = DateTime(
        now.year,
        now.month,
        now.day,
        now.hour,
        now.minute,
      );

      // Upcoming if starts within next hour
      return startTime.isAfter(currentTime) &&
          startTime.difference(currentTime).inMinutes <= 60;
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final days = _getDays(context);

    if (_tabController.length != days.length) {
      _tabController.dispose();
      _tabController = TabController(length: days.length, vsync: this);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _setInitialDay(days);
      });
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: localizations.translate('my_routine'),
            subtitle: localizations.translate('routine_week_hint'),
            showBackButton: true,
          ),
          _buildHeader(context, localizations),
          _buildDayTabs(context, days),
          Expanded(child: _buildRoutineContent(context, days)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations localizations) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Consumer<TeacherRoutineProvider>(
        builder: (context, provider, child) {
          final todayKey = DateFormat(
            'EEEE',
          ).format(DateTime.now()).toLowerCase();
          final routines = provider.getRoutinesForDay(
            DateFormat('EEEE').format(DateTime.now()),
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                localizations.translate(todayKey),
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkOf(context),
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                routines.isEmpty
                    ? localizations.translate('no_classes_today')
                    : '${routines.length} ${routines.length == 1 ? localizations.translate('class_today') : localizations.translate('classes_today')}',
                style: TextStyle(
                  fontSize: 13.sp,
                  color: AppColors.mutedOf(context),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDayTabs(BuildContext context, List<String> days) {
    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
      height: 50.h,
      decoration: dashboardCardDecoration(context),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        labelColor: AppColors.onPrimary,
        unselectedLabelColor:
            Theme.of(context).textTheme.bodySmall?.color ??
            AppColors.textSecondary,
        labelStyle: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: 13.sp,
          fontWeight: FontWeight.w500,
        ),
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(10.r),
          color: AppColors.primary,
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelPadding: EdgeInsets.symmetric(horizontal: 16.w),
        padding: EdgeInsets.all(4.w),
        tabAlignment: TabAlignment.start,
        dividerColor: Colors.transparent,
        tabs: days.map((day) {
          final today = DateFormat('EEEE').format(DateTime.now());
          final dayMap = {
            'Sunday': days[0],
            'Monday': days[1],
            'Tuesday': days[2],
            'Wednesday': days[3],
            'Thursday': days[4],
            'Saturday': days[5],
          };
          final isToday = day == dayMap[today];
          return Tab(
            height: 42.h,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(day),
                if (isToday) ...[
                  SizedBox(width: 6.w),
                  Container(
                    width: 6.w,
                    height: 6.w,
                    decoration: BoxDecoration(
                      color: AppColors.onPrimary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildRoutineContent(BuildContext context, List<String> days) {
    final localizations = AppLocalizations.of(context)!;
    return Consumer<TeacherRoutineProvider>(
      builder: (context, provider, child) {
        if (provider.routines.isEmpty &&
            (_waitingForInitialLoad || provider.isLoading) &&
            provider.errorMessage == null) {
          return LoadingShimmer.alignedList(itemCount: 5, itemHeight: 112);
        }

        if (provider.errorMessage != null && provider.routines.isEmpty) {
          return AppRefreshable(
            onRefresh: () => provider.fetchRoutines(),
            child: ErrorState(
              message: provider.errorMessage!,
              onRetry: () => provider.fetchRoutines(),
            ),
          );
        }

        return Column(
          children: [
            if (provider.isLoading)
              LinearProgressIndicator(
                minHeight: 2.h,
                color: AppColors.primary,
                backgroundColor: AppColors.borderOf(context),
              ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: days.map((day) {
                  final dayMap = {
                    localizations.translate('sunday'): 'Sunday',
                    localizations.translate('monday'): 'Monday',
                    localizations.translate('tuesday'): 'Tuesday',
                    localizations.translate('wednesday'): 'Wednesday',
                    localizations.translate('thursday'): 'Thursday',
                    localizations.translate('saturday'): 'Saturday',
                  };
                  final englishDay = dayMap[day] ?? day;
                  final routines = provider.getRoutinesForDay(englishDay);
                  if (routines.isEmpty) {
                    return AppRefreshable(
                      onRefresh: () => provider.fetchRoutines(),
                      child: _buildEmptyState(day, context),
                    );
                  }
                  return AppRefreshable(
                    onRefresh: () => provider.fetchRoutines(),
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                      itemCount: routines.length,
                      itemBuilder: (context, index) {
                        return _buildRoutineCard(
                          routines[index],
                          index,
                          context,
                        );
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState(String day, BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final today = DateFormat('EEEE').format(DateTime.now());
    final dayMap = {
      'Sunday': localizations.translate('sunday'),
      'Monday': localizations.translate('monday'),
      'Tuesday': localizations.translate('tuesday'),
      'Wednesday': localizations.translate('wednesday'),
      'Thursday': localizations.translate('thursday'),
      'Saturday': localizations.translate('saturday'),
    };
    final isToday = day == dayMap[today];

    return EmptyState(
      icon: isToday ? Icons.beach_access_rounded : Icons.event_busy_outlined,
      message: isToday
          ? localizations.translate('no_classes_today')
          : localizations.translate('no_classes_scheduled'),
      subMessage: isToday
          ? localizations.translate('enjoy_free_day')
          : '${localizations.translate('for_day')} $day',
    );
  }

  Widget _buildRoutineCard(
    TeacherRoutine routine,
    int index,
    BuildContext context,
  ) {
    final localizations = AppLocalizations.of(context)!;
    final isOngoing = _isCurrentClass(routine);
    final isUpcoming = !isOngoing && _isUpcomingClass(routine);

    final cardDecoration = dashboardCardDecoration(context).copyWith(
      border: Border.all(
        color: isOngoing
            ? AppColors.primary
            : isUpcoming
            ? AppColors.primary.withValues(alpha: 0.4)
            : AppColors.borderOf(context),
      ),
    );

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: cardDecoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            _showClassDetails(routine, context, localizations);
          },
          borderRadius: BorderRadius.circular(16.r),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with time and status
                Row(
                  children: [
                    // Time badge
                    Flexible(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 8.h,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? AppColors.borderDark
                              : AppColors.lightSage,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 16.sp,
                              color: AppColors.primary,
                            ),
                            SizedBox(width: 6.w),
                            Flexible(
                              child: Text(
                                '${_formatTime(routine.startTime)} - ${_formatTime(routine.endTime)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),

                    // Status badge
                    if (isOngoing)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6.w,
                              height: 6.w,
                              decoration: const BoxDecoration(
                                color: AppColors.onPrimary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: 5.w),
                            Text(
                              localizations.translate('ongoing'),
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.onPrimary,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (isUpcoming)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(
                            color: AppColors.warning.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          localizations.translate('next_label'),
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.warning,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                  ],
                ),

                SizedBox(height: 14.h),

                // Subject name
                Text(
                  routine.subject?.name ?? localizations.translate('unknown'),
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.inkOf(context),
                    letterSpacing: -0.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                SizedBox(height: 14.h),
                Divider(color: AppColors.borderOf(context), height: 1),
                SizedBox(height: 12.h),

                // Class and Room info
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoItem(
                        Icons.class_outlined,
                        localizations.translate('class_label'),
                        routine.routineClass?.name ??
                            localizations.translate('unknown'),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 30.h,
                      color: AppColors.borderOf(context),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: _buildInfoItem(
                        Icons.meeting_room_outlined,
                        localizations.translate('room'),
                        routine.roomNumber ??
                            localizations.translate('not_available'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18.sp,
          color:
              Theme.of(context).textTheme.bodySmall?.color ??
              AppColors.textSecondary,
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.sp,
                  color:
                      Theme.of(
                        context,
                      ).textTheme.bodySmall?.color?.withOpacity(0.7) ??
                      AppColors.mutedOf(context),
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color:
                      Theme.of(context).textTheme.bodyMedium?.color ??
                      AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showClassDetails(
    TeacherRoutine routine,
    BuildContext context,
    AppLocalizations localizations,
  ) {
    guardAdminBottomSheet(
      () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24.r),
              topRight: Radius.circular(24.r),
            ),
          ),
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors.borderOf(context),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              SizedBox(height: 24.h),

              Text(
                routine.subject?.name ?? localizations.translate('unknown'),
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color:
                      Theme.of(context).textTheme.titleLarge?.color ??
                      AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24.h),

              _buildDetailRow(
                Icons.schedule_rounded,
                localizations.translate('time'),
                '${_formatTime(routine.startTime)} - ${_formatTime(routine.endTime)}',
              ),
              SizedBox(height: 16.h),
              _buildDetailRow(
                Icons.class_outlined,
                localizations.translate('class_label'),
                routine.routineClass?.name ??
                    localizations.translate('unknown'),
              ),
              SizedBox(height: 16.h),
              _buildDetailRow(
                Icons.meeting_room_outlined,
                localizations.translate('room'),
                routine.roomNumber ?? localizations.translate('not_available'),
              ),

              SizedBox(height: 24.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color:
                        Theme.of(context).textTheme.bodySmall?.color ??
                        AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color:
                        Theme.of(context).textTheme.bodyLarge?.color ??
                        AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(String time) {
    final value = time.trim();
    for (final pattern in ['HH:mm:ss', 'HH:mm', 'h:mm a', 'hh:mm a']) {
      try {
        final parsed = DateFormat(pattern).parseStrict(value);
        return DateFormat('h:mm a').format(parsed);
      } catch (_) {}
    }
    return time;
  }
}
