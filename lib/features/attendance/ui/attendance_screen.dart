import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/child_chip.dart';
import '../../../../shared/widgets/custom_appbar.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AttendanceProvider>().fetchAttendance();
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
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'present':
        return AppColors.primary;
      case 'absent':
        return AppColors.error;
      default:
        return AppColors.mutedGreenGray;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(title: l10n.translate('attendance')),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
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
            child: DropdownButton<int>(
              value: provider.selectedMonth,
              isExpanded: true,
              items: List.generate(12, (index) {
                return DropdownMenuItem(
                  value: index + 1,
                  child: Text(l10n.translate(_monthKeys[index])),
                );
              }),
              onChanged: (value) {
                if (value != null) provider.setMonth(value);
              },
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: DropdownButton<int>(
              value: provider.selectedYear,
              isExpanded: true,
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
    if (provider.isLoading) {
      return Padding(
        padding: EdgeInsets.all(16.w),
        child: LoadingShimmer.list(itemCount: 4),
      );
    }
    if (provider.errorMessage != null) {
      return ErrorState(
        message: provider.errorMessage!,
        onRetry: provider.retry,
      );
    }
    if (provider.isEmpty) {
      return EmptyState(
        icon: Icons.event_available_outlined,
        message: l10n.translate('no_classes_scheduled'),
      );
    }
    if (!provider.hasData) return const SizedBox.shrink();

    final selected = context.watch<StudentProvider>().selectedStudent;
    var children = provider.data!.childrenAttendance;
    if (selected != null) {
      children = children
          .where((a) => a.studentId == selected.studentId)
          .toList();
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: provider.fetchAttendance,
      child: ListView(
        padding: EdgeInsets.all(16.w),
        children: children.map((child) => _childBlock(child, l10n)).toList(),
      ),
    );
  }

  Widget _childBlock(ChildAttendance child, AppLocalizations l10n) {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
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
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              for (var i = 0; i < child.attendanceLog.length; i++) ...[
                _logRow(child.attendanceLog[i], l10n, today),
                if (i != child.attendanceLog.length - 1)
                  const Divider(height: 1),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.inkOf(context),
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12.sp, color: AppColors.mutedOf(context)),
        ),
      ],
    );
  }

  Widget _logRow(AttendanceLog log, AppLocalizations l10n, String today) {
    DateTime? date;
    try {
      date = DateTime.parse(log.date);
    } catch (_) {}
    final isToday = log.date.startsWith(today);
    final color = _statusColor(log.status);

    return Container(
      color: isToday ? AppColors.lightSage.withValues(alpha: 0.5) : null,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          Icon(
            log.status.toLowerCase() == 'present'
                ? Icons.check_circle_outline
                : Icons.cancel_outlined,
            color: color,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              date != null ? DateFormat('d MMMM yyyy').format(date) : log.date,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: isToday ? FontWeight.w600 : FontWeight.w500,
                color: AppColors.inkOf(context),
              ),
            ),
          ),
          Text(
            _statusLabel(log.status, l10n),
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
