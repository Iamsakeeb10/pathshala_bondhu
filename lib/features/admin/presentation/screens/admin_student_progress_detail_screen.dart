import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../student_progress/data/progress_service.dart';
import '../../../student_progress/models/progress_models.dart';
import '../../../student_progress/ui/widgets/progress_widgets.dart';
import '../../../student_progress/utils/progress_format.dart';
import '../../models/admin_session.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_error_utils.dart';
import '../../utils/admin_module_access.dart';
import '../widgets/admin_daily_widgets.dart';
import '../widgets/admin_form_widgets.dart';
import '../widgets/admin_list_ui.dart';

/// Admin detail of one student's progress.
class AdminStudentProgressDetailScreen extends StatefulWidget {
  final AdminSession session;
  final String studentId;
  final String? studentName;
  final ProgressService? service;

  const AdminStudentProgressDetailScreen({
    super.key,
    required this.session,
    required this.studentId,
    this.studentName,
    this.service,
  });

  @override
  State<AdminStudentProgressDetailScreen> createState() =>
      _AdminStudentProgressDetailScreenState();
}

class _AdminStudentProgressDetailScreenState
    extends State<AdminStudentProgressDetailScreen> {
  late final ProgressService _service;
  bool _loading = true;
  bool _forbidden = false;
  String? _error;
  String _period = 'month';
  DateTime _date = progressToday();
  AdminStudentProgressDetail? _detail;

  bool get _allowed =>
      canViewStudentProgress(AdminAccessPolicy(widget.session));

  bool get _hasActiveFilters =>
      _period != 'month' ||
      progressDateParam(_date) != progressDateParam(progressToday());

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? ProgressService();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load({String? period, DateTime? date}) async {
    if (period != null) _period = period;
    if (date != null) _date = date;
    if (!_allowed) {
      setState(() {
        _loading = false;
        _forbidden = true;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final detail = await _service.getAdminStudentProgress(
        studentId: widget.studentId,
        period: _period,
        date: progressDateParam(_date),
      );
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _forbidden = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _forbidden = isAdminApiForbidden(error);
        _error = adminErrorText(error);
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openFilters() async {
    final result = await showAdminFilterSheet<_ProgressDetailFilter>(
      context: context,
      builder: (_) =>
          _AdminProgressDetailFilterSheet(period: _period, date: _date),
    );
    if (result == null || !mounted) return;
    await _load(period: result.period, date: result.date);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('admin_student_progress'),
            subtitle: widget.studentName,
            actions: [
              if (_allowed)
                AdminFilterButton(
                  key: const ValueKey('admin_progress_detail_filter_button'),
                  tooltip: l10n.translate('admin_filters'),
                  active: _hasActiveFilters,
                  onTap: _openFilters,
                ),
            ],
          ),
          Expanded(child: _body(l10n)),
        ],
      ),
    );
  }

  Widget _body(AppLocalizations l10n) {
    if (_forbidden || !_allowed) {
      return AdminForbiddenState(message: _error);
    }
    if (_loading && _detail == null) {
      return LoadingShimmer.alignedList(itemCount: 4, itemHeight: 96);
    }
    if (_error != null && _detail == null) {
      return ErrorState(
        message: localizeAdminError(context, _error),
        onRetry: _load,
        icon: Icons.wifi_off_rounded,
      );
    }
    final child = _detail?.child;
    return AppRefreshable(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
        children: [
          if (_detail != null && _loading)
            Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: LinearProgressIndicator(
                minHeight: 2.h,
                color: AppColors.primary,
                backgroundColor: AppColors.borderOf(context),
              ),
            ),
          if (_error != null && _detail != null)
            Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: AdminInlineBanner(
                message: localizeAdminError(context, _error),
              ),
            ),
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.surfaceOf(context),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: AppColors.borderOf(context)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (child?.student.name ?? '').isEmpty
                      ? (widget.studentName ?? '')
                      : child!.student.name,
                  style: TextStyle(
                    fontSize: 19.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: AppColors.inkOf(context),
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  [
                    if ((child?.student.className ?? '').isNotEmpty)
                      child!.student.className,
                    if ((child?.student.rollNo ?? '').isNotEmpty)
                      '${l10n.translate('roll')} ${child!.student.rollNo}',
                  ].join(' · '),
                  style: TextStyle(
                    fontSize: 13.sp,
                    height: 1.3,
                    color: AppColors.mutedOf(context),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          if (child == null || !child.hasRating)
            ProgressEmptyCard(
              title: _period == 'day' ? null : l10n.translate('progress_empty'),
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
            SizedBox(height: 16.h),
            AppSectionHeader(title: l10n.translate('progress_daily_scores')),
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
            AppSectionHeader(title: l10n.translate('progress_teacher_notes')),
            SizedBox(height: 12.h),
            ProgressNotesList(notes: child.notes),
          ],
        ],
      ),
    );
  }
}

class _ProgressDetailFilter {
  final String period;
  final DateTime date;

  const _ProgressDetailFilter({required this.period, required this.date});
}

class _AdminProgressDetailFilterSheet extends StatefulWidget {
  final String period;
  final DateTime date;

  const _AdminProgressDetailFilterSheet({
    required this.period,
    required this.date,
  });

  @override
  State<_AdminProgressDetailFilterSheet> createState() =>
      _AdminProgressDetailFilterSheetState();
}

class _AdminProgressDetailFilterSheetState
    extends State<_AdminProgressDetailFilterSheet> {
  late String _period;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    _period = widget.period;
    _date = widget.date;
  }

  bool get _hasDraft =>
      _period != 'month' ||
      progressDateParam(_date) != progressDateParam(progressToday());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AdminFilterSheetFrame(
      title: l10n.translate('admin_filters'),
      onClear: _hasDraft
          ? () => setState(() {
              _period = 'month';
              _date = progressToday();
            })
          : null,
      onApply: () => Navigator.of(
        context,
      ).pop(_ProgressDetailFilter(period: _period, date: _date)),
      children: [
        AdminFilterSectionLabel(l10n.translate('admin_progress_period')),
        SizedBox(height: 8.h),
        AdminFilterChipWrap(
          children: [
            AdminFilterChipOption(
              key: const ValueKey('admin_progress_detail_filter_day'),
              label: l10n.translate('today'),
              selected: _period == 'day',
              onTap: () => setState(() => _period = 'day'),
            ),
            AdminFilterChipOption(
              key: const ValueKey('admin_progress_detail_filter_week'),
              label: l10n.translate('this_week'),
              selected: _period == 'week',
              onTap: () => setState(() => _period = 'week'),
            ),
            AdminFilterChipOption(
              key: const ValueKey('admin_progress_detail_filter_month'),
              label: l10n.translate('admin_this_month'),
              selected: _period == 'month',
              onTap: () => setState(() => _period = 'month'),
            ),
          ],
        ),
        SizedBox(height: 18.h),
        AdminFilterSectionLabel(l10n.translate('admin_progress_date')),
        SizedBox(height: 8.h),
        CustomButton(
          text: progressDateParam(_date),
          isOutlined: true,
          onPressed: () async {
            final picked = await pickProgressDate(context, initial: _date);
            if (picked == null) return;
            setState(() => _date = picked);
          },
        ),
      ],
    );
  }
}
