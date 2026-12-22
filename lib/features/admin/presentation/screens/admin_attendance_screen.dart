import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/animated_dialog.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/app_surface_dropdown.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../data/services/admin_attendance_service.dart';
import '../../models/admin_daily_work.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_session.dart';
import '../../providers/admin_attendance_providers.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_module_access.dart';
import '../widgets/admin_daily_widgets.dart';
import '../widgets/admin_form_widgets.dart';
import '../widgets/admin_list_ui.dart';
import 'admin_attendance_edit_screen.dart';
import 'admin_notices_screen.dart';

enum AdminAttendanceKind { student, teacher }

/// Student or teacher attendance: marking sheet, saved records, monthly report.
class AdminAttendanceScreen extends StatefulWidget {
  final AdminSession session;
  final AdminAttendanceKind? initialKind;
  final String initialSection;
  final String? initialStudentId;
  final String? initialStudentName;
  final String? initialClassId;
  final AdminAttendanceService? service;

  const AdminAttendanceScreen({
    super.key,
    required this.session,
    this.initialKind,
    this.initialSection = 'mark',
    this.initialStudentId,
    this.initialStudentName,
    this.initialClassId,
    this.service,
  });

  @override
  State<AdminAttendanceScreen> createState() => _AdminAttendanceScreenState();
}

class _AdminAttendanceScreenState extends State<AdminAttendanceScreen> {
  late final AdminAttendanceService _service;
  late AdminAttendanceKind _kind;
  late String _section;
  AdminAttendanceSheetProvider? _sheet;
  AdminAttendanceRecordsProvider? _records;
  AdminAttendanceReportProvider? _report;
  bool changed = false;

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);

  bool get _canStudent => _policy.canViewStudentAttendance;
  bool get _canTeacher => _policy.canViewTeacherAttendance;

  bool _canAdd(bool teacher) => teacher
      ? canManageTeacherAttendance(_policy, AdminAction.create)
      : canManageStudentAttendance(_policy, AdminAction.create);

  bool _canEdit(bool teacher) => teacher
      ? canManageTeacherAttendance(_policy, AdminAction.edit)
      : canManageStudentAttendance(_policy, AdminAction.edit);

  bool get _teacher => _kind == AdminAttendanceKind.teacher;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminAttendanceService();
    if (widget.initialKind == AdminAttendanceKind.teacher && _canTeacher) {
      _kind = AdminAttendanceKind.teacher;
    } else if (widget.initialKind == AdminAttendanceKind.student &&
        _canStudent) {
      _kind = AdminAttendanceKind.student;
    } else if (_canStudent) {
      _kind = AdminAttendanceKind.student;
    } else {
      _kind = AdminAttendanceKind.teacher;
    }
    _section = widget.initialSection;
    if (widget.initialStudentId != null) _section = 'records';
    if (_section == 'mark' && !_canAdd(_teacher)) _section = 'records';
    _createProviders();
  }

  void _createProviders() {
    _sheet?.dispose();
    _records?.dispose();
    _report?.dispose();
    _sheet = AdminAttendanceSheetProvider(service: _service, teacher: _teacher);
    if (widget.initialClassId != null && !_teacher) {
      _sheet!.classId = widget.initialClassId;
    }
    _records = AdminAttendanceRecordsProvider(
      service: _service,
      teacher: _teacher,
      classId: _teacher ? null : widget.initialClassId,
      studentId: _teacher ? null : widget.initialStudentId,
    );
    _report = AdminAttendanceReportProvider(
      service: _service,
      teacher: _teacher,
    );
    if (widget.initialClassId != null && !_teacher) {
      _report!.classId = widget.initialClassId;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadSection());
  }

  Future<void> _loadSection() async {
    if (!mounted) return;
    if (_section == 'mark') {
      if (!_teacher && _sheet!.classes.isEmpty) await _sheet!.loadClasses();
      await _sheet!.loadSheet();
    } else if (_section == 'records') {
      await Future.wait([
        if (!_teacher && _records!.classes.isEmpty) _records!.loadClasses(),
        _records!.load(),
      ]);
    } else {
      if (!_teacher && _report!.classes.isEmpty) await _report!.loadClasses();
      await _report!.load();
    }
  }

  @override
  void dispose() {
    _sheet?.dispose();
    _records?.dispose();
    _report?.dispose();
    super.dispose();
  }

  Future<bool> _confirmDiscard() async {
    final sheet = _sheet;
    if (_section != 'mark' || sheet == null || !sheet.isDirty) return true;
    final l10n = AppLocalizations.of(context)!;
    final result = await AnimatedDialog.show<bool>(
      context: context,
      title: l10n.translate('admin_unsaved_attendance_title'),
      message: l10n.translate('admin_unsaved_attendance_message'),
      confirmText: l10n.translate('admin_discard'),
      cancelText: l10n.translate('cancel'),
      isDestructive: true,
      icon: Icons.warning_amber_rounded,
    );
    return result == true;
  }

  Future<void> _openFilters(AppLocalizations l10n) async {
    final records = _records!;
    final classes = <AdminOption>[...records.classes];
    for (final item in records.items) {
      final id = item.classId ?? '';
      if (id.isNotEmpty && !classes.any((option) => option.id == id)) {
        classes.add(AdminOption(id: id, label: item.className ?? id));
      }
    }
    final result = await showAdminFilterSheet<_AttendanceFilterResult>(
      context: context,
      builder: (_) => _AdminAttendanceFilterSheet(
        canStudent: _canStudent,
        canTeacher: _canTeacher,
        canMarkStudent: _canAdd(false),
        canMarkTeacher: _canAdd(true),
        initialTeacher: _teacher,
        initialSection: _section,
        classOptions: classes,
        initialClassId: records.classId,
        initialDateFilter: records.dateFilter,
        hasFixedStudent: (widget.initialStudentId ?? '').trim().isNotEmpty,
      ),
    );
    if (result == null || !mounted) return;
    final nextTeacher = result.teacher;
    final nextSection = result.section;
    final kindChanged = nextTeacher != _teacher;
    final sectionChanged = nextSection != _section;
    final filtersChanged =
        result.classId != _records!.classId ||
        result.dateFilter != _records!.dateFilter;
    if (!kindChanged && !sectionChanged && !filtersChanged) return;
    if (!await _confirmDiscard() || !mounted) return;
    if (kindChanged) {
      setState(() {
        _kind = nextTeacher
            ? AdminAttendanceKind.teacher
            : AdminAttendanceKind.student;
        _section = nextSection;
        if (_section == 'mark' && !_canAdd(_teacher)) _section = 'records';
        _createProviders();
        _records!.classId = nextTeacher ? null : result.classId;
        _records!.dateFilter = result.dateFilter;
      });
      return;
    }
    if (sectionChanged) {
      setState(() {
        _section = nextSection;
        _records!.classId = result.classId;
        _records!.dateFilter = result.dateFilter;
      });
      await _loadSection();
      return;
    }
    setState(() {
      _records!.classId = result.classId;
      _records!.dateFilter = result.dateFilter;
      _records!.items = const [];
    });
    await _records!.load();
  }

  Future<void> _pickDate({
    required DateTime initial,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(today) ? today : initial,
      firstDate: DateTime(today.year - 5),
      lastDate: DateTime(today.year, today.month, today.day),
    );
    if (picked != null) onPicked(picked);
  }

  Future<void> _saveSheet() async {
    final sheet = _sheet!;
    if (sheet.isSaving) return;
    final l10n = AppLocalizations.of(context)!;
    final tooLong = sheet.entries.any(
      (entry) => (entry.remarks ?? '').length > 500,
    );
    if (tooLong) {
      showAdminSnack(context, l10n.translate('admin_remarks_too_long'));
      return;
    }
    if (_teacher && sheet.teacherEntriesToSave.isEmpty) {
      showAdminSnack(context, l10n.translate('admin_select_status'));
      return;
    }
    if (_teacher) {
      final invalid = sheet.entries.any(
        (entry) =>
            (entry.checkIn ?? '').isNotEmpty &&
            (entry.checkOut ?? '').isNotEmpty &&
            entry.checkOut!.compareTo(entry.checkIn!) <= 0,
      );
      if (invalid) {
        showAdminSnack(
          context,
          l10n.translate('admin_check_out_after_check_in'),
        );
        return;
      }
    }
    if (!_teacher &&
        sheet.sections.length > 1 &&
        (sheet.sectionId ?? '').trim().isEmpty) {
      showAdminSnack(context, l10n.translate('admin_section_required'));
      return;
    }
    final absent = sheet.absentEntries;
    final classId = sheet.classId;
    final className = sheet.classes
        .where((option) => option.id == classId)
        .map((option) => option.label)
        .firstOrNull;
    final date = sheet.isoDate;
    final outcome = await sheet.save();
    if (!mounted) return;
    if (!outcome.success) return;
    changed = true;
    showAdminSnack(
      context,
      outcome.message ?? l10n.translate('admin_attendance_saved'),
    );
    if (_teacher || absent.isEmpty || classId == null) return;
    if (!canSendNotifications(_policy, AdminAction.create) ||
        !canViewNotifications(_policy)) {
      return;
    }
    final notify = await AnimatedDialog.show<bool>(
      context: context,
      title: l10n.translate('admin_notify_absent_title'),
      message: l10n
          .translate('admin_notify_absent_message')
          .replaceAll('{count}', '${absent.length}'),
      confirmText: l10n.translate('admin_notify_absent_guardians'),
      cancelText: l10n.translate('admin_not_now'),
      icon: Icons.notifications_outlined,
    );
    if (notify != true || !mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AdminNoticesScreen(
          session: widget.session,
          absenceNotice: AdminAbsenceNotice(
            classId: classId,
            className: className,
            date: date,
            absentStudents: absent,
          ),
        ),
      ),
    );
  }

  Future<void> _openSavedRecords() async {
    if (!await _confirmDiscard() || !mounted) return;
    final sheet = _sheet!;
    setState(() {
      _section = 'records';
      _records!.classId = _teacher ? null : sheet.classId;
      _records!.dateFilter = sheet.isoDate;
      _records!.items = const [];
    });
    await _loadSection();
  }

  Future<void> _openRecord(AdminAttendanceEntry record) async {
    if (!_canEdit(_teacher) || record.id.isEmpty) return;
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminAttendanceEditScreen(
          attendanceId: record.id,
          teacher: _teacher,
          service: _service,
          initial: record,
        ),
      ),
    );
    if (updated == true && mounted) {
      changed = true;
      await _records!.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final allowed = _canStudent || _canTeacher;
    final fromStudentProfile = (widget.initialStudentId ?? '')
        .trim()
        .isNotEmpty;
    final title = fromStudentProfile && _section == 'records'
        ? l10n.translate('admin_attendance_records_title')
        : _teacher
        ? l10n.translate('admin_teacher_attendance')
        : l10n.translate('admin_student_attendance');

    return PopScope(
      canPop: _section != 'mark' || !(_sheet?.isDirty ?? false),
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard() && context.mounted) {
          Navigator.of(context).pop(changed);
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Column(
          children: [
            CustomAppBar(
              title: title,
              subtitle: widget.initialStudentName,
              onBackPressed: () async {
                if (await _confirmDiscard() && context.mounted) {
                  Navigator.of(context).pop(changed);
                }
              },
              actions: [
                if (allowed)
                  AdminFilterButton(
                    key: const ValueKey('admin_attendance_filter_button'),
                    tooltip: l10n.translate('admin_filters'),
                    active: _teacher || _section != 'mark',
                    onTap: () => _openFilters(l10n),
                  ),
              ],
            ),
            Expanded(
              child: !allowed
                  ? const AdminForbiddenState()
                  : _sectionBody(l10n),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionBody(AppLocalizations l10n) {
    if (_section == 'records') {
      return ChangeNotifierProvider<AdminAttendanceRecordsProvider>.value(
        value: _records!,
        child: Consumer<AdminAttendanceRecordsProvider>(
          builder: (context, provider, _) => _recordsBody(l10n, provider),
        ),
      );
    }
    if (_section == 'report') {
      return ChangeNotifierProvider<AdminAttendanceReportProvider>.value(
        value: _report!,
        child: Consumer<AdminAttendanceReportProvider>(
          builder: (context, provider, _) => _reportBody(l10n, provider),
        ),
      );
    }
    return ChangeNotifierProvider<AdminAttendanceSheetProvider>.value(
      value: _sheet!,
      child: Consumer<AdminAttendanceSheetProvider>(
        builder: (context, provider, _) => _sheetBody(l10n, provider),
      ),
    );
  }

  Widget _dateButton(String value, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        height: 48.h,
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        decoration: BoxDecoration(
          color: AppColors.surfaceOf(context),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.borderOf(context)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 18.sp,
              color: AppColors.mutedOf(context),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.inkOf(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _classDropdown({
    required List<AdminOption> classes,
    required String? value,
    required ValueChanged<String?> onChanged,
    bool includeAll = false,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final ids = classes.map((item) => item.id).toSet();
    final selected = value != null && ids.contains(value)
        ? value
        : includeAll
        ? ''
        : null;
    return AppSurfaceDropdown<String>(
      value: selected,
      hint: l10n.translate('admin_class_batch'),
      items: [
        if (includeAll)
          DropdownMenuItem(
            value: '',
            child: Text(l10n.translate('admin_all_class_batches')),
          ),
        for (final option in classes)
          DropdownMenuItem(
            value: option.id,
            child: Text(option.label, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: onChanged,
    );
  }

  Widget _sheetBody(AppLocalizations l10n, AdminAttendanceSheetProvider sheet) {
    final filters = Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 4.h),
      child: Column(
        children: [
          Row(
            children: [
              if (!_teacher) ...[
                Expanded(
                  child: _classDropdown(
                    classes: sheet.classes,
                    value: sheet.classId,
                    onChanged: (value) async {
                      if (value == null || value == sheet.classId) return;
                      if (!await _confirmDiscard()) return;
                      sheet.classId = value;
                      sheet.sectionId = null;
                      sheet.entries = const [];
                      await sheet.loadSheet();
                    },
                  ),
                ),
                SizedBox(width: 8.w),
              ],
              Expanded(
                child: _dateButton(adminDateDisplay(sheet.isoDate), () async {
                  await _pickDate(
                    initial: sheet.date,
                    onPicked: (date) async {
                      if (adminIsoDate(date) == sheet.isoDate) return;
                      if (!await _confirmDiscard()) return;
                      sheet.date = date;
                      sheet.entries = const [];
                      await sheet.loadSheet();
                    },
                  );
                }),
              ),
            ],
          ),
          if (!_teacher && sheet.sections.length > 1) ...[
            SizedBox(height: 8.h),
            AppSurfaceDropdown<String>(
              value: sheet.sections.any((item) => item.id == sheet.sectionId)
                  ? sheet.sectionId
                  : null,
              hint: l10n.translate('admin_section'),
              items: [
                for (final section in sheet.sections)
                  DropdownMenuItem(
                    value: section.id,
                    child: Text(section.label),
                  ),
              ],
              onChanged: (value) async {
                if (value == sheet.sectionId) return;
                if (!await _confirmDiscard()) return;
                sheet.sectionId = value;
                sheet.entries = const [];
                await sheet.loadSheet();
              },
            ),
          ],
          if (!_teacher && sheet.classesError != null && sheet.classes.isEmpty)
            Padding(
              padding: EdgeInsets.only(top: 8.h),
              child: AdminInlineBanner(
                message: localizeAdminError(context, sheet.classesError),
                onRetry: () async {
                  await sheet.loadClasses();
                  await sheet.loadSheet();
                },
              ),
            ),
        ],
      ),
    );

    Widget content;
    final noClass =
        !_teacher &&
        (sheet.classId ?? '').isEmpty &&
        !sheet.classesLoading &&
        sheet.classesError == null;
    if (noClass && sheet.classes.isEmpty && sheet.isInitialized) {
      content = EmptyState(
        icon: Icons.class_outlined,
        message: l10n.translate('admin_no_classes'),
      );
    } else if (!_teacher &&
        (sheet.classId ?? '').isEmpty &&
        !sheet.isLoading &&
        sheet.isInitialized &&
        !sheet.classesLoading) {
      content = EmptyState(
        icon: Icons.class_outlined,
        message: sheet.classes.isEmpty
            ? l10n.translate('admin_no_classes')
            : l10n.translate('admin_select_class_first'),
      );
    } else {
      content = AdminAsyncBody(
        loading:
            sheet.isLoading || sheet.classesLoading || !sheet.isInitialized,
        hasData: sheet.entries.isNotEmpty,
        forbidden: sheet.isForbidden,
        error: sheet.errorMessage,
        empty: sheet.entries.isEmpty,
        emptyMessage: _teacher
            ? l10n.translate('admin_no_teachers_attendance')
            : l10n.translate('admin_no_students_found'),
        emptyIcon: Icons.groups_outlined,
        onRetry: sheet.loadSheet,
        child: Column(
          children: [
            if (sheet.errorMessage != null)
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                child: AdminInlineBanner(
                  message: localizeAdminError(context, sheet.errorMessage),
                  onRetry: sheet.loadSheet,
                ),
              ),
            if (sheet.isLoading)
              LinearProgressIndicator(
                minHeight: 2.h,
                color: AppColors.primary,
                backgroundColor: AppColors.borderOf(context),
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 4.h),
              child: _summary(l10n, sheet.entries),
            ),
            Expanded(
              child: AppRefreshable(
                onRefresh: () async {
                  if (!await _confirmDiscard()) return;
                  await sheet.loadSheet();
                },
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 16.h),
                  child: Column(
                    children: [
                      for (final entry in sheet.entries) ...[
                        _sheetRow(l10n, sheet, entry),
                        SizedBox(height: 10.h),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        filters,
        Expanded(child: content),
        if (sheet.entries.isNotEmpty && _canAdd(_teacher))
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceOf(context),
              border: Border(
                top: BorderSide(
                  color: AppColors.borderOf(context).withValues(alpha: 0.6),
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (sheet.saveError != null) ...[
                      AdminInlineBanner(
                        message: sheet.saveUncertain
                            ? l10n.translate('admin_attendance_unconfirmed')
                            : localizeAdminError(context, sheet.saveError),
                        icon: Icons.error_outline,
                      ),
                      SizedBox(height: 8.h),
                    ],
                    if (sheet.fieldErrors.isNotEmpty)
                      AdminFieldError(
                        sheet.fieldErrors.values
                            .where((list) => list.isNotEmpty)
                            .map((list) => list.first)
                            .join('\n'),
                      ),
                    if (sheet.alreadyTaken) ...[
                      Text(
                        l10n.translate('admin_attendance_already_saved'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.mutedOf(context),
                        ),
                      ),
                      SizedBox(height: 8.h),
                    ],
                    if (sheet.alreadyTaken && _canEdit(_teacher))
                      Row(
                        children: [
                          Expanded(
                            child: CustomButton(
                              key: const ValueKey(
                                'admin_edit_attendance_button',
                              ),
                              text: l10n.translate('admin_edit_attendance'),
                              icon: Icons.edit_outlined,
                              isOutlined: true,
                              height: 46.h,
                              onPressed: sheet.isSaving
                                  ? () {}
                                  : _openSavedRecords,
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: CustomButton(
                              text: l10n.translate('admin_update_attendance'),
                              icon: Icons.save_outlined,
                              height: 46.h,
                              isLoading: sheet.isSaving,
                              onPressed: _saveSheet,
                            ),
                          ),
                        ],
                      )
                    else
                      CustomButton(
                        text: l10n.translate(
                          sheet.alreadyTaken
                              ? 'admin_update_attendance'
                              : 'admin_save_attendance',
                        ),
                        icon: Icons.save_outlined,
                        isLoading: sheet.isSaving,
                        onPressed: _saveSheet,
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _summary(AppLocalizations l10n, List<AdminAttendanceEntry> entries) {
    int count(String status) =>
        entries.where((entry) => entry.status == status).length;
    final parts = [
      '${l10n.translate('present')}: ${count('present')}',
      '${l10n.translate('absent')}: ${count('absent')}',
      '${l10n.translate('late')}: ${count('late')}',
      '${l10n.translate('leave')}: ${count('leave')}',
    ];
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: adminCard(context),
      child: Row(
        children: [
          Expanded(
            child: Text(
              parts.join('  ·  '),
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.mutedOf(context),
              ),
            ),
          ),
          TextButton(
            onPressed: () => _sheet!.markAll('present'),
            child: Text(l10n.translate('admin_mark_all_present')),
          ),
        ],
      ),
    );
  }

  Widget _sheetRow(
    AppLocalizations l10n,
    AdminAttendanceSheetProvider sheet,
    AdminAttendanceEntry entry,
  ) {
    return Container(
      decoration: adminCard(context),
      padding: EdgeInsets.all(12.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.name.isEmpty
                          ? l10n.translate('not_available')
                          : entry.name,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkOf(context),
                      ),
                    ),
                    if ((entry.rollNo ?? '').isNotEmpty)
                      Text(
                        '${l10n.translate('roll')}: ${entry.rollNo}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.mutedOf(context),
                        ),
                      ),
                  ],
                ),
              ),
              AdminStatusLabel(status: entry.status),
              IconButton(
                tooltip: l10n.translate('admin_remarks'),
                onPressed: () => _editRemarks(sheet, entry),
                icon: Icon(
                  (entry.remarks ?? '').isEmpty
                      ? Icons.notes_outlined
                      : Icons.speaker_notes_outlined,
                  color: AppColors.mutedOf(context),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 6.h,
            children: [
              for (final status in const ['present', 'absent', 'late', 'leave'])
                _statusChoice(
                  l10n,
                  status,
                  entry.status == status,
                  () => sheet.updateEntry(
                    entry.personId,
                    (item) => item.copyWith(status: status),
                  ),
                ),
            ],
          ),
          if ((entry.remarks ?? '').isNotEmpty) ...[
            SizedBox(height: 6.h),
            Text(
              entry.remarks!,
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.mutedOf(context),
              ),
            ),
          ],
          if (_teacher) ...[
            SizedBox(height: 8.h),
            Row(
              children: [
                Expanded(
                  child: _timeButton(
                    label: l10n.translate('admin_check_in'),
                    time: entry.checkIn,
                    icon: Icons.login_rounded,
                    onTap: () => _pickEntryTime(sheet, entry, true),
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: _timeButton(
                    label: l10n.translate('admin_check_out'),
                    time: entry.checkOut,
                    icon: Icons.logout_rounded,
                    onTap: () => _pickEntryTime(sheet, entry, false),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _timeButton({
    required String label,
    required String? time,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final value = (time ?? '').trim();
    final hasTime = value.isNotEmpty;
    return Material(
      color: AppColors.pageOf(context),
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          constraints: BoxConstraints(minHeight: 52.h),
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: hasTime
                  ? AppColors.primary.withValues(alpha: 0.45)
                  : AppColors.borderOf(context),
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18.sp, color: AppColors.primary),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.mutedOf(context),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      hasTime ? adminTimeDisplay(value) : '--:--',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: hasTime
                            ? AppColors.inkOf(context)
                            : AppColors.mutedOf(context),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.schedule_rounded,
                size: 16.sp,
                color: AppColors.mutedOf(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusChoice(
    AppLocalizations l10n,
    String status,
    bool selected,
    VoidCallback onTap,
  ) {
    final color = adminStatusColor(context, status);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: selected ? color : AppColors.borderOf(context),
          ),
        ),
        child: Text(
          adminStatusLabel(l10n, status),
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? color : AppColors.mutedOf(context),
          ),
        ),
      ),
    );
  }

  Future<void> _pickEntryTime(
    AdminAttendanceSheetProvider sheet,
    AdminAttendanceEntry entry,
    bool checkIn,
  ) async {
    final current = adminTimeTo24Hour(checkIn ? entry.checkIn : entry.checkOut);
    final parts = (current ?? '').split(':');
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: parts.length == 2 ? int.tryParse(parts[0]) ?? 8 : 8,
        minute: parts.length == 2 ? int.tryParse(parts[1]) ?? 0 : 0,
      ),
    );
    if (picked == null) return;
    final value =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    sheet.updateEntry(entry.personId, (item) {
      final status = item.status.trim().isEmpty ? 'present' : item.status;
      return checkIn
          ? item.copyWith(checkIn: value, status: status)
          : item.copyWith(checkOut: value, status: status);
    });
  }

  Future<void> _editRemarks(
    AdminAttendanceSheetProvider sheet,
    AdminAttendanceEntry entry,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final remarks = await guardAdminBottomSheet(
      () => showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.surfaceOf(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        builder: (sheetContext) => _RemarksSheet(
          initial: entry.remarks ?? '',
          label: l10n.translate('admin_remarks'),
          hint: entry.name,
          doneLabel: l10n.translate('done'),
        ),
      ),
    );
    if (remarks != null) {
      sheet.updateEntry(
        entry.personId,
        (item) => item.copyWith(remarks: remarks.trim()),
      );
    }
  }

  Widget _recordsBody(
    AppLocalizations l10n,
    AdminAttendanceRecordsProvider records,
  ) {
    final visible = records.visibleItems;
    final fixedStudentId = (widget.initialStudentId ?? '').trim();
    final filtered =
        (fixedStudentId.isEmpty && (records.classId ?? '').isNotEmpty) ||
        (records.dateFilter ?? '').isNotEmpty ||
        ((records.studentId ?? '').isNotEmpty && fixedStudentId.isEmpty);

    return Column(
      children: [
        Expanded(
          child:
              visible.isEmpty &&
                  records.hasMore &&
                  records.isInitialized &&
                  records.errorMessage == null
              ? Center(
                  child: AdminLoadMoreFooter(
                    loading: records.isLoadingMore || records.isLoading,
                    error: records.loadMoreError,
                    hasMore: true,
                    onLoadMore: () => records.load(more: true),
                  ),
                )
              : AdminAsyncBody(
                  loading: records.isLoading || !records.isInitialized,
                  hasData: records.items.isNotEmpty,
                  forbidden: records.isForbidden,
                  error: records.errorMessage,
                  empty: visible.isEmpty,
                  filteredEmpty:
                      filtered && records.items.isNotEmpty ||
                      filtered &&
                          visible.isEmpty &&
                          records.isInitialized &&
                          records.errorMessage == null &&
                          records.items.isEmpty,
                  emptyMessage: l10n.translate('admin_no_attendance_records'),
                  emptyIcon: Icons.fact_check_outlined,
                  onRetry: records.load,
                  onClearFilters: () {
                    records.classId = null;
                    records.dateFilter = null;
                    records.studentId = fixedStudentId.isEmpty
                        ? null
                        : fixedStudentId;
                    records.items = const [];
                    records.load();
                  },
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification.metrics.extentAfter < 200 &&
                          records.hasMore &&
                          !records.isLoadingMore &&
                          records.loadMoreError == null) {
                        records.load(more: true);
                      }
                      return false;
                    },
                    child: AppRefreshable(
                      onRefresh: records.load,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                        child: Column(
                          children: [
                            if (records.errorMessage != null)
                              Padding(
                                padding: EdgeInsets.only(bottom: 8.h),
                                child: AdminInlineBanner(
                                  message: localizeAdminError(
                                    context,
                                    records.errorMessage,
                                  ),
                                  onRetry: records.load,
                                ),
                              ),
                            if (records.isLoading && records.items.isNotEmpty)
                              Padding(
                                padding: EdgeInsets.only(bottom: 8.h),
                                child: LinearProgressIndicator(
                                  minHeight: 2.h,
                                  color: AppColors.primary,
                                ),
                              ),
                            AppGroupedCard(
                              children: [
                                for (final record in visible)
                                  AppListRow(
                                    icon: Icons.person_outline,
                                    title: record.name.isEmpty
                                        ? l10n.translate('not_available')
                                        : record.name,
                                    subtitle: [
                                      if ((record.date ?? '').isNotEmpty)
                                        adminDateDisplay(record.date),
                                      if ((record.className ?? '').isNotEmpty)
                                        record.className!,
                                      if ((record.rollNo ?? '').isNotEmpty)
                                        '${l10n.translate('roll')} ${record.rollNo}',
                                      if (_teacher &&
                                          (record.checkIn ?? '').isNotEmpty)
                                        '${l10n.translate('admin_check_in')} ${adminTimeDisplay(record.checkIn)}',
                                      if (_teacher &&
                                          (record.checkOut ?? '').isNotEmpty)
                                        '${l10n.translate('admin_check_out')} ${adminTimeDisplay(record.checkOut)}',
                                      if ((record.remarks ?? '').isNotEmpty)
                                        record.remarks!,
                                    ].join(' · '),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        AdminStatusLabel(status: record.status),
                                        if (_canEdit(_teacher) &&
                                            record.id.isNotEmpty) ...[
                                          SizedBox(width: 4.w),
                                          IconButton(
                                            key: ValueKey(
                                              'admin_attendance_record_edit_${record.id}',
                                            ),
                                            tooltip: l10n.translate('edit'),
                                            visualDensity:
                                                VisualDensity.compact,
                                            onPressed: () =>
                                                _openRecord(record),
                                            icon: Icon(
                                              Icons.edit_outlined,
                                              size: 20.sp,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    onTap:
                                        _canEdit(_teacher) &&
                                            record.id.isNotEmpty
                                        ? () => _openRecord(record)
                                        : null,
                                  ),
                              ],
                            ),
                            AdminLoadMoreFooter(
                              loading: records.isLoadingMore,
                              error: records.loadMoreError,
                              hasMore: records.hasMore,
                              onLoadMore: () => records.load(more: true),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _reportBody(
    AppLocalizations l10n,
    AdminAttendanceReportProvider report,
  ) {
    final years = [
      for (
        var year = DateTime.now().year;
        year >= DateTime.now().year - 5;
        year--
      )
        year,
    ];
    if (!years.contains(report.year)) years.add(report.year);
    const monthKeys = [
      'admin_month_january',
      'admin_month_february',
      'admin_month_march',
      'admin_month_april',
      'admin_month_may',
      'admin_month_june',
      'admin_month_july',
      'admin_month_august',
      'admin_month_september',
      'admin_month_october',
      'admin_month_november',
      'admin_month_december',
    ];

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 4.h),
          child: Column(
            children: [
              if (!_teacher)
                _classDropdown(
                  classes: report.classes,
                  value: report.classId,
                  onChanged: (value) {
                    if (value == null) return;
                    report.classId = value;
                    report.rows = const [];
                    report.load();
                  },
                ),
              if (!_teacher) SizedBox(height: 8.h),
              Row(
                children: [
                  Expanded(
                    child: AppSurfaceDropdown<int>(
                      value: report.month,
                      items: [
                        for (var i = 0; i < 12; i++)
                          DropdownMenuItem(
                            value: i + 1,
                            child: Text(l10n.translate(monthKeys[i])),
                          ),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        report.month = value;
                        report.rows = const [];
                        report.load();
                      },
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: AppSurfaceDropdown<int>(
                      value: report.year,
                      items: [
                        for (final year in years)
                          DropdownMenuItem(value: year, child: Text('$year')),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        report.year = value;
                        report.rows = const [];
                        report.load();
                      },
                    ),
                  ),
                ],
              ),
              if (report.classesError != null && report.classes.isEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: AdminInlineBanner(
                    message: localizeAdminError(context, report.classesError),
                    onRetry: () async {
                      await report.loadClasses();
                      await report.load();
                    },
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child:
              !_teacher &&
                  (report.classId ?? '').isEmpty &&
                  !report.isLoading &&
                  report.isInitialized
              ? EmptyState(
                  icon: Icons.class_outlined,
                  message: report.classes.isEmpty
                      ? l10n.translate('admin_no_classes')
                      : l10n.translate('admin_select_class_first'),
                )
              : AdminAsyncBody(
                  loading: report.isLoading || !report.isInitialized,
                  hasData: report.rows.isNotEmpty,
                  forbidden: report.isForbidden,
                  error: report.errorMessage,
                  empty: report.rows.isEmpty,
                  emptyMessage: l10n.translate('admin_no_report_rows'),
                  onRetry: report.load,
                  child: AppRefreshable(
                    onRefresh: report.load,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                      child: Column(
                        children: [
                          if (report.errorMessage != null)
                            AdminInlineBanner(
                              message: localizeAdminError(
                                context,
                                report.errorMessage,
                              ),
                              onRetry: report.load,
                            ),
                          for (final row in report.rows) ...[
                            Container(
                              width: double.infinity,
                              decoration: adminCard(context),
                              padding: EdgeInsets.all(12.w),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    row.name.isEmpty
                                        ? l10n.translate('not_available')
                                        : row.name,
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.inkOf(context),
                                    ),
                                  ),
                                  if ((row.subtitle ?? '').isNotEmpty)
                                    Text(
                                      '${l10n.translate('roll')}: ${row.subtitle}',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: AppColors.mutedOf(context),
                                      ),
                                    ),
                                  if (row.values.isNotEmpty) ...[
                                    SizedBox(height: 8.h),
                                    Wrap(
                                      spacing: 8.w,
                                      runSpacing: 6.h,
                                      children: [
                                        for (final entry in row.values.entries)
                                          _reportValue(
                                            l10n,
                                            entry.key,
                                            entry.value,
                                          ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            SizedBox(height: 10.h),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _reportValue(AppLocalizations l10n, String key, String value) {
    final normalized = key.toLowerCase();
    String label;
    if (normalized.contains('present')) {
      label = l10n.translate('present');
    } else if (normalized.contains('absent')) {
      label = l10n.translate('absent');
    } else if (normalized.contains('late')) {
      label = l10n.translate('late');
    } else if (normalized.contains('leave')) {
      label = l10n.translate('leave');
    } else if (normalized.contains('excused')) {
      label = l10n.translate('admin_excused');
    } else if (normalized.contains('working') ||
        normalized.contains('total_day')) {
      label = l10n.translate('admin_total_working_days');
    } else if (normalized.contains('percentage')) {
      label = l10n.translate('admin_percentage');
    } else {
      label = key.replaceAll('_', ' ');
    }
    final status = normalized.contains('present')
        ? 'present'
        : normalized.contains('absent')
        ? 'absent'
        : '';
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: AppColors.pageOf(context),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Text(
        '$label: $value${normalized.contains('percentage') && !value.contains('%') ? '%' : ''}',
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w500,
          color: status.isEmpty
              ? AppColors.inkOf(context)
              : adminStatusColor(context, status),
        ),
      ),
    );
  }
}

/// Remark editor that owns its text controller until the sheet is removed.
class _RemarksSheet extends StatefulWidget {
  final String initial;
  final String label;
  final String hint;
  final String doneLabel;

  const _RemarksSheet({
    required this.initial,
    required this.label,
    required this.hint,
    required this.doneLabel,
  });

  @override
  State<_RemarksSheet> createState() => _RemarksSheetState();
}

class _RemarksSheetState extends State<_RemarksSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16.w,
        16.h,
        16.w,
        MediaQuery.of(context).viewInsets.bottom + 16.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            maxLength: 500,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: widget.label,
              hintText: widget.hint,
            ),
          ),
          SizedBox(height: 12.h),
          CustomButton(
            text: widget.doneLabel,
            onPressed: () => Navigator.of(context).pop(_controller.text),
          ),
        ],
      ),
    );
  }
}

class _AttendanceFilterResult {
  final bool teacher;
  final String section;
  final String? classId;
  final String? dateFilter;

  const _AttendanceFilterResult({
    required this.teacher,
    required this.section,
    this.classId,
    this.dateFilter,
  });
}

class _AdminAttendanceFilterSheet extends StatefulWidget {
  final bool canStudent;
  final bool canTeacher;
  final bool canMarkStudent;
  final bool canMarkTeacher;
  final bool initialTeacher;
  final String initialSection;
  final List<AdminOption> classOptions;
  final String? initialClassId;
  final String? initialDateFilter;
  final bool hasFixedStudent;

  const _AdminAttendanceFilterSheet({
    required this.canStudent,
    required this.canTeacher,
    required this.canMarkStudent,
    required this.canMarkTeacher,
    required this.initialTeacher,
    required this.initialSection,
    this.classOptions = const [],
    this.initialClassId,
    this.initialDateFilter,
    this.hasFixedStudent = false,
  });

  @override
  State<_AdminAttendanceFilterSheet> createState() =>
      _AdminAttendanceFilterSheetState();
}

class _AdminAttendanceFilterSheetState
    extends State<_AdminAttendanceFilterSheet> {
  late bool _teacher;
  late String _section;
  String? _classId;
  String? _dateFilter;

  bool get _canMark => _teacher ? widget.canMarkTeacher : widget.canMarkStudent;

  bool get _classFilterVisible =>
      _section == 'records' &&
      !_teacher &&
      !widget.hasFixedStudent &&
      widget.classOptions.isNotEmpty;

  bool get _hasDraftFilters =>
      _section == 'records' &&
      ((_classFilterVisible && (_classId ?? '').isNotEmpty) ||
          (_dateFilter ?? '').isNotEmpty);

  @override
  void initState() {
    super.initState();
    _teacher = widget.initialTeacher;
    _section = widget.initialSection;
    _classId = widget.initialClassId;
    _dateFilter = widget.initialDateFilter;
    if (_section == 'mark' && !_canMark) _section = 'records';
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final initial = DateTime.tryParse(_dateFilter ?? '') ?? today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(today) ? today : initial,
      firstDate: DateTime(today.year - 5),
      lastDate: today,
    );
    if (picked == null || !mounted) return;
    setState(() => _dateFilter = adminIsoDate(picked));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ids = widget.classOptions.map((option) => option.id).toSet();
    final selectedClass = (_classId ?? '').isNotEmpty && ids.contains(_classId)
        ? _classId
        : null;
    return AdminFilterSheetFrame(
      title: l10n.translate('admin_filters'),
      subtitle: l10n.translate(
        _teacher ? 'admin_teacher_attendance' : 'admin_student_attendance',
      ),
      onClear: _hasDraftFilters
          ? () => setState(() {
              if (_classFilterVisible) _classId = null;
              _dateFilter = null;
            })
          : null,
      onApply: () => Navigator.of(context).pop(
        _AttendanceFilterResult(
          teacher: _teacher,
          section: _section,
          classId: _classId,
          dateFilter: _dateFilter,
        ),
      ),
      children: [
        if (widget.canStudent && widget.canTeacher) ...[
          AdminFilterSectionLabel(l10n.translate('admin_filter_section')),
          SizedBox(height: 8.h),
          AdminFilterChipWrap(
            children: [
              AdminFilterChipOption(
                key: const ValueKey('admin_attendance_student'),
                label: l10n.translate('admin_student_attendance'),
                selected: !_teacher,
                onTap: () => setState(() {
                  _teacher = false;
                  if (_section == 'mark' && !_canMark) _section = 'records';
                }),
              ),
              AdminFilterChipOption(
                key: const ValueKey('admin_attendance_teacher'),
                label: l10n.translate('admin_teacher_attendance'),
                selected: _teacher,
                onTap: () => setState(() {
                  _teacher = true;
                  if (_section == 'mark' && !_canMark) _section = 'records';
                }),
              ),
            ],
          ),
          SizedBox(height: 18.h),
        ],
        AdminFilterSectionLabel(l10n.translate('admin_filter_section')),
        SizedBox(height: 8.h),
        AdminFilterChipWrap(
          children: [
            if (_canMark)
              AdminFilterChipOption(
                label: l10n.translate('admin_mark_attendance'),
                selected: _section == 'mark',
                onTap: () => setState(() => _section = 'mark'),
              ),
            AdminFilterChipOption(
              label: l10n.translate('admin_attendance_records'),
              selected: _section == 'records',
              onTap: () => setState(() => _section = 'records'),
            ),
            AdminFilterChipOption(
              label: l10n.translate('admin_monthly_report'),
              selected: _section == 'report',
              onTap: () => setState(() => _section = 'report'),
            ),
          ],
        ),
        if (_classFilterVisible) ...[
          SizedBox(height: 18.h),
          AdminFilterSectionLabel(l10n.translate('admin_class_batch')),
          SizedBox(height: 8.h),
          AppSurfaceDropdown<String>(
            value: selectedClass ?? '',
            items: [
              DropdownMenuItem(
                value: '',
                child: Text(l10n.translate('admin_all_class_batches')),
              ),
              for (final option in widget.classOptions)
                DropdownMenuItem(
                  value: option.id,
                  child: Text(
                    option.label.isEmpty ? option.id : option.label,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) => setState(() {
              final next = (value ?? '').trim();
              _classId = next.isEmpty ? null : next;
            }),
          ),
        ],
        if (_section == 'records') ...[
          SizedBox(height: 18.h),
          AdminFilterSectionLabel(l10n.translate('admin_date')),
          SizedBox(height: 8.h),
          InkWell(
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(12.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: AppColors.pageOf(context),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColors.borderOf(context)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 18.sp,
                    color: AppColors.mutedOf(context),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      (_dateFilter ?? '').isEmpty
                          ? l10n.translate('admin_all_dates')
                          : adminDateDisplay(_dateFilter),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: AppColors.inkOf(context),
                      ),
                    ),
                  ),
                  if ((_dateFilter ?? '').isNotEmpty)
                    GestureDetector(
                      onTap: () => setState(() => _dateFilter = null),
                      child: Icon(
                        Icons.close_rounded,
                        size: 18.sp,
                        color: AppColors.mutedOf(context),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
