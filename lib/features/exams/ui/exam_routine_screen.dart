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
import '../data/models/exam_routine_models.dart';
import '../provider/exam_routine_provider.dart';

/// Parent exam routine, dates first, quiet rows.
class ExamRoutineScreen extends StatefulWidget {
  const ExamRoutineScreen({super.key});

  @override
  State<ExamRoutineScreen> createState() => _ExamRoutineScreenState();
}

class _ExamRoutineScreenState extends State<ExamRoutineScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExamRoutineProvider>().fetchExamRoutines();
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
            title: l10n.translate('exam_routine'),
            showBackButton: true,
          ),
          Expanded(
            child: Consumer<ExamRoutineProvider>(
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

  Widget _body(ExamRoutineProvider provider, AppLocalizations l10n) {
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
          await context.read<ExamRoutineProvider>().fetchExamRoutines();
        },
        color: AppColors.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: EmptyState(
              icon: Icons.event_note_outlined,
              message: l10n.translate('no_exam_routines_found'),
              subMessage: l10n.translate('no_exam_routines_assigned'),
            ),
          ),
        ),
      );
    }

    if (provider.hasData) {
      return _buildExamRoutineList(provider.data!, l10n);
    }

    return const SizedBox.shrink();
  }

  Widget _buildExamRoutineList(
    ExamRoutineResponse data,
    AppLocalizations l10n,
  ) {
    final studentProvider = context.watch<StudentProvider>();
    final selectedStudent = studentProvider.selectedStudent;

    List<ChildExamRoutine> routinesToShow = data.childrenExamRoutines;
    if (selectedStudent != null) {
      final filtered = data.childrenExamRoutines
          .where((r) => r.studentId == selectedStudent.studentId)
          .toList();
      if (filtered.isNotEmpty) {
        routinesToShow = filtered;
      }
    }

    return RefreshIndicator(
      onRefresh: () async {
        await context.read<ExamRoutineProvider>().fetchExamRoutines();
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
          ...routinesToShow.map((child) => _buildStudentExam(child, l10n)),
        ],
      ),
    );
  }

  Widget _buildStudentExam(ChildExamRoutine child, AppLocalizations l10n) {
    final exams = [...child.examRoutines]
      ..sort((a, b) => a.date.compareTo(b.date));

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
    DateTime? examDate;
    try {
      examDate = DateTime.parse(exam.date);
    } catch (_) {}

    final formattedDate = examDate != null
        ? DateFormat('dd/MM/yyyy').format(examDate)
        : exam.date;
    final dayName = examDate != null
        ? l10n.translate(DateFormat('EEEE').format(examDate).toLowerCase())
        : '';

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
            exam.subject,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.inkOf(context),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            exam.examName,
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.mutedOf(context),
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            dayName.isEmpty ? formattedDate : '$formattedDate · $dayName',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          Text(
            '${exam.startTime} – ${exam.endTime}',
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.mutedOf(context),
            ),
          ),
          Text(
            '${l10n.translate('room')}: ${exam.roomNumber}',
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
