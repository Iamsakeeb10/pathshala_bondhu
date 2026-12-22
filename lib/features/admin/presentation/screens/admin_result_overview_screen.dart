import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/animated_dialog.dart';
import '../../../../shared/widgets/app_dialog_shell.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/app_surface_dropdown.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../data/services/admin_v1_service.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_result_overview_models.dart';
import '../../models/admin_session.dart';
import '../../models/admin_v1_models.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_error_utils.dart';
import '../../utils/admin_v1_access.dart';
import '../widgets/admin_daily_widgets.dart';
import '../widgets/admin_form_widgets.dart';
import '../widgets/admin_list_ui.dart';
import 'admin_results_screen.dart';

String _formatResultNumber(num? value, {int decimals = 2}) {
  if (value == null) return '—';
  if (value == value.roundToDouble() && decimals == 0) {
    return value.toStringAsFixed(0);
  }
  return value.toStringAsFixed(decimals);
}

String _formatMarks(num? value) {
  if (value == null) return '—';
  if (value == value.roundToDouble()) return value.toStringAsFixed(0);
  return value.toStringAsFixed(2);
}

List<AdminOption> _withSelected(List<AdminOption> options, String? selected) {
  if (selected == null ||
      selected.isEmpty ||
      options.any((option) => option.id == selected)) {
    return options;
  }
  return [...options, AdminOption(id: selected, label: selected)];
}

List<AdminOption> _mergeOptions(
  List<AdminOption> current,
  List<AdminOption> incoming,
) {
  if (incoming.isEmpty) return current;
  final ids = <String>{};
  final merged = <AdminOption>[];
  for (final option in [...incoming, ...current]) {
    if (ids.add(option.id)) merged.add(option);
  }
  return merged;
}

Widget _dropdown({
  required String value,
  required List<DropdownMenuItem<String>> items,
  required ValueChanged<String?> onChanged,
}) {
  final safe = items.any((item) => item.value == value) ? value : '';
  return AppSurfaceDropdown<String>(
    value: safe,
    items: items,
    onChanged: onChanged,
  );
}

class _OverviewFilterResult {
  final String year;
  final String classId;
  final String examId;
  final String status;

  const _OverviewFilterResult({
    required this.year,
    required this.classId,
    this.examId = '',
    this.status = '',
  });
}

/// Filter sheet shared by the result overview screens.
class _OverviewFilterSheet extends StatefulWidget {
  final List<AdminOption> years;
  final List<AdminOption> classes;
  final List<AdminOption>? exams;
  final bool showStatus;
  final bool allowAllClasses;
  final _OverviewFilterResult initial;

  const _OverviewFilterSheet({
    required this.years,
    required this.classes,
    required this.initial,
    this.exams,
    this.showStatus = false,
    this.allowAllClasses = true,
  });

  @override
  State<_OverviewFilterSheet> createState() => _OverviewFilterSheetState();
}

class _OverviewFilterSheetState extends State<_OverviewFilterSheet> {
  late String _year = widget.initial.year;
  late String _classId = widget.initial.classId;
  late String _examId = widget.initial.examId;
  late String _status = widget.initial.status;

  Widget _field(String label, Widget dropdown) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminFilterSectionLabel(label),
        SizedBox(height: 8.h),
        dropdown,
        SizedBox(height: 18.h),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final years = _withSelected(widget.years, _year);
    final classes = _withSelected(widget.classes, _classId);
    final exams = _withSelected(widget.exams ?? const [], _examId);
    final hasFilters =
        _year.isNotEmpty ||
        _classId != widget.initial.classId ||
        (widget.allowAllClasses && _classId.isNotEmpty) ||
        _examId.isNotEmpty ||
        _status.isNotEmpty;
    return AdminFilterSheetFrame(
      title: l10n.translate('admin_filters'),
      onClear: hasFilters
          ? () => setState(() {
              _year = '';
              if (widget.allowAllClasses) {
                _classId = '';
              }
              _examId = '';
              _status = '';
            })
          : null,
      onApply: () => Navigator.of(context).pop(
        _OverviewFilterResult(
          year: _year,
          classId: _classId,
          examId: _examId,
          status: _status,
        ),
      ),
      children: [
        if (years.isNotEmpty)
          _field(
            l10n.translate('admin_academic_year'),
            _dropdown(
              value: _year,
              items: [
                if (_year.isEmpty)
                  DropdownMenuItem(
                    value: '',
                    child: Text(l10n.translate('admin_academic_year')),
                  ),
                for (final option in years)
                  DropdownMenuItem(
                    value: option.id,
                    child: Text(option.label, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (value) => setState(() => _year = value ?? ''),
            ),
          ),
        _field(
          l10n.translate('admin_class_batch'),
          _dropdown(
            value: _classId,
            items: [
              if (widget.allowAllClasses || classes.isEmpty)
                DropdownMenuItem(
                  value: '',
                  child: Text(
                    l10n.translate(
                      widget.allowAllClasses
                          ? 'admin_all_classes'
                          : 'admin_select_class',
                    ),
                  ),
                ),
              for (final option in classes)
                DropdownMenuItem(
                  value: option.id,
                  child: Text(option.label, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (value) => setState(() {
              if (!widget.allowAllClasses && (value ?? '').isEmpty) return;
              _classId = value ?? '';
            }),
          ),
        ),
        if (widget.exams != null)
          _field(
            l10n.translate('admin_filter_exam'),
            _dropdown(
              value: _examId,
              items: [
                DropdownMenuItem(
                  value: '',
                  child: Text(l10n.translate('admin_all_exams')),
                ),
                for (final option in exams)
                  DropdownMenuItem(
                    value: option.id,
                    child: Text(option.label, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (value) => setState(() => _examId = value ?? ''),
            ),
          ),
        if (widget.showStatus) ...[
          AdminFilterSectionLabel(l10n.translate('admin_status')),
          SizedBox(height: 8.h),
          AdminFilterChipWrap(
            children: [
              for (final option in [
                ('', l10n.translate('admin_all_status')),
                ('draft', l10n.translate('draft')),
                ('published', l10n.translate('admin_published')),
              ])
                AdminFilterChipOption(
                  label: option.$2,
                  selected: _status == option.$1,
                  onTap: () => setState(() => _status = option.$1),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

Future<_OverviewFilterResult?> _openOverviewFilters(
  BuildContext context, {
  required List<AdminOption> years,
  required List<AdminOption> classes,
  required _OverviewFilterResult initial,
  List<AdminOption>? exams,
  bool showStatus = false,
  bool allowAllClasses = true,
}) {
  return showAdminFilterSheet<_OverviewFilterResult>(
    context: context,
    builder: (_) => _OverviewFilterSheet(
      years: years,
      classes: classes,
      exams: exams,
      showStatus: showStatus,
      allowAllClasses: allowAllClasses,
      initial: initial,
    ),
  );
}

Widget _loadingList() {
  return Column(
    children: [
      LoadingShimmer(height: 180.h, width: double.infinity),
      SizedBox(height: 12.h),
      for (var i = 0; i < 5; i++)
        Padding(
          padding: EdgeInsets.only(bottom: 10.h),
          child: LoadingShimmer(height: 72.h, width: double.infinity),
        ),
    ],
  );
}

// ------------------------------------------------------------------ All results

/// Ranked results across all classes and exams, as on the web All Results page.
class AdminAllResultsScreen extends StatefulWidget {
  final AdminSession session;
  final AdminV1Service? service;

  const AdminAllResultsScreen({super.key, required this.session, this.service});

  @override
  State<AdminAllResultsScreen> createState() => _AdminAllResultsScreenState();
}

class _AdminAllResultsScreenState extends State<AdminAllResultsScreen> {
  late final AdminV1Service _service;
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  bool _showSearch = false;

  bool _loading = true;
  bool _forbidden = false;
  String? _error;
  List<AdminResultRow> _rows = const [];
  List<AdminOption> _years = const [];
  List<AdminOption> _classes = const [];
  List<AdminOption> _exams = const [];

  String _appliedSearch = '';
  String _appliedYear = '';
  String _appliedClassId = '';
  String _appliedExamId = '';
  bool _yearInitialized = false;
  int _request = 0;

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminV1Service();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    final next = !_showSearch;
    setState(() => _showSearch = next);
    if (!next) {
      FocusScope.of(context).unfocus();
      _search.clear();
      setState(() => _appliedSearch = '');
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
  }

  Future<void> _openFilters() async {
    final result = await _openOverviewFilters(
      context,
      years: _years,
      classes: _classes,
      exams: _exams,
      initial: _OverviewFilterResult(
        year: _appliedYear,
        classId: _appliedClassId,
        examId: _appliedExamId,
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _appliedYear = result.year;
      _appliedClassId = result.classId;
      _appliedExamId = result.examId;
      _yearInitialized = true;
    });
    await _load();
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
      _forbidden = false;
    });
    try {
      final result = await _service.getResultList(
        classId: _appliedClassId,
        examId: _appliedExamId,
        year: int.tryParse(_appliedYear),
        search: _appliedSearch,
      );
      if (!mounted || request != _request) return;
      final filters = result.filters;
      setState(() {
        _rows = result.rows;
        _years = _mergeOptions(_years, filters.years);
        _classes = _mergeOptions(_classes, filters.classes);
        _exams = _mergeOptions(_exams, filters.exams);
        if (!_yearInitialized) {
          _yearInitialized = true;
          final serverYear = filters.year ?? '';
          if (_appliedYear.isEmpty && serverYear.isNotEmpty) {
            _appliedYear = serverYear;
          }
        }
        _loading = false;
      });
    } catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _forbidden = isAdminApiForbidden(error);
        _error = adminErrorText(error);
        _loading = false;
      });
    }
  }

  List<AdminResultRow> get _visibleRows {
    final query = _appliedSearch.toLowerCase();
    if (query.isEmpty) return _rows;
    return _rows
        .where((row) {
          final name = row.studentName.toLowerCase();
          final roll = (row.rollNo ?? '').toLowerCase();
          return name.contains(query) || roll.contains(query);
        })
        .toList(growable: false);
  }

  Future<void> _openDetails(AdminResultRow row) async {
    final examId = (row.examId ?? '').trim();
    if (row.studentId.isEmpty || examId.isEmpty) return;
    final canEdit = canViewAdminResults(_policy, AdminAction.edit);
    await guardAdminBottomSheet(
      () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.surfaceOf(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        builder: (_) => AdminAsyncSheet<AdminStudentResult>(
          load: () => _service.getStudentResult(
            studentId: row.studentId,
            examId: examId,
          ),
          closeOnError: true,
          onError: (error) {
            if (!mounted) return;
            showAdminSnack(
              context,
              localizeAdminError(context, adminErrorText(error)),
            );
          },
          builder: (sheetContext, result) => AdminStudentResultSheet(
            result: result,
            fallbackName: row.studentName,
            onEdit: canEdit
                ? (subject) async {
                    final resultId = (subject.resultId ?? '').trim();
                    if (resultId.isEmpty) return;
                    final changed = await _correctMark(
                      sheetContext,
                      resultId,
                      subject.marks,
                    );
                    if (changed != true || !sheetContext.mounted) return;
                    Navigator.of(sheetContext).pop();
                    if (!mounted) return;
                    await _load();
                  }
                : null,
          ),
        ),
      ),
    );
  }

  Future<bool?> _correctMark(
    BuildContext sheetContext,
    String resultId,
    num? initial,
  ) async {
    final controller = TextEditingController(
      text: initial == null ? '' : initial.toString(),
    );
    final l10n = AppLocalizations.of(context)!;
    final saved = await showDialog<bool>(
      context: sheetContext,
      builder: (dialogContext) => AppDialogShell(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppDialogTitle(l10n.translate('admin_edit_mark')),
            SizedBox(height: 16.h),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.translate('admin_marks'),
              ),
            ),
            SizedBox(height: 24.h),
            AppDialogActions(
              confirmText: l10n.translate('save'),
              cancelText: l10n.translate('cancel'),
              onCancel: () => Navigator.of(dialogContext).pop(false),
              onConfirm: () {
                final value = num.tryParse(controller.text.trim());
                if (value == null || value < 0 || value > 100) return;
                Navigator.of(dialogContext).pop(true);
              },
            ),
          ],
        ),
      ),
    );
    final value = num.tryParse(controller.text.trim());
    controller.dispose();
    if (saved != true || !mounted || value == null) return false;
    try {
      await _service.updateResult(resultId, marks: value);
      if (mounted) showAdminSnack(context, l10n.translate('admin_marks_saved'));
      return true;
    } catch (error) {
      if (mounted) {
        showAdminSnack(
          context,
          localizeAdminError(context, adminErrorText(error)),
        );
      }
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rows = _visibleRows;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('admin_result_management'),
            subtitle: l10n.translate('admin_manage_student_exam_results'),
            actions: [
              AppBarCircleButton(
                key: const ValueKey('admin_all_results_search_button'),
                icon: _showSearch ? Icons.close_rounded : Icons.search_rounded,
                tooltip: l10n.translate('admin_search'),
                onTap: _toggleSearch,
              ),
              AdminFilterButton(
                key: const ValueKey('admin_all_results_filter_button'),
                tooltip: l10n.translate('admin_filters'),
                active:
                    _appliedClassId.isNotEmpty ||
                    _appliedExamId.isNotEmpty ||
                    _appliedYear.isNotEmpty,
                onTap: _openFilters,
              ),
            ],
          ),
          AdminCollapsibleSearch(
            visible: _showSearch,
            controller: _search,
            focusNode: _searchFocus,
            hintText: l10n.translate('admin_search_student_name_roll'),
            onChanged: (value) => setState(() => _appliedSearch = value.trim()),
          ),
          Expanded(
            child: AppRefreshable(
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
                children: [
                  if (_loading && _rows.isEmpty)
                    _loadingList()
                  else if (_forbidden && _rows.isEmpty)
                    AdminForbiddenState(message: _error)
                  else if (_error != null && _rows.isEmpty)
                    AdminInlineBanner(
                      message: localizeAdminError(context, _error),
                      onRetry: _load,
                    )
                  else if (rows.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 32.h),
                      child: EmptyState(
                        icon: Icons.leaderboard_outlined,
                        message: l10n.translate('admin_no_results'),
                      ),
                    )
                  else ...[
                    if (_error != null)
                      Padding(
                        padding: EdgeInsets.only(bottom: 8.h),
                        child: AdminInlineBanner(
                          message: localizeAdminError(context, _error),
                          onRetry: _load,
                        ),
                      ),
                    if (_loading)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: LinearProgressIndicator(),
                      ),
                    AppGroupedCard(
                      children: [for (final row in rows) _resultRow(row, l10n)],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _resultRow(AdminResultRow row, AppLocalizations l10n) {
    final meta = <String>[
      if ((row.rollNo ?? '').trim().isNotEmpty)
        '${l10n.translate('roll')}: ${row.rollNo}',
      if ((row.className ?? '').trim().isNotEmpty) row.className!.trim(),
      if ((row.examName ?? '').trim().isNotEmpty) row.examName!.trim(),
    ];
    return AppListRow(
      icon: Icons.person_outline_rounded,
      title: row.studentName.trim().isEmpty
          ? l10n.translate('not_available')
          : row.studentName,
      subtitle: meta.isEmpty ? null : meta.join(' · '),
      onTap: () => _openDetails(row),
      alignTrailingWithTitle: true,
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _formatMarks(row.total),
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.inkOf(context),
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            '${l10n.translate('admin_gpa')} ${row.gpa == null ? '—' : _formatResultNumber(row.gpa)}',
            style: TextStyle(
              fontSize: 11.sp,
              color: AppColors.mutedOf(context),
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- Publication

/// Publication list of classes and exams, as on the web Result Publication page.
class AdminResultPublicationScreen extends StatefulWidget {
  final AdminSession session;
  final AdminV1Service? service;

  const AdminResultPublicationScreen({
    super.key,
    required this.session,
    this.service,
  });

  @override
  State<AdminResultPublicationScreen> createState() =>
      _AdminResultPublicationScreenState();
}

class _AdminResultPublicationScreenState
    extends State<AdminResultPublicationScreen> {
  late final AdminV1Service _service;
  bool _loading = true;
  bool _forbidden = false;
  String? _error;
  bool _publishing = false;
  List<AdminPublishGroup> _groups = const [];
  List<AdminOption> _years = const [];
  List<AdminOption> _classes = const [];
  List<AdminOption> _exams = const [];
  final Set<String> _selected = <String>{};

  String _appliedYear = '';
  String _appliedClassId = '';
  String _appliedExamId = '';
  String _appliedStatus = '';
  bool _yearInitialized = false;
  int _request = 0;

  bool get _canEdit =>
      canViewAdminResults(AdminAccessPolicy(widget.session), AdminAction.edit);

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminV1Service();
    _load();
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
      _forbidden = false;
    });
    try {
      final result = await _service.getPublishList(
        classId: _appliedClassId,
        examId: _appliedExamId,
        year: int.tryParse(_appliedYear),
        status: _appliedStatus,
      );
      if (!mounted || request != _request) return;
      var classes = result.filters.classes;
      var exams = result.filters.exams;
      if (classes.isEmpty) {
        try {
          final batches = await _service.getClassBatches();
          classes = [
            for (final item in batches)
              AdminOption(
                id: item.id,
                label: item.name.isEmpty ? item.id : item.name,
              ),
          ];
        } catch (_) {}
      }
      if (exams.isEmpty) {
        try {
          final list = await _service.getExams();
          exams = [
            for (final item in list)
              AdminOption(
                id: item.id,
                label: item.name.isEmpty ? item.id : item.name,
              ),
          ];
        } catch (_) {}
      }
      if (!mounted || request != _request) return;
      final keys = result.groups.map((group) => group.selectionKey).toSet();
      setState(() {
        _groups = result.groups;
        _years = _mergeOptions(_years, result.filters.years);
        _classes = _mergeOptions(_classes, classes);
        _exams = _mergeOptions(_exams, exams);
        _selected.removeWhere((key) => !keys.contains(key));
        if (!_yearInitialized) {
          _yearInitialized = true;
          final serverYear = result.filters.year ?? '';
          if (_appliedYear.isEmpty && serverYear.isNotEmpty) {
            _appliedYear = serverYear;
          } else if (_appliedYear.isEmpty && _years.isNotEmpty) {
            final current = DateTime.now().year.toString();
            _appliedYear = _years.any((option) => option.id == current)
                ? current
                : _years.last.id;
          }
        }
        if (_years.isEmpty) {
          final current = DateTime.now().year;
          _years = [
            AdminOption(id: '${current - 1}', label: '${current - 1}'),
            AdminOption(id: '$current', label: '$current'),
          ];
          if (_appliedYear.isEmpty) _appliedYear = '$current';
        }
        _loading = false;
      });
    } catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _forbidden = isAdminApiForbidden(error);
        _error = adminErrorText(error);
        _loading = false;
      });
    }
  }

  Future<void> _openFilters() async {
    final result = await _openOverviewFilters(
      context,
      years: _years,
      classes: _classes,
      exams: _exams,
      showStatus: true,
      initial: _OverviewFilterResult(
        year: _appliedYear,
        classId: _appliedClassId,
        examId: _appliedExamId,
        status: _appliedStatus,
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _appliedYear = result.year;
      _appliedClassId = result.classId;
      _appliedExamId = result.examId;
      _appliedStatus = result.status;
      _yearInitialized = true;
      _selected.clear();
    });
    await _load();
  }

  List<AdminPublishGroup> get _visible {
    return _groups
        .where((group) {
          if (_appliedClassId.isNotEmpty && group.classId != _appliedClassId) {
            return false;
          }
          if (_appliedExamId.isNotEmpty && group.examId != _appliedExamId) {
            return false;
          }
          if (_appliedYear.isNotEmpty &&
              (group.year ?? '').isNotEmpty &&
              group.year != _appliedYear) {
            return false;
          }
          if (_appliedStatus == 'published' && !group.published) return false;
          if (_appliedStatus == 'draft' && (group.published || group.partial)) {
            return false;
          }
          return true;
        })
        .toList(growable: false);
  }

  String _classLabel(AdminPublishGroup group) {
    if (group.className.trim().isNotEmpty) return group.className;
    for (final option in _classes) {
      if (option.id == group.classId) return option.label;
    }
    return group.classId;
  }

  String _examLabel(AdminPublishGroup group) {
    if (group.examName.trim().isNotEmpty) return group.examName;
    for (final option in _exams) {
      if (option.id == group.examId) return option.label;
    }
    return group.examId;
  }

  Future<void> _publishSelected(bool publish) async {
    final l10n = AppLocalizations.of(context)!;
    final selected = _visible
        .where((group) => _selected.contains(group.selectionKey))
        .toList(growable: false);
    if (selected.isEmpty || _publishing) {
      if (selected.isEmpty) {
        showAdminSnack(context, l10n.translate('admin_no_results_selected'));
      }
      return;
    }
    final confirmed = await AnimatedDialog.show<bool>(
      context: context,
      title: l10n.translate(
        publish ? 'admin_publish_selected' : 'admin_unpublish_selected',
      ),
      message: [
        l10n.translate(
          publish
              ? 'admin_publish_selected_confirm'
              : 'admin_unpublish_selected_confirm',
        ),
        l10n
            .translate('admin_selected_count')
            .replaceAll('{count}', '${selected.length}'),
      ].join('\n\n'),
      icon: Icons.fact_check_outlined,
      confirmText: l10n.translate('confirm'),
      cancelText: l10n.translate('cancel'),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _publishing = true);
    try {
      await _service.publishItems(
        items: selected.map((group) => group.publishItem).toList(),
        action: publish ? 'publish' : 'unpublish',
        scope: 'class',
      );
      if (!mounted) return;
      setState(() {
        _publishing = false;
        _selected.clear();
      });
      showAdminSnack(
        context,
        l10n.translate(
          publish ? 'admin_results_published' : 'admin_results_unpublished',
        ),
      );
      await _load();
    } catch (error) {
      if (!mounted) return;
      setState(() => _publishing = false);
      showAdminSnack(
        context,
        localizeAdminError(context, adminErrorText(error)),
      );
    }
  }

  Future<void> _openStudents(AdminPublishGroup group) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AdminPublishStudentsScreen(
          session: widget.session,
          service: _service,
          group: group,
          className: _classLabel(group),
          examName: _examLabel(group),
        ),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final groups = _visible;
    final allSelected =
        groups.isNotEmpty &&
        groups.every((group) => _selected.contains(group.selectionKey));
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('admin_result_publication'),
            subtitle: l10n.translate('admin_result_publication_subtitle'),
            actions: [
              AdminFilterButton(
                key: const ValueKey('admin_publish_result_filter_button'),
                tooltip: l10n.translate('admin_filters'),
                active:
                    _appliedClassId.isNotEmpty ||
                    _appliedExamId.isNotEmpty ||
                    _appliedStatus.isNotEmpty,
                onTap: _openFilters,
              ),
            ],
          ),
          Expanded(
            child: AppRefreshable(
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
                children: [
                  if (_loading && _groups.isEmpty)
                    _loadingList()
                  else if (_forbidden && _groups.isEmpty)
                    AdminForbiddenState(message: _error)
                  else if (_error != null && _groups.isEmpty)
                    AdminInlineBanner(
                      message: localizeAdminError(context, _error),
                      onRetry: _load,
                    )
                  else if (groups.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 32.h),
                      child: EmptyState(
                        icon: Icons.campaign_outlined,
                        message: l10n.translate('admin_no_results'),
                      ),
                    )
                  else
                    AppGroupedCard(
                      children: [
                        if (_canEdit)
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4.w),
                            child: Row(
                              children: [
                                Checkbox(
                                  value: allSelected,
                                  onChanged: (_) => setState(() {
                                    if (allSelected) {
                                      _selected.clear();
                                    } else {
                                      _selected.addAll(
                                        groups.map(
                                          (group) => group.selectionKey,
                                        ),
                                      );
                                    }
                                  }),
                                ),
                                Expanded(
                                  child: Text(
                                    l10n.translate('admin_select_all'),
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        for (final group in groups) _groupRow(group, l10n),
                      ],
                    ),
                  if (_canEdit && groups.isNotEmpty) ...[
                    SizedBox(height: 16.h),
                    AdminFormCard(
                      children: [
                        Text(
                          l10n.translate('admin_publish_hint'),
                          style: TextStyle(
                            fontSize: 12.sp,
                            height: 1.35,
                            color: AppColors.mutedOf(context),
                          ),
                        ),
                        SizedBox(height: 14.h),
                        AdminFilterSectionLabel(
                          l10n.translate('admin_publish_selected_actions'),
                        ),
                        SizedBox(height: 8.h),
                        FilledButton(
                          onPressed: _publishing || _selected.isEmpty
                              ? null
                              : () => _publishSelected(true),
                          child: Text(
                            _selected.isEmpty
                                ? l10n.translate('admin_publish_selected')
                                : '${l10n.translate('admin_publish_selected')} (${_selected.length})',
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        OutlinedButton(
                          onPressed: _publishing || _selected.isEmpty
                              ? null
                              : () => _publishSelected(false),
                          child: Text(
                            _selected.isEmpty
                                ? l10n.translate('admin_unpublish_selected')
                                : '${l10n.translate('admin_unpublish_selected')} (${_selected.length})',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _groupRow(AdminPublishGroup group, AppLocalizations l10n) {
    final selected = _selected.contains(group.selectionKey);
    final statusLabel = group.partial
        ? l10n.translate('admin_partially_published')
        : group.published
        ? l10n.translate('admin_published')
        : l10n.translate('draft');
    return InkWell(
      onTap: () => _openStudents(group),
      child: Padding(
        padding: EdgeInsets.fromLTRB(8.w, 12.h, 12.w, 12.h),
        child: Row(
          children: [
            if (_canEdit)
              Checkbox(
                value: selected,
                visualDensity: VisualDensity.compact,
                onChanged: (_) => setState(() {
                  if (!_selected.add(group.selectionKey)) {
                    _selected.remove(group.selectionKey);
                  }
                }),
              )
            else
              Padding(
                padding: EdgeInsets.only(left: 8.w),
                child: Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.borderDark
                        : AppColors.lightSage,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(
                    Icons.campaign_outlined,
                    size: 22.sp,
                    color: AppColors.primary,
                  ),
                ),
              ),
            SizedBox(width: 8.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _classLabel(group),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.inkOf(context),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    [
                      _examLabel(group),
                      if (group.studentsCount != null)
                        '${l10n.translate('students')}: ${group.studentsCount}',
                    ].join(' · '),
                    maxLines: 2,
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
            _PublicationStatusChip(
              label: statusLabel,
              published: group.published,
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.mutedOf(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _PublicationStatusChip extends StatelessWidget {
  final String label;
  final bool published;

  const _PublicationStatusChip({required this.label, required this.published});

  @override
  Widget build(BuildContext context) {
    final background = published
        ? AppColors.primary.withValues(alpha: 0.12)
        : AppColors.warningContainerOf(context);
    final foreground = published
        ? AppColors.primary
        : AppColors.onWarningContainerOf(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}

/// Students of one class and exam, where selected students can be published.
class AdminPublishStudentsScreen extends StatefulWidget {
  final AdminSession session;
  final AdminV1Service service;
  final AdminPublishGroup group;
  final String className;
  final String examName;

  const AdminPublishStudentsScreen({
    super.key,
    required this.session,
    required this.service,
    required this.group,
    required this.className,
    required this.examName,
  });

  @override
  State<AdminPublishStudentsScreen> createState() =>
      _AdminPublishStudentsScreenState();
}

class _AdminPublishStudentsScreenState
    extends State<AdminPublishStudentsScreen> {
  bool _loading = true;
  bool _forbidden = false;
  String? _error;
  bool _publishing = false;
  List<AdminResultRow> _rows = const [];
  final Set<String> _selected = <String>{};

  bool get _canEdit =>
      canViewAdminResults(AdminAccessPolicy(widget.session), AdminAction.edit);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _forbidden = false;
    });
    try {
      final rows = await widget.service.getPublishDetails(
        classId: widget.group.classId,
        examId: widget.group.examId,
      );
      if (!mounted) return;
      final ids = rows.map((row) => row.studentId).toSet();
      setState(() {
        _rows = rows;
        _selected.removeWhere((id) => !ids.contains(id));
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

  Future<void> _publish({
    required bool publish,
    required String scope,
    List<String> studentIds = const [],
  }) async {
    if (_publishing) return;
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await AnimatedDialog.show<bool>(
      context: context,
      title: l10n.translate(
        publish ? 'admin_publish_selected' : 'admin_unpublish_selected',
      ),
      message: l10n.translate(
        publish
            ? 'admin_publish_selected_confirm'
            : 'admin_unpublish_selected_confirm',
      ),
      icon: Icons.fact_check_outlined,
      confirmText: l10n.translate('confirm'),
      cancelText: l10n.translate('cancel'),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _publishing = true);
    try {
      await widget.service.publish(
        classId: widget.group.classId,
        examId: widget.group.examId,
        action: publish ? 'publish' : 'unpublish',
        scope: scope,
        studentIds: studentIds,
      );
      if (!mounted) return;
      setState(() {
        _publishing = false;
        _selected.clear();
      });
      showAdminSnack(
        context,
        l10n.translate(
          publish ? 'admin_results_published' : 'admin_results_unpublished',
        ),
      );
      await _load();
    } catch (error) {
      if (!mounted) return;
      setState(() => _publishing = false);
      showAdminSnack(
        context,
        localizeAdminError(context, adminErrorText(error)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selectable = _rows
        .where((row) => row.studentId.isNotEmpty)
        .toList(growable: false);
    final selectedRows = selectable
        .where((row) => _selected.contains(row.studentId))
        .toList(growable: false);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(title: widget.className, subtitle: widget.examName),
          Expanded(
            child: AppRefreshable(
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
                children: [
                  if (_loading && _rows.isEmpty)
                    _loadingList()
                  else if (_forbidden && _rows.isEmpty)
                    AdminForbiddenState(message: _error)
                  else if (_error != null && _rows.isEmpty)
                    AdminInlineBanner(
                      message: localizeAdminError(context, _error),
                      onRetry: _load,
                    )
                  else if (_rows.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 32.h),
                      child: EmptyState(
                        icon: Icons.people_outline,
                        message: l10n.translate('admin_no_results'),
                      ),
                    )
                  else
                    AppGroupedCard(
                      children: [
                        if (_canEdit && selectable.isNotEmpty)
                          CheckboxListTile(
                            value: selectable.every(
                              (row) => _selected.contains(row.studentId),
                            ),
                            onChanged: (value) => setState(() {
                              if (value == true) {
                                _selected.addAll(
                                  selectable.map((row) => row.studentId),
                                );
                              } else {
                                _selected.clear();
                              }
                            }),
                            title: Text(l10n.translate('admin_select_all')),
                            controlAffinity: ListTileControlAffinity.leading,
                          ),
                        for (final row in _rows)
                          CheckboxListTile(
                            value: _selected.contains(row.studentId),
                            onChanged: !_canEdit || row.studentId.isEmpty
                                ? null
                                : (_) => setState(() {
                                    if (!_selected.add(row.studentId)) {
                                      _selected.remove(row.studentId);
                                    }
                                  }),
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(row.studentName),
                            subtitle: Text(
                              [
                                if ((row.rollNo ?? '').isNotEmpty)
                                  '${l10n.translate('roll')}: ${row.rollNo}',
                                if (row.total != null)
                                  '${l10n.translate('admin_total_marks')}: ${_formatMarks(row.total)}',
                              ].join(' · '),
                            ),
                            secondary: _PublicationStatusChip(
                              label: l10n.translate(
                                row.isPublic == true
                                    ? 'admin_published'
                                    : 'draft',
                              ),
                              published: row.isPublic == true,
                            ),
                          ),
                      ],
                    ),
                  if (_canEdit && _rows.isNotEmpty) ...[
                    SizedBox(height: 16.h),
                    AdminFormCard(
                      children: [
                        Text(
                          l10n.translate('admin_publish_hint'),
                          style: TextStyle(
                            fontSize: 12.sp,
                            height: 1.35,
                            color: AppColors.mutedOf(context),
                          ),
                        ),
                        SizedBox(height: 14.h),
                        AdminFilterSectionLabel(
                          l10n.translate('admin_publish_selected_actions'),
                        ),
                        SizedBox(height: 8.h),
                        FilledButton(
                          onPressed: _publishing
                              ? null
                              : () => _publish(publish: true, scope: 'class'),
                          child: Text(
                            l10n.translate('admin_publish_whole_class'),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        OutlinedButton(
                          onPressed: _publishing
                              ? null
                              : () => _publish(publish: false, scope: 'class'),
                          child: Text(
                            l10n.translate('admin_unpublish_whole_class'),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        FilledButton(
                          onPressed:
                              _publishing ||
                                  selectedRows.every(
                                    (row) => row.isPublic == true,
                                  )
                              ? null
                              : () => _publish(
                                  publish: true,
                                  scope: 'student',
                                  studentIds: selectedRows
                                      .where((row) => row.isPublic != true)
                                      .map((row) => row.studentId)
                                      .toList(),
                                ),
                          child: Text(
                            l10n.translate('admin_publish_selected'),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        OutlinedButton(
                          onPressed:
                              _publishing ||
                                  selectedRows.every(
                                    (row) => row.isPublic != true,
                                  )
                              ? null
                              : () => _publish(
                                  publish: false,
                                  scope: 'student',
                                  studentIds: selectedRows
                                      .where((row) => row.isPublic == true)
                                      .map((row) => row.studentId)
                                      .toList(),
                                ),
                          child: Text(
                            l10n.translate('admin_unpublish_selected'),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ Semester results

/// Semester and annual results of a class, as on the web Semester Results page.
class AdminSemesterResultsScreen extends StatefulWidget {
  final AdminSession session;
  final AdminV1Service? service;

  const AdminSemesterResultsScreen({
    super.key,
    required this.session,
    this.service,
  });

  @override
  State<AdminSemesterResultsScreen> createState() =>
      _AdminSemesterResultsScreenState();
}

class _AdminSemesterResultsScreenState
    extends State<AdminSemesterResultsScreen> {
  late final AdminV1Service _service;
  bool _loading = true;
  bool _forbidden = false;
  String? _error;
  AdminSemesterResults? _results;
  List<AdminOption> _classes = const [];
  List<AdminOption> _years = const [];
  String _classId = '';
  String _year = '';
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminV1Service();
    _start();
  }

  Future<void> _start() async {
    setState(() {
      _loading = true;
      _error = null;
      _forbidden = false;
    });
    try {
      final classes = await _service.getClassBatches();
      if (!mounted) return;
      _classes = [
        for (final item in classes)
          AdminOption(
            id: item.id,
            label: item.name.isEmpty ? item.id : item.name,
          ),
      ];
      if (_classId.isEmpty && classes.isNotEmpty) {
        _classId = classes
            .firstWhere(
              (item) => (item.studentsCount ?? 0) > 0,
              orElse: () => classes.first,
            )
            .id;
      }
      final current = DateTime.now().year;
      _years = [
        AdminOption(id: '${current - 1}', label: '${current - 1}'),
        AdminOption(id: '$current', label: '$current'),
      ];
      if (_year.isEmpty) _year = '$current';
      if (_classId.isEmpty) {
        setState(() => _loading = false);
        return;
      }
      await _load();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _forbidden = isAdminApiForbidden(error);
        _error = adminErrorText(error);
        _loading = false;
      });
    }
  }

  Future<void> _load() async {
    if (_classId.isEmpty) return;
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
      _forbidden = false;
    });
    try {
      final results = await _service.getSemesterResults(
        classId: _classId,
        year: int.tryParse(_year),
      );
      if (!mounted || request != _request) return;
      setState(() {
        _results = results;
        _classes = _mergeOptions(_classes, results.filters.classes);
        _years = _mergeOptions(_years, results.filters.years);
        final serverYear = results.filters.year;
        if (serverYear != null &&
            serverYear.isNotEmpty &&
            !_years.any((option) => option.id == _year)) {
          _year = serverYear;
        }
        _loading = false;
      });
    } catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _forbidden = isAdminApiForbidden(error);
        _error = adminErrorText(error);
        _loading = false;
      });
    }
  }

  String _classLabel() {
    for (final option in _classes) {
      if (option.id == _classId) return option.label;
    }
    return '';
  }

  Future<void> _openFilters() async {
    final result = await _openOverviewFilters(
      context,
      years: _years,
      classes: _classes,
      allowAllClasses: false,
      initial: _OverviewFilterResult(year: _year, classId: _classId),
    );
    if (result == null || !mounted) return;
    setState(() {
      _year = result.year.isEmpty ? _year : result.year;
      if (result.classId.isNotEmpty) _classId = result.classId;
    });
    if (_classId.isEmpty) {
      await _start();
    } else {
      await _load();
    }
  }

  String _semesterLabel(
    AdminSemesterWeight semester,
    int index,
    AppLocalizations l10n,
  ) {
    if (semester.name.trim().isNotEmpty) return semester.name;
    return '${l10n.translate('admin_semester')} ${index + 1}';
  }

  String _scoreTitle(AdminSemesterScore score) {
    if (score.isEmpty) return '—';
    final parts = <String>[
      if (score.gpa != null) _formatResultNumber(score.gpa),
      if ((score.grade ?? '').trim().isNotEmpty) score.grade!.trim(),
    ];
    if (parts.isEmpty && score.percentage != null) {
      return '${_formatResultNumber(score.percentage)}%';
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final results = _results;
    final semesters = results?.semesters ?? const <AdminSemesterWeight>[];
    final weights = [
      for (var i = 0; i < semesters.length; i++)
        if (semesters[i].weight != null)
          '${_semesterLabel(semesters[i], i, l10n)} ${_formatMarks(semesters[i].weight)}%',
    ];
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('semester_results'),
            subtitle: l10n.translate('admin_semester_results_subtitle'),
            actions: [
              AdminFilterButton(
                key: const ValueKey('admin_semester_results_filter_button'),
                tooltip: l10n.translate('admin_filters'),
                active: _classId.isNotEmpty || _year.isNotEmpty,
                onTap: _openFilters,
              ),
            ],
          ),
          Expanded(
            child: AppRefreshable(
              onRefresh: _classId.isEmpty ? _start : _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
                children: [
                  AdminFormCard(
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
                              Icons.calendar_view_month_outlined,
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
                                  _classLabel().isEmpty
                                      ? l10n.translate('semester_results')
                                      : _classLabel(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.inkOf(context),
                                  ),
                                ),
                                if (_year.isNotEmpty) ...[
                                  SizedBox(height: 4.h),
                                  Text(
                                    '${l10n.translate('admin_academic_year')}: $_year',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: AppColors.mutedOf(context),
                                    ),
                                  ),
                                ],
                                if (weights.isNotEmpty) ...[
                                  SizedBox(height: 4.h),
                                  Text(
                                    '${l10n.translate('admin_annual_weights')}: ${weights.join(' · ')}',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      height: 1.3,
                                      color: AppColors.mutedOf(context),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  if (_loading && results == null)
                    _loadingList()
                  else if (_forbidden && results == null)
                    AdminForbiddenState(message: _error)
                  else if (_error != null && results == null)
                    AdminInlineBanner(
                      message: localizeAdminError(context, _error),
                      onRetry: _classId.isEmpty ? _start : _load,
                    )
                  else if (results == null || results.students.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 32.h),
                      child: EmptyState(
                        icon: Icons.calendar_view_month_outlined,
                        message: _classes.isEmpty
                            ? l10n.translate('admin_no_classes')
                            : l10n.translate('admin_no_results'),
                      ),
                    )
                  else ...[
                    if (_loading)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: LinearProgressIndicator(),
                      ),
                    if (_error != null)
                      Padding(
                        padding: EdgeInsets.only(bottom: 8.h),
                        child: AdminInlineBanner(
                          message: localizeAdminError(context, _error),
                          onRetry: _load,
                        ),
                      ),
                    for (final student in results.students)
                      Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: _studentCard(student, semesters, l10n),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _studentCard(
    AdminSemesterStudent student,
    List<AdminSemesterWeight> semesters,
    AppLocalizations l10n,
  ) {
    final scores = [
      for (var i = 0; i < semesters.length; i++)
        student.scoreFor(semesters[i], i),
    ];
    final missingSemester = scores.any((score) => score.isEmpty);
    final provisional =
        student.annual.provisional ??
        (!student.annual.isEmpty && missingSemester && semesters.length > 1);
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            student.studentName.isEmpty
                ? l10n.translate('not_available')
                : student.studentName,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.inkOf(context),
            ),
          ),
          if ((student.rollNo ?? '').isNotEmpty)
            Text(
              '${l10n.translate('roll')}: ${student.rollNo}',
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.mutedOf(context),
              ),
            ),
          SizedBox(height: 10.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              for (var i = 0; i < semesters.length; i++)
                _scoreCell(
                  label: _semesterLabel(semesters[i], i, l10n),
                  score: scores[i],
                ),
              _scoreCell(
                label: l10n.translate('annual_result'),
                score: student.annual,
                provisional: provisional,
                l10n: l10n,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _scoreCell({
    required String label,
    required AdminSemesterScore score,
    bool provisional = false,
    AppLocalizations? l10n,
  }) {
    return Container(
      constraints: BoxConstraints(minWidth: 96.w),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              color: AppColors.mutedOf(context),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            _scoreTitle(score),
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: score.isEmpty
                  ? AppColors.mutedOf(context)
                  : AppColors.inkOf(context),
            ),
          ),
          if (score.percentage != null &&
              (score.gpa != null || (score.grade ?? '').isNotEmpty))
            Text(
              '${_formatResultNumber(score.percentage)}%',
              style: TextStyle(
                fontSize: 11.sp,
                color: AppColors.mutedOf(context),
              ),
            ),
          if (provisional && l10n != null)
            Text(
              l10n.translate('admin_provisional'),
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.onWarningContainerOf(context),
              ),
            ),
        ],
      ),
    );
  }
}
