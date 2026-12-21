import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../data/services/admin_students_service.dart';
import '../../models/admin_admission.dart';
import '../../models/admin_session.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_module_access.dart';
import '../widgets/admin_form_widgets.dart';
import '../../utils/admin_v1_flags.dart';
import 'admin_admission_form_screen.dart';

/// Admission receipt built from `GET /v1/admin/admissions/{admission}`.
class AdminAdmissionReceiptScreen extends StatefulWidget {
  final String admissionId;
  final AdminSession session;
  final AdminStudentsService service;

  const AdminAdmissionReceiptScreen({
    super.key,
    required this.admissionId,
    required this.session,
    required this.service,
  });

  @override
  State<AdminAdmissionReceiptScreen> createState() =>
      _AdminAdmissionReceiptScreenState();
}

class _AdminAdmissionReceiptScreenState
    extends State<AdminAdmissionReceiptScreen> {
  AdminAdmission? _admission;
  bool _loading = true;
  bool _changed = false;
  String? _error;
  late String _admissionId;

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);
  bool get _canEdit =>
      AdminV1Flags.admissionEdit &&
      canManageStudents(_policy, AdminAction.edit);
  bool get _showAmounts => _policy.canSeeFinance;

  @override
  void initState() {
    super.initState();
    _admissionId = widget.admissionId;
    _load();
  }

  Future<AdminAdmission> _loadAdmission() async {
    try {
      return await widget.service.getAdmission(_admissionId);
    } on ApiException catch (error) {
      if (error.statusCode != 404) rethrow;
      var page = 1;
      var hasMore = true;
      while (hasMore && page <= 50) {
        final admissions = await widget.service.getAdmissions(page: page);
        for (final admission in admissions.items) {
          if (admission.id == _admissionId ||
              admission.studentId == _admissionId) {
            _admissionId = admission.id;
            return widget.service.getAdmission(admission.id);
          }
        }
        hasMore = admissions.hasMore;
        page++;
      }
      rethrow;
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final admission = await _loadAdmission();
      if (!mounted) return;
      setState(() {
        _admission = admission;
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

  Future<void> _edit() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminAdmissionFormScreen(
          session: widget.session,
          admissionId: _admissionId,
          service: widget.service,
        ),
      ),
    );
    if (changed == true && mounted) {
      _changed = true;
      await _load();
    }
  }

  String _text(AppLocalizations l10n, AdminAdmission admission) {
    final lines = <String>[
      l10n.translate('admin_admission_receipt'),
      if (widget.session.school.name.trim().isNotEmpty)
        widget.session.school.name.trim(),
      '${l10n.translate('admin_admission')}: ${admission.id}',
      '${l10n.translate('students')}: ${admission.studentName?.trim().isNotEmpty == true ? admission.studentName!.trim() : (admission.studentId ?? l10n.translate('not_available'))}',
      if ((admission.className ?? '').trim().isNotEmpty)
        '${l10n.translate('admin_class_batch')}: ${admission.className!.trim()}',
      if ((admission.rollNo ?? '').trim().isNotEmpty)
        '${l10n.translate('roll')}: ${admission.rollNo!.trim()}',
      if (adminDateDisplay(admission.admissionDate).isNotEmpty)
        '${l10n.translate('admin_admission_date')}: ${adminDateDisplay(admission.admissionDate)}',
    ];
    if (_showAmounts) {
      for (final item in admission.feeItems) {
        final name = item.feeTypeName?.trim().isNotEmpty == true
            ? item.feeTypeName!.trim()
            : (item.feeTypeId ?? l10n.translate('admin_fee_type'));
        lines.add('$name: ${adminMoney(item.amount)}');
      }
      lines.add(
        '${l10n.translate('admin_total_fees')}: ${adminMoney(admission.totalAmount)}',
      );
    }
    if ((admission.notes ?? '').trim().isNotEmpty) {
      lines.add('${l10n.translate('admin_notes')}: ${admission.notes!.trim()}');
    }
    return lines.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final admission = _admission;
    Widget body;
    if (_loading && admission == null) {
      body = Padding(
        padding: EdgeInsets.all(16.w),
        child: LoadingShimmer.list(itemCount: 5, itemHeight: 56),
      );
    } else if (admission == null) {
      body = ErrorState(
        message: localizeAdminError(
          context,
          _error ?? l10n.translate('admin_unexpected_error'),
        ),
        onRetry: _load,
      );
    } else {
      final text = _text(l10n, admission);
      body = ListView(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
        children: [
          AdminFormCard(
            children: [
              Text(
                widget.session.school.name.trim().isEmpty
                    ? l10n.translate('admin_admission_receipt')
                    : widget.session.school.name.trim(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.inkOf(context),
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                l10n.translate('admin_admission_receipt'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: AppColors.mutedOf(context),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          AppGroupedCard(
            children: [
              _row(l10n.translate('admin_admission'), admission.id),
              _row(
                l10n.translate('students'),
                admission.studentName?.trim().isNotEmpty == true
                    ? admission.studentName!.trim()
                    : (admission.studentId ?? l10n.translate('not_available')),
              ),
              if ((admission.className ?? '').trim().isNotEmpty)
                _row(
                  l10n.translate('admin_class_batch'),
                  admission.className!.trim(),
                ),
              if ((admission.rollNo ?? '').trim().isNotEmpty)
                _row(l10n.translate('roll'), admission.rollNo!.trim()),
              if (adminDateDisplay(admission.admissionDate).isNotEmpty)
                _row(
                  l10n.translate('admin_admission_date'),
                  adminDateDisplay(admission.admissionDate),
                ),
              if (_showAmounts)
                for (final item in admission.feeItems)
                  _row(
                    item.feeTypeName?.trim().isNotEmpty == true
                        ? item.feeTypeName!.trim()
                        : l10n.translate('admin_fee_type'),
                    adminMoney(item.amount),
                  ),
              if (_showAmounts)
                _row(
                  l10n.translate('admin_total_fees'),
                  adminMoney(admission.totalAmount),
                ),
              if ((admission.notes ?? '').trim().isNotEmpty)
                _row(l10n.translate('admin_notes'), admission.notes!.trim()),
            ],
          ),
          SizedBox(height: 16.h),
          CustomButton(
            text: l10n.translate('admin_copy_receipt'),
            icon: Icons.copy_rounded,
            isOutlined: true,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: text));
              if (context.mounted) {
                showAdminSnack(context, l10n.translate('admin_receipt_copied'));
              }
            },
          ),
          SizedBox(height: 8.h),
          CustomButton(
            text: l10n.translate('admin_share_receipt'),
            icon: Icons.share_outlined,
            onPressed: () => shareAdminText(
              context,
              text,
              copiedMessage: l10n.translate('admin_receipt_copied'),
            ),
          ),
          if (_canEdit) ...[
            SizedBox(height: 8.h),
            CustomButton(
              text: l10n.translate('admin_edit_admission'),
              icon: Icons.edit_outlined,
              isOutlined: true,
              onPressed: _edit,
            ),
          ],
        ],
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        Navigator.of(context).pop(_changed);
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Column(
          children: [
            CustomAppBar(title: l10n.translate('admin_admission_receipt')),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return AppListRow(
      icon: Icons.receipt_long_outlined,
      title: label,
      subtitle: value,
      trailing: const SizedBox.shrink(),
    );
  }
}
