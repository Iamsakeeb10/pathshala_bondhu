import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../data/services/admin_fees_service.dart';
import '../../models/admin_fees.dart';
import '../../models/admin_session.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_module_access.dart';
import '../widgets/admin_fee_widgets.dart';
import '../widgets/admin_form_widgets.dart';
import 'admin_other_fee_form_screen.dart';
import '../../utils/admin_v1_flags.dart';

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

class AdminOtherFeeReceiptScreen extends StatefulWidget {
  final AdminSession session;
  final String financeId;
  final AdminOtherFeeReceipt? initialReceipt;
  final AdminFeesService? service;

  const AdminOtherFeeReceiptScreen({
    super.key,
    required this.session,
    required this.financeId,
    this.initialReceipt,
    this.service,
  });

  @override
  State<AdminOtherFeeReceiptScreen> createState() =>
      _AdminOtherFeeReceiptScreenState();
}

class _AdminOtherFeeReceiptScreenState
    extends State<AdminOtherFeeReceiptScreen> {
  late final AdminFeesService _service;
  AdminOtherFeeReceipt? _receipt;
  bool _isLoading = false;
  bool _changed = false;
  String? _errorMessage;
  late String _financeId;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminFeesService();
    _receipt = widget.initialReceipt;
    _isLoading = _receipt == null;
    _financeId = widget.financeId;
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _isLoading = _receipt == null;
      _errorMessage = null;
    });
    try {
      final fallback = widget.initialReceipt ?? _receipt;
      AdminOtherFeeReceipt receipt;
      try {
        receipt = await _service.getFinance(_financeId);
      } catch (_) {
        final replacement = await _findCurrentReceipt();
        if (replacement == null) rethrow;
        receipt = replacement;
      }
      final grouped = (await _groupReceipt(
        receipt.mergeFallback(fallback),
      )).mergeFallback(fallback);
      if (!mounted) return;
      setState(() {
        _receipt = grouped;
        _financeId = grouped.id;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        if (_receipt == null) {
          _errorMessage = error.toString();
        }
      });
    }
  }

  String _dateKey(String? value) {
    final text = (value ?? '').trim();
    final parsed = DateTime.tryParse(text);
    if (parsed == null) return text;
    return adminIsoDate(parsed);
  }

  Future<List<AdminOtherFeeReceipt>> _loadFinanceRecords() async {
    final records = <AdminOtherFeeReceipt>[];
    var page = 1;
    var hasMore = true;
    while (hasMore && page <= 50) {
      final result = await _service.getFinances(page: page);
      records.addAll(result.items);
      hasMore = result.hasMore;
      page++;
    }
    return records;
  }

  Future<AdminOtherFeeReceipt> _groupReceipt(
    AdminOtherFeeReceipt receipt,
  ) async {
    final records = <AdminOtherFeeReceipt>[receipt];
    try {
      for (final record in await _loadFinanceRecords()) {
        if (record.groupKey == receipt.groupKey &&
            !records.any((item) => item.id == record.id)) {
          records.add(record);
        }
      }
    } catch (_) {}
    final grouped = AdminOtherFeeReceipt.groupByStudentAndDate(records);
    return grouped.isEmpty ? receipt : grouped.first;
  }

  Future<AdminOtherFeeReceipt?> _findCurrentReceipt() async {
    final previous = _receipt ?? widget.initialReceipt;
    if (previous == null) return null;
    try {
      final records = await _loadFinanceRecords();
      final matches = records.where((record) {
        return record.studentId == previous.studentId &&
            _dateKey(record.date) == _dateKey(previous.date);
      }).toList();
      if (matches.isEmpty) return null;
      return AdminOtherFeeReceipt.groupByStudentAndDate(matches).first;
    } catch (_) {
      return null;
    }
  }

  Future<void> _copyReceipt(AppLocalizations l10n) async {
    final receipt = _receipt;
    if (receipt == null) return;
    final text = otherFeeShareText(
      l10n,
      receipt,
      widget.session.school.name,
      showAmounts: widget.session.canSeeFinance,
    );
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      showAdminSnack(context, l10n.translate('admin_fee_receipt_copied'));
    }
  }

  Future<void> _shareReceipt(AppLocalizations l10n) async {
    final receipt = _receipt;
    if (receipt == null) return;
    await shareAdminText(
      context,
      otherFeeShareText(
        l10n,
        receipt,
        widget.session.school.name,
        showAmounts: widget.session.canSeeFinance,
      ),
      copiedMessage: l10n.translate('admin_fee_receipt_copied'),
    );
  }

  Future<void> _edit() async {
    final receipt = _receipt;
    if (receipt == null) return;
    final changed = await Navigator.of(context).push<dynamic>(
      MaterialPageRoute(
        builder: (_) => AdminOtherFeeFormScreen(
          session: widget.session,
          financeId: receipt.id,
          initialReceipt: receipt,
          service: _service,
        ),
      ),
    );
    if (changed != null && mounted) {
      _changed = true;
      if (changed is String && changed.isNotEmpty) _financeId = changed;
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final receipt = _receipt;
    final policy = AdminAccessPolicy(widget.session);
    final canEdit =
        policy.canSeeFinance &&
        policy.canViewIncomeExpense &&
        canManageFinances(policy, AdminAction.edit);
    return _FinanceVisibility(
      visible: widget.session.canSeeFinance,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) Navigator.of(context).pop(_changed);
        },
        child: Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: Column(
            children: [
              CustomAppBar(
                title: l10n.translate('admin_fee_receipt'),
                onBackPressed: () => Navigator.of(context).pop(_changed),
                actions: [
                  if (receipt != null)
                    AppBarCircleButton(
                      icon: Icons.ios_share_rounded,
                      tooltip: l10n.translate('admin_share_receipt'),
                      onTap: () => _shareReceipt(l10n),
                    ),
                ],
              ),
              Expanded(
                child: _isLoading && receipt == null
                    ? Padding(
                        padding: EdgeInsets.all(16.w),
                        child: LoadingShimmer.list(),
                      )
                    : receipt == null
                    ? ErrorState(
                        message: localizeAdminError(
                          context,
                          _errorMessage ??
                              l10n.translate('admin_unexpected_error'),
                        ),
                        onRetry: _load,
                      )
                    : ListView(
                        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                        children: [
                          AdminFormCard(
                            children: [
                              Text(
                                receipt.studentName ?? '—',
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.inkOf(context),
                                ),
                              ),
                              SizedBox(height: 8.h),
                              AdminFeeInfoRow(
                                label: l10n.translate('admin_class_batch'),
                                value: receipt.className ?? '—',
                              ),
                              AdminFeeInfoRow(
                                label: l10n.translate('admin_date'),
                                value: adminDateDisplay(receipt.date),
                              ),
                              Divider(color: AppColors.borderOf(context)),
                              if (receipt.feeLines.isEmpty)
                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8.h),
                                  child: Text(
                                    l10n.translate('admin_no_fee_items'),
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: AppColors.mutedOf(context),
                                    ),
                                  ),
                                )
                              else
                                for (final line in receipt.feeLines)
                                  AdminFeeInfoRow(
                                    label: line.feeTypeName ?? '—',
                                    value: _visibleMoney(context, line.amount),
                                  ),
                              Divider(color: AppColors.borderOf(context)),
                              AdminFeeInfoRow(
                                label: l10n.translate('admin_total'),
                                value: _visibleMoney(
                                  context,
                                  receipt.totalAmount,
                                ),
                              ),
                              if ((receipt.notes ?? '').trim().isNotEmpty)
                                AdminFeeInfoRow(
                                  label: l10n.translate('admin_notes'),
                                  value: receipt.notes!,
                                ),
                            ],
                          ),
                          SizedBox(height: 20.h),
                          CustomButton(
                            text: l10n.translate('admin_copy_fee_receipt'),
                            icon: Icons.copy_rounded,
                            isOutlined: true,
                            onPressed: () => _copyReceipt(l10n),
                          ),
                          SizedBox(height: 12.h),
                          CustomButton(
                            text: l10n.translate('admin_share_receipt'),
                            icon: Icons.sms_outlined,
                            isOutlined: true,
                            onPressed: () => _shareReceipt(l10n),
                          ),
                          if (AdminV1Flags.otherFeeReceiptEdit && canEdit) ...[
                            SizedBox(height: 12.h),
                            CustomButton(
                              text: l10n.translate('edit'),
                              icon: Icons.edit_outlined,
                              onPressed: _edit,
                            ),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
