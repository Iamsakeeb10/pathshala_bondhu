import '../../../../shared/widgets/loading_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../data/services/admin_fees_service.dart';
import '../../models/admin_fees.dart';
import '../../models/admin_session.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_module_access.dart';
import '../widgets/admin_fee_widgets.dart';
import '../widgets/admin_form_widgets.dart';
import 'admin_fee_collect_screen.dart';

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

class AdminMonthlyFeeReceiptScreen extends StatefulWidget {
  final AdminSession session;
  final String feeId;
  final AdminMonthlyFee? initialFee;
  final AdminFeesService? service;

  const AdminMonthlyFeeReceiptScreen({
    super.key,
    required this.session,
    required this.feeId,
    this.initialFee,
    this.service,
  });

  @override
  State<AdminMonthlyFeeReceiptScreen> createState() =>
      _AdminMonthlyFeeReceiptScreenState();
}

class _AdminMonthlyFeeReceiptScreenState
    extends State<AdminMonthlyFeeReceiptScreen> {
  late final AdminFeesService _service;
  AdminMonthlyFee? _fee;
  bool _isLoading = false;
  bool _changed = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminFeesService();
    _fee = widget.initialFee;
    _isLoading = _fee == null;
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _isLoading = _fee == null;
      _errorMessage = null;
    });
    try {
      final fee = await _service.getMonthlyFee(widget.feeId);
      if (!mounted) return;
      setState(() {
        _fee = fee;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        if (_fee == null) {
          _errorMessage = error.toString();
        }
      });
    }
  }

  Future<void> _copyReceipt(AppLocalizations l10n) async {
    final fee = _fee;
    if (fee == null) return;
    final text = monthlyFeeShareText(
      l10n,
      fee,
      widget.session.school.name,
      showAmounts: widget.session.canSeeFinance,
    );
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      showAdminSnack(context, l10n.translate('admin_fee_receipt_copied'));
    }
  }

  Future<void> _shareReceipt(AppLocalizations l10n) async {
    final fee = _fee;
    if (fee == null) return;
    await shareAdminText(
      context,
      monthlyFeeShareText(
        l10n,
        fee,
        widget.session.school.name,
        showAmounts: widget.session.canSeeFinance,
      ),
      copiedMessage: l10n.translate('admin_fee_receipt_copied'),
    );
  }

  Future<void> _edit() async {
    final fee = _fee;
    if (fee == null) return;
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminFeeCollectScreen(
          session: widget.session,
          feeId: fee.id,
          initialFee: fee,
          service: _service,
        ),
      ),
    );
    if (changed == true && mounted) {
      _changed = true;
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fee = _fee;
    final policy = AdminAccessPolicy(widget.session);
    final canEdit = canManageFees(policy, AdminAction.edit);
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
                title: l10n.translate('admin_monthly_fee_receipt'),
                onBackPressed: () => Navigator.of(context).pop(_changed),
                actions: [
                  if (fee != null)
                    AppBarCircleButton(
                      icon: Icons.ios_share_rounded,
                      tooltip: l10n.translate('admin_share_receipt'),
                      onTap: () => _shareReceipt(l10n),
                    ),
                ],
              ),
              Expanded(
                child: _isLoading && fee == null
                    ? Center(child: LoadingShimmer.list())
                    : fee == null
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
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      fee.studentName ?? '—',
                                      style: TextStyle(
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.inkOf(context),
                                      ),
                                    ),
                                  ),
                                  AdminFeeStatusBadge(status: fee.status),
                                ],
                              ),
                              SizedBox(height: 8.h),
                              AdminFeeInfoRow(
                                label: l10n.translate('admin_class_batch'),
                                value: fee.className ?? '—',
                              ),
                              AdminFeeInfoRow(
                                label: l10n.translate('admin_month'),
                                value:
                                    '${adminMonthLabel(l10n, fee.month)} ${fee.paymentYear ?? ''}'
                                        .trim(),
                              ),
                              AdminFeeInfoRow(
                                label: l10n.translate('admin_amount'),
                                value: _visibleMoney(context, fee.amount),
                              ),
                              AdminFeeInfoRow(
                                label: l10n.translate('admin_discount'),
                                value: _visibleMoney(context, fee.discount),
                              ),
                              Divider(color: AppColors.borderOf(context)),
                              AdminFeeInfoRow(
                                label: l10n.translate('admin_payable'),
                                value: _visibleMoney(context, fee.payable),
                              ),
                              if ((fee.paidDate ?? '').trim().isNotEmpty)
                                AdminFeeInfoRow(
                                  label: l10n.translate('admin_paid_date'),
                                  value: adminDateDisplay(fee.paidDate),
                                ),
                              if ((fee.notes ?? '').trim().isNotEmpty)
                                AdminFeeInfoRow(
                                  label: l10n.translate('admin_notes'),
                                  value: fee.notes!,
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
                          if (canEdit) ...[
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
