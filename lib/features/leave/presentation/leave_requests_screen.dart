import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../shared/localization/app_localizations.dart';
import '../../../shared/utils/app_colors.dart';
import '../../../shared/utils/selected_child.dart';
import '../../../shared/widgets/animated_dialog.dart';
import '../../../shared/widgets/child_chip.dart';
import '../../../shared/widgets/app_list_row.dart';
import '../../../shared/widgets/app_refreshable.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/app_circular_fab.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../../admin/presentation/widgets/admin_form_widgets.dart';
import '../../admin/utils/admin_error_utils.dart';
import '../../students/provider/student_provider.dart';
import '../data/leave_service.dart';
import '../models/leave_models.dart';
import '../../admin/presentation/widgets/admin_list_ui.dart';

enum LeaveScope { teacher, child }

class LeaveRequestsScreen extends StatefulWidget {
  final LeaveScope scope;
  final LeaveService? service;

  const LeaveRequestsScreen({super.key, required this.scope, this.service});

  @override
  State<LeaveRequestsScreen> createState() => _LeaveRequestsScreenState();
}

class _LeaveRequestsScreenState extends State<LeaveRequestsScreen> {
  late final LeaveService _service;
  bool _loading = true;
  bool _forbidden = false;
  String? _error;
  LeaveCollection _collection = const LeaveCollection();

  bool get _isChild => widget.scope == LeaveScope.child;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? LeaveService();
    _load();
    if (_isChild) {
      final students = context.read<StudentProvider>();
      if (students.students.isEmpty && !students.isLoading) {
        students.fetchStudents();
      }
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = _isChild
          ? await _service.getChildLeaves()
          : await _service.getTeacherLeaves();
      if (!mounted) return;
      setState(() {
        _collection = data;
        _forbidden = false;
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

  Future<void> _cancel(LeaveApplicationInfo leave) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await AnimatedDialog.show<bool>(
      context: context,
      title: l10n.translate('cancel_leave'),
      message: l10n.translate('cancel_leave_confirm'),
      icon: Icons.event_busy_outlined,
      isDestructive: true,
      confirmText: l10n.translate('confirm'),
      cancelText: l10n.translate('cancel'),
    );
    if (confirmed != true || !mounted) return;
    try {
      if (_isChild) {
        await _service.cancelChildLeave(leave.id);
      } else {
        await _service.cancelTeacherLeave(leave.id);
      }
      if (!mounted) return;
      showAdminSnack(context, l10n.translate('leave_cancelled'));
      await _load();
    } catch (error) {
      if (!mounted) return;
      showAdminSnack(
        context,
        localizeAdminError(context, adminErrorText(error)),
      );
    }
  }

  Future<void> _openApplySheet() async {
    final saved = await guardAdminBottomSheet(
      () => showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.surfaceOf(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
        ),
        builder: (sheetContext) => _LeaveApplySheet(
          scope: widget.scope,
          service: _service,
          types: _collection.types,
        ),
      ),
    );
    if (saved == true && mounted) {
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selected = _isChild
        ? context.watch<StudentProvider>().selectedStudent
        : null;
    final leaves = !_isChild || selected == null
        ? _collection.leaves
        : _collection.leaves.where((leave) {
            final id = (leave.studentId ?? '').trim();
            if (id.isEmpty) return true;
            return recordMatchesStudent(id, selected);
          }).toList();
    final types = _collection.types;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButton: _forbidden
          ? null
          : AppCircularFab(
              key: const ValueKey('teacher_leave_add_button'),
              tooltip: l10n.translate('apply_leave'),
              onPressed: _openApplySheet,
            ),
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate(_isChild ? 'child_leave' : 'my_leave'),
            subtitle: _isChild
                ? (selectedChildName(context) ??
                      l10n.translate('leave_apply_hint'))
                : l10n.translate('leave_apply_hint'),
          ),
          if (_isChild)
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
              child: const ChildChip(),
            ),
          Expanded(
            child: _loading && leaves.isEmpty && types.isEmpty
                ? LoadingShimmer.alignedList(itemCount: 5)
                : _forbidden
                ? AppRefreshable(
                    onRefresh: _load,
                    child: ErrorState(
                      icon: Icons.lock_outline,
                      message: _error ?? l10n.translate('leave_not_available'),
                      onRetry: _load,
                    ),
                  )
                : _error != null && leaves.isEmpty && types.isEmpty
                ? AppRefreshable(
                    onRefresh: _load,
                    child: ErrorState(
                      message: localizeAdminError(context, _error),
                      onRetry: _load,
                      icon: Icons.wifi_off_rounded,
                    ),
                  )
                : AppRefreshable(
                    onRefresh: _load,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 96.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_error != null)
                            Padding(
                              padding: EdgeInsets.only(bottom: 8.h),
                              child: Text(
                                localizeAdminError(context, _error),
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                          if (_loading)
                            Padding(
                              padding: EdgeInsets.only(bottom: 8.h),
                              child: LinearProgressIndicator(
                                minHeight: 2.h,
                                color: AppColors.primary,
                                backgroundColor: AppColors.borderOf(context),
                              ),
                            ),
                          if (!_isChild && types.isNotEmpty) ...[
                            Text(
                              l10n.translate('leave_types'),
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.inkOf(context),
                              ),
                            ),
                            SizedBox(height: 8.h),
                            AppGroupedCard(
                              children: [
                                for (final type in types)
                                  AppListRow(
                                    icon: Icons.event_note_outlined,
                                    title: type.name.isEmpty
                                        ? l10n.translate('leave')
                                        : type.name,
                                    subtitle: [
                                      if (type.daysPerYear != null)
                                        '${l10n.translate('leave_days_per_year')}: ${type.daysPerYear}',
                                      if (type.used != null)
                                        '${l10n.translate('leave_used')}: ${type.used}',
                                      if (type.remaining != null)
                                        '${l10n.translate('leave_remaining')}: ${type.remaining}',
                                    ].join(' · '),
                                  ),
                              ],
                            ),
                            SizedBox(height: 20.h),
                          ],
                          Text(
                            l10n.translate('leave_applications'),
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.inkOf(context),
                            ),
                          ),
                          SizedBox(height: 8.h),
                          if (leaves.isEmpty)
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 32.h),
                              child: EmptyState(
                                icon: Icons.event_available_outlined,
                                message: l10n.translate('no_leaves'),
                              ),
                            )
                          else
                            AppGroupedCard(
                              children: [
                                for (final leave in leaves)
                                  AppListRow(
                                    icon: Icons.event_busy_outlined,
                                    title: _leaveTitle(l10n, leave),
                                    subtitle: _leaveSubtitle(l10n, leave),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        AppStatusChip(
                                          label: _leaveStatus(
                                            l10n,
                                            leave.status,
                                          ),
                                          positive:
                                              leave.status.toLowerCase() ==
                                              'approved',
                                        ),
                                        if (leave.isPending)
                                          IconButton(
                                            onPressed: () => _cancel(leave),
                                            tooltip: l10n.translate(
                                              'cancel_leave',
                                            ),
                                            icon: Icon(
                                              Icons.close,
                                              size: 18.sp,
                                              color: AppColors.error,
                                            ),
                                          ),
                                      ],
                                    ),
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

  String _leaveTitle(AppLocalizations l10n, LeaveApplicationInfo leave) {
    final type = (leave.leaveTypeName ?? '').trim();
    final subject = _isChild && (leave.studentName ?? '').isNotEmpty
        ? leave.studentName!
        : type.isNotEmpty
        ? type
        : l10n.translate('leave');
    if (_isChild && type.isNotEmpty) return '$subject · $type';
    return subject;
  }

  String _leaveSubtitle(AppLocalizations l10n, LeaveApplicationInfo leave) {
    final dates = [
      leave.startDate,
      leave.endDate,
    ].whereType<String>().where((e) => e.trim().isNotEmpty).join(' → ');
    return [
      if (dates.isNotEmpty) dates,
      if ((leave.reason ?? '').trim().isNotEmpty) leave.reason!.trim(),
    ].join(' · ');
  }

  String _leaveStatus(AppLocalizations l10n, String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return l10n.translate('pending');
      case 'approved':
        return l10n.translate('approved');
      case 'rejected':
        return l10n.translate('rejected');
      case 'cancelled':
        return l10n.translate('cancelled');
      default:
        return status;
    }
  }
}

class _LeaveApplySheet extends StatefulWidget {
  final LeaveScope scope;
  final LeaveService service;
  final List<LeaveTypeInfo> types;

  const _LeaveApplySheet({
    required this.scope,
    required this.service,
    required this.types,
  });

  @override
  State<_LeaveApplySheet> createState() => _LeaveApplySheetState();
}

class _LeaveApplySheetState extends State<_LeaveApplySheet> {
  final TextEditingController _reason = TextEditingController();
  String? _studentId;
  String? _leaveTypeId;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _saving = false;
  String? _error;

  bool get _isChild => widget.scope == LeaveScope.child;

  @override
  void initState() {
    super.initState();
    if (widget.types.isNotEmpty) {
      _leaveTypeId = widget.types.first.id;
    }
    if (_isChild) {
      final selected = context.read<StudentProvider>().selectedStudent;
      if (selected != null) {
        _studentId = selected.id.toString();
      }
    }
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool start) async {
    final now = DateTime.now();
    final initial = (start ? _startDate : _endDate) ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (start) {
        _startDate = picked;
        if (_endDate != null && _endDate!.isBefore(picked)) {
          _endDate = picked;
        }
      } else {
        _endDate = picked;
      }
      _error = null;
    });
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final reason = _reason.text.trim();
    if (_isChild && (_studentId ?? '').isEmpty) {
      setState(() => _error = l10n.translate('select_child'));
      return;
    }
    if (widget.types.isNotEmpty && (_leaveTypeId ?? '').isEmpty) {
      setState(() => _error = l10n.translate('select_leave_type'));
      return;
    }
    if (_startDate == null || _endDate == null) {
      setState(() => _error = l10n.translate('leave_dates_required'));
      return;
    }
    if (_endDate!.isBefore(_startDate!)) {
      setState(() => _error = l10n.translate('leave_end_before_start'));
      return;
    }
    if (reason.isEmpty) {
      setState(() => _error = l10n.translate('leave_reason_required'));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final format = DateFormat('yyyy-MM-dd');
      final start = format.format(_startDate!);
      final end = format.format(_endDate!);
      if (_isChild) {
        await widget.service.applyChildLeave(
          studentId: _studentId!,
          leaveTypeId: _leaveTypeId,
          startDate: start,
          endDate: end,
          reason: reason,
        );
      } else {
        await widget.service.applyTeacherLeave(
          leaveTypeId: _leaveTypeId,
          startDate: start,
          endDate: end,
          reason: reason,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = localizeAdminError(context, adminErrorText(error));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final format = DateFormat('yyyy-MM-dd');
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, bottomInset + 16.h),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.translate('apply_leave'),
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.inkOf(context),
              ),
            ),
            SizedBox(height: 16.h),
            if (_isChild)
              Consumer<StudentProvider>(
                builder: (context, students, _) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: DropdownButtonFormField<String>(
                      value: _studentId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.translate('child'),
                      ),
                      items: [
                        for (final student in students.students)
                          DropdownMenuItem(
                            value: student.id.toString(),
                            child: Text(
                              '${student.user?.name ?? student.studentId} · ${student.classInfo.name}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (value) => setState(() => _studentId = value),
                    ),
                  );
                },
              ),
            if (widget.types.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: DropdownButtonFormField<String>(
                  value: _leaveTypeId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.translate('leave_type_optional'),
                  ),
                  items: [
                    for (final type in widget.types)
                      DropdownMenuItem(
                        value: type.id,
                        child: Text(
                          type.remaining == null
                              ? type.name
                              : '${type.name} (${type.remaining} ${l10n.translate('days')})',
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() => _leaveTypeId = value),
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    label: l10n.translate('start_date'),
                    hint: l10n.translate('select_date'),
                    readOnly: true,
                    onTap: () => _pickDate(true),
                    controller: TextEditingController(
                      text: _startDate == null
                          ? ''
                          : format.format(_startDate!),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: CustomTextField(
                    label: l10n.translate('end_date'),
                    hint: l10n.translate('select_date'),
                    readOnly: true,
                    onTap: () => _pickDate(false),
                    controller: TextEditingController(
                      text: _endDate == null ? '' : format.format(_endDate!),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            CustomTextField(
              controller: _reason,
              label: l10n.translate('reason'),
              hint: l10n.translate('leave_reason_hint'),
              maxLines: 3,
              maxLength: 500,
            ),
            if (_error != null) ...[
              SizedBox(height: 8.h),
              Text(
                _error!,
                style: TextStyle(fontSize: 13.sp, color: AppColors.error),
              ),
            ],
            SizedBox(height: 16.h),
            CustomButton(
              text: l10n.translate('submit'),
              isLoading: _saving,
              onPressed: _saving ? () {} : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
