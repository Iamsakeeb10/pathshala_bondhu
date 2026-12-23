import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../shared/localization/app_localizations.dart';
import '../../../shared/utils/app_colors.dart';
import '../../../shared/utils/selected_child.dart';
import '../../../shared/widgets/app_list_row.dart';
import '../../../shared/widgets/app_refreshable.dart';
import '../../../shared/widgets/child_chip.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../../shared/widgets/dashboard_widgets.dart';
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
  bool _waitingForInitialLoad = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await context.read<ResultProvider>().fetchResults();
      } finally {
        if (mounted) setState(() => _waitingForInitialLoad = false);
      }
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
            subtitle: selectedChildName(context),
            showBackButton: true,
          ),
          Expanded(
            child: Consumer<ResultProvider>(
              builder: (context, provider, child) {
                return Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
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
    Future<void> refresh() => provider.fetchResults();

    if (provider.resultResponse == null &&
        (_waitingForInitialLoad || provider.isLoading) &&
        provider.error == null) {
      return LoadingShimmer.alignedList(itemCount: 3);
    }

    if (provider.error != null && provider.resultResponse == null) {
      return AppRefreshable(
        onRefresh: refresh,
        child: ErrorState(
          message: provider.error!,
          onRetry: () => provider.fetchResults(),
        ),
      );
    }

    if (!provider.hasResults) {
      return AppRefreshable(
        onRefresh: refresh,
        child: EmptyState(
          icon: Icons.emoji_events_outlined,
          message: localizations.translate('no_results_found'),
          subMessage: localizations.translate('no_results_available'),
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
        Expanded(child: _buildResultsList(provider.resultResponse!, context)),
      ],
    );
  }

  Widget _buildResultsList(ResultResponse data, BuildContext context) {
    final studentProvider = context.watch<StudentProvider>();
    final selectedStudent = studentProvider.selectedStudent;
    final localizations = AppLocalizations.of(context)!;

    final resultsToShow = recordsForSelectedChild(
      records: data.childrenResults,
      selected: selectedStudent,
      studentIdOf: (child) => child.studentId,
    );

    if (resultsToShow.isEmpty) {
      return AppRefreshable(
        onRefresh: () => context.read<ResultProvider>().fetchResults(),
        child: EmptyState(
          icon: Icons.emoji_events_outlined,
          message: localizations.translate('no_child_records'),
        ),
      );
    }

    return AppRefreshable(
      onRefresh: () => context.read<ResultProvider>().fetchResults(),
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
    final semesterResults = uniqueSemesterResults(child);
    final annualResults = uniqueAnnualResults(child, semesterResults);
    final hasAnyResult =
        exams.isNotEmpty ||
        semesterResults.isNotEmpty ||
        annualResults.isNotEmpty;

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
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.inkOf(context),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            '${child.classInfo} · ${localizations.translate('academic_session')}: ${child.academicSession}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.mutedOf(context),
            ),
          ),
          SizedBox(height: 16.h),
          if (!hasAnyResult)
            Text(
              localizations.translate('no_results_available'),
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.mutedOf(context),
              ),
            )
          else ...[
            ...exams.map((exam) => _buildExamCard(exam, context)),
            if (semesterResults.isNotEmpty) ...[
              _buildSectionTitle(
                localizations.translate('semester_results'),
                context,
              ),
              ...semesterResults.map(
                (result) => _buildSemesterCard(
                  result,
                  context,
                  fallbackTitle: localizations.translate('semester_results'),
                ),
              ),
            ],
            if (annualResults.isNotEmpty) ...[
              _buildSectionTitle(
                localizations.translate('annual_result'),
                context,
              ),
              ...annualResults.map(
                (result) => _buildSemesterCard(
                  result,
                  context,
                  fallbackTitle: localizations.translate('annual_result'),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.mutedOf(context),
        ),
      ),
    );
  }

  Widget _buildExamCard(ExamResult exam, BuildContext context) {
    return _buildResultCard(
      context: context,
      title: exam.examName,
      totalMarks: '${exam.totalMarks}',
      averageGpa: exam.averageGpa,
      status: exam.status,
      subjects: exam.subjects,
    );
  }

  Widget _buildSemesterCard(
    SemesterResult result,
    BuildContext context, {
    required String fallbackTitle,
  }) {
    final obtained = result.obtainedMarks;
    final totalValue = obtained != null && result.totalMarks > 0
        ? '${_formatNumber(obtained)} / ${_formatNumber(result.totalMarks)}'
        : _formatNumber(result.totalMarks);
    return _buildResultCard(
      context: context,
      title: result.name.trim().isEmpty ? fallbackTitle : result.name,
      totalMarks: totalValue,
      averageGpa: result.averageGpa,
      status: result.status,
      subjects: result.subjects,
    );
  }

  Widget _buildResultCard({
    required BuildContext context,
    required String title,
    required String totalMarks,
    required double averageGpa,
    required String status,
    required List<SubjectResult> subjects,
  }) {
    final localizations = AppLocalizations.of(context)!;
    final passed = status.toLowerCase() == 'passed';
    final statusLabel = passed
        ? localizations.translate('passed')
        : status.toLowerCase() == 'failed'
        ? localizations.translate('failed')
        : status;

    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkOf(context),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              if (status.trim().isNotEmpty)
                AppStatusChip(label: statusLabel, positive: passed),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: _buildStat(
                  localizations.translate('total_marks'),
                  totalMarks,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _buildStat(
                  localizations.translate('grade'),
                  averageGpa.toStringAsFixed(2),
                ),
              ),
            ],
          ),
          if (subjects.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Text(
              localizations.translate('subject_wise_results'),
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.mutedOf(context),
              ),
            ),
            SizedBox(height: 8.h),
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColors.borderOf(context)),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (var i = 0; i < subjects.length; i++) ...[
                    _buildSubjectRow(subjects[i], context),
                    if (i != subjects.length - 1)
                      Divider(height: 1, color: AppColors.borderOf(context)),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatNumber(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(2);
  }

  Widget _buildStat(String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: isDark ? AppColors.borderDark : AppColors.lightSage,
        borderRadius: BorderRadius.circular(12.r),
      ),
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
          SizedBox(height: 2.h),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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
    return Padding(
      padding: EdgeInsets.all(12.w),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject.subject,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkOf(context),
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  '${localizations.translate('marks')}: ${subject.marks} · GPA: ${subject.gpa}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.mutedOf(context),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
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
