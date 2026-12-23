import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/utils/selected_child.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/app_surface_dropdown.dart';
import '../../../../shared/widgets/child_chip.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../students/provider/student_provider.dart';
import '../data/models/attendance_models.dart';
import '../provider/attendance_provider.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  static const _monthKeys = [
    'january',
    'february',
    'march',
    'april',
    'may',
    'june',
    'july',
    'august',
    'september',
    'october',
    'november',
    'december',
  ];
  bool _waitingForInitialLoad = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await context.read<AttendanceProvider>().fetchAttendance();
      } finally {
        if (mounted) setState(() => _waitingForInitialLoad = false);
      }
    });
  }

  String _statusLabel(String status, AppLocalizations l10n) {
    switch (status.toLowerCase()) {
      case 'present':
        return l10n.translate('present');
      case 'absent':
        return l10n.translate('absent');
      case 'late':
        return l10n.translate('late');
      case 'leave':
        return l10n.translate('leave');
      case 'excused':
        return l10n.translate('excused');
      default:
        return status;
    }
  }

  Color _statusColor(String status, BuildContext context) {
    switch (status.toLowerCase()) {
      case 'present':
        return AppColors.primary;
      case 'absent':
        return AppColors.error;
      default:
        return AppColors.mutedOf(context);
    }
  }

  IconData _statusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'present':
        return Icons.check_circle_outline;
      case 'late':
        return Icons.schedule_outlined;
      case 'leave':
        return Icons.event_busy_outlined;
      case 'excused':
        return Icons.verified_outlined;
      default:
        return Icons.cancel_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('attendance'),
            subtitle: selectedChildName(context),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
            child: const ChildChip(),
          ),
          Expanded(
            child: Consumer<AttendanceProvider>(
              builder: (context, provider, child) {
                return Column(
                  children: [
                    _filters(provider, l10n),
                    Expanded(child: _content(provider, l10n)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filters(AttendanceProvider provider, AppLocalizations l10n) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      child: Row(
        children: [
          Expanded(
            child: AppSurfaceDropdown<int>(
              value: provider.selectedMonth,
              items: List.generate(12, (index) {
                return DropdownMenuItem(
                  value: index + 1,
                  child: Text(
                    l10n.translate(_monthKeys[index]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }),
              onChanged: (value) {
                if (value != null) provider.setMonth(value);
              },
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: AppSurfaceDropdown<int>(
              value: provider.selectedYear,
              items: List.generate(5, (i) => DateTime.now().year - 2 + i)
                  .map(
                    (year) => DropdownMenuItem(
                      value: year,
                      child: Text(year.toString()),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) provider.setYear(value);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(AttendanceProvider provider, AppLocalizations l10n) {
    Future<void> refresh() => provider.fetchAttendance();
    final firstLoad =
        !provider.hasData &&
        (_waitingForInitialLoad || provider.isLoading) &&
        provider.errorMessage == null;

    if (firstLoad) {
      return LoadingShimmer.alignedList(itemCount: 4);
    }
    if (provider.errorMessage != null && !provider.hasData) {
      return AppRefreshable(
        onRefresh: refresh,
        child: ErrorState(
          message: provider.errorMessage!,
          onRetry: provider.retry,
        ),
      );
    }
    if (provider.isEmpty || !provider.hasData) {
      return AppRefreshable(
        onRefresh: refresh,
        child: EmptyState(
          icon: Icons.event_available_outlined,
          message: l10n.translate('no_classes_scheduled'),
        ),
      );
    }

    final selected = context.watch<StudentProvider>().selectedStudent;
    var children = provider.data!.childrenAttendance;
    if (selected != null) {
      children = children
          .where((a) => a.studentId == selected.studentId)
          .toList();
    }

    if (children.isEmpty) {
      return AppRefreshable(
        onRefresh: refresh,
        child: EmptyState(
          icon: Icons.event_available_outlined,
          message: l10n.translate('no_child_records'),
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
          child: AppRefreshable(
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
              children: children
                  .map((child) => _childBlock(child, l10n))
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _childBlock(ChildAttendance child, AppLocalizations l10n) {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final locale = Localizations.localeOf(context).toString();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: dashboardCardDecoration(context),
          child: Row(
            children: [
              _stat(l10n.translate('present'), '${child.summary.present}'),
              _stat(l10n.translate('absent'), '${child.summary.absent}'),
              _stat(l10n.translate('late'), '${child.summary.late}'),
              _stat(l10n.translate('attendance'), child.summary.attendanceRate),
            ],
          ),
        ),
        SizedBox(height: 12.h),
        Container(
          decoration: dashboardCardDecoration(context),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < child.attendanceLog.length; i++) ...[
                _logRow(child.attendanceLog[i], l10n, today, locale),
                if (i != child.attendanceLog.length - 1)
                  Divider(height: 1, color: AppColors.borderOf(context)),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _stat(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.inkOf(context),
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.sp,
              color: AppColors.mutedOf(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _logRow(
    AttendanceLog log,
    AppLocalizations l10n,
    String today,
    String locale,
  ) {
    DateTime? date;
    try {
      date = DateTime.parse(log.date);
    } catch (_) {}
    final isToday = log.date.startsWith(today);
    final color = _statusColor(log.status, context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    String formattedDate = log.date;
    if (date != null) {
      try {
        formattedDate = DateFormat.yMMMMd(locale).format(date);
      } catch (_) {
        formattedDate = DateFormat('d MMMM yyyy').format(date);
      }
    }

    return Container(
      color: isToday
          ? (isDark
                ? AppColors.borderDark.withValues(alpha: 0.5)
                : AppColors.lightSage.withValues(alpha: 0.5))
          : null,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          Icon(_statusIcon(log.status), color: color, size: 20.sp),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              formattedDate,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: isToday ? FontWeight.w600 : FontWeight.w500,
                color: AppColors.inkOf(context),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            _statusLabel(log.status, l10n),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
