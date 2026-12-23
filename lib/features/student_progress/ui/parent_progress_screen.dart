import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/providers/auth_provider.dart';
import '../../../shared/localization/app_localizations.dart';
import '../../../shared/localization/ui_message_localizer.dart';
import '../../../shared/utils/app_colors.dart';
import '../../../shared/utils/selected_child.dart';
import '../../../shared/widgets/app_filter_chip.dart';
import '../../../shared/widgets/app_refreshable.dart';
import '../../../shared/widgets/child_chip.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../../shared/widgets/dashboard_widgets.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../../auth/data/services/plan_feature_service.dart';
import '../../students/provider/student_provider.dart';
import '../provider/parent_progress_provider.dart';
import '../utils/progress_format.dart';
import 'widgets/progress_widgets.dart';

/// Parent screen for a child's daily, weekly, or monthly progress.
class ParentProgressScreen extends StatefulWidget {
  const ParentProgressScreen({super.key});

  @override
  State<ParentProgressScreen> createState() => _ParentProgressScreenState();
}

class _ParentProgressScreenState extends State<ParentProgressScreen> {
  bool _waitingForInitialLoad = true;
  String? _loadedStudentKey;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load({String? period, DateTime? date}) async {
    final students = context.read<StudentProvider>();
    if (students.students.isEmpty) {
      await students.fetchStudents();
    }
    if (!mounted) return;
    final selected = context.read<StudentProvider>().selectedStudent;
    _loadedStudentKey = selected?.studentId;
    await context.read<ParentProgressProvider>().fetch(
      student: selected,
      period: period,
      date: date,
    );
    if (mounted) setState(() => _waitingForInitialLoad = false);
  }

  Future<void> _pickDate() async {
    final provider = context.read<ParentProgressProvider>();
    final picked = await pickProgressDate(context, initial: provider.date);
    if (picked == null || !mounted) return;
    await _load(date: picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = context.watch<AuthProvider>();
    final students = context.watch<StudentProvider>();
    final selected = students.selectedStudent;
    if (selected != null && selected.studentId != _loadedStudentKey) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _load();
      });
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('student_progress'),
            subtitle: selectedChildName(context),
            actions: [
              AppBarCircleButton(
                key: const ValueKey('parent_progress_date_button'),
                icon: Icons.calendar_today_outlined,
                tooltip: l10n.translate('progress_pick_date'),
                onTap: _pickDate,
              ),
            ],
          ),
          Expanded(child: _body(l10n, auth)),
        ],
      ),
    );
  }

  Widget _body(AppLocalizations l10n, AuthProvider auth) {
    if (!auth.isPlanFeatureAvailable(PlanFeature.studentProgress) &&
        auth.planFeatureMessage(PlanFeature.studentProgress) != null) {
      return EmptyState(
        icon: Icons.lock_outline,
        message:
            auth.planFeatureMessage(PlanFeature.studentProgress) ??
            l10n.translate('progress_feature_unavailable'),
      );
    }

    return Consumer<ParentProgressProvider>(
      builder: (context, provider, _) {
        final selected = context.watch<StudentProvider>().selectedStudent;
        final child = provider.childFor(selected);
        final loading = _waitingForInitialLoad || provider.isLoading;

        if (loading && !provider.hasData) {
          return LoadingShimmer.alignedList(itemCount: 4, itemHeight: 96);
        }
        if (provider.error != null && !provider.hasData) {
          return AppRefreshable(
            onRefresh: _load,
            child: ErrorState(
              message: localizeUiMessage(context, provider.error),
              onRetry: _load,
              icon: Icons.wifi_off_rounded,
            ),
          );
        }

        return AppRefreshable(
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
            children: [
              if (provider.hasData && provider.isLoading)
                Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: LinearProgressIndicator(
                    minHeight: 2.h,
                    color: AppColors.primary,
                    backgroundColor: AppColors.borderOf(context),
                  ),
                ),
              if (provider.error != null && provider.hasData)
                Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: Text(
                    localizeUiMessage(context, provider.error),
                    style: TextStyle(fontSize: 12.sp, color: AppColors.error),
                  ),
                ),
              const ChildChip(),
              SizedBox(height: 16.h),
              AppFilterChipRow(
                children: [
                  AppFilterChip(
                    key: const ValueKey('parent_progress_period_day'),
                    label: l10n.translate('today'),
                    selected: provider.period == 'day',
                    onTap: () => _load(period: 'day'),
                  ),
                  AppFilterChip(
                    key: const ValueKey('parent_progress_period_week'),
                    label: l10n.translate('this_week'),
                    selected: provider.period == 'week',
                    onTap: () => _load(period: 'week'),
                  ),
                  AppFilterChip(
                    key: const ValueKey('parent_progress_period_month'),
                    label: l10n.translate('admin_this_month'),
                    selected: provider.period == 'month',
                    onTap: () => _load(period: 'month'),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              if (child == null || !child.hasRating)
                ProgressEmptyCard(
                  title: provider.period == 'day'
                      ? null
                      : l10n.translate('progress_empty'),
                )
              else ...[
                ProgressScoreCard(
                  score: child.score,
                  rank: child.classRank,
                  daysRated: child.daysRated,
                  caption: child.notes.isEmpty ? null : child.notes.last.note,
                ),
                SizedBox(height: 16.h),
                AppSectionHeader(title: l10n.translate('progress_criteria')),
                SizedBox(height: 12.h),
                ProgressCriteriaList(criteria: child.criteria),
                SizedBox(height: 8.h),
                AppSectionHeader(
                  title: l10n.translate('progress_daily_scores'),
                ),
                SizedBox(height: 12.h),
                if (child.days.isEmpty)
                  Text(
                    l10n.translate('progress_no_days'),
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: AppColors.mutedOf(context),
                    ),
                  )
                else
                  ProgressDayChart(days: child.days),
                SizedBox(height: 16.h),
                AppSectionHeader(
                  title: l10n.translate('progress_teacher_notes'),
                ),
                SizedBox(height: 12.h),
                ProgressNotesList(notes: child.notes),
              ],
              SizedBox(height: 16.h),
              AppSectionHeader(title: l10n.translate('progress_top_students')),
              SizedBox(height: 12.h),
              ProgressToppersList(
                toppers: provider.toppers?.toppers ?? const [],
              ),
            ],
          ),
        );
      },
    );
  }
}
