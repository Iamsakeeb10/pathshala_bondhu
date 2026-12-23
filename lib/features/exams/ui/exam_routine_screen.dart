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
import '../data/models/exam_routine_models.dart';
import '../provider/exam_routine_provider.dart';

/// Parent exam routine, dates first, quiet rows.
class ExamRoutineScreen extends StatefulWidget {
  const ExamRoutineScreen({super.key});

  @override
  State<ExamRoutineScreen> createState() => _ExamRoutineScreenState();
}

class _ExamRoutineScreenState extends State<ExamRoutineScreen> {
  static const _englishWeekdays = [
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
    'sunday',
  ];

  bool _waitingForInitialLoad = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await context.read<ExamRoutineProvider>().fetchExamRoutines();
      } finally {
        if (mounted) setState(() => _waitingForInitialLoad = false);
      }
    });
  }

  Future<void> _refresh() {
    return context.read<ExamRoutineProvider>().fetchExamRoutines(
      forceRefresh: true,
    );
  }

  DateTime? _parseDate(String raw) {
    try {
      return DateTime.parse(raw);
    } catch (_) {
      return null;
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
            title: l10n.translate('exam_routine'),
            subtitle: selectedChildName(context),
            showBackButton: true,
          ),
          Expanded(
            child: Consumer<ExamRoutineProvider>(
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

  Widget _body(ExamRoutineProvider provider, AppLocalizations l10n) {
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
          icon: Icons.event_note_outlined,
          message: l10n.translate('no_exam_routines_found'),
          subMessage: l10n.translate('no_exam_routines_assigned'),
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
          Expanded(child: _buildExamRoutineList(provider.data!, l10n)),
        ],
      );
    }

    return AppRefreshable(
      onRefresh: _refresh,
      child: EmptyState(
        icon: Icons.event_note_outlined,
        message: l10n.translate('no_exam_routines_found'),
      ),
    );
  }

  Widget _buildExamRoutineList(
    ExamRoutineResponse data,
    AppLocalizations l10n,
  ) {
    final studentProvider = context.watch<StudentProvider>();
    final selectedStudent = studentProvider.selectedStudent;

    List<ChildExamRoutine> routinesToShow = data.childrenExamRoutines;
    if (selectedStudent != null) {
      routinesToShow = data.childrenExamRoutines
          .where((r) => r.studentId == selectedStudent.studentId)
          .toList();
    }

    if (routinesToShow.isEmpty) {
      return AppRefreshable(
        onRefresh: _refresh,
        child: EmptyState(
          icon: Icons.event_note_outlined,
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
          ...routinesToShow.map((child) => _buildStudentExam(child, l10n)),
        ],
      ),
    );
  }

  Widget _buildStudentExam(ChildExamRoutine child, AppLocalizations l10n) {
    final exams = [...child.examRoutines]
      ..sort((a, b) {
        final aDate = _parseDate(a.date);
        final bDate = _parseDate(b.date);
        if (aDate != null && bDate != null) return aDate.compareTo(bDate);
        return a.date.compareTo(b.date);
      });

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
          if (exams.isEmpty)
            Text(
              l10n.translate('no_exam_routines_found'),
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.mutedOf(context),
              ),
            )
          else
            ...exams.map((exam) => _buildExamRow(exam, l10n)),
          Text(
            '${l10n.translate('total_exams')}: ${exams.length}',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExamRow(ExamEntry exam, AppLocalizations l10n) {
    final examDate = _parseDate(exam.date);
    final locale = Localizations.localeOf(context).toString();
    String formattedDate = exam.date;
    if (examDate != null) {
      try {
        formattedDate = DateFormat.yMMMd(locale).format(examDate);
      } catch (_) {
        formattedDate = DateFormat('dd/MM/yyyy').format(examDate);
      }
    }
    final dayName = examDate != null
        ? l10n.translate(_englishWeekdays[examDate.weekday - 1])
        : '';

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
            exam.subject,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.inkOf(context),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            exam.examName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.mutedOf(context),
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            dayName.isEmpty ? formattedDate : '$formattedDate · $dayName',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          Text(
            '${_displayTime(exam.startTime)} – ${_displayTime(exam.endTime)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.mutedOf(context),
            ),
          ),
          if (exam.roomNumber.trim().isNotEmpty)
            Text(
              '${l10n.translate('room')}: ${exam.roomNumber}',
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

  /// Shows an exam time on the 12-hour clock, for example `5:58 PM`.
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
