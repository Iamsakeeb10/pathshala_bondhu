import '../../../../shared/widgets/loading_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../core/network/api_exception.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/utils/image_url_helper.dart';
import '../../../../shared/widgets/animated_dialog.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../data/services/admin_parents_service.dart';
import '../../data/services/admin_students_service.dart';
import '../../data/services/admin_v1_service.dart';
import '../../models/admin_parent.dart';
import '../../models/admin_session.dart';
import '../../models/admin_student.dart';
import '../../models/admin_v1_models.dart';
import '../../providers/admin_student_detail_provider.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_error_utils.dart';
import '../../utils/admin_module_access.dart';
import '../../utils/admin_v1_access.dart';
import '../widgets/admin_form_widgets.dart';
import '../widgets/admin_list_ui.dart';
import 'admin_fee_reports_screen.dart';
import 'admin_parent_detail_screen.dart';
import 'admin_student_edit_screen.dart';
import 'admin_attendance_screen.dart';
import 'admin_leave_screen.dart';
import 'admin_student_progress_detail_screen.dart';
import '../../providers/admin_dashboard_provider.dart';

class AdminStudentDetailScreen extends StatefulWidget {
  final String studentId;
  final AdminSession session;
  final AdminStudentsService? service;

  const AdminStudentDetailScreen({
    super.key,
    required this.studentId,
    required this.session,
    this.service,
  });

  @override
  State<AdminStudentDetailScreen> createState() =>
      _AdminStudentDetailScreenState();
}

class _AdminStudentDetailScreenState extends State<AdminStudentDetailScreen> {
  late final AdminStudentsService _service;
  late final AdminStudentDetailProvider _provider;
  AdminParent? _linkedParent;
  String? _linkedParentId;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminStudentsService();
    _provider = AdminStudentDetailProvider(service: _service);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void didUpdateWidget(covariant AdminStudentDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.studentId != widget.studentId) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load(force: true));
    }
  }

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  Future<void> _load({bool force = false}) async {
    if (!mounted) return;
    await _provider.load(widget.studentId, force: force);
    await _loadLinkedParent();
  }

  Future<void> _loadLinkedParent() async {
    final student = _provider.student;
    if (student == null || !mounted) return;
    final parentId = student.parentId?.trim() ?? '';
    final phone = student.contactPhone?.trim() ?? '';
    if (parentId.isEmpty || phone.isNotEmpty) return;
    if (!AdminAccessPolicy(widget.session).canViewParents) return;
    if (_linkedParentId == parentId && _linkedParent != null) return;
    try {
      final parent = await AdminParentsService().getParent(parentId);
      if (!mounted) return;
      setState(() {
        _linkedParent = parent;
        _linkedParentId = parentId;
      });
    } catch (_) {
      // The student details remain available when the parent cannot be loaded.
    }
  }

  Future<void> _openFeeHistory(AdminStudent student) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AdminFeeReportsScreen(
          session: widget.session,
          initialStudentId: student.id,
          initialStudentName: student.name,
          studentOnly: true,
        ),
      ),
    );
  }

  Future<void> _edit(AdminStudent student) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminStudentEditScreen(
          studentId: student.id,
          session: widget.session,
          service: _service,
        ),
      ),
    );
    if (changed == true && mounted) {
      await _provider.refresh();
      if (mounted) {
        showAdminSnack(
          context,
          AppLocalizations.of(context)!.translate('admin_student_updated'),
        );
      }
    }
  }

  Future<void> _refreshDashboard() async {
    if (!mounted) return;
    try {
      await context.read<AdminDashboardProvider>().load(
        session: widget.session,
        force: true,
      );
    } catch (_) {
      // The dashboard refreshes again when Home is opened.
    }
  }

  Future<void> _openResults(AdminStudent student) async {
    final l10n = AppLocalizations.of(context)!;
    final service = AdminV1Service();
    final exam = await guardAdminBottomSheet(
      () => showModalBottomSheet<AdminExam>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.surfaceOf(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        builder: (_) => AdminAsyncSheet<List<AdminExam>>(
          load: service.getExams,
          closeOnError: true,
          onError: (error) {
            if (!mounted) return;
            showAdminSnack(
              context,
              localizeAdminError(context, adminErrorText(error)),
            );
          },
          closeWhen: (exams) => exams.isEmpty,
          onCloseWhen: () {
            if (!mounted) return;
            showAdminSnack(context, l10n.translate('admin_no_exams'));
          },
          builder: (sheetContext, exams) => _ProfileBottomSheetFrame(
            title: l10n.translate('admin_select_exam'),
            subtitle: student.name.trim().isEmpty ? null : student.name.trim(),
            icon: Icons.fact_check_outlined,
            children: [
              AppGroupedCard(
                children: [
                  for (final item in exams)
                    AppListRow(
                      icon: Icons.fact_check_outlined,
                      title: item.name.isEmpty
                          ? l10n.translate('not_available')
                          : item.name,
                      onTap: () => Navigator.of(sheetContext).pop(item),
                      trailing: const SizedBox.shrink(),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (exam == null || !mounted) return;
    await guardAdminBottomSheet(
      () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.surfaceOf(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        builder: (_) => AdminAsyncSheet<AdminStudentResult>(
          load: () =>
              service.getStudentResult(studentId: student.id, examId: exam.id),
          closeOnError: true,
          onError: (error) {
            if (!mounted) return;
            showAdminSnack(
              context,
              localizeAdminError(context, adminErrorText(error)),
            );
          },
          builder: (sheetContext, result) => _ProfileBottomSheetFrame(
            title: l10n.translate('admin_student_result'),
            subtitle: exam.name.trim().isEmpty ? null : exam.name.trim(),
            icon: Icons.leaderboard_outlined,
            children: [
              if (result.subjects.isEmpty)
                AdminFormCard(
                  children: [
                    Text(
                      l10n.translate('admin_no_results'),
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: AppColors.mutedOf(sheetContext),
                      ),
                    ),
                  ],
                )
              else ...[
                AdminFormCard(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _resultSummary(
                            sheetContext,
                            l10n.translate('admin_total_marks'),
                            result.total?.toString() ?? '—',
                          ),
                        ),
                        Expanded(
                          child: _resultSummary(
                            sheetContext,
                            l10n.translate('admin_gpa'),
                            result.gpa?.toString() ?? '—',
                          ),
                        ),
                        Expanded(
                          child: _resultSummary(
                            sheetContext,
                            l10n.translate('admin_grade'),
                            (result.grade ?? '').trim().isEmpty
                                ? '—'
                                : result.grade!.trim(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                AppGroupedCard(
                  children: [
                    for (final mark in result.subjects)
                      AppListRow(
                        icon: Icons.menu_book_outlined,
                        title: mark.subjectName.isEmpty
                            ? l10n.translate('not_available')
                            : mark.subjectName,
                        trailing: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              mark.marks?.toString() ?? '—',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.inkOf(sheetContext),
                              ),
                            ),
                            if ((mark.grade ?? '').isNotEmpty ||
                                mark.gpa != null)
                              Text(
                                [
                                  if ((mark.grade ?? '').isNotEmpty)
                                    mark.grade!,
                                  if (mark.gpa != null) 'GPA ${mark.gpa}',
                                ].join(' · '),
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: AppColors.mutedOf(sheetContext),
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _resultSummary(BuildContext context, String label, String value) {
    return Column(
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
          style: TextStyle(fontSize: 11.sp, color: AppColors.mutedOf(context)),
        ),
      ],
    );
  }

  Future<void> _openAttendance(AdminStudent student) async {
    await Navigator.of(context).push<Object?>(
      MaterialPageRoute(
        builder: (_) => AdminAttendanceScreen(
          session: widget.session,
          initialKind: AdminAttendanceKind.student,
          initialSection: 'records',
          initialStudentId: student.id,
          initialStudentName: student.name,
          initialClassId: student.classId,
        ),
      ),
    );
    await _refreshDashboard();
  }

  Future<void> _openProgress(AdminStudent student) async {
    await Navigator.of(context).push<Object?>(
      MaterialPageRoute(
        builder: (_) => AdminStudentProgressDetailScreen(
          session: widget.session,
          studentId: student.id,
          studentName: student.name,
        ),
      ),
    );
  }

  Future<void> _openLeaves(AdminStudent student) async {
    await Navigator.of(context).push<Object?>(
      MaterialPageRoute(
        builder: (_) => AdminLeaveScreen(
          session: widget.session,
          initialStudentId: student.id,
          initialStudentName: student.name,
        ),
      ),
    );
    await _refreshDashboard();
  }

  Future<void> _markLeft(AdminStudent student) async {
    final l10n = AppLocalizations.of(context)!;
    final service = AdminV1Service();
    Map<String, dynamic> prefilled = const {};
    final result = await guardAdminBottomSheet(
      () => showModalBottomSheet<_StudentLeftResult>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.surfaceOf(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        builder: (_) => AdminAsyncSheet<Map<String, dynamic>>(
          load: () => service.getTransferCertificateOptions(student.id),
          closeOnError: true,
          onError: (error) {
            if (!mounted) return;
            showAdminSnack(
              context,
              localizeAdminError(context, adminErrorText(error)),
            );
          },
          builder: (_, options) {
            prefilled = options;
            return _StudentLeftSheet(
              studentName: student.name,
              initialDate: DateTime.tryParse(
                options['leaving_date']?.toString() ?? '',
              ),
              hasDues: _hasDues(options),
              duesAmount: _duesAmount(options),
            );
          },
        ),
      ),
    );
    if (result == null || !mounted) return;
    final leavingDate = adminIsoDate(result.date);
    var acceptDues = result.acceptDues;
    final studentDetails = _certificateStudentDetails(student);
    try {
      await service.issueTransferCertificate(
        studentId: student.id,
        leavingDate: leavingDate,
        acceptDues: acceptDues,
        prefilled: prefilled,
        studentDetails: studentDetails,
      );
    } catch (error) {
      final message = adminErrorText(error);
      final fieldErrorText = error is ApiException
          ? error.fieldErrors.entries
                .map((entry) => '${entry.key} ${entry.value.join(' ')}')
                .join(' ')
          : '';
      final duesText = '$message $fieldErrorText'.toLowerCase();
      final mentionsDues =
          duesText.contains('due') ||
          duesText.contains('owe') ||
          duesText.contains('fee') ||
          duesText.contains('বকেয়া');
      if (!mounted) return;
      if (!acceptDues && mentionsDues) {
        final proceed = await AnimatedDialog.show<bool>(
          context: context,
          title: l10n.translate('admin_student_left'),
          message: l10n.translate('admin_student_left_dues_warning'),
          icon: Icons.warning_amber_rounded,
          confirmText: l10n.translate('confirm'),
          cancelText: l10n.translate('cancel'),
        );
        if (proceed != true || !mounted) return;
        acceptDues = true;
        try {
          await service.issueTransferCertificate(
            studentId: student.id,
            leavingDate: leavingDate,
            acceptDues: true,
            prefilled: prefilled,
            studentDetails: studentDetails,
          );
        } catch (retryError) {
          if (!mounted) return;
          showAdminSnack(
            context,
            localizeAdminError(context, adminErrorText(retryError)),
          );
          return;
        }
      } else {
        showAdminSnack(context, localizeAdminError(context, message));
        return;
      }
    }
    if (!mounted) return;
    showAdminSnack(context, l10n.translate('admin_student_marked_left'));
    await _provider.refresh();
    await _refreshDashboard();
  }

  /// Student and guardian values used to fill the transfer certificate when
  /// the create-options response does not include them.
  Map<String, dynamic> _certificateStudentDetails(AdminStudent student) {
    final parent = _linkedParent;
    return {
      ...student.raw,
      if (student.name.trim().isNotEmpty) 'student_name': student.name.trim(),
      if (student.className?.trim().isNotEmpty ?? false)
        'class_name': student.className!.trim(),
      if (student.rollNo?.trim().isNotEmpty ?? false)
        'roll_no': student.rollNo!.trim(),
      if (student.sessionName?.trim().isNotEmpty ?? false)
        'session_title': student.sessionName!.trim(),
      if (student.dateOfBirth?.trim().isNotEmpty ?? false)
        'date_of_birth': student.dateOfBirth!.trim(),
      if (student.admissionDate?.trim().isNotEmpty ?? false)
        'admission_date': student.admissionDate!.trim(),
      if (student.parentName?.trim().isNotEmpty ?? false)
        'father_name': student.parentName!.trim(),
      if (student.address?.trim().isNotEmpty ?? false)
        'address': student.address!.trim(),
      if (parent != null)
        'parent': {
          if (parent.fatherName?.trim().isNotEmpty ?? false)
            'father_name': parent.fatherName!.trim(),
          if (parent.motherName?.trim().isNotEmpty ?? false)
            'mother_name': parent.motherName!.trim(),
          if (parent.address?.trim().isNotEmpty ?? false)
            'address': parent.address!.trim(),
        },
    };
  }

  static bool _hasDues(Map<String, dynamic> data) {
    for (final key in const [
      'has_dues',
      'dues',
      'unpaid_fees',
      'has_unpaid',
      'unpaid_count',
      'dues_count',
    ]) {
      final value = data[key];
      if (value is bool && value) return true;
      if (value is num && value > 0) return true;
      if (value is String) {
        final lowered = value.toLowerCase();
        if (lowered == 'true' || lowered == 'yes') return true;
        final parsed = num.tryParse(value);
        if (parsed != null && parsed > 0) return true;
      }
    }
    if ((_duesAmount(data) ?? 0) > 0) return true;
    for (final key in const ['student', 'certificate', 'current']) {
      final nested = data[key];
      if (nested is Map && _hasDues(Map<String, dynamic>.from(nested))) {
        return true;
      }
    }
    return false;
  }

  static num? _duesAmount(Map<String, dynamic> data) {
    for (final key in const [
      'dues',
      'due_amount',
      'unpaid_amount',
      'total_dues',
      'unpaid_fees',
      'dues_amount',
      'total_due',
      'outstanding_amount',
    ]) {
      final value = data[key];
      if (value is num) return value;
      if (value is String) {
        final parsed = num.tryParse(value);
        if (parsed != null) return parsed;
      }
    }
    for (final key in const ['student', 'certificate', 'current']) {
      final nested = data[key];
      if (nested is Map) {
        final value = _duesAmount(Map<String, dynamic>.from(nested));
        if (value != null) return value;
      }
    }
    return null;
  }

  Future<void> _openParent(String parentId) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AdminParentDetailScreen(
          parentId: parentId,
          session: widget.session,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AdminStudentDetailProvider>.value(
      value: _provider,
      child: Consumer<AdminStudentDetailProvider>(
        builder: (context, provider, _) {
          final l10n = AppLocalizations.of(context)!;
          final policy = AdminAccessPolicy(widget.session);
          final student = provider.student;
          final canEdit =
              canManageStudents(policy, AdminAction.edit) &&
              !provider.isForbidden;
          final canViewParents = policy.canViewParents;

          Widget body;
          if ((student != null && student.id != widget.studentId.trim()) ||
              ((provider.isLoading || !provider.isInitialized) &&
                  student == null)) {
            body = Center(child: LoadingShimmer.list());
          } else if ((provider.hasError || provider.isForbidden) &&
              student == null) {
            body = ErrorState(
              message: localizeAdminError(
                context,
                provider.errorMessage ??
                    l10n.translate('admin_unexpected_error'),
              ),
              onRetry: () => _load(force: true),
            );
          } else if (student == null) {
            body = EmptyState(
              message: l10n.translate('admin_no_students'),
              icon: Icons.person_off_outlined,
            );
          } else {
            body = AppRefreshable(
              onRefresh: () => _load(force: true),
              child: _content(
                context,
                l10n,
                student,
                canEdit: canEdit,
                canViewParents: canViewParents,
              ),
            );
          }

          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: Column(
              children: [
                CustomAppBar(
                  title: l10n.translate('admin_student_profile'),
                  subtitle: student?.name.trim().isNotEmpty == true
                      ? student!.name.trim()
                      : null,
                  actions: [
                    if (student != null && canEdit)
                      IconAction(
                        icon: Icons.edit_outlined,
                        tooltip: l10n.translate('admin_edit_student'),
                        onTap: () => _edit(student),
                      ),
                  ],
                ),
                Expanded(child: body),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _content(
    BuildContext context,
    AppLocalizations l10n,
    AdminStudent student, {
    required bool canEdit,
    required bool canViewParents,
  }) {
    final name = student.name.trim().isEmpty
        ? l10n.translate('not_available')
        : student.name.trim();
    final classText = _valueOrNA(l10n, student.className);
    final rollText = _valueOrNA(l10n, student.rollNo);
    final sessionText = _valueOrNA(l10n, student.sessionName);
    final studentPhone = student.contactPhone?.trim() ?? '';
    final linkedPhone = _linkedParentId == student.parentId?.trim()
        ? (_linkedParent?.phone?.trim() ?? '')
        : '';
    final phone = studentPhone.isNotEmpty ? studentPhone : linkedPhone;
    final guardianName = (student.parentName?.trim().isNotEmpty ?? false)
        ? student.parentName
        : _linkedParent?.displayName;
    final policy = AdminAccessPolicy(widget.session);
    final canViewFees =
        policy.canViewFees &&
        policy.canSeeFinance &&
        canManageFees(policy, AdminAction.view);
    final statusLabel = student.isLeft
        ? l10n.translate('admin_left')
        : l10n.translate('admin_current');
    final canViewResults = canViewAdminResults(policy, AdminAction.view);
    final canMarkLeft = !student.isLeft && canMarkStudentLeft(policy);

    final actions = <Widget>[
      if (phone.isNotEmpty)
        _ProfileActionTile(
          key: const ValueKey('admin_student_call_guardian'),
          icon: Icons.call_outlined,
          label: l10n.translate('admin_call_guardian'),
          onTap: () => openAdminPhone(
            context,
            phone,
            l10n.translate('admin_call_unavailable'),
            l10n.translate('admin_call_failed'),
          ),
        ),
      if (canViewFees)
        _ProfileActionTile(
          key: const ValueKey('admin_student_fee_history'),
          icon: Icons.receipt_long_outlined,
          label: l10n.translate('admin_fee_history'),
          onTap: () => _openFeeHistory(student),
        ),
      if (canViewResults)
        _ProfileActionTile(
          key: const ValueKey('admin_student_results'),
          icon: Icons.leaderboard_outlined,
          label: l10n.translate('admin_results'),
          onTap: () => _openResults(student),
        ),
      if (policy.canViewStudentAttendance)
        _ProfileActionTile(
          key: const ValueKey('admin_student_attendance_records'),
          icon: Icons.fact_check_outlined,
          label: l10n.translate('admin_attendance_records_title'),
          onTap: () => _openAttendance(student),
        ),
      if (policy.canViewLeaves)
        _ProfileActionTile(
          key: const ValueKey('admin_student_leave_requests'),
          icon: Icons.event_busy_outlined,
          label: l10n.translate('admin_leave_requests'),
          onTap: () => _openLeaves(student),
        ),
      if (canViewStudentProgress(policy))
        _ProfileActionTile(
          key: const ValueKey('admin_student_progress'),
          icon: Icons.insights_outlined,
          label: l10n.translate('admin_student_progress'),
          onTap: () => _openProgress(student),
        ),
      if (canMarkLeft)
        _ProfileActionTile(
          key: const ValueKey('admin_student_left_action'),
          icon: Icons.logout_rounded,
          label: l10n.translate('admin_student_left'),
          destructive: true,
          onTap: () => _markLeft(student),
        ),
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 32.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.surfaceOf(context),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: AppColors.borderOf(context)),
            ),
            child: Row(
              children: [
                _StudentAvatar(student: student, name: name),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 19.sp,
                                fontWeight: FontWeight.w700,
                                height: 1.2,
                                color: AppColors.inkOf(context),
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          AppStatusChip(
                            label: statusLabel,
                            positive: !student.isLeft,
                          ),
                        ],
                      ),
                      SizedBox(height: 5.h),
                      Text(
                        '$classText · ${l10n.translate('roll')} $rollText',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          height: 1.25,
                          color: AppColors.mutedOf(context),
                        ),
                      ),
                      if (student.sessionName?.trim().isNotEmpty == true) ...[
                        SizedBox(height: 4.h),
                        Text(
                          '${l10n.translate('admin_session')} ${student.sessionName!.trim()}',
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
              ],
            ),
          ),
          if (canEdit) ...[
            SizedBox(height: 10.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 16.sp,
                  color: AppColors.mutedOf(context),
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    l10n.translate('admin_move_class_hint'),
                    style: TextStyle(
                      fontSize: 12.sp,
                      height: 1.3,
                      color: AppColors.mutedOf(context),
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (actions.isNotEmpty) ...[
            SizedBox(height: 18.h),
            AppSectionHeader(title: l10n.translate('admin_shortcuts')),
            _actionGrid(actions),
          ],
          SizedBox(height: 14.h),
          AppSectionHeader(title: l10n.translate('admin_admission_details')),
          AppGroupedCard(
            children: [
              _row(
                context,
                l10n,
                icon: Icons.badge_outlined,
                label: l10n.translate('admin_student_id'),
                value: _valueOrNA(l10n, student.displayId),
              ),
              _row(
                context,
                l10n,
                icon: Icons.class_outlined,
                label: l10n.translate('admin_class_batch'),
                value: classText,
              ),
              _row(
                context,
                l10n,
                icon: Icons.format_list_numbered_rounded,
                label: l10n.translate('roll'),
                value: rollText,
              ),
              _row(
                context,
                l10n,
                icon: Icons.event_note_outlined,
                label: l10n.translate('admin_session'),
                value: sessionText,
              ),
              _row(
                context,
                l10n,
                icon: Icons.wc_outlined,
                label: l10n.translate('admin_gender'),
                value: _gender(l10n, student.gender),
              ),
              _row(
                context,
                l10n,
                icon: Icons.cake_outlined,
                label: l10n.translate('admin_date_of_birth'),
                value: _dateOrNA(l10n, student.dateOfBirth),
              ),
              _row(
                context,
                l10n,
                icon: Icons.event_available_outlined,
                label: l10n.translate('admin_admission_date'),
                value: _dateOrNA(l10n, student.admissionDate),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          AppSectionHeader(title: l10n.translate('admin_guardian_contact')),
          AppGroupedCard(
            children: [
              _row(
                context,
                l10n,
                icon: Icons.family_restroom_outlined,
                label: l10n.translate('admin_guardian'),
                value: _valueOrNA(l10n, guardianName),
                onTap:
                    canViewParents &&
                        (student.parentId?.trim().isNotEmpty ?? false)
                    ? () => _openParent(student.parentId!.trim())
                    : null,
              ),
              _row(
                context,
                l10n,
                icon: Icons.phone_outlined,
                label: l10n.translate('admin_guardian_phone'),
                value: _valueOrNA(l10n, phone),
                onTap: phone.isEmpty
                    ? null
                    : () => openAdminPhone(
                        context,
                        phone,
                        l10n.translate('admin_call_unavailable'),
                        l10n.translate('admin_call_failed'),
                      ),
              ),
              _row(
                context,
                l10n,
                icon: Icons.home_outlined,
                label: l10n.translate('address'),
                value: _valueOrNA(l10n, student.address),
              ),
              _row(
                context,
                l10n,
                icon: Icons.mail_outline_rounded,
                label: l10n.translate('email'),
                value: _valueOrNA(l10n, student.email ?? student.parentEmail),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionGrid(List<Widget> tiles) {
    final rows = <Widget>[];
    for (var i = 0; i < tiles.length; i += 2) {
      final hasSecond = i + 1 < tiles.length;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: tiles[i]),
              SizedBox(width: 10.w),
              Expanded(
                child: hasSecond ? tiles[i + 1] : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
      if (i + 2 < tiles.length) rows.add(SizedBox(height: 10.h));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }

  Widget _row(
    BuildContext context,
    AppLocalizations l10n, {
    required IconData icon,
    required String label,
    required String value,
    VoidCallback? onTap,
  }) {
    return AppListRow(
      icon: icon,
      title: label,
      subtitle: value,
      onTap: onTap,
      trailing: onTap == null
          ? const SizedBox.shrink()
          : Icon(
              Icons.chevron_right_rounded,
              color: AppColors.mutedOf(context),
            ),
    );
  }

  static String _valueOrNA(AppLocalizations l10n, String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? l10n.translate('not_available') : trimmed;
  }

  static String _dateOrNA(AppLocalizations l10n, String? raw) {
    final formatted = adminDateDisplay(raw);
    return formatted.isEmpty ? l10n.translate('not_available') : formatted;
  }

  static String _gender(AppLocalizations l10n, String? raw) {
    final value = raw?.trim().toLowerCase() ?? '';
    if (value.isEmpty) return l10n.translate('not_available');
    if (value == 'male') return l10n.translate('admin_male');
    if (value == 'female') return l10n.translate('admin_female');
    if (value == 'other') return l10n.translate('admin_other_gender');
    return raw!.trim();
  }
}

class _ProfileBottomSheetFrame extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final List<Widget> children;

  const _ProfileBottomSheetFrame({
    required this.title,
    required this.icon,
    required this.children,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    final subtitleText = subtitle?.trim() ?? '';
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h + viewInsets),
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
                    width: 36.w,
                    height: 36.w,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(icon, size: 18.sp, color: AppColors.primary),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.inkOf(context),
                          ),
                        ),
                        if (subtitleText.isNotEmpty)
                          Text(
                            subtitleText,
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
              SizedBox(height: 14.h),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _StudentAvatar extends StatelessWidget {
  final AdminStudent student;
  final String name;

  const _StudentAvatar({required this.student, required this.name});

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    final fallback = Container(
      width: 64.w,
      height: 64.w,
      alignment: Alignment.center,
      color: AppColors.lightSage,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: 24.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
    final url = ImageUrlHelper.resolveAvatarUrl(student.avatarUrl);
    return ClipOval(
      child: SizedBox(
        width: 64.w,
        height: 64.w,
        child: url.isEmpty
            ? fallback
            : Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => fallback,
              ),
      ),
    );
  }
}

class _ProfileActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;

  const _ProfileActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = destructive ? AppColors.error : AppColors.primary;
    final iconBg = destructive
        ? AppColors.error.withValues(alpha: isDark ? 0.18 : 0.10)
        : (isDark ? AppColors.borderDark : AppColors.lightSage);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: destructive
                  ? AppColors.error.withValues(alpha: 0.22)
                  : AppColors.borderOf(context),
            ),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: 64.h),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 11.h),
              child: Row(
                children: [
                  Container(
                    width: 36.w,
                    height: 36.w,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(11.r),
                    ),
                    child: Icon(icon, size: 18.sp, color: accent),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                        color: destructive
                            ? AppColors.error
                            : AppColors.inkOf(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StudentLeftResult {
  final DateTime date;
  final bool acceptDues;

  const _StudentLeftResult({required this.date, required this.acceptDues});
}

class _StudentLeftSheet extends StatefulWidget {
  final String studentName;
  final DateTime? initialDate;
  final bool hasDues;
  final num? duesAmount;

  const _StudentLeftSheet({
    required this.studentName,
    this.initialDate,
    required this.hasDues,
    this.duesAmount,
  });

  @override
  State<_StudentLeftSheet> createState() => _StudentLeftSheetState();
}

class _StudentLeftSheetState extends State<_StudentLeftSheet> {
  late DateTime _date;
  bool _acceptDues = false;

  @override
  void initState() {
    super.initState();
    _date = widget.initialDate ?? DateTime.now();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(_date.year - 5),
      lastDate: DateTime(_date.year + 2),
    );
    if (picked != null) setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canSubmit = !widget.hasDues || _acceptDues;
    return _ProfileBottomSheetFrame(
      title: l10n.translate('admin_student_left'),
      subtitle: widget.studentName.trim().isEmpty
          ? null
          : widget.studentName.trim(),
      icon: Icons.logout_rounded,
      children: [
        Text(
          l10n.translate('admin_student_left_leaving_date'),
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.inkOf(context),
          ),
        ),
        SizedBox(height: 8.h),
        InkWell(
          onTap: _pickDate,
          borderRadius: BorderRadius.circular(14.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: AppColors.pageOf(context),
              borderRadius: BorderRadius.circular(14.r),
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
                    adminDateDisplay(adminIsoDate(_date)),
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.inkOf(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (widget.hasDues) ...[
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColors.warningContainerOf(context),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              widget.duesAmount != null && widget.duesAmount! > 0
                  ? '${l10n.translate('admin_student_left_dues_warning')} (${adminMoney(widget.duesAmount!)})'
                  : l10n.translate('admin_student_left_dues_warning'),
              style: TextStyle(
                fontSize: 12.sp,
                height: 1.3,
                color: AppColors.onWarningContainerOf(context),
              ),
            ),
          ),
          SizedBox(height: 4.h),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              l10n.translate('admin_student_left_accept_dues'),
              style: TextStyle(
                fontSize: 13.sp,
                color: AppColors.inkOf(context),
              ),
            ),
            value: _acceptDues,
            onChanged: (value) => setState(() => _acceptDues = value),
          ),
        ],
        SizedBox(height: 18.h),
        SizedBox(
          height: 52.h,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              disabledBackgroundColor: AppColors.borderOf(context),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            onPressed: canSubmit
                ? () => Navigator.of(context).pop(
                    _StudentLeftResult(date: _date, acceptDues: _acceptDues),
                  )
                : null,
            child: Text(
              l10n.translate('confirm'),
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}
