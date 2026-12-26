import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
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

class AdminSubjectsScreen extends StatefulWidget {
  final AdminSession session;
  final AdminV1Service? service;

  const AdminSubjectsScreen({super.key, required this.session, this.service});

  @override
  State<AdminSubjectsScreen> createState() => _AdminSubjectsScreenState();
}

class _AdminSubjectsScreenState extends State<AdminSubjectsScreen> {
  late final AdminV1Service _service;
  bool _loading = true;
  bool _forbidden = false;
  String? _error;
  String _tab = 'subjects';
  List<AdminSubjectRecord> _subjects = const [];
  List<AdminGradeSystem> _gradeSystems = const [];
  List<AdminClassBatch> _classes = const [];

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);
  bool get _canViewSubjects => canViewAdminClasses(_policy, AdminAction.view);
  bool get _canAddSubjects => canViewAdminClasses(_policy, AdminAction.create);
  bool get _canViewGrades => canViewAdminExams(_policy, AdminAction.view);
  bool get _canAddGrades => canViewAdminExams(_policy, AdminAction.create);

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminV1Service();
    _load();
  }

  Future<void> _load() async {
    if (!_canViewSubjects && !_canViewGrades) {
      setState(() {
        _loading = false;
        _forbidden = true;
      });
      return;
    }
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
      _forbidden = false;
    });
    try {
      var subjects = _subjects;
      var grades = _gradeSystems;
      var classes = _classes;
      var subjectsLoaded = false;
      var gradesLoaded = false;
      Object? subjectsError;
      Object? gradesError;
      if (_canViewSubjects) {
        try {
          subjects = await _service.getSubjectRecords();
          subjectsLoaded = true;
        } catch (error) {
          subjectsError = error;
        }
      }
      if (_canViewGrades || _canAddSubjects) {
        try {
          grades = await _service.getGradeSystems();
          gradesLoaded = true;
        } catch (error) {
          gradesError = error;
        }
      }
      if (_canAddSubjects) {
        try {
          classes = await _service.getClassBatches();
        } catch (_) {}
      }
      if (!mounted) return;
      final blockingError = _canViewSubjects ? subjectsError : gradesError;
      if (blockingError != null && _subjects.isEmpty && _gradeSystems.isEmpty) {
        throw blockingError;
      }
      setState(() {
        if (subjectsLoaded || !_canViewSubjects) _subjects = subjects;
        if (gradesLoaded) _gradeSystems = grades;
        _classes = classes;
        if (!_canViewSubjects && _canViewGrades) _tab = 'grades';
        _error = blockingError == null ? null : adminErrorText(blockingError);
        _loading = false;
      });
      if (!subjectsLoaded &&
          gradesError != null &&
          _subjects.isNotEmpty &&
          mounted) {
        showAdminSnack(
          context,
          localizeAdminError(context, adminErrorText(gradesError)),
        );
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _forbidden = isAdminApiForbidden(error);
        _error = adminErrorText(error);
        _loading = false;
      });
    }
  }

  Future<void> _createGradeSystem() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_canAddGrades) {
      showAdminSnack(context, l10n.translate('admin_permission_denied'));
      return;
    }
    final saved = await guardAdminBottomSheet(
      () => showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        builder: (_) => AdminAsyncSheet<bool>(
          load: () async {
            await _service.getGradeSystemCreateOptions();
            return true;
          },
          closeOnError: true,
          onError: (error) {
            if (!mounted) return;
            showAdminSnack(
              context,
              localizeAdminError(context, adminErrorText(error)),
            );
          },
          builder: (_, _) => _GradeSystemFormSheet(service: _service),
        ),
      ),
    );
    if (saved != true || !mounted) return;
    showAdminSnack(context, l10n.translate('admin_grade_system_created'));
    await _load();
  }

  Future<void> _createSubject() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_canAddSubjects) {
      showAdminSnack(context, l10n.translate('admin_permission_denied'));
      return;
    }
    if (_gradeSystems.isEmpty && !_canAddGrades) {
      showAdminSnack(context, l10n.translate('admin_no_grade_systems_hint'));
      return;
    }
    final saved = await guardAdminBottomSheet(
      () => showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        builder: (_) => AdminAsyncSheet<AdminFormOptions>(
          load: _service.getSubjectCreateOptions,
          closeOnError: true,
          onError: (error) {
            if (!mounted) return;
            showAdminSnack(
              context,
              localizeAdminError(context, adminErrorText(error)),
            );
          },
          builder: (_, options) => _SubjectFormSheet(
            service: _service,
            gradeSystems: _gradeSystems,
            classes: _classes,
            options: options,
            canCreateGradeSystem: _canAddGrades,
          ),
        ),
      ),
    );
    if (saved == false && mounted && _canAddGrades) {
      await _createGradeSystem();
      if (mounted && _gradeSystems.isNotEmpty) await _createSubject();
      return;
    }
    if (saved != true || !mounted) return;
    showAdminSnack(context, l10n.translate('admin_subject_created'));
    await _load();
  }

  Future<void> _openSectionSheet(AppLocalizations l10n) async {
    final selected = await showAdminFilterSheet<String>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.translate('admin_filters'),
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkOf(sheetContext),
                  ),
                ),
                SizedBox(height: 12.h),
                ListTile(
                  title: Text(l10n.translate('admin_subjects_list')),
                  selected: _tab == 'subjects',
                  onTap: () => Navigator.of(sheetContext).pop('subjects'),
                ),
                ListTile(
                  title: Text(l10n.translate('admin_grade_systems')),
                  selected: _tab == 'grades',
                  onTap: () => Navigator.of(sheetContext).pop('grades'),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (selected == null || !mounted) return;
    setState(() => _tab = selected);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final showingGrades = _tab == 'grades';
    final canCreate = showingGrades ? _canAddGrades : _canAddSubjects;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButton: canCreate
          ? AdminCircularFab(
              key: const ValueKey('admin_subjects_add_button'),
              tooltip: l10n.translate(
                showingGrades ? 'admin_new_grade_system' : 'admin_new_subject',
              ),
              onPressed: showingGrades ? _createGradeSystem : _createSubject,
            )
          : null,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate(
              showingGrades ? 'admin_grade_systems' : 'admin_subjects_list',
            ),
            actions: [
              if (_canViewSubjects && _canViewGrades)
                AdminFilterButton(
                  key: const ValueKey('admin_subjects_section_button'),
                  tooltip: l10n.translate('admin_filters'),
                  active: showingGrades,
                  onTap: () => _openSectionSheet(l10n),
                ),
            ],
          ),
          Expanded(
            child: AdminAsyncBody(
              loading: _loading,
              hasData: showingGrades
                  ? _gradeSystems.isNotEmpty
                  : _subjects.isNotEmpty,
              forbidden: _forbidden,
              error: _error,
              empty: showingGrades ? _gradeSystems.isEmpty : _subjects.isEmpty,
              emptyMessage: l10n.translate(
                showingGrades
                    ? 'admin_no_grade_systems'
                    : (_gradeSystems.isEmpty &&
                              (_canViewGrades || _canAddSubjects)
                          ? 'admin_no_grade_systems_hint'
                          : 'admin_no_subjects_hint'),
              ),
              emptyIcon: showingGrades
                  ? Icons.grade_outlined
                  : Icons.menu_book_outlined,
              onRetry: _load,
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
                    AppGroupedCard(
                      children: [
                        if (showingGrades)
                          for (final item in _gradeSystems)
                            AppListRow(
                              icon: Icons.grade_outlined,
                              title: item.name.isEmpty
                                  ? l10n.translate('not_available')
                                  : item.name,
                              subtitle: [
                                if (item.maxMarks != null)
                                  '${l10n.translate('admin_max_marks')}: ${item.maxMarks}',
                                if (item.passMarks != null)
                                  '${l10n.translate('admin_pass_marks')}: ${item.passMarks}',
                              ].join(' · '),
                            )
                        else
                          for (final item in _subjects)
                            AppListRow(
                              icon: Icons.menu_book_outlined,
                              title: item.name.isEmpty
                                  ? l10n.translate('not_available')
                                  : item.name,
                              subtitle: [
                                if ((item.code ?? '').trim().isNotEmpty)
                                  item.code!.trim(),
                                if ((item.gradeSystemName ?? '')
                                    .trim()
                                    .isNotEmpty)
                                  item.gradeSystemName!.trim(),
                              ].join(' · '),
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
}

class _GradeSystemFormSheet extends StatefulWidget {
  final AdminV1Service service;

  const _GradeSystemFormSheet({required this.service});

  @override
  State<_GradeSystemFormSheet> createState() => _GradeSystemFormSheetState();
}

class _GradeSystemFormSheetState extends State<_GradeSystemFormSheet> {
  final _name = TextEditingController();
  final _maxMarks = TextEditingController(text: '100');
  final _passMarks = TextEditingController(text: '33');
  bool _saving = false;
  String? _error;
  Map<String, List<String>> _fieldErrors = const {};

  @override
  void dispose() {
    _name.dispose();
    _maxMarks.dispose();
    _passMarks.dispose();
    super.dispose();
  }

  String? _serverError(String field) {
    final errors = _fieldErrors[field];
    if (errors == null || errors.isEmpty) return null;
    return errors.first;
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (_saving) return;
    final name = _name.text.trim();
    final maxMarks = int.tryParse(_maxMarks.text.trim());
    final passMarks = int.tryParse(_passMarks.text.trim());
    if (name.isEmpty) {
      setState(
        () => _error = l10n.translate('admin_grade_system_name_required'),
      );
      return;
    }
    if (maxMarks == null || maxMarks < 1 || maxMarks > 1000) {
      setState(() => _error = l10n.translate('admin_max_marks_required'));
      return;
    }
    if (passMarks == null || passMarks < 0) {
      setState(() => _error = l10n.translate('admin_pass_marks_required'));
      return;
    }
    if (passMarks > maxMarks) {
      setState(() => _error = l10n.translate('admin_pass_marks_too_high'));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
      _fieldErrors = const {};
    });
    try {
      await widget.service.createGradeSystem(
        name: name,
        maxMarks: maxMarks,
        passMarks: passMarks,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _fieldErrors = error is ApiException ? error.fieldErrors : const {};
        _error = _fieldErrors.isEmpty ? adminErrorText(error) : null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16.w,
        16.h,
        16.w,
        MediaQuery.of(context).viewInsets.bottom + 24.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.translate('admin_new_grade_system'),
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 16.h),
          CustomTextField(
            label: l10n.translate('admin_grade_system_name'),
            controller: _name,
            maxLength: 255,
          ),
          if (_serverError('name') != null)
            Text(
              _serverError('name')!,
              style: TextStyle(fontSize: 12.sp, color: AppColors.error),
            ),
          SizedBox(height: 12.h),
          CustomTextField(
            label: l10n.translate('admin_max_marks'),
            controller: _maxMarks,
            keyboardType: TextInputType.number,
          ),
          if (_serverError('max_marks') != null)
            Text(
              _serverError('max_marks')!,
              style: TextStyle(fontSize: 12.sp, color: AppColors.error),
            ),
          SizedBox(height: 12.h),
          CustomTextField(
            label: l10n.translate('admin_pass_marks'),
            controller: _passMarks,
            keyboardType: TextInputType.number,
          ),
          if (_serverError('min_passing_marks') != null)
            Text(
              _serverError('min_passing_marks')!,
              style: TextStyle(fontSize: 12.sp, color: AppColors.error),
            ),
          if (_error != null) ...[
            SizedBox(height: 8.h),
            Text(
              localizeAdminError(context, _error),
              style: TextStyle(fontSize: 13.sp, color: AppColors.error),
            ),
          ],
          SizedBox(height: 16.h),
          CustomButton(
            text: l10n.translate('save'),
            icon: Icons.check_rounded,
            isLoading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

class _SubjectFormSheet extends StatefulWidget {
  final AdminV1Service service;
  final List<AdminGradeSystem> gradeSystems;
  final List<AdminClassBatch> classes;
  final AdminFormOptions options;
  final bool canCreateGradeSystem;

  const _SubjectFormSheet({
    required this.service,
    required this.gradeSystems,
    required this.classes,
    required this.options,
    this.canCreateGradeSystem = false,
  });

  @override
  State<_SubjectFormSheet> createState() => _SubjectFormSheetState();
}

class _SubjectFormSheetState extends State<_SubjectFormSheet> {
  final _name = TextEditingController();
  final _code = TextEditingController();
  final _maxMarks = TextEditingController();
  String? _gradeSystemId;
  final Set<String> _classIds = {};
  bool _saving = false;
  String? _error;
  Map<String, List<String>> _fieldErrors = const {};

  List<AdminOption> get _gradeOptions {
    final fromApi = AdminOption.listFrom(
      widget.options.raw['grade_systems'] ?? widget.options.raw['gradeSystems'],
    );
    if (fromApi.isNotEmpty) return fromApi;
    return [
      for (final item in widget.gradeSystems)
        AdminOption(id: item.id, label: item.name),
    ];
  }

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _maxMarks.dispose();
    super.dispose();
  }

  String? _serverError(String field) {
    final errors = _fieldErrors[field];
    if (errors == null || errors.isEmpty) return null;
    return errors.first;
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (_saving) return;
    if (_name.text.trim().isEmpty) {
      setState(() => _error = l10n.translate('admin_subject_name_required'));
      return;
    }
    if ((_gradeSystemId ?? '').isEmpty) {
      setState(() => _error = l10n.translate('admin_no_grade_systems_hint'));
      return;
    }
    final maxMarksText = _maxMarks.text.trim();
    final maxMarks = maxMarksText.isEmpty ? null : int.tryParse(maxMarksText);
    if (maxMarksText.isNotEmpty &&
        (maxMarks == null || maxMarks < 1 || maxMarks > 1000)) {
      setState(() => _error = l10n.translate('admin_max_marks_required'));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
      _fieldErrors = const {};
    });
    try {
      await widget.service.createSubject(
        name: _name.text.trim(),
        gradeSystemId: _gradeSystemId!,
        code: _code.text.trim(),
        maxMarks: maxMarks,
        classIds: _classIds.toList(growable: false),
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _fieldErrors = error is ApiException ? error.fieldErrors : const {};
        _error = _fieldErrors.isEmpty ? adminErrorText(error) : null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final grades = _gradeOptions;
    if (grades.isEmpty) {
      return Padding(
        padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.translate('admin_no_grade_systems_hint'),
              textAlign: TextAlign.center,
            ),
            if (widget.canCreateGradeSystem) ...[
              SizedBox(height: 16.h),
              CustomButton(
                text: l10n.translate('admin_new_grade_system'),
                icon: Icons.add_rounded,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
          ],
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16.w,
        16.h,
        16.w,
        MediaQuery.of(context).viewInsets.bottom + 24.h,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.translate('admin_new_subject'),
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 16.h),
            CustomTextField(
              label: l10n.translate('admin_subject_name'),
              controller: _name,
              maxLength: 255,
            ),
            if (_serverError('name') != null)
              Text(
                _serverError('name')!,
                style: TextStyle(fontSize: 12.sp, color: AppColors.error),
              ),
            SizedBox(height: 12.h),
            AdminFormDropdown<String>(
              label: l10n.translate('admin_grade_systems'),
              value: grades.any((item) => item.id == _gradeSystemId)
                  ? _gradeSystemId
                  : null,
              items: [
                for (final option in grades)
                  DropdownMenuItem(
                    value: option.id,
                    child: Text(option.label, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (value) => setState(() => _gradeSystemId = value),
            ),
            if (_serverError('grade_system_id') != null)
              Text(
                _serverError('grade_system_id')!,
                style: TextStyle(fontSize: 12.sp, color: AppColors.error),
              ),
            SizedBox(height: 12.h),
            CustomTextField(
              label: l10n.translate('admin_subject_code_optional'),
              controller: _code,
            ),
            SizedBox(height: 12.h),
            CustomTextField(
              label: l10n.translate('admin_max_marks'),
              controller: _maxMarks,
              keyboardType: TextInputType.number,
            ),
            if (widget.classes.isNotEmpty) ...[
              SizedBox(height: 12.h),
              Text(l10n.translate('admin_assign_batches_optional')),
              SizedBox(height: 8.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: [
                  for (final item in widget.classes)
                    AppFilterChip(
                      label: item.name.isEmpty ? item.id : item.name,
                      selected: _classIds.contains(item.id),
                      onTap: () => setState(() {
                        if (!_classIds.add(item.id)) {
                          _classIds.remove(item.id);
                        }
                      }),
                    ),
                ],
              ),
            ],
            if (_error != null) ...[
              SizedBox(height: 8.h),
              Text(
                localizeAdminError(context, _error),
                style: TextStyle(fontSize: 13.sp, color: AppColors.error),
              ),
            ],
            SizedBox(height: 16.h),
            CustomButton(
              text: l10n.translate('save'),
              icon: Icons.check_rounded,
              isLoading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
