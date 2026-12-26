import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../data/services/admin_fees_service.dart';
import '../../data/services/admin_v1_service.dart';
import 'admin_class_fee_form_screen.dart';
import '../../models/admin_fees.dart';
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
  final AdminFeesService? feesService;

  const AdminClassesScreen({
    super.key,
    required this.session,
    this.service,
    this.feesService,
  });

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

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);
  bool _canEdit(AdminAction action) => canViewAdminClasses(_policy, action);
  bool get _canAssignSubjects => _canEdit(AdminAction.edit);
  bool get _canSetFee =>
      _policy.canSeeFinance &&
      (canManageFees(_policy, AdminAction.create) ||
          canManageFees(_policy, AdminAction.edit));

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
          showSubjects: _canAssignSubjects,
          showMonthlyFee: _canSetFee,
          monthlyFeeLabel: l10n.translate('admin_monthly_fee_amount'),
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
      showAdminSnack(context, l10n.translate('admin_class_created'));
      await _load();
      if (!mounted) return;
      var createdId = created.id?.trim() ?? '';
      if (createdId.isEmpty) {
        final addedIds = _classes
            .map((item) => item.id)
            .toSet()
            .difference(beforeIds);
        if (addedIds.length == 1) createdId = addedIds.first;
      }
      if (createdId.isEmpty) return;
      if (_canAssignSubjects && result.subjectIds.isNotEmpty) {
        await _service.assignClassSubjects(
          createdId,
          name: result.name,
          numericValue: result.numericValue,
          subjectIds: result.subjectIds,
        );
      } else if (_canAssignSubjects &&
          _subjects.isEmpty &&
          result.subjectIds.isEmpty) {
        showAdminSnack(context, l10n.translate('admin_add_subject_first'));
      }
      if (!mounted) return;
      if (_canSetFee && result.monthlyFee != null) {
        await _service.setClassMonthlyFee(
          classId: createdId,
          amount: result.monthlyFee!,
        );
        if (!mounted) return;
        showAdminSnack(context, l10n.translate('admin_monthly_fee_updated'));
      }
      if (mounted) await _load();
    } catch (error) {
      if (!mounted) return;
      showAdminSnack(
        context,
        localizeAdminError(context, adminErrorText(error)),
      );
    }
  }

  Future<void> _openClassDetails(AdminClassBatch item) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => _ClassDetailScreen(
          item: item,
          session: widget.session,
          service: _service,
          feesService: widget.feesService,
          subjects: _subjects,
          canAssignSubjects: _canAssignSubjects,
          canSetFee: _canSetFee,
          canCreateFee: canManageFees(_policy, AdminAction.create),
          canEditFee: canManageFees(_policy, AdminAction.edit),
          onChanged: _load,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canCreate = _canEdit(AdminAction.create);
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
                            onTap: () => _openClassDetails(item),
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

class _ClassDetailScreen extends StatefulWidget {
  final AdminClassBatch item;
  final AdminSession session;
  final AdminV1Service service;
  final AdminFeesService? feesService;
  final List<AdminOption> subjects;
  final bool canAssignSubjects;
  final bool canSetFee;
  final bool canCreateFee;
  final bool canEditFee;
  final VoidCallback onChanged;

  const _ClassDetailScreen({
    required this.item,
    required this.session,
    required this.service,
    this.feesService,
    required this.subjects,
    required this.canAssignSubjects,
    required this.canSetFee,
    required this.canCreateFee,
    required this.canEditFee,
    required this.onChanged,
  });

  @override
  State<_ClassDetailScreen> createState() => _ClassDetailScreenState();
}

class _ClassDetailScreenState extends State<_ClassDetailScreen> {
  late AdminClassBatch _item;
  AdminMonthlyFeeAmount? _monthlyFee;

  Map<String, AdminOption> get _subjectsById => {
    for (final subject in widget.subjects) subject.id: subject,
  };

  @override
  void initState() {
    super.initState();
    _item = _withResolvedSubjects(widget.item, widget.item.subjects);
    _loadMonthlyFee();
  }

  Future<void> _loadMonthlyFee() async {
    if (!widget.canSetFee) return;
    try {
      final fee = await widget.service.findMonthlyFeeAmountForClass(_item.id);
      if (!mounted) return;
      setState(() => _monthlyFee = fee);
    } catch (_) {}
  }

  AdminClassBatch _withResolvedSubjects(
    AdminClassBatch item,
    List<AdminOption> subjects,
  ) {
    final byId = _subjectsById;
    return AdminClassBatch(
      id: item.id,
      name: item.name,
      numericValue: item.numericValue,
      studentsCount: item.studentsCount,
      subjects: subjects
          .map(
            (subject) => subject.label == subject.id && byId[subject.id] != null
                ? byId[subject.id]!
                : subject,
          )
          .toList(growable: false),
      raw: item.raw,
    );
  }

  Future<void> _assignSubjects() async {
    final l10n = AppLocalizations.of(context)!;
    if (widget.subjects.isEmpty) {
      showAdminSnack(context, l10n.translate('admin_add_subject_first'));
      return;
    }
    final currentSubjectIds = _item.subjects.map((item) => item.id).toSet();
    final result = await guardAdminBottomSheet(
      () => showModalBottomSheet<_ClassDraft>(
        context: context,
        isScrollControlled: true,
        builder: (sheetContext) => _ClassFormSheet(
          title: l10n.translate('admin_assign_subjects'),
          subjects: widget.subjects,
          nameLabel: l10n.translate('admin_class_name'),
          numericLabel: l10n.translate('admin_class_numeric_value'),
          subjectsLabel: l10n.translate('admin_subjects'),
          saveLabel: l10n.translate('save'),
          initialName: _item.name,
          initialNumeric: _item.numericValue,
          initialSubjectIds: currentSubjectIds,
          showIdentityFields: false,
          subtitle: _item.name,
        ),
      ),
    );
    if (result == null || !mounted) return;
    try {
      await widget.service.assignClassSubjects(
        _item.id,
        name: _item.name,
        numericValue: _item.numericValue,
        subjectIds: result.subjectIds,
      );
      if (!mounted) return;
      final refreshed = await widget.service.getClassDetails(_item.id);
      if (!mounted) return;
      final byId = _subjectsById;
      final nextSubjects = refreshed != null
          ? refreshed.subjects
          : [
              for (final id in result.subjectIds)
                byId[id] ?? AdminOption(id: id, label: id),
            ];
      setState(() {
        _item = _withResolvedSubjects(_item, nextSubjects);
      });
      widget.onChanged();
      if (!mounted) return;
      showAdminSnack(context, l10n.translate('admin_subjects_updated'));
    } catch (error) {
      if (!mounted) return;
      showAdminSnack(
        context,
        localizeAdminError(context, adminErrorText(error)),
      );
    }
  }

  Future<void> _setMonthlyFee() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final existing = await widget.service.findMonthlyFeeAmountForClass(
        _item.id,
      );
      if (!mounted) return;
      if (existing != null) {
        if (!widget.canEditFee) {
          showAdminSnack(context, l10n.translate('admin_permission_denied'));
          return;
        }
        final changed = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (_) => AdminClassFeeFormScreen(
              session: widget.session,
              amountId: existing.id,
              lockedClassId: _item.id,
              lockedClassName: _item.name,
              service: widget.feesService,
            ),
          ),
        );
        if (changed == true && mounted) {
          showAdminSnack(context, l10n.translate('admin_monthly_fee_updated'));
          await _loadMonthlyFee();
          widget.onChanged();
        }
        return;
      }
      if (!widget.canCreateFee) {
        showAdminSnack(context, l10n.translate('admin_permission_denied'));
        return;
      }
    } catch (error) {
      if (!mounted) return;
      showAdminSnack(
        context,
        localizeAdminError(context, adminErrorText(error)),
      );
      return;
    }
    final amount = await guardAdminBottomSheet(
      () => showModalBottomSheet<num>(
        context: context,
        isScrollControlled: true,
        builder: (sheetContext) => _MonthlyFeeSheet(
          title: '${l10n.translate('admin_set_monthly_fee')} · ${_item.name}',
          amountLabel: l10n.translate('admin_monthly_fee_amount'),
          saveLabel: l10n.translate('save'),
        ),
      ),
    );
    if (amount == null || !mounted) return;
    try {
      await widget.service.setClassMonthlyFee(
        classId: _item.id,
        amount: amount,
      );
      if (!mounted) return;
      showAdminSnack(context, l10n.translate('admin_monthly_fee_updated'));
      await _loadMonthlyFee();
      widget.onChanged();
    } catch (error) {
      if (!mounted) return;
      showAdminSnack(
        context,
        localizeAdminError(context, adminErrorText(error)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = _item.name.trim().isEmpty
        ? l10n.translate('not_available')
        : _item.name.trim();
    final subjects = _item.subjects
        .map((subject) => subject.label.trim())
        .where((label) => label.isNotEmpty)
        .toList(growable: false);
    final canAct = widget.canAssignSubjects || widget.canSetFee;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('admin_class_details'),
            subtitle: name,
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
              children: [
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: AppColors.borderOf(context)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56.w,
                        height: 56.w,
                        decoration: BoxDecoration(
                          color: AppColors.lightSage,
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Icon(
                          Icons.class_outlined,
                          size: 28.sp,
                          color: AppColors.primary,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          name,
                          style: TextStyle(
                            fontSize: 19.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.inkOf(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (canAct) ...[
                  SizedBox(height: 14.h),
                  if (widget.canAssignSubjects)
                    CustomButton(
                      text: l10n.translate('admin_assign_subjects'),
                      icon: Icons.menu_book_outlined,
                      isOutlined: true,
                      onPressed: _assignSubjects,
                    ),
                  if (widget.canAssignSubjects && widget.canSetFee)
                    SizedBox(height: 10.h),
                  if (widget.canSetFee)
                    CustomButton(
                      text: l10n.translate(
                        _monthlyFee == null
                            ? 'admin_set_monthly_fee'
                            : 'admin_edit_class_fee',
                      ),
                      icon: Icons.payments_outlined,
                      onPressed: _setMonthlyFee,
                    ),
                ],
                SizedBox(height: 18.h),
                AppSectionHeader(title: l10n.translate('admin_class_batch')),
                AppGroupedCard(
                  children: [
                    _row(
                      icon: Icons.badge_outlined,
                      label: l10n.translate('admin_class_name'),
                      value: name,
                    ),
                    _row(
                      icon: Icons.tag_rounded,
                      label: l10n.translate('admin_class_numeric_value'),
                      value:
                          _item.numericValue?.toString() ??
                          l10n.translate('not_available'),
                    ),
                    if (widget.canSetFee)
                      _row(
                        icon: Icons.payments_outlined,
                        label: l10n.translate('admin_monthly_fee_amount'),
                        value: _monthlyFee == null
                            ? l10n.translate('not_available')
                            : _monthlyFee!.amount.toString(),
                      ),
                    _row(
                      icon: Icons.people_outline_rounded,
                      label: l10n.translate('students'),
                      value:
                          _item.studentsCount?.toString() ??
                          l10n.translate('not_available'),
                    ),
                  ],
                ),
                SizedBox(height: 18.h),
                AppSectionHeader(title: l10n.translate('admin_subjects')),
                if (subjects.isEmpty)
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceOf(context),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: AppColors.borderOf(context)),
                    ),
                    child: Text(
                      l10n.translate('admin_no_subjects_assigned'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: AppColors.mutedOf(context),
                      ),
                    ),
                  )
                else
                  AppGroupedCard(
                    children: [
                      for (final subject in subjects)
                        AppListRow(
                          icon: Icons.menu_book_outlined,
                          title: subject,
                          trailing: const SizedBox.shrink(),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return AppListRow(
      icon: icon,
      title: label,
      subtitle: value,
      trailing: const SizedBox.shrink(),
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
  String? _error;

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
            if (_error != null) ...[
              SizedBox(height: 8.h),
              Text(
                _error!,
                style: TextStyle(fontSize: 13.sp, color: AppColors.error),
              ),
            ],
            SizedBox(height: 16.h),
            FilledButton(
              onPressed: () {
                final l10n = AppLocalizations.of(context)!;
                final value = num.tryParse(_controller.text.trim());
                if (value == null || value < 0) {
                  setState(
                    () => _error = l10n.translate(
                      'admin_monthly_fee_amount_required',
                    ),
                  );
                  return;
                }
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
  final num? monthlyFee;

  const _ClassDraft({
    required this.name,
    required this.subjectIds,
    this.numericValue,
    this.monthlyFee,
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
  final bool showMonthlyFee;
  final String? monthlyFeeLabel;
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
    this.showMonthlyFee = false,
    this.monthlyFeeLabel,
    this.subtitle,
  });

  @override
  State<_ClassFormSheet> createState() => _ClassFormSheetState();
}

class _ClassFormSheetState extends State<_ClassFormSheet> {
  late final TextEditingController _name;
  late final TextEditingController _numeric;
  late final TextEditingController _fee;
  late final Set<String> _selected;
  String? _feeError;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initialName);
    _numeric = TextEditingController(
      text: widget.initialNumeric?.toString() ?? '',
    );
    _fee = TextEditingController();
    _selected = {...widget.initialSubjectIds};
  }

  @override
  void dispose() {
    _name.dispose();
    _numeric.dispose();
    _fee.dispose();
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
            if (widget.showMonthlyFee) ...[
              SizedBox(height: 16.h),
              TextField(
                controller: _fee,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText:
                      widget.monthlyFeeLabel ??
                      AppLocalizations.of(
                        context,
                      )!.translate('admin_monthly_fee_amount'),
                ),
              ),
              if (_feeError != null) ...[
                SizedBox(height: 8.h),
                Text(
                  _feeError!,
                  style: TextStyle(fontSize: 13.sp, color: AppColors.error),
                ),
              ],
            ],
            SizedBox(height: 20.h),
            FilledButton(
              onPressed: () {
                final name = widget.showIdentityFields
                    ? _name.text.trim()
                    : widget.initialName;
                if (widget.showIdentityFields && name.isEmpty) return;
                num? monthlyFee;
                if (widget.showMonthlyFee) {
                  final raw = _fee.text.trim();
                  if (raw.isNotEmpty) {
                    monthlyFee = num.tryParse(raw.replaceAll(',', ''));
                    if (monthlyFee == null || monthlyFee < 0) {
                      setState(
                        () => _feeError = AppLocalizations.of(
                          context,
                        )!.translate('admin_monthly_fee_amount_required'),
                      );
                      return;
                    }
                  }
                }
                Navigator.of(context).pop(
                  _ClassDraft(
                    name: name,
                    numericValue: widget.showIdentityFields
                        ? int.tryParse(_numeric.text.trim())
                        : widget.initialNumeric,
                    subjectIds: _selected.toList(growable: false),
                    monthlyFee: monthlyFee,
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
