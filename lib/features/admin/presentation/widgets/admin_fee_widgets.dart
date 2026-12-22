import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../models/admin_fees.dart';
import 'admin_form_widgets.dart';

const List<String> kAdminFeeMonths = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String adminMonthLabel(AppLocalizations l10n, String? month) {
  final value = (month ?? '').trim();
  if (value.isEmpty) return '';
  final key = 'admin_month_${value.toLowerCase()}';
  final translated = l10n.translate(key);
  return translated == key ? value : translated;
}

String adminMonthFromDate(DateTime date) => kAdminFeeMonths[date.month - 1];

String adminFeeStatusLabel(AppLocalizations l10n, String? status) {
  switch ((status ?? '').trim().toLowerCase()) {
    case 'paid':
      return l10n.translate('admin_paid');
    case 'cancelled':
      return l10n.translate('admin_cancelled');
    case 'unpaid':
    case 'unbilled':
    case 'due':
      return l10n.translate('unpaid');
    case 'active':
      return l10n.translate('admin_active');
    case 'inactive':
      return l10n.translate('admin_inactive');
    case 'pending':
    default:
      return l10n.translate('admin_pending');
  }
}

class AdminFeeStatusBadge extends StatelessWidget {
  final String status;

  const AdminFeeStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final normalized = status.trim().toLowerCase();
    final Color color;
    switch (normalized) {
      case 'paid':
      case 'active':
        color = AppColors.success;
        break;
      case 'cancelled':
      case 'inactive':
      case 'unpaid':
      case 'unbilled':
      case 'due':
        color = AppColors.error;
        break;
      default:
        color = AppColors.warning;
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999.r),
      ),
      child: Text(
        adminFeeStatusLabel(l10n, status),
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

String monthlyFeeShareText(
  AppLocalizations l10n,
  AdminMonthlyFee fee,
  String schoolName, {
  bool showAmounts = true,
}) {
  final lines = <String>[
    schoolName.trim(),
    l10n.translate('admin_monthly_fee_receipt'),
    '${l10n.translate('admin_student')}: ${fee.studentName ?? ''}',
    if ((fee.className ?? '').isNotEmpty)
      '${l10n.translate('admin_class_batch')}: ${fee.className}',
    '${l10n.translate('admin_month')}: ${adminMonthLabel(l10n, fee.month)} ${fee.paymentYear ?? ''}',
    if (showAmounts)
      '${l10n.translate('admin_amount')}: ${adminMoney(fee.amount)}',
    if (showAmounts && fee.discount > 0)
      '${l10n.translate('admin_discount')}: ${adminMoney(fee.discount)}',
    if (showAmounts)
      '${l10n.translate('admin_payable')}: ${adminMoney(fee.payable)}',
    '${l10n.translate('admin_status')}: ${adminFeeStatusLabel(l10n, fee.status)}',
    if ((fee.paidDate ?? '').trim().isNotEmpty)
      '${l10n.translate('admin_paid_date')}: ${adminDateDisplay(fee.paidDate)}',
    if ((fee.notes ?? '').trim().isNotEmpty)
      '${l10n.translate('admin_notes')}: ${fee.notes}',
  ];
  return lines.where((line) => line.trim().isNotEmpty).join('\n');
}

String otherFeeShareText(
  AppLocalizations l10n,
  AdminOtherFeeReceipt receipt,
  String schoolName, {
  bool showAmounts = true,
}) {
  final lines = <String>[
    schoolName.trim(),
    l10n.translate('admin_fee_receipt'),
    '${l10n.translate('admin_student')}: ${receipt.studentName ?? ''}',
    if ((receipt.className ?? '').isNotEmpty)
      '${l10n.translate('admin_class_batch')}: ${receipt.className}',
    if ((receipt.date ?? '').trim().isNotEmpty)
      '${l10n.translate('admin_date')}: ${adminDateDisplay(receipt.date)}',
    for (final line in receipt.feeLines)
      showAmounts
          ? '${line.feeTypeName ?? ''}: ${adminMoney(line.amount)}'
          : (line.feeTypeName ?? ''),
    if (showAmounts)
      '${l10n.translate('admin_total')}: ${adminMoney(receipt.totalAmount)}',
    if ((receipt.notes ?? '').trim().isNotEmpty)
      '${l10n.translate('admin_notes')}: ${receipt.notes}',
  ];
  return lines.where((line) => line.trim().isNotEmpty).join('\n');
}

String feeReportShareText(
  AppLocalizations l10n,
  AdminFeeReport report,
  String title,
  String schoolName, {
  bool showAmounts = true,
}) {
  final lines = <String>[
    schoolName.trim(),
    title,
    if ((report.className ?? '').isNotEmpty)
      '${l10n.translate('admin_class_batch')}: ${report.className}',
    if ((report.studentName ?? '').isNotEmpty)
      '${l10n.translate('admin_student')}: ${report.studentName}',
    if (report.year != null)
      '${l10n.translate('admin_report_year')}: ${report.year}',
    for (final row in report.rows)
      [
        row.label,
        if (showAmounts && row.amount != null) adminMoney(row.amount!),
        if (row.status != null) adminFeeStatusLabel(l10n, row.status),
      ].where((part) => part.trim().isNotEmpty).join(' — '),
    if (showAmounts && report.totalAmount != null)
      '${l10n.translate('admin_report_total')}: ${adminMoney(report.totalAmount!)}',
    if (showAmounts && report.paidAmount != null)
      '${l10n.translate('admin_report_paid')}: ${adminMoney(report.paidAmount!)}',
    if (showAmounts && report.dueAmount != null)
      '${l10n.translate('admin_report_due')}: ${adminMoney(report.dueAmount!)}',
  ];
  return lines.where((line) => line.trim().isNotEmpty).join('\n');
}

class AdminFeeInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Widget? trailing;
  final Color? valueColor;

  const AdminFeeInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.trailing,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13.sp,
                color: AppColors.mutedOf(context),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            flex: 3,
            child: Align(
              alignment: Alignment.centerRight,
              child:
                  trailing ??
                  Text(
                    value,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: valueColor ?? AppColors.inkOf(context),
                    ),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
