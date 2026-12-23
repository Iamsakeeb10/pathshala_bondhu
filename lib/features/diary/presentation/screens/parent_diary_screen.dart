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
import '../../../students/provider/student_provider.dart';
import '../../data/models/parent_diary_model.dart';
import '../../provider/parent_diary_provider.dart';
import '../../utils/diary_attachment.dart';

class ParentDiaryScreen extends StatefulWidget {
  final String studentId;

  const ParentDiaryScreen({super.key, required this.studentId});

  @override
  State<ParentDiaryScreen> createState() => _ParentDiaryScreenState();
}

class _ParentDiaryScreenState extends State<ParentDiaryScreen> {
  String? _syncedStudentId;
  bool _waitingForInitialLoad = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncSelectedChild(force: true);
    });
  }

  Future<void> _syncSelectedChild({bool force = false}) async {
    final students = context.read<StudentProvider>();
    final selected = students.selectedStudent;
    final selectedId = selected?.studentId;
    final id = (selectedId != null && selectedId.isNotEmpty)
        ? selectedId
        : widget.studentId;
    if (!force && id == _syncedStudentId) return;
    _syncedStudentId = id;
    final provider = context.read<ParentDiaryProvider>();
    if (selected != null) {
      provider.setSelectedChild(selected);
    } else {
      provider.setSelectedStudent(id);
    }
    if (mounted) setState(() => _waitingForInitialLoad = true);
    try {
      await provider.fetchDiaries();
    } finally {
      if (mounted && _syncedStudentId == id) {
        setState(() => _waitingForInitialLoad = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selectedId = context
        .watch<StudentProvider>()
        .selectedStudent
        ?.studentId;
    if (selectedId != null &&
        selectedId.isNotEmpty &&
        selectedId != _syncedStudentId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _syncSelectedChild();
      });
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('diary'),
            subtitle: selectedChildName(context),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
            child: const ChildChip(),
          ),
          _dateStrip(),
          Expanded(
            child: Consumer<ParentDiaryProvider>(
              builder: (context, provider, child) {
                Future<void> refresh() => provider.fetchDiaries();
                final childChanged =
                    selectedId != null &&
                    selectedId.isNotEmpty &&
                    selectedId != _syncedStudentId;
                if (provider.diaryResponse == null &&
                    (_waitingForInitialLoad ||
                        childChanged ||
                        provider.isLoading) &&
                    provider.errorMessage == null) {
                  return LoadingShimmer.alignedList(
                    itemCount: 4,
                    itemHeight: 96,
                  );
                }
                if (provider.errorMessage != null &&
                    provider.diaryResponse == null) {
                  return AppRefreshable(
                    onRefresh: refresh,
                    child: ErrorState(
                      message: provider.errorMessage!,
                      onRetry: provider.fetchDiaries,
                    ),
                  );
                }
                final diaries = provider.currentStudentDiaries;
                if (diaries.isEmpty) {
                  return AppRefreshable(
                    onRefresh: refresh,
                    child: EmptyState(
                      icon: Icons.menu_book_outlined,
                      message: l10n.translate('no_diary_recent'),
                      subMessage: l10n.translate('select_date'),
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
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
                          itemCount: diaries.length,
                          separatorBuilder: (_, __) => SizedBox(height: 12.h),
                          itemBuilder: (context, index) =>
                              _diaryCard(diaries[index], l10n),
                        ),
                      ),
                    ),
                  ],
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
        final locale = Localizations.localeOf(context).toString();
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
              String weekday;
              try {
                weekday = DateFormat.E(locale).format(day);
              } catch (_) {
                weekday = DateFormat('E').format(day);
              }
              return InkWell(
                onTap: () => provider.setSelectedDate(day),
                borderRadius: BorderRadius.circular(16.r),
                child: Container(
                  width: 56.w,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primary
                        : AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: selected
                          ? AppColors.primary
                          : AppColors.borderOf(context),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        weekday,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
      decoration: dashboardCardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            diary.subject,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            diary.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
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
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.sp,
                color: AppColors.mutedOf(context),
              ),
            ),
          ],
          if ((diary.attachmentUrl ?? '').trim().isNotEmpty) ...[
            SizedBox(height: 10.h),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () =>
                    openDiaryAttachment(context, diary.attachmentUrl),
                icon: Icon(Icons.attach_file_rounded, size: 18.sp),
                label: Text(l10n.translate('open_attachment')),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final parsed = DateTime.parse(dateStr);
      final locale = Localizations.localeOf(context).toString();
      try {
        return DateFormat.yMMMMd(locale).format(parsed);
      } catch (_) {
        return DateFormat('d MMMM yyyy').format(parsed);
      }
    } catch (_) {
      return dateStr;
    }
  }
}
