import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/app_surface_dropdown.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../data/services/admin_v1_service.dart';
import '../../models/admin_session.dart';
import '../../models/admin_v1_models.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_error_utils.dart';
import '../../utils/admin_v1_access.dart';
import '../widgets/admin_daily_widgets.dart';
import '../widgets/admin_form_widgets.dart';
import '../widgets/admin_list_ui.dart';
import 'admin_result_overview_screen.dart';
import 'admin_results_screen.dart';

class AdminExamsScreen extends StatefulWidget {
  final AdminSession session;
  final AdminV1Service? service;

  const AdminExamsScreen({super.key, required this.session, this.service});

  @override
  State<AdminExamsScreen> createState() => _AdminExamsScreenState();
}

class _AdminExamsScreenState extends State<AdminExamsScreen> {
  late final AdminV1Service _service;
  bool _loading = true;
  bool _forbidden = false;
  String? _error;
  List<AdminExam> _exams = const [];

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);
  bool _can(AdminAction action) => canViewAdminExams(_policy, action);

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminV1Service();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
      _forbidden = false;
    });
    try {
      final exams = await _service.getExams();
      if (!mounted) return;
      setState(() {
        _exams = exams;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _forbidden = isAdminApiForbidden(error);
        _error = adminErrorText(error);
        _loading = false;
      });
    }
  }

  Future<void> _editExam([AdminExam? exam]) async {
    final l10n = AppLocalizations.of(context)!;
    final draft = await guardAdminBottomSheet(
      () => showModalBottomSheet<_ExamDraft>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.surfaceOf(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        builder: (_) => AdminAsyncSheet<AdminExamOptions>(
          load: () => _service.getExamFormOptions(exam?.id),
          closeOnError: true,
          onError: (error) {
            if (!mounted) return;
            showAdminSnack(
              context,
              localizeAdminError(context, adminErrorText(error)),
            );
          },
          builder: (_, options) => _ExamFormSheet(exam: exam, options: options),
        ),
      ),
    );
    if (draft == null || !mounted) return;
    try {
      if (exam == null) {
        await _service.createExam(draft.name, semesterId: draft.semesterId);
      } else {
        await _service.updateExam(
          exam.id,
          name: draft.name,
          isActive: draft.isActive,
          semesterId: draft.semesterId,
        );
      }
      if (!mounted) return;
      showAdminSnack(
        context,
        l10n.translate(
          exam == null ? 'admin_exam_created' : 'admin_exam_updated',
        ),
      );
      await _load();
    } catch (error) {
      if (!mounted) return;
      showAdminSnack(
        context,
        localizeAdminError(context, adminErrorText(error)),
      );
    }
  }

  Future<void> _openResults(AdminExam exam) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AdminResultsScreen(
          session: widget.session,
          exam: exam,
          service: _service,
        ),
      ),
    );
    if (!mounted) return;
    await _load();
  }

  String? _examSubtitle(AdminExam exam, AppLocalizations l10n) {
    if (!exam.isActive) return l10n.translate('admin_inactive');
    final semester = (exam.semesterName ?? '').trim();
    if (semester.isNotEmpty) return semester;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canCreate = _can(AdminAction.create);
    final canEdit = _can(AdminAction.edit);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButton: canCreate
          ? AdminCircularFab(
              key: const ValueKey('admin_exams_add_button'),
              tooltip: l10n.translate('admin_new_exam'),
              onPressed: () => _editExam(),
            )
          : null,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('admin_exams_results'),
            subtitle: l10n.translate('admin_exams_subtitle'),
          ),
          if (canViewAdminResults(_policy, AdminAction.view))
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 4.h),
              child: _resultLinks(l10n),
            ),
          Expanded(
            child: AdminAsyncBody(
              loading: _loading,
              hasData: _exams.isNotEmpty,
              forbidden: _forbidden,
              error: _error,
              empty: _exams.isEmpty,
              emptyMessage: l10n.translate('admin_no_exams'),
              emptyIcon: Icons.fact_check_outlined,
              onRetry: _load,
              loadingWidget: const _ExamsShimmer(),
              child: AppRefreshable(
                onRefresh: _load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 96.h),
                  children: [
                    if (_error != null)
                      Padding(
                        padding: EdgeInsets.only(bottom: 8.h),
                        child: AdminInlineBanner(
                          message: localizeAdminError(context, _error),
                          onRetry: _load,
                        ),
                      ),
                    _examsSummary(l10n),
                    SizedBox(height: 12.h),
                    AppGroupedCard(
                      children: [
                        for (final exam in _exams)
                          AppListRow(
                            icon: Icons.fact_check_outlined,
                            iconColor: exam.isActive
                                ? AppColors.primary
                                : AppColors.mutedOf(context),
                            title: exam.name.isEmpty
                                ? l10n.translate('not_available')
                                : exam.name,
                            subtitle: _examSubtitle(exam, l10n),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (!exam.isActive)
                                  Padding(
                                    padding: EdgeInsets.only(right: 8.w),
                                    child: AppStatusChip(
                                      label: l10n.translate('admin_inactive'),
                                      positive: false,
                                    ),
                                  ),
                                if (canEdit)
                                  IconButton(
                                    tooltip: l10n.translate('admin_edit_exam'),
                                    onPressed: () => _editExam(exam),
                                    icon: const Icon(Icons.edit_outlined),
                                  )
                                else
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: AppColors.mutedOf(context),
                                  ),
                              ],
                            ),
                            onTap: () => _openResults(exam),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openOverview(Widget screen) async {
    await Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => screen));
  }

  Widget _resultLinks(AppLocalizations l10n) {
    return AppGroupedCard(
      children: [
        AppListRow(
          key: const ValueKey('admin_all_results_link'),
          icon: Icons.leaderboard_outlined,
          title: l10n.translate('admin_all_results'),
          subtitle: l10n.translate('admin_manage_student_exam_results'),
          onTap: () => _openOverview(
            AdminAllResultsScreen(session: widget.session, service: _service),
          ),
        ),
        AppListRow(
          key: const ValueKey('admin_semester_results_link'),
          icon: Icons.calendar_view_month_outlined,
          title: l10n.translate('semester_results'),
          subtitle: l10n.translate('admin_semester_results_link_subtitle'),
          onTap: () => _openOverview(
            AdminSemesterResultsScreen(
              session: widget.session,
              service: _service,
            ),
          ),
        ),
        AppListRow(
          key: const ValueKey('admin_publish_result_link'),
          icon: Icons.campaign_outlined,
          title: l10n.translate('admin_publish_result'),
          subtitle: l10n.translate('admin_result_publication_subtitle'),
          onTap: () => _openOverview(
            AdminResultPublicationScreen(
              session: widget.session,
              service: _service,
            ),
          ),
        ),
      ],
    );
  }

  Widget _examsSummary(AppLocalizations l10n) {
    final activeCount = _exams.where((exam) => exam.isActive).length;
    return AdminFormCard(
      children: [
        Row(
          children: [
            Container(
              width: 44.w,
              height: 44.w,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.fact_check_outlined,
                size: 22.sp,
                color: AppColors.primary,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.translate('admin_exams_results'),
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.inkOf(context),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '${l10n.translate('admin_active')}: $activeCount/${_exams.length}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.mutedOf(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ExamsShimmer extends StatelessWidget {
  const _ExamsShimmer();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
      children: [
        LoadingShimmer(height: 76.h, width: double.infinity),
        SizedBox(height: 12.h),
        for (var i = 0; i < 5; i++)
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: Container(
              padding: EdgeInsets.all(14.w),
              decoration: BoxDecoration(
                color: AppColors.surfaceOf(context),
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: AppColors.borderOf(context)),
              ),
              child: Row(
                children: [
                  LoadingShimmer(
                    width: 40.w,
                    height: 40.w,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LoadingShimmer(height: 16.h, width: 150.w),
                        SizedBox(height: 8.h),
                        LoadingShimmer(height: 12.h, width: 90.w),
                      ],
                    ),
                  ),
                  SizedBox(width: 12.w),
                  LoadingShimmer(
                    width: 20.w,
                    height: 20.w,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ExamDraft {
  final String name;
  final bool isActive;
  final String? semesterId;

  const _ExamDraft({
    required this.name,
    required this.isActive,
    this.semesterId,
  });
}

class _ExamFormSheet extends StatefulWidget {
  final AdminExam? exam;
  final AdminExamOptions options;

  const _ExamFormSheet({this.exam, required this.options});

  @override
  State<_ExamFormSheet> createState() => _ExamFormSheetState();
}

class _ExamFormSheetState extends State<_ExamFormSheet> {
  late final TextEditingController _controller;
  late bool _isActive;
  String? _semesterId;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.exam?.name ?? '');
    _isActive = widget.exam?.isActive ?? widget.options.isActive;
    final semesterId = widget.options.semesterId ?? widget.exam?.semesterId;
    _semesterId =
        semesterId != null &&
            widget.options.semesters.any((option) => option.id == semesterId)
        ? semesterId
        : null;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    final semesters = widget.options.semesters;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, viewInsets + 24.h),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColors.borderOf(context),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                l10n.translate(
                  widget.exam == null ? 'admin_new_exam' : 'admin_edit_exam',
                ),
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.inkOf(context),
                ),
              ),
              SizedBox(height: 16.h),
              TextField(
                controller: _controller,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: l10n.translate('admin_exam_name'),
                ),
              ),
              if (semesters.isNotEmpty) ...[
                SizedBox(height: 14.h),
                AdminLabeledField(
                  label: l10n.translate('admin_exam_semester'),
                  child: AppSurfaceDropdown<String>(
                    value: _semesterId ?? '',
                    hint: l10n.translate('admin_no_semester'),
                    items: [
                      DropdownMenuItem(
                        value: '',
                        child: Text(
                          l10n.translate('admin_no_semester'),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      for (final option in semesters)
                        DropdownMenuItem(
                          value: option.id,
                          child: Text(
                            option.label.isEmpty ? option.id : option.label,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      final normalized = (value ?? '').trim();
                      setState(() {
                        _semesterId = normalized.isEmpty ? null : normalized;
                      });
                    },
                  ),
                ),
              ],
              if (widget.exam != null) ...[
                SizedBox(height: 8.h),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.translate('admin_active')),
                  value: _isActive,
                  onChanged: (value) => setState(() => _isActive = value),
                ),
              ],
              SizedBox(height: 20.h),
              FilledButton(
                onPressed: () {
                  final name = _controller.text.trim();
                  if (name.isEmpty) return;
                  Navigator.of(context).pop(
                    _ExamDraft(
                      name: name,
                      isActive: _isActive,
                      semesterId: _semesterId,
                    ),
                  );
                },
                child: Text(l10n.translate('save')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
