import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/animated_dialog.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../data/services/admin_leave_service.dart';
import '../../models/admin_daily_work.dart';
import '../widgets/admin_daily_widgets.dart';
import '../widgets/admin_form_widgets.dart';

class AdminLeaveDetailScreen extends StatefulWidget {
  final AdminLeave leave;
  final AdminLeaveService service;
  final bool canDecide;

  const AdminLeaveDetailScreen({
    super.key,
    required this.leave,
    required this.service,
    required this.canDecide,
  });

  @override
  State<AdminLeaveDetailScreen> createState() => _AdminLeaveDetailScreenState();
}

class _AdminLeaveDetailScreenState extends State<AdminLeaveDetailScreen> {
  late AdminLeave _leave;
  bool _busy = false;
  String? _error;
  bool _uncertain = false;
  bool _changed = false;
  Map<String, List<String>> _fieldErrors = const {};

  @override
  void initState() {
    super.initState();
    _leave = widget.leave;
  }

  Future<String?> _askNote({
    required String title,
    required String message,
    required String confirm,
    bool destructive = false,
  }) async {
    var note = '';
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await AnimatedDialog.show<bool>(
      context: context,
      title: title,
      message: message,
      confirmText: confirm,
      cancelText: l10n.translate('cancel'),
      isDestructive: destructive,
      icon: destructive
          ? Icons.event_busy_outlined
          : Icons.event_available_outlined,
      customContent: _DecisionNoteField(
        message: message,
        label: l10n.translate('admin_decision_note'),
        onChanged: (value) => note = value,
      ),
    );
    final value = note.trim();
    if (confirmed != true) return null;
    return value;
  }

  Future<void> _decide(String action) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    String title;
    String message;
    String confirm;
    var destructive = false;
    switch (action) {
      case 'approve':
        title = l10n.translate('admin_approve_leave_title');
        message = l10n.translate('admin_approve_leave_message');
        confirm = l10n.translate('admin_approve');
      case 'reject':
        title = l10n.translate('admin_reject_leave_title');
        message = l10n.translate('admin_reject_leave_message');
        confirm = l10n.translate('admin_reject');
        destructive = true;
      default:
        title = l10n.translate('admin_cancel_leave_title');
        message = l10n.translate('admin_cancel_leave_message');
        confirm = l10n.translate('admin_cancel_leave');
        destructive = true;
    }
    final note = await _askNote(
      title: title,
      message: message,
      confirm: confirm,
      destructive: destructive,
    );
    if (note == null || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
      _uncertain = false;
      _fieldErrors = const {};
    });
    try {
      final result = await widget.service.decide(
        _leave.id,
        action: action,
        note: note,
      );
      if (!mounted) return;
      final status = switch (action) {
        'approve' => 'approved',
        'reject' => 'rejected',
        _ => 'cancelled',
      };
      setState(() {
        _busy = false;
        _changed = true;
        _leave = AdminLeave(
          id: _leave.id,
          personName: _leave.personName,
          who: _leave.who,
          personId: _leave.personId,
          typeName: _leave.typeName,
          startDate: _leave.startDate,
          endDate: _leave.endDate,
          reason: _leave.reason,
          status: status,
          note: note.isEmpty ? _leave.note : note,
          className: _leave.className,
          raw: _leave.raw,
        );
      });
      showAdminSnack(
        context,
        result.message ?? l10n.translate('admin_leave_decision_saved'),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _fieldErrors = error.fieldErrors;
        _uncertain = error.isNetwork || error.isTimeout;
        if (_uncertain) {
          _error = l10n.translate('admin_leave_write_unconfirmed');
        } else if (error.kind == ApiErrorKind.notFound) {
          _error = l10n.translate('admin_record_unavailable');
        } else if (error.statusCode == 409) {
          _error = error.message;
        } else {
          _error = error.message;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = AdminApiHelperFallback.unexpected.message;
      });
    }
  }

  static String _initial(String name) {
    final trimmed = name.trim();
    return trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final leave = _leave;
    String whoLabel;
    if (leave.who == 'teacher') {
      whoLabel = l10n.translate('admin_teacher');
    } else if (leave.who == 'student') {
      whoLabel = l10n.translate('admin_student');
    } else {
      whoLabel = l10n.translate('not_available');
    }
    final dates = [
      if ((leave.startDate ?? '').isNotEmpty) adminDateDisplay(leave.startDate),
      if ((leave.endDate ?? '').isNotEmpty) adminDateDisplay(leave.endDate),
    ].join(' – ');

    Widget row(IconData icon, String label, String? value) {
      final text = (value ?? '').trim();
      return AppListRow(
        icon: icon,
        title: label,
        subtitle: text.isEmpty ? l10n.translate('not_available') : text,
        trailing: const SizedBox.shrink(),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Column(
          children: [
            CustomAppBar(
              title: l10n.translate('admin_leave_details'),
              subtitle: leave.personName,
              onBackPressed: () => Navigator.of(context).pop(_changed),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                children: [
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceOf(context),
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: AppColors.borderOf(context)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 56.w,
                          height: 56.w,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: AppColors.lightSage,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            _initial(
                              leave.personName.isEmpty
                                  ? l10n.translate('not_available')
                                  : leave.personName,
                            ),
                            style: TextStyle(
                              fontSize: 22.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        SizedBox(width: 14.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                leave.personName.isEmpty
                                    ? l10n.translate('not_available')
                                    : leave.personName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 19.sp,
                                  fontWeight: FontWeight.w700,
                                  height: 1.2,
                                  color: AppColors.inkOf(context),
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                [
                                  whoLabel,
                                  if ((leave.className ?? '').trim().isNotEmpty)
                                    leave.className!.trim(),
                                ].join(' · '),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  height: 1.25,
                                  color: AppColors.mutedOf(context),
                                ),
                              ),
                              SizedBox(height: 8.h),
                              AdminStatusLabel(status: leave.status),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 14.h),
                  AppSectionHeader(
                    title: l10n.translate('admin_leave_details'),
                  ),
                  AppGroupedCard(
                    children: [
                      row(
                        Icons.person_outline,
                        l10n.translate('admin_leave_for'),
                        whoLabel,
                      ),
                      row(
                        Icons.category_outlined,
                        l10n.translate('admin_leave_type'),
                        leave.typeName,
                      ),
                      row(
                        Icons.date_range_outlined,
                        l10n.translate('admin_leave_dates'),
                        dates,
                      ),
                      if ((leave.className ?? '').isNotEmpty)
                        row(
                          Icons.class_outlined,
                          l10n.translate('admin_class_batch'),
                          leave.className,
                        ),
                      row(
                        Icons.notes_outlined,
                        l10n.translate('admin_reason'),
                        leave.reason,
                      ),
                      if ((leave.note ?? '').isNotEmpty)
                        row(
                          Icons.comment_outlined,
                          l10n.translate('admin_decision_note'),
                          leave.note,
                        ),
                    ],
                  ),
                  if (_error != null) ...[
                    SizedBox(height: 12.h),
                    AdminInlineBanner(
                      message: _uncertain
                          ? _error!
                          : localizeAdminError(context, _error),
                      icon: Icons.error_outline,
                    ),
                  ],
                  AdminFieldError(
                    adminFirstFieldError(_fieldErrors, const [
                      'action',
                      'note',
                    ]),
                  ),
                ],
              ),
            ),
            if (widget.canDecide && (leave.isPending || leave.isApproved))
              Container(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
                decoration: BoxDecoration(
                  color: AppColors.surfaceOf(context),
                  border: Border(
                    top: BorderSide(color: AppColors.borderOf(context)),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: leave.isPending
                      ? Row(
                          children: [
                            Expanded(
                              child: CustomButton(
                                text: l10n.translate('admin_approve'),
                                icon: Icons.check_rounded,
                                isLoading: _busy,
                                onPressed: () => _decide('approve'),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: CustomButton(
                                text: l10n.translate('admin_reject'),
                                icon: Icons.close_rounded,
                                isOutlined: true,
                                backgroundColor: AppColors.error,
                                textColor: AppColors.error,
                                onPressed: _busy
                                    ? () {}
                                    : () => _decide('reject'),
                              ),
                            ),
                          ],
                        )
                      : CustomButton(
                          text: l10n.translate('admin_cancel_leave'),
                          isOutlined: true,
                          isLoading: _busy,
                          backgroundColor: AppColors.error,
                          textColor: AppColors.error,
                          onPressed: () => _decide('cancel'),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Optional decision note that owns its text controller for the dialog lifetime.
class _DecisionNoteField extends StatefulWidget {
  final String message;
  final String label;
  final ValueChanged<String> onChanged;

  const _DecisionNoteField({
    required this.message,
    required this.label,
    required this.onChanged,
  });

  @override
  State<_DecisionNoteField> createState() => _DecisionNoteFieldState();
}

class _DecisionNoteFieldState extends State<_DecisionNoteField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.message,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15.sp,
            color: AppColors.mutedOf(context),
            height: 1.5,
          ),
        ),
        SizedBox(height: 12.h),
        TextField(
          controller: _controller,
          maxLength: 500,
          maxLines: 3,
          onChanged: widget.onChanged,
          decoration: InputDecoration(labelText: widget.label),
        ),
      ],
    );
  }
}
