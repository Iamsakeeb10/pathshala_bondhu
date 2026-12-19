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
import '../../../students/provider/student_provider.dart';
import '../../data/models/parent_diary_model.dart';
import '../../provider/parent_diary_provider.dart';

class ParentDiaryScreen extends StatefulWidget {
  final String studentId;

  const ParentDiaryScreen({super.key, required this.studentId});

  @override
  State<ParentDiaryScreen> createState() => _ParentDiaryScreenState();
}

class _ParentDiaryScreenState extends State<ParentDiaryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final students = context.read<StudentProvider>();
      final id = widget.studentId.isNotEmpty
          ? widget.studentId
          : students.selectedStudent?.studentId ?? '';
      final provider = context.read<ParentDiaryProvider>();
      provider.setSelectedStudent(id);
      provider.fetchDiaries();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(title: l10n.translate('diary')),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
            child: const ChildChip(),
          ),
          _dateStrip(),
          Expanded(
            child: Consumer<ParentDiaryProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (provider.errorMessage != null) {
                  return ErrorState(
                    message: provider.errorMessage!,
                    onRetry: provider.fetchDiaries,
                  );
                }
                final diaries = provider.currentStudentDiaries;
                if (diaries.isEmpty) {
                  return EmptyState(
                    icon: Icons.menu_book_outlined,
                    message: l10n.translate('no_diary_recent'),
                    subMessage: l10n.translate('select_date'),
                  );
                }
                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: provider.fetchDiaries,
                  child: ListView.separated(
                    padding: EdgeInsets.all(16.w),
                    itemCount: diaries.length,
                    separatorBuilder: (_, __) => SizedBox(height: 8.h),
                    itemBuilder: (context, index) =>
                        _diaryCard(diaries[index], l10n),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateStrip() {
    return Consumer<ParentDiaryProvider>(
      builder: (context, provider, _) {
        final days = List.generate(
          14,
          (i) => DateTime.now().subtract(Duration(days: i)),
        );
        return SizedBox(
          height: 72.h,
          child: ListView.separated(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
            scrollDirection: Axis.horizontal,
            itemCount: days.length,
            separatorBuilder: (_, __) => SizedBox(width: 8.w),
            itemBuilder: (context, index) {
              final day = days[index];
              final selected = DateUtils.isSameDay(day, provider.selectedDate);
              return InkWell(
                onTap: () => provider.setSelectedDate(day),
                borderRadius: BorderRadius.circular(10.r),
                child: Container(
                  width: 56.w,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primary
                        : AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: selected ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormat('E').format(day),
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: selected
                              ? AppColors.white
                              : AppColors.mutedOf(context),
                        ),
                      ),
                      Text(
                        '${day.day}',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? AppColors.white
                              : AppColors.inkOf(context),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _diaryCard(ParentDiaryEntry diary, AppLocalizations l10n) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            diary.subject,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            diary.title,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.inkOf(context),
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            diary.description,
            style: TextStyle(
              fontSize: 14.sp,
              height: 1.45,
              color: AppColors.mutedOf(context),
            ),
          ),
          if (diary.submissionDate.isNotEmpty) ...[
            SizedBox(height: 10.h),
            Text(
              '${l10n.translate('submission_date')}: ${_formatDate(diary.submissionDate)}',
              style: TextStyle(
                fontSize: 13.sp,
                color: AppColors.mutedOf(context),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      return DateFormat('d MMMM yyyy').format(DateTime.parse(dateStr));
    } catch (_) {
      return dateStr;
    }
  }
}
