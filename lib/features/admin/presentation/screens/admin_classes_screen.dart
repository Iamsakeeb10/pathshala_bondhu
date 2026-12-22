import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../data/services/admin_v1_service.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_session.dart';
import '../../models/admin_v1_models.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_module_access.dart';
import '../../utils/admin_error_utils.dart';
import '../../utils/admin_v1_access.dart';
import '../widgets/admin_daily_widgets.dart';
import '../widgets/admin_form_widgets.dart';
import '../widgets/admin_list_ui.dart';

class AdminClassesScreen extends StatefulWidget {
  final AdminSession session;
  final AdminV1Service? service;

  const AdminClassesScreen({super.key, required this.session, this.service});

  @override
  State<AdminClassesScreen> createState() => _AdminClassesScreenState();
}

class _AdminClassesScreenState extends State<AdminClassesScreen> {
  late final AdminV1Service _service;
  bool _loading = true;
  bool _forbidden = false;
  String? _error;
  List<AdminClassBatch> _classes = const [];
  List<AdminOption> _subjects = const [];
  static final Set<String> _pendingSetupIds = <String>{};
  final Set<String> _newClassIds = _pendingSetupIds;

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);
  bool _canEdit(AdminAction action) => canViewAdminClasses(_policy, action);
  bool get _canAssignSubjects => _canEdit(AdminAction.edit);
  bool get _canSetFee =>
      _policy.canSeeFinance && canManageFees(_policy, AdminAction.create);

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
      final results = await Future.wait([
        _service.getClassBatches(),
        _service.getSubjects(),
      ]);
      if (!mounted) return;
      final batches = results[0] as List<AdminClassBatch>;
      final subjects = results[1] as List<AdminOption>;
      final details = await Future.wait(
        batches.map((item) => _service.getClassDetails(item.id)),
      );
      if (!mounted) return;
      final subjectsById = {
        for (final subject in subjects) subject.id: subject,
      };
      List<AdminOption> resolveSubjects(List<AdminOption> raw) {
        return raw
            .map(
              (subject) =>
                  subject.label == subject.id &&
                      subjectsById[subject.id] != null
                  ? subjectsById[subject.id]!
                  : subject,
            )
            .toList(growable: false);
      }

      setState(() {
        _subjects = subjects;
        _classes = [
          for (var i = 0; i < batches.length; i++)
            AdminClassBatch(
              id: batches[i].id,
              name: batches[i].name,
              numericValue: batches[i].numericValue,
              studentsCount:
                  batches[i].studentsCount ?? details[i]?.studentsCount,
              subjects: resolveSubjects(
                details[i]?.subjects ?? batches[i].subjects,
              ),
              raw: batches[i].raw,
            ),
        ];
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

  Future<void> _createClass() async {
    final l10n = AppLocalizations.of(context)!;
    final result = await guardAdminBottomSheet(
      () => showModalBottomSheet<_ClassDraft>(
        context: context,
        isScrollControlled: true,
        builder: (sheetContext) => _ClassFormSheet(
          title: l10n.translate('admin_new_class'),
          subjects: _subjects,
          nameLabel: l10n.translate('admin_class_name'),
          numericLabel: l10n.translate('admin_class_numeric_value'),
          subjectsLabel: l10n.translate('admin_subjects'),
          saveLabel: l10n.translate('save'),
          showSubjects: false,
        ),
      ),
    );
    if (result == null || !mounted) return;
    final beforeIds = _classes.map((item) => item.id).toSet();
    try {
      final created = await _service.createClass(
        name: result.name,
        numericValue: result.numericValue,
      );
      if (!mounted) return;
      final createdId = created.id;
      if (createdId != null && createdId.isNotEmpty) {
        setState(() => _newClassIds.add(createdId));
      }
      showAdminSnack(context, l10n.translate('admin_class_created'));
      await _load();
      if (!mounted) return;
      final addedIds = _classes
          .map((item) => item.id)
          .toSet()
          .difference(beforeIds);
      if (addedIds.isNotEmpty) {
        setState(() => _newClassIds.addAll(addedIds));
      }
      if (!mounted) return;
      final target = _classes
          .where((item) => _newClassIds.contains(item.id))
          .cast<AdminClassBatch?>()
          .firstWhere((item) => item != null, orElse: () => null);
      if (target != null && _canAssignSubjects && _subjects.isNotEmpty) {
        await _assignSubjects(target);
      }
      if (!mounted || target == null || !_canSetFee) return;
      final updated = _classes.where((item) => item.id == target.id);
      await _setMonthlyFee(updated.isNotEmpty ? updated.first : target);
    } catch (error) {
      if (!mounted) return;
      showAdminSnack(
        context,
        localizeAdminError(context, adminErrorText(error)),
      );
    }
  }

  Future<void> _assignSubjects(AdminClassBatch item) async {
    final l10n = AppLocalizations.of(context)!;
    final currentSubjectIds = item.subjects.map((item) => item.id).toSet();
    final result = await guardAdminBottomSheet(
      () => showModalBottomSheet<_ClassDraft>(
        context: context,
        isScrollControlled: true,
        builder: (sheetContext) => _ClassFormSheet(
          title: l10n.translate('admin_assign_subjects'),
          subjects: _subjects,
          nameLabel: l10n.translate('admin_class_name'),
          numericLabel: l10n.translate('admin_class_numeric_value'),
          subjectsLabel: l10n.translate('admin_subjects'),
          saveLabel: l10n.translate('save'),
          initialName: item.name,
          initialNumeric: item.numericValue,
          initialSubjectIds: currentSubjectIds,
          showIdentityFields: false,
          subtitle: item.name,
        ),
      ),
    );
    if (result == null || !mounted) return;
    try {
      await _service.assignClassSubjects(
        item.id,
        name: item.name,
        numericValue: item.numericValue,
        subjectIds: result.subjectIds,
      );
      if (!mounted) return;
      showAdminSnack(context, l10n.translate('admin_subjects_updated'));
      await _load();
    } catch (error) {
      if (!mounted) return;
      showAdminSnack(
        context,
        localizeAdminError(context, adminErrorText(error)),
      );
    }
  }

  Future<void> _setMonthlyFee(AdminClassBatch item) async {
    final l10n = AppLocalizations.of(context)!;
    final amount = await guardAdminBottomSheet(
      () => showModalBottomSheet<num>(
        context: context,
        isScrollControlled: true,
        builder: (sheetContext) => _MonthlyFeeSheet(
          title: '${l10n.translate('admin_set_monthly_fee')} · ${item.name}',
          amountLabel: l10n.translate('admin_monthly_fee_amount'),
          saveLabel: l10n.translate('save'),
        ),
      ),
    );
    if (amount == null || !mounted) return;
    try {
      await _service.setClassMonthlyFee(classId: item.id, amount: amount);
      if (!mounted) return;
      showAdminSnack(context, l10n.translate('admin_monthly_fee_updated'));
    } catch (error) {
      if (!mounted) return;
      showAdminSnack(
        context,
        localizeAdminError(context, adminErrorText(error)),
      );
    }
  }

  bool _isNewClass(AdminClassBatch item) =>
      _newClassIds.contains(item.id) ||
      (item.subjects.isEmpty && item.raw['is_new'] == true);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canCreate = _canEdit(AdminAction.create);
    final canEdit = _canEdit(AdminAction.edit);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButton: canCreate
          ? AdminCircularFab(
              key: const ValueKey('admin_classes_add_button'),
              tooltip: l10n.translate('admin_new_class'),
              onPressed: _createClass,
            )
          : null,
      body: Column(
        children: [
          CustomAppBar(title: l10n.translate('admin_classes_batches')),
          Expanded(
            child: AdminAsyncBody(
              loading: _loading,
              hasData: _classes.isNotEmpty,
              forbidden: _forbidden,
              error: _error,
              empty: _classes.isEmpty,
              emptyMessage: l10n.translate('admin_no_classes'),
              emptyIcon: Icons.class_outlined,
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
                        for (final item in _classes)
                          AppListRow(
                            icon: Icons.class_outlined,
                            title: item.name.isEmpty
                                ? l10n.translate('not_available')
                                : item.name,
                            subtitle: [
                              item.subjects.isEmpty
                                  ? l10n.translate('admin_no_subjects_assigned')
                                  : item.subjects
                                        .map((subject) => subject.label)
                                        .where((label) => label.isNotEmpty)
                                        .join(', '),
                              if (item.studentsCount != null)
                                '${l10n.translate('students')}: ${item.studentsCount}',
                            ].join(' · '),
                            trailing:
                                _isNewClass(item) &&
                                    ((canEdit && _canAssignSubjects) ||
                                        _canSetFee)
                                ? PopupMenuButton<String>(
                                    onSelected: (value) {
                                      if (value == 'subjects') {
                                        _assignSubjects(item);
                                      } else if (value == 'fee') {
                                        _setMonthlyFee(item);
                                      }
                                    },
                                    itemBuilder: (menuContext) => [
                                      if (canEdit && _canAssignSubjects)
                                        PopupMenuItem(
                                          value: 'subjects',
                                          child: Text(
                                            l10n.translate(
                                              'admin_assign_subjects',
                                            ),
                                          ),
                                        ),
                                      if (_canSetFee)
                                        PopupMenuItem(
                                          value: 'fee',
                                          child: Text(
                                            l10n.translate(
                                              'admin_set_monthly_fee',
                                            ),
                                          ),
                                        ),
                                    ],
                                  )
                                : null,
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

class _MonthlyFeeSheet extends StatefulWidget {
  final String title;
  final String amountLabel;
  final String saveLabel;

  const _MonthlyFeeSheet({
    required this.title,
    required this.amountLabel,
    required this.saveLabel,
  });

  @override
  State<_MonthlyFeeSheet> createState() => _MonthlyFeeSheetState();
}

class _MonthlyFeeSheetState extends State<_MonthlyFeeSheet> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, viewInsets + 24.h),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.title,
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
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: widget.amountLabel),
            ),
            SizedBox(height: 16.h),
            FilledButton(
              onPressed: () {
                final value = num.tryParse(_controller.text.trim());
                if (value == null || value < 0) return;
                Navigator.of(context).pop(value);
              },
              child: Text(widget.saveLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClassDraft {
  final String name;
  final int? numericValue;
  final List<String> subjectIds;

  const _ClassDraft({
    required this.name,
    required this.subjectIds,
    this.numericValue,
  });
}

class _ClassFormSheet extends StatefulWidget {
  final String title;
  final List<AdminOption> subjects;
  final String nameLabel;
  final String numericLabel;
  final String subjectsLabel;
  final String saveLabel;
  final String initialName;
  final int? initialNumeric;
  final Set<String> initialSubjectIds;
  final bool showIdentityFields;
  final bool showSubjects;
  final String? subtitle;

  const _ClassFormSheet({
    required this.title,
    required this.subjects,
    required this.nameLabel,
    required this.numericLabel,
    required this.subjectsLabel,
    required this.saveLabel,
    this.initialName = '',
    this.initialNumeric,
    this.initialSubjectIds = const {},
    this.showIdentityFields = true,
    this.showSubjects = true,
    this.subtitle,
  });

  @override
  State<_ClassFormSheet> createState() => _ClassFormSheetState();
}

class _ClassFormSheetState extends State<_ClassFormSheet> {
  late final TextEditingController _name;
  late final TextEditingController _numeric;
  late final Set<String> _selected;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initialName);
    _numeric = TextEditingController(
      text: widget.initialNumeric?.toString() ?? '',
    );
    _selected = {...widget.initialSubjectIds};
  }

  @override
  void dispose() {
    _name.dispose();
    _numeric.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, viewInsets + 24.h),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.title,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.inkOf(context),
              ),
            ),
            if (!widget.showIdentityFields &&
                (widget.subtitle ?? '').trim().isNotEmpty) ...[
              SizedBox(height: 6.h),
              Text(
                widget.subtitle!.trim(),
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.mutedOf(context),
                ),
              ),
            ],
            if (widget.showIdentityFields) ...[
              SizedBox(height: 16.h),
              TextField(
                controller: _name,
                decoration: InputDecoration(labelText: widget.nameLabel),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _numeric,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: widget.numericLabel),
              ),
            ],
            if (widget.showSubjects && widget.subjects.isNotEmpty) ...[
              SizedBox(height: 16.h),
              Text(
                widget.subjectsLabel,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkOf(context),
                ),
              ),
              SizedBox(height: 8.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: [
                  for (final subject in widget.subjects)
                    AppFilterChip(
                      label: subject.label.isEmpty ? subject.id : subject.label,
                      selected: _selected.contains(subject.id),
                      onTap: () {
                        setState(() {
                          if (!_selected.add(subject.id)) {
                            _selected.remove(subject.id);
                          }
                        });
                      },
                    ),
                ],
              ),
            ],
            SizedBox(height: 20.h),
            FilledButton(
              onPressed: () {
                final name = widget.showIdentityFields
                    ? _name.text.trim()
                    : widget.initialName;
                if (widget.showIdentityFields && name.isEmpty) return;
                Navigator.of(context).pop(
                  _ClassDraft(
                    name: name,
                    numericValue: widget.showIdentityFields
                        ? int.tryParse(_numeric.text.trim())
                        : widget.initialNumeric,
                    subjectIds: _selected.toList(growable: false),
                  ),
                );
              },
              child: Text(widget.saveLabel),
            ),
          ],
        ),
      ),
    );
  }
}
