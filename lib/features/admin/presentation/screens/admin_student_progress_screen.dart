import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_list_row.dart'
    show AppGroupedCard, AppListRow;
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/app_surface_dropdown.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/dashboard_widgets.dart'
    show AppSectionHeader;
import '../../../../shared/widgets/empty_state.dart';
import '../../../student_progress/data/progress_service.dart';
import '../../../student_progress/models/progress_models.dart';
import '../../../student_progress/ui/widgets/progress_widgets.dart';
import '../../../student_progress/utils/progress_format.dart';
import '../../data/services/admin_students_service.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_session.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_error_utils.dart';
import '../../utils/admin_module_access.dart';
import '../widgets/admin_daily_widgets.dart';
import '../widgets/admin_form_widgets.dart';
import '../widgets/admin_list_ui.dart';
import 'admin_student_progress_detail_screen.dart';

/// Admin view of student progress, toppers, and class filters.
class AdminStudentProgressScreen extends StatefulWidget {
  final AdminSession session;
  final ProgressService? service;
  final AdminStudentsService? studentsService;

  const AdminStudentProgressScreen({
    super.key,
    required this.session,
    this.service,
    this.studentsService,
  });

  @override
  State<AdminStudentProgressScreen> createState() =>
      _AdminStudentProgressScreenState();
}

class _AdminStudentProgressScreenState
    extends State<AdminStudentProgressScreen> {
  late final ProgressService _service;
  late final AdminStudentsService _studentsService;
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  bool _showSearch = false;
  bool _loading = true;
  bool _loadingMore = false;
  bool _forbidden = false;
  String? _error;
  String _period = 'day';
  DateTime _date = progressToday();
  String? _classId;
  String _query = '';
  int _page = 1;
  bool _hasMore = false;
  List<AdminOption> _classes = const [];
  AdminProgressList? _data;

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);

  bool get _allowed => canViewStudentProgress(_policy);

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? ProgressService();
    _studentsService = widget.studentsService ?? AdminStudentsService();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _load({bool more = false}) async {
    if (!_allowed) {
      setState(() {
        _loading = false;
        _forbidden = true;
      });
      return;
    }
    setState(() {
      if (more) {
        _loadingMore = true;
      } else {
        _loading = true;
        _error = null;
        _page = 1;
      }
    });
    try {
      if (_classes.isEmpty) {
        try {
          _classes = await _studentsService.getClasses();
        } catch (_) {}
      }
      final page = more ? _page + 1 : 1;
      final result = await _service.getAdminProgress(
        period: _period,
        date: progressDateParam(_date),
        classId: _classId,
        page: page,
      );
      if (!mounted) return;
      setState(() {
        _page = page;
        _hasMore = result.hasMore;
        _data = more && _data != null
            ? AdminProgressList(
                period: result.period,
                from: result.from,
                to: result.to,
                toppers: result.toppers.isEmpty
                    ? _data!.toppers
                    : result.toppers,
                students: [..._data!.students, ...result.students],
                hasMore: result.hasMore,
                page: page,
              )
            : result;
        _forbidden = false;
        _error = null;
        if (_classes.isEmpty) {
          _classes = _classesFromStudents(_data?.students ?? const []);
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _forbidden = isAdminApiForbidden(error);
        _error = adminErrorText(error);
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  void _toggleSearch() {
    final next = !_showSearch;
    setState(() => _showSearch = next);
    if (!next) {
      FocusScope.of(context).unfocus();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
  }

  Future<void> _openFilters() async {
    final result = await showAdminFilterSheet<_ProgressFilterResult>(
      context: context,
      builder: (_) => _AdminProgressFilterSheet(
        period: _period,
        date: _date,
        classId: _classId,
        classes: _classes,
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _period = result.period;
      _date = result.date;
      _classId = result.classId;
    });
    await _load();
  }

  List<AdminOption> _classesFromStudents(List<AdminProgressStudent> students) {
    final seen = <String>{};
    final options = <AdminOption>[];
    for (final item in students) {
      final id = item.student.classId;
      final label = item.student.className;
      if (id == null || id.isEmpty || label == null || label.isEmpty) continue;
      if (!seen.add(id)) continue;
      options.add(AdminOption(id: id, label: label));
    }
    return options;
  }

  List<AdminProgressStudent> get _visibleStudents {
    final students = _data?.students ?? const <AdminProgressStudent>[];
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return students;
    return students.where((item) {
      final name = item.student.name.toLowerCase();
      final roll = (item.student.rollNo ?? '').toLowerCase();
      return name.contains(query) || roll.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasActiveFilters =
        _period != 'day' ||
        _classId != null ||
        progressDateParam(_date) != progressDateParam(progressToday());

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('admin_student_progress'),
            subtitle: l10n.translate('admin_student_progress_subtitle'),
            actions: [
              if (_allowed) ...[
                AppBarCircleButton(
                  key: const ValueKey('admin_progress_search_button'),
                  icon: _showSearch
                      ? Icons.close_rounded
                      : Icons.search_rounded,
                  tooltip: l10n.translate('admin_search'),
                  onTap: _toggleSearch,
                ),
                AdminFilterButton(
                  key: const ValueKey('admin_progress_filter_button'),
                  tooltip: l10n.translate('admin_filters'),
                  active: hasActiveFilters,
                  onTap: _openFilters,
                ),
              ],
            ],
          ),
          if (_allowed)
            AdminCollapsibleSearch(
              visible: _showSearch,
              controller: _search,
              focusNode: _searchFocus,
              hintText: l10n.translate('admin_progress_search'),
              onChanged: (value) => setState(() => _query = value),
              isBusy: _loading,
            ),
          Expanded(
            child: AdminAsyncBody(
              loading: _loading,
              hasData: _data != null,
              forbidden: _forbidden || !_allowed,
              error: _error,
              empty:
                  _data != null &&
                  _visibleStudents.isEmpty &&
                  (_data?.toppers.isEmpty ?? true) &&
                  _query.trim().isEmpty,
              emptyMessage: l10n.translate('admin_no_progress_students'),
              emptyIcon: Icons.insights_outlined,
              onRetry: _load,
              child: AppRefreshable(
                onRefresh: _load,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
                  children: [
                    if (_data != null && _loading)
                      Padding(
                        padding: EdgeInsets.only(bottom: 8.h),
                        child: LinearProgressIndicator(
                          minHeight: 2.h,
                          color: AppColors.primary,
                          backgroundColor: AppColors.borderOf(context),
                        ),
                      ),
                    if (_error != null && _data != null)
                      Padding(
                        padding: EdgeInsets.only(bottom: 12.h),
                        child: AdminInlineBanner(
                          message: localizeAdminError(context, _error),
                        ),
                      ),
                    AppSectionHeader(
                      title: l10n.translate('progress_top_students'),
                    ),
                    SizedBox(height: 12.h),
                    ProgressToppersList(toppers: _data?.toppers ?? const []),
                    SizedBox(height: 16.h),
                    AppSectionHeader(
                      title: l10n.translate('students'),
                      trailing: _data == null
                          ? null
                          : '${_visibleStudents.length}',
                    ),
                    SizedBox(height: 12.h),
                    if (_visibleStudents.isEmpty)
                      EmptyState(
                        icon: _query.trim().isNotEmpty
                            ? Icons.filter_alt_off_outlined
                            : Icons.insights_outlined,
                        message: _query.trim().isNotEmpty
                            ? l10n.translate('admin_no_filter_results')
                            : l10n.translate('admin_no_progress_students'),
                        onAction: _query.trim().isEmpty
                            ? null
                            : () {
                                _search.clear();
                                setState(() => _query = '');
                              },
                        actionLabel: _query.trim().isEmpty
                            ? null
                            : l10n.translate('admin_clear_filters'),
                      )
                    else
                      AppGroupedCard(
                        children: [
                          for (final item in _visibleStudents)
                            AppListRow(
                              icon: Icons.person_outline,
                              title: item.student.name,
                              subtitle: [
                                if ((item.student.className ?? '').isNotEmpty)
                                  item.student.className,
                                if ((item.student.rollNo ?? '').isNotEmpty)
                                  '${l10n.translate('roll')} ${item.student.rollNo}',
                                if (item.rank != null)
                                  '${l10n.translate('progress_class_rank')} ${item.rank}',
                              ].join(' · '),
                              trailing: Text(
                                item.score == null
                                    ? l10n.translate('progress_not_rated')
                                    : progressPercentLabel(l10n, item.score),
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                  color: item.score == null
                                      ? AppColors.mutedOf(context)
                                      : AppColors.inkOf(context),
                                ),
                              ),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        AdminStudentProgressDetailScreen(
                                          session: widget.session,
                                          studentId: item.student.id.toString(),
                                          studentName: item.student.name,
                                          service: _service,
                                        ),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    AdminLoadMoreFooter(
                      loading: _loadingMore,
                      error: null,
                      hasMore: _hasMore,
                      onLoadMore: () => _load(more: true),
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
}

class _ProgressFilterResult {
  final String period;
  final DateTime date;
  final String? classId;

  const _ProgressFilterResult({
    required this.period,
    required this.date,
    this.classId,
  });
}

class _AdminProgressFilterSheet extends StatefulWidget {
  final String period;
  final DateTime date;
  final String? classId;
  final List<AdminOption> classes;

  const _AdminProgressFilterSheet({
    required this.period,
    required this.date,
    required this.classId,
    required this.classes,
  });

  @override
  State<_AdminProgressFilterSheet> createState() =>
      _AdminProgressFilterSheetState();
}

class _AdminProgressFilterSheetState extends State<_AdminProgressFilterSheet> {
  late String _period;
  late DateTime _date;
  late String? _classId;

  @override
  void initState() {
    super.initState();
    _period = widget.period;
    _date = widget.date;
    _classId = widget.classId;
  }

  bool get _hasDraft =>
      _period != 'day' ||
      _classId != null ||
      progressDateParam(_date) != progressDateParam(progressToday());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AdminFilterSheetFrame(
      title: l10n.translate('admin_filters'),
      onClear: _hasDraft
          ? () => setState(() {
              _period = 'day';
              _date = progressToday();
              _classId = null;
            })
          : null,
      onApply: () => Navigator.of(context).pop(
        _ProgressFilterResult(period: _period, date: _date, classId: _classId),
      ),
      children: [
        AdminFilterSectionLabel(l10n.translate('admin_progress_period')),
        SizedBox(height: 8.h),
        AdminFilterChipWrap(
          children: [
            AdminFilterChipOption(
              key: const ValueKey('admin_progress_filter_day'),
              label: l10n.translate('today'),
              selected: _period == 'day',
              onTap: () => setState(() => _period = 'day'),
            ),
            AdminFilterChipOption(
              key: const ValueKey('admin_progress_filter_week'),
              label: l10n.translate('this_week'),
              selected: _period == 'week',
              onTap: () => setState(() => _period = 'week'),
            ),
            AdminFilterChipOption(
              key: const ValueKey('admin_progress_filter_month'),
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
        SizedBox(height: 18.h),
        AdminFilterSectionLabel(l10n.translate('admin_class')),
        SizedBox(height: 8.h),
        AppSurfaceDropdown<String>(
          value: _classId ?? '',
          hint: l10n.translate('admin_all_classes'),
          items: [
            DropdownMenuItem(
              value: '',
              child: Text(l10n.translate('admin_all_classes')),
            ),
            for (final item in widget.classes)
              DropdownMenuItem(value: item.id, child: Text(item.label)),
          ],
          onChanged: (value) => setState(() {
            _classId = (value == null || value.isEmpty) ? null : value;
          }),
        ),
      ],
    );
  }
}
