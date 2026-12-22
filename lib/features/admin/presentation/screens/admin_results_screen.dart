import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/animated_dialog.dart';
import '../../../../shared/widgets/app_dialog_shell.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_surface_dropdown.dart';
import '../../../../shared/widgets/custom_appbar.dart';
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

  bool _publishLoading = false;
  bool _publishForbidden = false;
  bool _publishLoaded = false;
  String? _publishError;
  List<AdminResultRow> _publishRows = const [];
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
      final selected =
          _classId ?? (options.isNotEmpty ? options.first.id : null);
      setState(() {
        _classes = options;
        _classId = selected;
        _classesLoading = false;
      });
      if (selected != null) await _loadSheet();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _classesForbidden = isAdminApiForbidden(error);
        _classesError = adminErrorText(error);
        _classesLoading = false;
      });
    }
  }

  Future<void> _loadSheet() async {
    final classId = _classId;
    if (classId == null) return;
    if (!mounted) return;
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
      if (!mounted) return;
      final subjectId = (sheet.subjects.any((item) => item.id == _subjectId))
          ? _subjectId
          : (sheet.subjects.isNotEmpty ? sheet.subjects.first.id : null);
      final studentId = (sheet.students.any((item) => item.id == _studentId))
          ? _studentId
          : (sheet.students.isNotEmpty ? sheet.students.first.id : null);
      setState(() {
        _sheet = sheet;
        _subjectId = subjectId;
        _studentId = studentId;
        _sheetLoading = false;
      });
      _rebuildMarkControllers();
      _rebuildStudentMarkControllers();
    } catch (error) {
      if (!mounted) return;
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

  Future<void> _selectClass(String? classId) async {
    if (classId == null || classId == _classId) return;
    setState(() {
      _classId = classId;
      _subjectId = null;
      _studentId = null;
      _results = const [];
      _resultsLoaded = false;
      _publishRows = const [];
      _publishLoaded = false;
      _selectedStudentIds.clear();
    });
    await _loadSheet();
    if (_tab == 'results') await _loadResults();
    if (_tab == 'publish') await _loadPublish();
  }

  Future<void> _selectTab(String tab) async {
    if (_tab == tab) return;
    setState(() => _tab = tab);
    if (tab == 'results' && !_resultsLoaded) await _loadResults();
    if (tab == 'publish' && !_publishLoaded) await _loadPublish();
  }

  Future<void> _openFilters(AppLocalizations l10n) async {
    final result = await showAdminFilterSheet<_ResultFilterResult>(
      context: context,
      builder: (_) => _AdminResultsFilterSheet(
        classes: _classes,
        initialClassId: _classId,
        initialTab: _tab,
        tabLabels: {
          'entry': l10n.translate('admin_marks_entry'),
          'results': l10n.translate('admin_results'),
          'publish': l10n.translate('admin_publish'),
        },
      ),
    );
    if (result == null || !mounted) return;
    if (result.classId != null && result.classId != _classId) {
      await _selectClass(result.classId);
    }
    if (!mounted) return;
    await _selectTab(result.tab);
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
      setState(() => _savingMarks = false);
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
      setState(() => _savingStudentMarks = false);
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
    setState(() {
      _resultsLoading = true;
      _resultsError = null;
      _resultsForbidden = false;
    });
    try {
      final rows = await _service.getResults(
        classId: classId,
        examId: widget.exam.id,
      );
      if (!mounted) return;
      setState(() {
        _results = rows;
        _resultsLoaded = true;
        _resultsLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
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
      if (!mounted) return;
      final availableIds = rows
          .map((row) => row.studentId)
          .where((id) => id.isNotEmpty)
          .toSet();
      setState(() {
        _publishRows = rows;
        _selectedStudentIds.removeWhere((id) => !availableIds.contains(id));
        _publishLoaded = true;
        _publishLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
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
    bool selectedStudents = false,
  }) async {
    final classId = _classId;
    final l10n = AppLocalizations.of(context)!;
    if (classId == null) return;
    final studentIds = _selectedStudentIds.toList(growable: false);
    if (selectedStudents && studentIds.isEmpty) {
      showAdminSnack(context, l10n.translate('admin_no_students_selected'));
      return;
    }
    final titleKey = selectedStudents
        ? (publish ? 'admin_publish_selected' : 'admin_unpublish_selected')
        : (publish ? 'admin_publish_results' : 'admin_unpublish_results');
    final confirmKey = selectedStudents
        ? (publish
              ? 'admin_publish_selected_confirm'
              : 'admin_unpublish_selected_confirm')
        : (publish
              ? 'admin_publish_results_confirm'
              : 'admin_unpublish_results_confirm');
    final confirmed = await AnimatedDialog.show<bool>(
      context: context,
      title: l10n.translate(titleKey),
      message: [
        l10n.translate(confirmKey),
        if (selectedStudents)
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
        scope: selectedStudents ? 'student' : 'class',
        studentIds: studentIds,
      );
      if (!mounted) return;
      setState(() {
        _publishing = false;
        if (selectedStudents) _selectedStudentIds.clear();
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
    final l10n = AppLocalizations.of(context)!;
    await guardAdminBottomSheet(
      () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => AdminAsyncSheet<List<AdminSubjectMark>>(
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
          builder: (sheetContext, subjects) => Padding(
            padding: EdgeInsets.fromLTRB(
              16.w,
              16.h,
              16.w,
              MediaQuery.of(sheetContext).viewInsets.bottom + 24.h,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  row.studentName.isEmpty
                      ? l10n.translate('admin_student_result')
                      : row.studentName,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkOf(sheetContext),
                  ),
                ),
                SizedBox(height: 12.h),
                if (subjects.isEmpty)
                  Text(
                    l10n.translate('admin_no_results'),
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: AppColors.mutedOf(sheetContext),
                    ),
                  )
                else
                  for (final subject in subjects)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 6.h),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              subject.subjectName.isEmpty
                                  ? l10n.translate('not_available')
                                  : subject.subjectName,
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: AppColors.inkOf(sheetContext),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Text(
                            [
                              subject.marks?.toString() ?? '—',
                              if ((subject.grade ?? '').isNotEmpty)
                                subject.grade!,
                            ].join(' · '),
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: AppColors.mutedOf(sheetContext),
                            ),
                          ),
                          if (_can(AdminAction.edit) &&
                              (subject.resultId ?? '').trim().isNotEmpty)
                            IconButton(
                              tooltip: l10n.translate('edit'),
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              onPressed: () async {
                                final resultId = subject.resultId!.trim();
                                final changed = await _correctMark(
                                  resultId,
                                  subject.marks,
                                );
                                if (changed != true || !sheetContext.mounted) {
                                  return;
                                }
                                Navigator.of(sheetContext).pop();
                                if (!mounted) return;
                                await _loadResults();
                                await _openStudentResult(row);
                              },
                            ),
                        ],
                      ),
                    ),
              ],
            ),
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: '${l10n.translate('admin_results')} · ${widget.exam.name}',
            actions: [
              AdminFilterButton(
                key: const ValueKey('admin_results_filter_button'),
                tooltip: l10n.translate('admin_filters'),
                active: _tab != 'entry',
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
              child: ListView(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 96.h),
                children: [
                  if (_tab == 'entry') _entrySection(l10n),
                  if (_tab == 'results') _resultsSection(l10n),
                  if (_tab == 'publish') _publishSection(l10n),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _entrySection(AppLocalizations l10n) {
    if (_sheetLoading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 24.h),
        child: const LinearProgressIndicator(),
      );
    }
    if (_sheetForbidden && _sheet == null) {
      return AdminForbiddenState(message: _sheetError);
    }
    if (_sheetError != null && _sheet == null) {
      return Padding(
        padding: EdgeInsets.only(bottom: 8.h),
        child: AdminInlineBanner(
          message: localizeAdminError(context, _sheetError),
          onRetry: _loadSheet,
        ),
      );
    }
    final sheet = _sheet;
    if (sheet == null) return const SizedBox.shrink();
    final canAdd = _can(AdminAction.create);
    if (sheet.students.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Text(
          l10n.translate('admin_no_students_in_class'),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13.sp, color: AppColors.mutedOf(context)),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFilterChipRow(
          children: [
            AppFilterChip(
              label: l10n.translate('admin_entry_by_subject'),
              selected: _entryMode == 'subject',
              onTap: () => setState(() => _entryMode = 'subject'),
            ),
            AppFilterChip(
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
        if (sheet.subjects.isEmpty)
          Text(
            l10n.translate('admin_no_subjects_assigned'),
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.mutedOf(context),
            ),
          )
        else if (_entryMode == 'student')
          ..._studentEntryFields(sheet, canAdd, l10n)
        else
          ..._subjectEntryFields(sheet, canAdd, l10n),
      ],
    );
  }

  List<Widget> _subjectEntryFields(
    AdminResultSheet sheet,
    bool canAdd,
    AppLocalizations l10n,
  ) {
    return [
      DropdownButtonFormField<String>(
        value: _subjectId,
        isExpanded: true,
        decoration: InputDecoration(labelText: l10n.translate('admin_subject')),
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
      SizedBox(height: 12.h),
      for (final student in sheet.students)
        Padding(
          padding: EdgeInsets.only(bottom: 10.h),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  student.label.isEmpty ? student.id : student.label,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.inkOf(context),
                  ),
                ),
              ),
              SizedBox(
                width: 110.w,
                child: TextField(
                  controller: _markControllers[student.id],
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    hintText: l10n.translate('admin_marks'),
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      SizedBox(height: 12.h),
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
      DropdownButtonFormField<String>(
        value: _studentId,
        isExpanded: true,
        decoration: InputDecoration(labelText: l10n.translate('admin_student')),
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
      SizedBox(height: 12.h),
      for (final subject in sheet.subjects)
        Padding(
          padding: EdgeInsets.only(bottom: 10.h),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  subject.label.isEmpty ? subject.id : subject.label,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.inkOf(context),
                  ),
                ),
              ),
              SizedBox(
                width: 110.w,
                child: TextField(
                  controller: _studentMarkControllers[subject.id],
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    hintText: l10n.translate('admin_marks'),
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      SizedBox(height: 12.h),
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

  Widget _resultsSection(AppLocalizations l10n) {
    return AdminAsyncBody(
      loading: !_resultsLoaded && (_resultsLoading || _classId != null),
      hasData: _results.isNotEmpty,
      forbidden: _resultsForbidden,
      error: _resultsError,
      empty: _results.isEmpty,
      emptyMessage: l10n.translate('admin_no_results'),
      emptyIcon: Icons.leaderboard_outlined,
      onRetry: _loadResults,
      child: Column(
        children: [
          if (_resultsError != null)
            Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: AdminInlineBanner(
                message: localizeAdminError(context, _resultsError),
                onRetry: _loadResults,
              ),
            ),
          AppGroupedCard(
            children: [
              for (var index = 0; index < _results.length; index++)
                Builder(
                  builder: (context) {
                    final row = _results[index];
                    final position = row.position ?? index + 1;
                    return AppListRow(
                      icon: Icons.leaderboard_outlined,
                      title: row.studentName.isEmpty
                          ? l10n.translate('not_available')
                          : row.studentName,
                      subtitle: [
                        '${l10n.translate('admin_position')}: $position',
                        if (row.total != null)
                          '${l10n.translate('admin_total_marks')}: ${row.total}',
                        if ((row.grade ?? '').isNotEmpty) row.grade!,
                      ].join(' · '),
                      trailing: row.gpa == null
                          ? null
                          : Text(
                              'GPA ${row.gpa}',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.mutedOf(context),
                              ),
                            ),
                      onTap: () => _openStudentResult(row),
                    );
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _publishSection(AppLocalizations l10n) {
    final canPublish = _can(AdminAction.edit);
    return AdminAsyncBody(
      loading: !_publishLoaded && (_publishLoading || _classId != null),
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
          if (_publishError != null)
            Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: AdminInlineBanner(
                message: localizeAdminError(context, _publishError),
                onRetry: _loadPublish,
              ),
            ),
          AppGroupedCard(
            children: [
              for (final row in _publishRows)
                AppListRow(
                  icon: Icons.person_outline,
                  title: row.studentName.isEmpty
                      ? l10n.translate('not_available')
                      : row.studentName,
                  subtitle: [
                    if (row.rollNo != null && row.rollNo!.isNotEmpty)
                      row.rollNo!,
                    if (row.total != null)
                      '${l10n.translate('admin_total_marks')}: ${row.total}',
                  ].join(' · '),
                  onTap: row.studentId.isEmpty
                      ? null
                      : () => setState(() {
                          if (!_selectedStudentIds.add(row.studentId)) {
                            _selectedStudentIds.remove(row.studentId);
                          }
                        }),
                  trailing: row.studentId.isEmpty
                      ? null
                      : Checkbox(
                          value: _selectedStudentIds.contains(row.studentId),
                          onChanged: canPublish
                              ? (selected) => setState(() {
                                  if (selected == true) {
                                    _selectedStudentIds.add(row.studentId);
                                  } else {
                                    _selectedStudentIds.remove(row.studentId);
                                  }
                                })
                              : null,
                        ),
                ),
            ],
          ),
          if (_selectedStudentIds.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Text(
              l10n
                  .translate('admin_selected_count')
                  .replaceAll('{count}', '${_selectedStudentIds.length}'),
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.mutedOf(context),
              ),
            ),
          ],
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: (!canPublish || _publishing)
                      ? null
                      : () => _publishResults(true),
                  child: Text(l10n.translate('admin_publish_results')),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: OutlinedButton(
                  onPressed: (!canPublish || _publishing)
                      ? null
                      : () => _publishResults(false),
                  child: Text(l10n.translate('admin_unpublish_results')),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed:
                      (!canPublish ||
                          _publishing ||
                          _selectedStudentIds.isEmpty)
                      ? null
                      : () => _publishResults(true, selectedStudents: true),
                  child: Text(l10n.translate('admin_publish_selected')),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: OutlinedButton(
                  onPressed:
                      (!canPublish ||
                          _publishing ||
                          _selectedStudentIds.isEmpty)
                      ? null
                      : () => _publishResults(false, selectedStudents: true),
                  child: Text(l10n.translate('admin_unpublish_selected')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResultFilterResult {
  final String tab;
  final String? classId;

  const _ResultFilterResult({required this.tab, this.classId});
}

class _AdminResultsFilterSheet extends StatefulWidget {
  final List<AdminOption> classes;
  final String? initialClassId;
  final String initialTab;
  final Map<String, String> tabLabels;

  const _AdminResultsFilterSheet({
    required this.classes,
    required this.initialClassId,
    required this.initialTab,
    required this.tabLabels,
  });

  @override
  State<_AdminResultsFilterSheet> createState() =>
      _AdminResultsFilterSheetState();
}

class _AdminResultsFilterSheetState extends State<_AdminResultsFilterSheet> {
  String? _classId;
  late String _tab;

  @override
  void initState() {
    super.initState();
    _classId = widget.initialClassId;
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
      onApply: () => Navigator.of(
        context,
      ).pop(_ResultFilterResult(tab: _tab, classId: _classId)),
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
      ],
    );
  }
}
