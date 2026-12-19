import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../shared/localization/app_localizations.dart';
import '../../../shared/utils/app_colors.dart';
import '../../../shared/widgets/app_list_row.dart';
import '../../../shared/widgets/child_chip.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../../students/provider/student_provider.dart';
import '../data/models/result_models.dart';
import '../provider/result_provider.dart';

/// Parent results: latest exam first, subject rows, grade as text.
class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ResultProvider>().fetchResults();
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: localizations.translate('result'),
            showBackButton: true,
          ),
          Expanded(
            child: Consumer<ResultProvider>(
              builder: (context, provider, child) {
                return Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                      child: const ChildChip(),
                    ),
                    Expanded(child: _buildContent(provider, context)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(ResultProvider provider, BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    if (provider.isLoading) {
      return Padding(
        padding: EdgeInsets.all(16.w),
        child: LoadingShimmer.list(itemCount: 3),
      );
    }

    if (provider.error != null) {
      return ErrorState(
        message: provider.error!,
        onRetry: () => provider.fetchResults(),
      );
    }

    if (!provider.hasResults) {
      return RefreshIndicator(
        onRefresh: () async {
          await provider.fetchResults();
        },
        color: AppColors.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: EmptyState(
              icon: Icons.emoji_events_outlined,
              message: localizations.translate('no_results_found'),
              subMessage: localizations.translate('no_results_available'),
            ),
          ),
        ),
      );
    }

    return _buildResultsList(provider.resultResponse!, context);
  }

  Widget _buildResultsList(ResultResponse data, BuildContext context) {
    final studentProvider = context.watch<StudentProvider>();
    final selectedStudent = studentProvider.selectedStudent;

    List<ChildResult> resultsToShow = data.childrenResults;
    if (selectedStudent != null) {
      final filtered = data.childrenResults
          .where((r) => r.studentId == selectedStudent.studentId)
          .toList();
      if (filtered.isNotEmpty) {
        resultsToShow = filtered;
      }
    }

    return RefreshIndicator(
      onRefresh: () async {
        await context.read<ResultProvider>().fetchResults();
      },
      color: AppColors.primary,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
        itemCount: resultsToShow.length,
        itemBuilder: (context, index) {
          return _buildStudentResults(resultsToShow[index], context);
        },
      ),
    );
  }

  Widget _buildStudentResults(ChildResult child, BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final exams = [...child.exams].reversed.toList();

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
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.inkOf(context),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            '${child.classInfo} · ${localizations.translate('academic_session')}: ${child.academicSession}',
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.mutedOf(context),
            ),
          ),
          SizedBox(height: 16.h),
          if (exams.isEmpty)
            Text(
              localizations.translate('no_results_available'),
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.mutedOf(context),
              ),
            )
          else
            ...exams.map((exam) => _buildExamCard(exam, context)),
        ],
      ),
    );
  }

  Widget _buildExamCard(ExamResult exam, BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final passed = exam.status.toLowerCase() == 'passed';
    final statusLabel = passed
        ? localizations.translate('passed')
        : exam.status.toLowerCase() == 'failed'
        ? localizations.translate('failed')
        : exam.status;

    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  exam.examName,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkOf(context),
                  ),
                ),
              ),
              AppStatusChip(label: statusLabel, positive: passed),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: _buildStat(
                  localizations.translate('total_marks'),
                  '${exam.totalMarks}',
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _buildStat(
                  localizations.translate('grade'),
                  exam.averageGpa.toStringAsFixed(2),
                ),
              ),
            ],
          ),
          if (exam.subjects.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Text(
              localizations.translate('subject_wise_results'),
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.mutedOf(context),
              ),
            ),
            SizedBox(height: 8.h),
            ...exam.subjects.map(
              (subject) => _buildSubjectRow(subject, context),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.borderDark
            : AppColors.lightSage,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.inkOf(context),
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.mutedOf(context),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectRow(SubjectResult subject, BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Container(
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
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject.subject,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkOf(context),
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  '${localizations.translate('marks')}: ${subject.marks} · GPA: ${subject.gpa}',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.mutedOf(context),
                  ),
                ),
              ],
            ),
          ),
          Text(
            subject.grade,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
