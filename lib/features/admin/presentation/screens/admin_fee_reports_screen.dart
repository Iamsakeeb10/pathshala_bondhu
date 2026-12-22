import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../data/services/admin_fees_service.dart';
import '../../data/services/admin_students_service.dart';
import '../../models/admin_fees.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_session.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_search_field.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../../core/network/api_exception.dart';
import '../../providers/admin_fees_providers.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_module_access.dart';
import '../widgets/admin_fee_widgets.dart';
import '../widgets/admin_form_widgets.dart';
import '../widgets/admin_list_ui.dart';

class _FinanceVisibility extends InheritedWidget {
  const _FinanceVisibility({required this.visible, required super.child});

  final bool visible;

  static bool of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<_FinanceVisibility>()
            ?.visible ??
        true;
  }

  @override
  bool updateShouldNotify(_FinanceVisibility oldWidget) =>
      oldWidget.visible != visible;
}

String _visibleMoney(BuildContext context, num value) {
  if (!_FinanceVisibility.of(context)) return '—';
  return adminMoney(value);
}

class AdminFeeReportsScreen extends StatefulWidget {
  final AdminSession session;
  final AdminFeesService? service;
  final String? initialStudentId;
  final String? initialStudentName;
  final bool studentOnly;
  final bool embedded;
  final ValueChanged<bool>? onReportChanged;

  const AdminFeeReportsScreen({
    super.key,
    required this.session,
    this.service,
    this.initialStudentId,
    this.initialStudentName,
    this.studentOnly = false,
    this.embedded = false,
    this.onReportChanged,
  });

  @override
  State<AdminFeeReportsScreen> createState() => AdminFeeReportsScreenState();
}

class AdminFeeReportsScreenState extends State<AdminFeeReportsScreen> {
  late final AdminFeesService _service;
  late final AdminFeeReportsProvider _provider;
  String _mode = 'class';
  String? _classId;
  final _studentController = TextEditingController();
  String? _studentId;
  String? _studentName;
  int _year = DateTime.now().year;
  bool _initialReportPending = false;

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);
  bool get _canView => canManageFees(_policy, AdminAction.view);

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminFeesService();
    _provider = AdminFeeReportsProvider(service: _service);
    _studentId = widget.initialStudentId?.trim();
    _studentName = widget.initialStudentName?.trim();
    if (widget.studentOnly || (_studentId?.isNotEmpty ?? false)) {
      _mode = 'student';
      _studentController.text = _studentId ?? '';
    }
    _initialReportPending = _canView && (_studentId?.isNotEmpty ?? false);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      if (_canView) {
        _provider.loadFilterOptions();
        if ((_studentId?.isNotEmpty ?? false)) {
          await _provider.loadStudentReport(
            studentId: _studentId!,
            year: _year,
          );
        }
      }
      if (mounted && _initialReportPending) {
        setState(() => _initialReportPending = false);
      }
    });
  }

  @override
  void dispose() {
    _provider.dispose();
    _studentController.dispose();
    super.dispose();
  }

  Future<void> _loadReport() async {
    final l10n = AppLocalizations.of(context)!;
    if (_mode == 'class') {
      if (_classId == null || _classId!.isEmpty) {
        showAdminSnack(context, l10n.translate('admin_select_class_first'));
        return;
      }
      await _provider.loadClassReport(classId: _classId!, year: _year);
    } else {
      final studentId = (_studentId ?? _studentController.text).trim();
      if (studentId.isEmpty) {
        showAdminSnack(context, l10n.translate('admin_student_required'));
        return;
      }
      await _provider.loadStudentReport(studentId: studentId, year: _year);
    }
  }

  Future<void> shareReport() {
    return _copyReport(AppLocalizations.of(context)!);
  }

  bool? _lastReady;

  void _notifyReport(bool ready) {
    final callback = widget.onReportChanged;
    if (callback == null || _lastReady == ready) return;
    _lastReady = ready;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) callback(ready);
    });
  }

  Future<void> _copyReport(AppLocalizations l10n) async {
    final report = _provider.report;
    if (report == null) return;
    final title = l10n.translate(
      _provider.mode == 'student'
          ? 'admin_report_student'
          : 'admin_report_class',
    );
    final text = feeReportShareText(
      l10n,
      report,
      title,
      widget.session.school.name,
      showAmounts: widget.session.canSeeFinance,
    );
    await shareAdminText(
      context,
      text,
      copiedMessage: l10n.translate('admin_report_copied'),
    );
  }

  Future<void> _pickStudent() async {
    final selected = await guardAdminBottomSheet(
      () => showModalBottomSheet<AdminOption>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.surfaceOf(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        builder: (_) => _ReportStudentPicker(classes: _provider.classes),
      ),
    );
    if (selected == null || !mounted) return;
    setState(() {
      _studentId = selected.id;
      _studentName = selected.label;
      _studentController.text = selected.id;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _FinanceVisibility(
      visible: widget.session.canSeeFinance,
      child: ChangeNotifierProvider<AdminFeeReportsProvider>.value(
        value: _provider,
        child: Consumer<AdminFeeReportsProvider>(
          builder: (context, provider, _) {
            final studentName = ((_studentName ?? '').trim().isNotEmpty
                ? _studentName!.trim()
                : (provider.report?.studentName ?? '').trim());
            _notifyReport(provider.report != null);
            if (widget.embedded) {
              return !_canView
                  ? EmptyState(
                      icon: Icons.lock_outline,
                      message: l10n.translate('admin_permission_denied'),
                    )
                  : _content(context, provider, l10n);
            }
            return Scaffold(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              body: Column(
                children: [
                  CustomAppBar(
                    title: l10n.translate(
                      widget.studentOnly
                          ? 'admin_fee_history'
                          : 'admin_reports',
                    ),
                    subtitle: widget.studentOnly && studentName.isNotEmpty
                        ? studentName
                        : null,
                    actions: [
                      if (provider.report != null)
                        AppBarCircleButton(
                          icon: Icons.ios_share_rounded,
                          tooltip: l10n.translate('admin_share_report'),
                          onTap: () => _copyReport(l10n),
                        ),
                    ],
                  ),
                  Expanded(
                    child: !_canView
                        ? EmptyState(
                            icon: Icons.lock_outline,
                            message: l10n.translate('admin_permission_denied'),
                          )
                        : _content(context, provider, l10n),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  String? _rowSubtitle(AdminFeeReportRow row) {
    final l10n = AppLocalizations.of(context)!;
    final paidMonths = row.raw['paid_months'];
    final dueMonths = row.raw['due_months'];
    final parts = [
      if ((row.studentName ?? '').isNotEmpty && row.studentName != row.label)
        row.studentName!,
      if ((row.month ?? '').isNotEmpty && row.month != row.label) row.month!,
      if (paidMonths != null)
        '${l10n.translate('admin_report_paid')}: $paidMonths',
      if (dueMonths != null)
        '${l10n.translate('admin_report_due')}: $dueMonths',
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  Widget _content(
    BuildContext context,
    AdminFeeReportsProvider provider,
    AppLocalizations l10n,
  ) {
    final years = [for (var year = 2020; year <= 2099; year++) year];
    final classes = provider.classes;
    final report = provider.report;
    final studentName = (_studentName ?? '').trim();
    return ListView(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
      children: [
        AdminFormCard(
          children: [
            if (!widget.studentOnly) ...[
              AdminLabeledField(
                label: l10n.translate('admin_reports'),
                child: Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: [
                    AppFilterChip(
                      label: l10n.translate('admin_report_class'),
                      selected: _mode == 'class',
                      onTap: () => setState(() => _mode = 'class'),
                    ),
                    AppFilterChip(
                      label: l10n.translate('admin_report_student'),
                      selected: _mode == 'student',
                      onTap: () => setState(() => _mode = 'student'),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
            ],
            if (_mode == 'class')
              AdminFormDropdown<String>(
                label: l10n.translate('admin_class_batch'),
                value: _classId,
                hint: l10n.translate('admin_select_class'),
                items: classes
                    .map(
                      (option) => DropdownMenuItem<String>(
                        value: option.id,
                        child: Text(
                          option.label,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(growable: false),
                onChanged: (value) => setState(() => _classId = value),
              )
            else if (!widget.studentOnly)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    studentName.isNotEmpty
                        ? studentName
                        : l10n.translate('admin_select_student'),
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.inkOf(context),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  CustomButton(
                    key: const ValueKey('admin_report_pick_student'),
                    text: l10n.translate('admin_select_student'),
                    icon: Icons.search_rounded,
                    isOutlined: true,
                    onPressed: _pickStudent,
                  ),
                ],
              ),
            if (_mode == 'class' || !widget.studentOnly) SizedBox(height: 16.h),
            AdminFormDropdown<int>(
              label: l10n.translate('admin_report_year'),
              value: _year,
              items: years
                  .map(
                    (year) => DropdownMenuItem<int>(
                      value: year,
                      child: Text('$year'),
                    ),
                  )
                  .toList(growable: false),
              onChanged: (value) {
                if (value != null) setState(() => _year = value);
              },
            ),
            SizedBox(height: 16.h),
            CustomButton(
              text: l10n.translate('admin_generate_report'),
              icon: Icons.assessment_outlined,
              isLoading: provider.isLoading,
              onPressed: _loadReport,
            ),
          ],
        ),
        SizedBox(height: 16.h),
        if (provider.hasError)
          ErrorState(
            message: localizeAdminError(context, provider.errorMessage!),
            onRetry: _loadReport,
          )
        else if (report == null &&
            (provider.isLoading || _initialReportPending))
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: LoadingShimmer.list(itemCount: 4, itemHeight: 64),
          )
        else if (report == null)
          EmptyState(
            icon: Icons.bar_chart_outlined,
            message: l10n.translate('admin_no_report'),
            subMessage: l10n.translate('admin_no_report_hint'),
          )
        else ...[
          AdminFormCard(
            children: [
              Text(
                l10n.translate(
                  provider.mode == 'student'
                      ? 'admin_report_student'
                      : 'admin_report_class',
                ),
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.inkOf(context),
                ),
              ),
              SizedBox(height: 8.h),
              if ((report.className ?? '').isNotEmpty)
                AdminFeeInfoRow(
                  label: l10n.translate('admin_class_batch'),
                  value: report.className!,
                ),
              if ((report.studentName ?? '').isNotEmpty)
                AdminFeeInfoRow(
                  label: l10n.translate('admin_student'),
                  value: report.studentName!,
                ),
              if (report.totalAmount != null)
                AdminFeeInfoRow(
                  label: l10n.translate('admin_report_total'),
                  value: _visibleMoney(context, report.totalAmount!),
                ),
              if (report.paidAmount != null)
                AdminFeeInfoRow(
                  label: l10n.translate('admin_report_paid'),
                  value: _visibleMoney(context, report.paidAmount!),
                ),
              if (report.dueAmount != null)
                AdminFeeInfoRow(
                  label: l10n.translate('admin_report_due'),
                  value: _visibleMoney(context, report.dueAmount!),
                  valueColor: AppColors.error,
                ),
            ],
          ),
          SizedBox(height: 14.h),
          AppSectionHeader(
            title: l10n.translate(
              widget.studentOnly ? 'admin_fee_history' : 'admin_reports',
            ),
          ),
          if (report.rows.isEmpty)
            AdminFormCard(
              children: [
                Text(
                  l10n.translate('admin_no_report_rows'),
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.mutedOf(context),
                  ),
                ),
              ],
            )
          else
            AppGroupedCard(
              children: [
                for (final row in report.rows)
                  AppListRow(
                    icon: row.isPaid
                        ? Icons.check_circle_outline_rounded
                        : Icons.receipt_long_outlined,
                    title: row.label,
                    subtitle: _rowSubtitle(row),
                    trailing: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (row.amount != null)
                          Text(
                            _visibleMoney(context, row.amount!),
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.inkOf(context),
                            ),
                          ),
                        if (row.status != null)
                          AdminFeeStatusBadge(status: row.status!),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ],
    );
  }
}

class _ReportStudentPicker extends StatefulWidget {
  final List<AdminOption> classes;

  const _ReportStudentPicker({this.classes = const []});

  @override
  State<_ReportStudentPicker> createState() => _ReportStudentPickerState();
}

class _ReportStudentPickerState extends State<_ReportStudentPicker> {
  final _service = AdminFeesService();
  final _studentsService = AdminStudentsService();
  final _controller = TextEditingController();
  List<AdminOption> _allStudents = const [];
  List<AdminOption> _students = const [];
  String? _classId;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.classes.isNotEmpty) {
      _classId = widget.classes.first.id;
    }
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    final query = value.trim().toLowerCase();
    setState(() {
      _students = query.isEmpty
          ? _allStudents
          : _allStudents
                .where(
                  (item) => '${item.label} ${item.subtitle ?? ''} ${item.id}'
                      .toLowerCase()
                      .contains(query),
                )
                .toList(growable: false);
    });
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      List<AdminOption> students = const [];
      if (_classId != null && _classId!.isNotEmpty) {
        try {
          students = await _service.getStudentsByClass(_classId!);
        } catch (_) {
          students = const [];
        }
      }
      if (students.isEmpty && widget.classes.isEmpty) {
        final page = await _studentsService.getStudents(status: 'current');
        students = page.items
            .map(
              (student) => AdminOption(
                id: student.id,
                label: student.name.trim().isEmpty
                    ? student.displayId
                    : student.name.trim(),
                subtitle: [
                  if (student.displayId.trim().isNotEmpty)
                    student.displayId.trim(),
                  if ((student.className ?? '').trim().isNotEmpty)
                    student.className!.trim(),
                ].join(' · '),
              ),
            )
            .toList(growable: false);
      }
      if (!mounted) return;
      setState(() {
        _allStudents = students;
        _students = students;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AppLocalizations.of(
          context,
        )!.translate('admin_unexpected_error');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.72,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 8.h),
              child: Column(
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
                  SizedBox(height: 14.h),
                  Row(
                    children: [
                      Container(
                        width: 36.w,
                        height: 36.w,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.person_search_outlined,
                          size: 18.sp,
                          color: AppColors.primary,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Text(
                          l10n.translate('admin_select_student'),
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.inkOf(context),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.translate('close'),
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.close_rounded,
                          size: 20.sp,
                          color: AppColors.mutedOf(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (widget.classes.isNotEmpty)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: AdminFormDropdown<String>(
                  label: l10n.translate('admin_class_batch'),
                  value: _classId,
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
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _classId = value);
                    _load();
                  },
                ),
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
              child: AppSearchField(
                controller: _controller,
                hintText: l10n.translate('admin_search_students'),
                onChanged: _onChanged,
                onClear: () => _onChanged(''),
                isBusy: _loading,
              ),
            ),
            SizedBox(height: 8.h),
            Expanded(
              child: _loading && _students.isEmpty
                  ? Padding(
                      padding: EdgeInsets.all(16.w),
                      child: LoadingShimmer.list(itemCount: 5, itemHeight: 56),
                    )
                  : _error != null && _students.isEmpty
                  ? ErrorState(
                      message: localizeAdminError(context, _error),
                      onRetry: _load,
                    )
                  : _students.isEmpty
                  ? EmptyState(
                      message: l10n.translate('admin_no_students'),
                      icon: Icons.person_search_outlined,
                    )
                  : ListView(
                      padding: EdgeInsets.fromLTRB(16.w, 8.w, 16.w, 24.h),
                      children: [
                        if (_error != null)
                          Padding(
                            padding: EdgeInsets.only(bottom: 8.h),
                            child: Text(
                              localizeAdminError(context, _error),
                              style: TextStyle(color: AppColors.error),
                            ),
                          ),
                        AppGroupedCard(
                          children: [
                            for (final option in _students)
                              AppListRow(
                                icon: Icons.person_outline_rounded,
                                title: option.label,
                                subtitle: option.subtitle,
                                onTap: () => Navigator.of(context).pop(option),
                              ),
                          ],
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
