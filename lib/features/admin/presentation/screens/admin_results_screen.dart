import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/animated_dialog.dart';
import '../../../../shared/widgets/app_dialog_shell.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/app_surface_dropdown.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../data/services/admin_v1_service.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_session.dart';
import '../../models/admin_v1_models.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_error_utils.dart';
import '../../utils/admin_v1_access.dart';
import '../widgets/admin_daily_widgets.dart';
import '../widgets/admin_form_widgets.dart';
import '../widgets/admin_list_ui.dart';

class AdminResultsScreen extends StatefulWidget {
  final AdminSession session;
  final AdminExam exam;
  final AdminV1Service? service;

  const AdminResultsScreen({
    super.key,
    required this.session,
    required this.exam,
    this.service,
  });

  @override
  State<AdminResultsScreen> createState() => _AdminResultsScreenState();
}

class _AdminResultsScreenState extends State<AdminResultsScreen> {
  late final AdminV1Service _service;
  String _tab = 'entry';

  bool _classesLoading = true;
  bool _classesForbidden = false;
  String? _classesError;
  List<AdminOption> _classes = const [];
  String? _classId;

  bool _sheetLoading = false;
  bool _sheetForbidden = false;
  String? _sheetError;
  AdminResultSheet? _sheet;
  List<AdminOption> _years = const [];
  String? _year;
  int _sheetRequest = 0;
  String _entryMode = 'subject';
  String? _subjectId;
  String? _studentId;
  final Map<String, TextEditingController> _markControllers = {};
  final Map<String, TextEditingController> _studentMarkControllers = {};
  bool _savingMarks = false;
  bool _savingStudentMarks = false;

  bool _resultsLoading = false;
  bool _resultsForbidden = false;
  bool _resultsLoaded = false;
  String? _resultsError;
  List<AdminResultRow> _results = const [];
  int _resultsRequest = 0;

  bool _publishLoading = false;
  bool _publishForbidden = false;
  bool _publishLoaded = false;
  String? _publishError;
  List<AdminResultRow> _publishRows = const [];
  int _publishRequest = 0;
  bool _publishing = false;
  final Set<String> _selectedStudentIds = <String>{};

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);
  bool _can(AdminAction action) => canViewAdminResults(_policy, action);

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminV1Service();
    _loadClasses();
  }

  @override
  void dispose() {
    for (final controller in _markControllers.values) {
      controller.dispose();
    }
    for (final controller in _studentMarkControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadClasses() async {
    if (!mounted) return;
    setState(() {
      _classesLoading = true;
      _classesError = null;
      _classesForbidden = false;
    });
    try {
      final classes = await _service.getClassBatches();
      if (!mounted) return;
      final options = classes
          .map(
            (item) => AdminOption(
              id: item.id,
              label: item.name.isEmpty ? item.id : item.name,
            ),
          )
          .toList(growable: false);
      final preferred = classes.isEmpty
          ? null
          : classes
                .firstWhere(
                  (item) => (item.studentsCount ?? 0) > 0,
                  orElse: () => classes.first,
                )
                .id;
      final current = _classId;
      final selected =
          current != null && options.any((option) => option.id == current)
          ? current
          : preferred;
      setState(() {
        _classes = options;
        _classId = selected;
        _classesLoading = false;
      });
      if (selected != null) {
        await _loadSheet();
        if (!mounted) return;
        if (_tab == 'results' && !_resultsLoaded) await _loadResults();
        if (_tab == 'publish' && !_publishLoaded) await _loadPublish();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _classesForbidden = isAdminApiForbidden(error);
        _classesError = adminErrorText(error);
        _classesLoading = false;
      });
    }
  }

  static String? _latestYear(List<AdminOption> years) {
    if (years.isEmpty) return null;
    final currentYear = DateTime.now().year.toString();
    if (years.any((item) => item.id == currentYear)) return currentYear;
    final sorted = [...years]
      ..sort((a, b) {
        final left = int.tryParse(a.id) ?? 0;
        final right = int.tryParse(b.id) ?? 0;
        return right.compareTo(left);
      });
    return sorted.first.id;
  }

  Future<void> _loadSheet() async {
    final classId = _classId;
    if (classId == null) return;
    if (!mounted) return;
    final request = ++_sheetRequest;
    setState(() {
      _sheetLoading = true;
      _sheetError = null;
      _sheetForbidden = false;
    });
    try {
      final sheet = await _service.getResultSheet(
        classId: classId,
        examId: widget.exam.id,
      );
      if (!mounted || request != _sheetRequest) return;
      final subjectId = (sheet.subjects.any((item) => item.id == _subjectId))
          ? _subjectId
          : (sheet.subjects.isNotEmpty ? sheet.subjects.first.id : null);
      final studentId = (sheet.students.any((item) => item.id == _studentId))
          ? _studentId
          : (sheet.students.isNotEmpty ? sheet.students.first.id : null);
      final years = sheet.years;
      var year = _year;
      if (years.isNotEmpty &&
          (year == null || !years.any((item) => item.id == year))) {
        year = _latestYear(years);
      }
      setState(() {
        _sheet = sheet;
        _years = years;
        _year = year;
        _subjectId = subjectId;
        _studentId = studentId;
        _sheetLoading = false;
      });
      _rebuildMarkControllers();
      _rebuildStudentMarkControllers();
    } catch (error) {
      if (!mounted || request != _sheetRequest) return;
      setState(() {
        _sheetForbidden = isAdminApiForbidden(error);
        _sheetError = adminErrorText(error);
        _sheetLoading = false;
      });
    }
  }

  void _rebuildMarkControllers() {
    for (final controller in _markControllers.values) {
      controller.dispose();
    }
    _markControllers.clear();
    final sheet = _sheet;
    final subjectId = _subjectId;
    if (sheet == null || subjectId == null) return;
    for (final student in sheet.students) {
      _markControllers[student.id] = TextEditingController(
        text: _initialMark(sheet, student, subjectId),
      );
    }
  }

  void _rebuildStudentMarkControllers() {
    for (final controller in _studentMarkControllers.values) {
      controller.dispose();
    }
    _studentMarkControllers.clear();
    final sheet = _sheet;
    final studentId = _studentId;
    if (sheet == null || studentId == null) return;
    AdminOption? student;
    for (final item in sheet.students) {
      if (item.id == studentId) {
        student = item;
        break;
      }
    }
    if (student == null) return;
    for (final subject in sheet.subjects) {
      _studentMarkControllers[subject.id] = TextEditingController(
        text: _initialMark(sheet, student, subject.id),
      );
    }
  }

  static String _initialMark(
    AdminResultSheet sheet,
    AdminOption student,
    String subjectId,
  ) {
    final raw = student.raw;
    final marks = raw['marks'];
    if (marks is Map) {
      final value =
          marks[subjectId] ??
          marks[int.tryParse(subjectId)] ??
          marks[student.id];
      if (value is Map) {
        final map = Map<String, dynamic>.from(value);
        return (map['marks'] ?? map['mark'] ?? '').toString();
      }
      if (value != null) return value.toString();
    }
    final results = raw['results'];
    if (results is List) {
      for (final item in results) {
        if (item is! Map) continue;
        final json = Map<String, dynamic>.from(item);
        final sid = (json['subject_id'] ?? json['id'] ?? '').toString();
        if (sid != subjectId) continue;
        final value = json['marks'] ?? json['mark'];
        if (value != null) return value.toString();
      }
    }
    for (final row in sheet.existing) {
      if (row.studentId != student.id || row.marks == null) continue;
      final rawSubjectId = row.raw['subject_id'];
      if (rawSubjectId != null && rawSubjectId.toString() != subjectId) {
        continue;
      }
      return row.marks.toString();
    }
    return '';
  }

  Future<void> _openFilters(AppLocalizations l10n) async {
    final result = await showAdminFilterSheet<_ResultFilterResult>(
      context: context,
      builder: (_) => _AdminResultsFilterSheet(
        classes: _classes,
        years: _years,
        initialClassId: _classId,
        initialYear: _year,
        initialTab: _tab,
        tabLabels: {
          'entry': l10n.translate('admin_marks_entry'),
          'results': l10n.translate('admin_results'),
          'publish': l10n.translate('admin_publish'),
        },
      ),
    );
    if (result == null || !mounted) return;
    final classChanged = result.classId != null && result.classId != _classId;
    final yearChanged = result.year != _year;
    setState(() {
      _tab = result.tab;
      if (classChanged) {
        _classId = result.classId;
        _subjectId = null;
        _studentId = null;
        _sheet = null;
        _sheetError = null;
        _sheetForbidden = false;
        _results = const [];
        _resultsLoaded = false;
        _publishRows = const [];
        _publishLoaded = false;
        _selectedStudentIds.clear();
      }
      if (yearChanged) {
        _year = result.year;
        _results = const [];
        _resultsLoaded = false;
      }
    });
    if (classChanged) {
      await _loadSheet();
      if (!mounted) return;
    }
    if (_tab == 'results' && !_resultsLoaded) await _loadResults();
    if (_tab == 'publish' && !_publishLoaded) await _loadPublish();
  }

  Future<void> _refresh() async {
    await _loadSheet();
    if (!mounted) return;
    if (_tab == 'results') {
      await _loadResults();
    } else if (_tab == 'publish') {
      await _loadPublish();
    }
  }

  Future<void> _saveMarks() async {
    final classId = _classId;
    final subjectId = _subjectId;
    final sheet = _sheet;
    final l10n = AppLocalizations.of(context)!;
    if (classId == null || subjectId == null || sheet == null) return;
    final marks = <String, num?>{};
    for (final student in sheet.students) {
      final text = _markControllers[student.id]?.text.trim() ?? '';
      if (text.isEmpty) {
        marks[student.id] = null;
        continue;
      }
      final value = num.tryParse(text);
      if (value == null || value < 0 || value > 100) {
        showAdminSnack(context, l10n.translate('admin_enter_valid_marks'));
        return;
      }
      marks[student.id] = value;
    }
    setState(() => _savingMarks = true);
    try {
      await _service.saveSubjectMarks(
        classId: classId,
        subjectId: subjectId,
        examId: widget.exam.id,
        marks: marks,
      );
      if (!mounted) return;
      setState(() {
        _savingMarks = false;
        _publishLoaded = false;
      });
      showAdminSnack(context, l10n.translate('admin_marks_saved'));
      await _loadSheet();
      if (_tab == 'results') await _loadResults();
    } catch (error) {
      if (!mounted) return;
      setState(() => _savingMarks = false);
      showAdminSnack(
        context,
        localizeAdminError(context, adminErrorText(error)),
      );
    }
  }

  Future<void> _saveStudentMarks() async {
    final classId = _classId;
    final studentId = _studentId;
    final sheet = _sheet;
    final l10n = AppLocalizations.of(context)!;
    if (classId == null || studentId == null || sheet == null) return;
    final marks = <String, num?>{};
    for (final subject in sheet.subjects) {
      final text = _studentMarkControllers[subject.id]?.text.trim() ?? '';
      if (text.isEmpty) {
        marks[subject.id] = null;
        continue;
      }
      final value = num.tryParse(text);
      if (value == null || value < 0 || value > 100) {
        showAdminSnack(context, l10n.translate('admin_enter_valid_marks'));
        return;
      }
      marks[subject.id] = value;
    }
    setState(() => _savingStudentMarks = true);
    try {
      await _service.saveStudentMarks(
        studentId: studentId,
        classId: classId,
        examId: widget.exam.id,
        marks: marks,
      );
      if (!mounted) return;
      setState(() {
        _savingStudentMarks = false;
        _publishLoaded = false;
      });
      showAdminSnack(context, l10n.translate('admin_student_marks_saved'));
      await _loadSheet();
      if (_tab == 'results') await _loadResults();
    } catch (error) {
      if (!mounted) return;
      setState(() => _savingStudentMarks = false);
      showAdminSnack(
        context,
        localizeAdminError(context, adminErrorText(error)),
      );
    }
  }

  Future<void> _loadResults() async {
    final classId = _classId;
    if (classId == null || _resultsLoading) return;
    final request = ++_resultsRequest;
    setState(() {
      _resultsLoading = true;
      _resultsError = null;
      _resultsForbidden = false;
    });
    try {
      final rows = await _service.getResults(
        classId: classId,
        examId: widget.exam.id,
        year: int.tryParse(_year ?? ''),
      );
      if (!mounted || request != _resultsRequest) return;
      setState(() {
        _results = rows;
        _resultsLoaded = true;
        _resultsLoading = false;
      });
    } catch (error) {
      if (!mounted || request != _resultsRequest) return;
      setState(() {
        _resultsForbidden = isAdminApiForbidden(error);
        _resultsError = adminErrorText(error);
        _resultsLoaded = true;
        _resultsLoading = false;
      });
    }
  }

  Future<void> _loadPublish() async {
    final classId = _classId;
    if (classId == null || _publishLoading) return;
    final request = ++_publishRequest;
    setState(() {
      _publishLoading = true;
      _publishError = null;
      _publishForbidden = false;
    });
    try {
      final rows = await _service.getPublishDetails(
        classId: classId,
        examId: widget.exam.id,
      );
      if (!mounted || request != _publishRequest) return;
      final uniqueRows = <AdminResultRow>[];
      final seen = <String>{};
      for (final row in rows) {
        final key = row.studentId.isNotEmpty
            ? row.studentId
            : '${row.studentName}|${row.rollNo ?? ''}';
        if (seen.add(key)) uniqueRows.add(row);
      }
      final availableIds = uniqueRows
          .map((row) => row.studentId)
          .where((id) => id.isNotEmpty)
          .toSet();
      setState(() {
        _publishRows = uniqueRows;
        _selectedStudentIds.removeWhere((id) => !availableIds.contains(id));
        _publishLoaded = true;
        _publishLoading = false;
      });
    } catch (error) {
      if (!mounted || request != _publishRequest) return;
      setState(() {
        _publishForbidden = isAdminApiForbidden(error);
        _publishError = adminErrorText(error);
        _publishLoaded = true;
        _publishLoading = false;
      });
    }
  }

  Future<void> _publishResults(
    bool publish, {
    required List<String> studentIds,
  }) async {
    final classId = _classId;
    final l10n = AppLocalizations.of(context)!;
    if (classId == null || _publishing) return;
    if (studentIds.isEmpty) {
      showAdminSnack(context, l10n.translate('admin_no_students_selected'));
      return;
    }
    final titleKey = publish
        ? 'admin_publish_selected'
        : 'admin_unpublish_selected';
    final confirmKey = publish
        ? 'admin_publish_selected_confirm'
        : 'admin_unpublish_selected_confirm';
    final confirmed = await AnimatedDialog.show<bool>(
      context: context,
      title: l10n.translate(titleKey),
      message: [
        l10n.translate(confirmKey),
        l10n
            .translate('admin_selected_count')
            .replaceAll('{count}', '${studentIds.length}'),
      ].join('\n\n'),
      icon: Icons.fact_check_outlined,
      confirmText: l10n.translate('confirm'),
      cancelText: l10n.translate('cancel'),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _publishing = true);
    try {
      await _service.publish(
        classId: classId,
        examId: widget.exam.id,
        action: publish ? 'publish' : 'unpublish',
        scope: 'student',
        studentIds: studentIds,
      );
      if (!mounted) return;
      setState(() {
        _publishing = false;
        _selectedStudentIds.clear();
      });
      showAdminSnack(
        context,
        l10n.translate(
          publish ? 'admin_results_published' : 'admin_results_unpublished',
        ),
      );
      await _loadPublish();
    } catch (error) {
      if (!mounted) return;
      setState(() => _publishing = false);
      showAdminSnack(
        context,
        localizeAdminError(context, adminErrorText(error)),
      );
    }
  }

  Future<void> _openStudentResult(AdminResultRow row) async {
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
            examId: widget.exam.id,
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
            onEdit: _can(AdminAction.edit)
                ? (subject) async {
                    final resultId = (subject.resultId ?? '').trim();
                    if (resultId.isEmpty) return;
                    final changed = await _correctMark(resultId, subject.marks);
                    if (changed != true || !sheetContext.mounted) return;
                    Navigator.of(sheetContext).pop();
                    if (!mounted) return;
                    await _loadResults();
                    await _openStudentResult(row);
                  }
                : null,
          ),
        ),
      ),
    );
  }

  Future<bool?> _correctMark(String resultId, num? initial) async {
    final controller = TextEditingController(
      text: initial == null ? '' : initial.toString(),
    );
    final l10n = AppLocalizations.of(context)!;
    final saved = await showDialog<bool>(
      context: context,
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
      if (mounted) {
        showAdminSnack(context, l10n.translate('admin_marks_saved'));
      }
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

  String _classLabel() {
    for (final option in _classes) {
      if (option.id == _classId) return option.label;
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final latestYear = _latestYear(_years);
    final filterActive =
        _tab != 'entry' ||
        (_years.isNotEmpty && _year != null && _year != latestYear);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('admin_results'),
            subtitle: widget.exam.name,
            actions: [
              AdminFilterButton(
                key: const ValueKey('admin_results_filter_button'),
                tooltip: l10n.translate('admin_filters'),
                active: filterActive,
                onTap: () => _openFilters(l10n),
              ),
            ],
          ),
          Expanded(
            child: AdminAsyncBody(
              loading: _classesLoading,
              hasData: _classes.isNotEmpty,
              forbidden: _classesForbidden,
              error: _classesError,
              empty: _classes.isEmpty,
              emptyMessage: l10n.translate('admin_no_classes'),
              emptyIcon: Icons.class_outlined,
              onRetry: _loadClasses,
              loadingWidget: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                child: const _ResultsLoadingSkeleton(),
              ),
              child: AppRefreshable(
                onRefresh: _refresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 96.h),
                  children: [
                    if (_tab == 'entry') _entrySection(l10n),
                    if (_tab == 'results') _resultsSection(l10n),
                    if (_tab == 'publish') _publishSection(l10n),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _entrySection(AppLocalizations l10n) {
    if (_sheetLoading && _sheet == null) {
      return const _ResultsLoadingSkeleton();
    }
    if (_sheetForbidden && _sheet == null) {
      return AdminForbiddenState(message: _sheetError);
    }
    if (_sheetError != null && _sheet == null) {
      return AdminInlineBanner(
        message: localizeAdminError(context, _sheetError),
        onRetry: _loadSheet,
      );
    }
    final sheet = _sheet;
    if (sheet == null) return const SizedBox.shrink();
    final canAdd = _can(AdminAction.create);
    if (sheet.students.isEmpty) {
      return EmptyState(
        icon: Icons.people_outline,
        message: l10n.translate('admin_no_students_in_class'),
      );
    }
    if (sheet.subjects.isEmpty) {
      return EmptyState(
        icon: Icons.menu_book_outlined,
        message: l10n.translate('admin_no_subjects_assigned'),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _entrySummary(sheet, l10n),
        if (_sheetError != null) ...[
          SizedBox(height: 8.h),
          AdminInlineBanner(
            message: localizeAdminError(context, _sheetError),
            onRetry: _loadSheet,
          ),
        ],
        SizedBox(height: 12.h),
        AppFilterChipRow(
          children: [
            AppFilterChip(
              key: const ValueKey('admin_results_entry_subject'),
              label: l10n.translate('admin_entry_by_subject'),
              selected: _entryMode == 'subject',
              onTap: () => setState(() => _entryMode = 'subject'),
            ),
            AppFilterChip(
              key: const ValueKey('admin_results_entry_student'),
              label: l10n.translate('admin_entry_by_student'),
              selected: _entryMode == 'student',
              onTap: () {
                setState(() => _entryMode = 'student');
                _rebuildStudentMarkControllers();
              },
            ),
          ],
        ),
        SizedBox(height: 12.h),
        if (_entryMode == 'student')
          ..._studentEntryFields(sheet, canAdd, l10n)
        else
          ..._subjectEntryFields(sheet, canAdd, l10n),
      ],
    );
  }

  Widget _entrySummary(AdminResultSheet sheet, AppLocalizations l10n) {
    final classLabel = _classLabel();
    return AdminFormCard(
      children: [
        Row(
          children: [
            _iconBadge(context, Icons.edit_note_rounded),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    classLabel.isEmpty
                        ? l10n.translate('admin_marks_entry')
                        : classLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.inkOf(context),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '${sheet.students.length} ${l10n.translate('students').toLowerCase()}'
                    ' · ${sheet.subjects.length} ${l10n.translate('admin_subjects').toLowerCase()}',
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
        SizedBox(height: 10.h),
        Text(
          l10n.translate('admin_marks_entry_hint'),
          style: TextStyle(
            fontSize: 12.sp,
            height: 1.35,
            color: AppColors.mutedOf(context),
          ),
        ),
      ],
    );
  }

  List<Widget> _subjectEntryFields(
    AdminResultSheet sheet,
    bool canAdd,
    AppLocalizations l10n,
  ) {
    return [
      AdminLabeledField(
        label: l10n.translate('admin_subject'),
        child: AppSurfaceDropdown<String>(
          value: _subjectId,
          hint: l10n.translate('admin_subject'),
          items: [
            for (final option in sheet.subjects)
              DropdownMenuItem(
                value: option.id,
                child: Text(
                  option.label.isEmpty ? option.id : option.label,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (value) {
            setState(() => _subjectId = value);
            _rebuildMarkControllers();
          },
        ),
      ),
      SizedBox(height: 12.h),
      for (var i = 0; i < sheet.students.length; i++)
        _markFieldRow(
          title: sheet.students[i].label.isEmpty
              ? sheet.students[i].id
              : sheet.students[i].label,
          subtitle: _rollSubtitle(sheet.students[i], l10n),
          controller: _markControllers[sheet.students[i].id],
          hint: l10n.translate('admin_marks'),
          index: i,
        ),
      SizedBox(height: 8.h),
      FilledButton(
        onPressed: (_savingMarks || _subjectId == null || !canAdd)
            ? null
            : _saveMarks,
        child: Text(
          l10n.translate(_savingMarks ? 'saving' : 'admin_save_marks'),
        ),
      ),
    ];
  }

  List<Widget> _studentEntryFields(
    AdminResultSheet sheet,
    bool canAdd,
    AppLocalizations l10n,
  ) {
    return [
      AdminLabeledField(
        label: l10n.translate('admin_student'),
        child: AppSurfaceDropdown<String>(
          value: _studentId,
          hint: l10n.translate('admin_student'),
          items: [
            for (final option in sheet.students)
              DropdownMenuItem(
                value: option.id,
                child: Text(
                  option.label.isEmpty ? option.id : option.label,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (value) {
            setState(() => _studentId = value);
            _rebuildStudentMarkControllers();
          },
        ),
      ),
      SizedBox(height: 12.h),
      for (var i = 0; i < sheet.subjects.length; i++)
        _markFieldRow(
          title: sheet.subjects[i].label.isEmpty
              ? sheet.subjects[i].id
              : sheet.subjects[i].label,
          controller: _studentMarkControllers[sheet.subjects[i].id],
          hint: l10n.translate('admin_marks'),
          index: i,
        ),
      SizedBox(height: 8.h),
      FilledButton(
        onPressed: (_savingStudentMarks || _studentId == null || !canAdd)
            ? null
            : _saveStudentMarks,
        child: Text(
          l10n.translate(
            _savingStudentMarks ? 'saving' : 'admin_save_student_marks',
          ),
        ),
      ),
    ];
  }

  String? _rollSubtitle(AdminOption option, AppLocalizations l10n) {
    final roll =
        option.raw['roll_no'] ??
        option.raw['roll'] ??
        option.raw['roll_number'];
    if (roll == null || roll.toString().trim().isEmpty) return null;
    return '${l10n.translate('roll')}: $roll';
  }

  Widget _markFieldRow({
    required String title,
    String? subtitle,
    required TextEditingController? controller,
    required String hint,
    int? index,
  }) {
    final hasSubtitle = (subtitle ?? '').trim().isNotEmpty;
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 10.h),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Row(
        children: [
          if (index != null) ...[
            Container(
              width: 28.w,
              height: 28.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
            SizedBox(width: 10.w),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkOf(context),
                  ),
                ),
                if (hasSubtitle)
                  Padding(
                    padding: EdgeInsets.only(top: 2.h),
                    child: Text(
                      subtitle!.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppColors.mutedOf(context),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          SizedBox(
            width: 96.w,
            child: TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.inkOf(context),
              ),
              decoration: InputDecoration(
                hintText: hint,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 8.w,
                  vertical: 10.h,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _resultsSection(AppLocalizations l10n) {
    if (!_resultsLoaded && (_resultsLoading || _classId != null)) {
      return const _ResultsLoadingSkeleton();
    }
    return AdminAsyncBody(
      loading: false,
      hasData: _results.isNotEmpty,
      forbidden: _resultsForbidden,
      error: _resultsError,
      empty: _results.isEmpty,
      emptyMessage: l10n.translate('admin_no_results'),
      emptyIcon: Icons.leaderboard_outlined,
      onRetry: _loadResults,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_resultsError != null) ...[
            AdminInlineBanner(
              message: localizeAdminError(context, _resultsError),
              onRetry: _loadResults,
            ),
            SizedBox(height: 8.h),
          ],
          _resultsSummary(l10n),
          SizedBox(height: 12.h),
          AppGroupedCard(
            children: [
              for (var index = 0; index < _results.length; index++)
                _resultRow(_results[index], index, l10n),
            ],
          ),
        ],
      ),
    );
  }

  Widget _resultsSummary(AppLocalizations l10n) {
    final gpaValues = _results
        .map((row) => row.gpa)
        .whereType<num>()
        .toList(growable: false);
    final avgGpa = gpaValues.isEmpty
        ? null
        : gpaValues.reduce((a, b) => a + b) / gpaValues.length;
    final passed = _results.where((row) => !_isFailed(row.status)).length;
    final classLabel = _classLabel();
    return AdminFormCard(
      children: [
        Row(
          children: [
            _iconBadge(context, Icons.leaderboard_outlined),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    classLabel.isEmpty
                        ? l10n.translate('admin_results')
                        : classLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.inkOf(context),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    [
                      widget.exam.name,
                      if ((_year ?? '').trim().isNotEmpty)
                        '${l10n.translate('admin_academic_year')}: $_year',
                    ].join(' · '),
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
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: _SummaryStat(
                label: l10n.translate('students'),
                value: '${_results.length}',
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: _SummaryStat(
                label: l10n.translate('admin_gpa'),
                value: avgGpa == null ? '—' : _formatNumber(avgGpa),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: _SummaryStat(
                label: l10n.translate('admin_passed'),
                value: '$passed/${_results.length}',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _resultRow(AdminResultRow row, int index, AppLocalizations l10n) {
    final position = row.position ?? index + 1;
    final grade = (row.grade ?? '').trim();
    final failed = _isFailed(row.status);
    final subtitleParts = <String>[
      if ((row.rollNo ?? '').trim().isNotEmpty)
        '${l10n.translate('roll')}: ${row.rollNo}',
      '${l10n.translate('admin_position')}: $position',
      if ((row.status ?? '').trim().isNotEmpty) _statusText(row.status, l10n),
    ];
    return AppListRow(
      icon: Icons.leaderboard_outlined,
      iconColor: index == 0 ? AppColors.primary : AppColors.mutedOf(context),
      title: row.studentName.trim().isEmpty
          ? l10n.translate('not_available')
          : row.studentName,
      subtitle: subtitleParts.join(' · '),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (row.total != null)
                Text(
                  _formatNumber(row.total),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkOf(context),
                  ),
                ),
              if (row.gpa != null)
                Text(
                  '${l10n.translate('admin_gpa')} ${_formatNumber(row.gpa)}',
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: AppColors.mutedOf(context),
                  ),
                ),
            ],
          ),
          if (grade.isNotEmpty) ...[
            SizedBox(width: 8.w),
            AppStatusChip(label: grade, positive: !failed),
          ],
        ],
      ),
      onTap: () => _openStudentResult(row),
    );
  }

  Widget _publishSection(AppLocalizations l10n) {
    if (!_publishLoaded && (_publishLoading || _classId != null)) {
      return const _ResultsLoadingSkeleton();
    }
    return AdminAsyncBody(
      loading: false,
      hasData: _publishRows.isNotEmpty,
      forbidden: _publishForbidden,
      error: _publishError,
      empty: _publishRows.isEmpty,
      emptyMessage: l10n.translate('admin_no_results'),
      emptyIcon: Icons.campaign_outlined,
      onRetry: _loadPublish,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_publishError != null) ...[
            AdminInlineBanner(
              message: localizeAdminError(context, _publishError),
              onRetry: _loadPublish,
            ),
            SizedBox(height: 8.h),
          ],
          _publishSummary(l10n),
          SizedBox(height: 12.h),
          AppGroupedCard(
            children: [for (final row in _publishRows) _publishRow(row, l10n)],
          ),
          if (_can(AdminAction.edit)) ...[
            SizedBox(height: 16.h),
            _publishActions(l10n),
          ],
        ],
      ),
    );
  }

  Widget _publishSummary(AppLocalizations l10n) {
    final canPublish = _can(AdminAction.edit);
    final selectable = _publishRows
        .where((row) => row.studentId.isNotEmpty)
        .toList(growable: false);
    final published = _publishRows.where((row) => row.isPublic == true).length;
    final allSelected =
        selectable.isNotEmpty &&
        selectable.every((row) => _selectedStudentIds.contains(row.studentId));
    final classLabel = _classLabel();
    return AdminFormCard(
      children: [
        Row(
          children: [
            _iconBadge(context, Icons.campaign_outlined),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    classLabel.isEmpty
                        ? l10n.translate('admin_publish')
                        : classLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.inkOf(context),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '${_publishRows.length} ${l10n.translate('students').toLowerCase()}'
                    ' · $published ${l10n.translate('admin_published').toLowerCase()}',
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
        if (canPublish && selectable.isNotEmpty) ...[
          SizedBox(height: 8.h),
          Row(
            children: [
              SizedBox(
                width: 32.w,
                height: 32.w,
                child: Checkbox(
                  value: allSelected,
                  onChanged: (_) => _toggleAllPublish(selectable, allSelected),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  l10n.translate('admin_select_all'),
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkOf(context),
                  ),
                ),
              ),
              if (_selectedStudentIds.isNotEmpty)
                Text(
                  l10n
                      .translate('admin_selected_count')
                      .replaceAll('{count}', '${_selectedStudentIds.length}'),
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.mutedOf(context),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  void _toggleAllPublish(List<AdminResultRow> rows, bool allSelected) {
    setState(() {
      for (final row in rows) {
        if (allSelected) {
          _selectedStudentIds.remove(row.studentId);
        } else {
          _selectedStudentIds.add(row.studentId);
        }
      }
    });
  }

  void _togglePublishStudent(String studentId) {
    if (studentId.trim().isEmpty) return;
    setState(() {
      if (!_selectedStudentIds.add(studentId)) {
        _selectedStudentIds.remove(studentId);
      }
    });
  }

  Widget _publishRow(AdminResultRow row, AppLocalizations l10n) {
    final canPublish = _can(AdminAction.edit);
    final selectable = row.studentId.isNotEmpty;
    final selected = selectable && _selectedStudentIds.contains(row.studentId);
    final published = row.isPublic == true;
    final subtitleParts = <String>[
      if ((row.rollNo ?? '').trim().isNotEmpty)
        '${l10n.translate('roll')}: ${row.rollNo}',
      if (row.total != null)
        '${l10n.translate('admin_total_marks')}: ${_formatNumber(row.total)}',
      if ((row.grade ?? '').trim().isNotEmpty)
        '${l10n.translate('admin_grade')}: ${row.grade}',
      published
          ? l10n.translate('admin_published')
          : l10n.translate('admin_not_published'),
    ];
    return AppListRow(
      icon: published ? Icons.check_circle_outline : Icons.person_outline,
      iconColor: published ? AppColors.primary : AppColors.mutedOf(context),
      title: row.studentName.trim().isEmpty
          ? l10n.translate('not_available')
          : row.studentName,
      subtitle: subtitleParts.join(' · '),
      onTap: canPublish && selectable
          ? () => _togglePublishStudent(row.studentId)
          : null,
      trailing: canPublish && selectable
          ? Checkbox(
              value: selected,
              onChanged: (_) => _togglePublishStudent(row.studentId),
            )
          : AppStatusChip(
              label: l10n.translate(
                published ? 'admin_published' : 'admin_not_published',
              ),
              positive: published,
            ),
    );
  }

  Widget _publishActions(AppLocalizations l10n) {
    final selectedRows = _publishRows
        .where(
          (row) =>
              row.studentId.isNotEmpty &&
              _selectedStudentIds.contains(row.studentId),
        )
        .toList(growable: false);
    final publishIds = selectedRows
        .where((row) => row.isPublic != true)
        .map((row) => row.studentId)
        .toList(growable: false);
    final unpublishIds = selectedRows
        .where((row) => row.isPublic == true)
        .map((row) => row.studentId)
        .toList(growable: false);
    final publishLabel = l10n.translate('admin_publish_selected');
    final unpublishLabel = l10n.translate('admin_unpublish_selected');
    return AdminFormCard(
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
          onPressed: (_publishing || publishIds.isEmpty)
              ? null
              : () => _publishResults(true, studentIds: publishIds),
          child: Text(
            publishIds.isEmpty
                ? publishLabel
                : '$publishLabel (${publishIds.length})',
          ),
        ),
        SizedBox(height: 8.h),
        OutlinedButton(
          onPressed: (_publishing || unpublishIds.isEmpty)
              ? null
              : () => _publishResults(false, studentIds: unpublishIds),
          child: Text(
            unpublishIds.isEmpty
                ? unpublishLabel
                : '$unpublishLabel (${unpublishIds.length})',
          ),
        ),
      ],
    );
  }

  Widget _iconBadge(BuildContext context, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 44.w,
      height: 44.w,
      decoration: BoxDecoration(
        color: isDark ? AppColors.borderDark : AppColors.lightSage,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Icon(icon, size: 22.sp, color: AppColors.primary),
    );
  }
}

String _formatNumber(num? value) {
  if (value == null) return '—';
  if (value == value.roundToDouble()) return value.toStringAsFixed(0);
  return value.toStringAsFixed(2);
}

bool _isFailed(String? status) {
  final value = (status ?? '').trim().toLowerCase();
  return value == 'failed' || value == 'fail';
}

String _statusText(String? status, AppLocalizations l10n) {
  final value = (status ?? '').trim().toLowerCase();
  if (value == 'passed' || value == 'pass') {
    return l10n.translate('admin_passed');
  }
  if (value == 'failed' || value == 'fail') {
    return l10n.translate('admin_failed');
  }
  return (status ?? '').trim();
}

class _ResultsLoadingSkeleton extends StatelessWidget {
  const _ResultsLoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LoadingShimmer(height: 88.h, width: double.infinity),
        SizedBox(height: 12.h),
        for (var i = 0; i < 4; i++)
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
                        LoadingShimmer(height: 15.h, width: 150.w),
                        SizedBox(height: 8.h),
                        LoadingShimmer(height: 12.h, width: 100.w),
                      ],
                    ),
                  ),
                  SizedBox(width: 12.w),
                  LoadingShimmer(
                    width: 42.w,
                    height: 22.h,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _SummaryStat extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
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
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.inkOf(context),
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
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

/// Subject-wise result of one student in one exam.
class AdminStudentResultSheet extends StatelessWidget {
  final AdminStudentResult result;
  final String fallbackName;
  final Future<void> Function(AdminSubjectMark subject)? onEdit;

  const AdminStudentResultSheet({
    super.key,
    required this.result,
    required this.fallbackName,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    final name = result.studentName.trim().isNotEmpty
        ? result.studentName
        : (fallbackName.trim().isNotEmpty
              ? fallbackName
              : l10n.translate('admin_student_result'));
    final metaParts = <String>[
      if ((result.className ?? '').trim().isNotEmpty) result.className!.trim(),
      if ((result.rollNo ?? '').trim().isNotEmpty)
        '${l10n.translate('roll')}: ${result.rollNo}',
      if ((result.examName ?? '').trim().isNotEmpty) result.examName!.trim(),
    ];
    final statusText = _statusText(result.status, l10n);
    final failed = _isFailed(result.status);
    final grade = (result.grade ?? '').trim();
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, viewInsets + 24.h),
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
              Row(
                children: [
                  Container(
                    width: 48.w,
                    height: 48.w,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Icon(
                      Icons.person_outline_rounded,
                      size: 24.sp,
                      color: AppColors.primary,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.inkOf(context),
                          ),
                        ),
                        if (metaParts.isNotEmpty) ...[
                          SizedBox(height: 4.h),
                          Text(
                            metaParts.join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppColors.mutedOf(context),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (statusText.isNotEmpty) ...[
                    SizedBox(width: 8.w),
                    AppStatusChip(label: statusText, positive: !failed),
                  ],
                ],
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Expanded(
                    child: _SummaryStat(
                      label: l10n.translate('admin_total_marks'),
                      value: _formatNumber(result.total),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: _SummaryStat(
                      label: l10n.translate('admin_gpa'),
                      value: _formatNumber(result.gpa),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: _SummaryStat(
                      label: l10n.translate('admin_grade'),
                      value: grade.isEmpty ? '—' : grade,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              AdminFilterSectionLabel(l10n.translate('admin_subjects')),
              SizedBox(height: 8.h),
              if (result.subjects.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  child: Text(
                    l10n.translate('admin_no_results'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: AppColors.mutedOf(context),
                    ),
                  ),
                )
              else
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: AppColors.borderOf(context)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (var i = 0; i < result.subjects.length; i++) ...[
                        if (i > 0)
                          Divider(
                            height: 1,
                            color: AppColors.borderOf(context),
                          ),
                        _subjectRow(context, result.subjects[i], l10n),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _subjectRow(
    BuildContext context,
    AdminSubjectMark subject,
    AppLocalizations l10n,
  ) {
    final grade = (subject.grade ?? '').trim();
    final metaParts = <String>[
      if (grade.isNotEmpty) '${l10n.translate('admin_grade')}: $grade',
      if (subject.gpa != null)
        '${l10n.translate('admin_gpa')}: ${_formatNumber(subject.gpa)}',
    ];
    final canEdit =
        onEdit != null && (subject.resultId ?? '').trim().isNotEmpty;
    return Padding(
      padding: EdgeInsets.fromLTRB(14.w, 12.h, 8.w, 12.h),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject.subjectName.trim().isEmpty
                      ? l10n.translate('not_available')
                      : subject.subjectName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkOf(context),
                  ),
                ),
                if (metaParts.isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  Text(
                    metaParts.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppColors.mutedOf(context),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            subject.marks == null ? '—' : _formatNumber(subject.marks),
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.inkOf(context),
            ),
          ),
          if (canEdit)
            IconButton(
              tooltip: l10n.translate('admin_edit_mark'),
              icon: Icon(Icons.edit_outlined, size: 18.sp),
              onPressed: () => onEdit!(subject),
            )
          else
            SizedBox(width: 8.w),
        ],
      ),
    );
  }
}

class _ResultFilterResult {
  final String tab;
  final String? classId;
  final String? year;

  const _ResultFilterResult({required this.tab, this.classId, this.year});
}

class _AdminResultsFilterSheet extends StatefulWidget {
  final List<AdminOption> classes;
  final List<AdminOption> years;
  final String? initialClassId;
  final String? initialYear;
  final String initialTab;
  final Map<String, String> tabLabels;

  const _AdminResultsFilterSheet({
    required this.classes,
    required this.years,
    required this.initialClassId,
    required this.initialYear,
    required this.initialTab,
    required this.tabLabels,
  });

  @override
  State<_AdminResultsFilterSheet> createState() =>
      _AdminResultsFilterSheetState();
}

class _AdminResultsFilterSheetState extends State<_AdminResultsFilterSheet> {
  String? _classId;
  String? _year;
  late String _tab;

  @override
  void initState() {
    super.initState();
    _classId = widget.initialClassId;
    _year = widget.initialYear;
    _tab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final validClass =
        _classId != null &&
        widget.classes.any((option) => option.id == _classId);
    return AdminFilterSheetFrame(
      title: l10n.translate('admin_filters'),
      subtitle: widget.tabLabels[_tab],
      onClear: () => setState(() {
        _classId = null;
        _year = null;
        _tab = widget.initialTab;
      }),
      onApply: () => Navigator.of(
        context,
      ).pop(_ResultFilterResult(tab: _tab, classId: _classId, year: _year)),
      children: [
        AdminFilterSectionLabel(l10n.translate('admin_filter_section')),
        SizedBox(height: 8.h),
        AdminFilterChipWrap(
          children: [
            for (final tab in const ['entry', 'results', 'publish'])
              AdminFilterChipOption(
                key: ValueKey('admin_results_filter_$tab'),
                label: widget.tabLabels[tab] ?? tab,
                selected: _tab == tab,
                onTap: () => setState(() => _tab = tab),
              ),
          ],
        ),
        SizedBox(height: 18.h),
        AdminFilterSectionLabel(l10n.translate('admin_class_batch')),
        SizedBox(height: 8.h),
        AppSurfaceDropdown<String>(
          value: validClass ? _classId : '',
          hint: l10n.translate('admin_select_class'),
          items: [
            for (final option in widget.classes)
              DropdownMenuItem(
                value: option.id,
                child: Text(
                  option.label.isEmpty ? option.id : option.label,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (value) => setState(() {
            final normalized = (value ?? '').trim();
            _classId = normalized.isEmpty ? null : normalized;
          }),
        ),
        if (widget.years.isNotEmpty) ...[
          SizedBox(height: 18.h),
          AdminFilterSectionLabel(l10n.translate('admin_academic_year')),
          SizedBox(height: 8.h),
          AdminFilterChipWrap(
            children: [
              for (final option in widget.years)
                AdminFilterChipOption(
                  key: ValueKey('admin_results_filter_year_${option.id}'),
                  label: option.label.isEmpty ? option.id : option.label,
                  selected: _year == option.id,
                  onTap: () => setState(() {
                    _year = _year == option.id ? null : option.id;
                  }),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
