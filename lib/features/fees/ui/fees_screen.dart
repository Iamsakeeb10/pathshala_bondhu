import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/child_chip.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../students/provider/student_provider.dart';
import '../data/models/fees_models.dart';
import '../provider/fees_provider.dart';

class FeesScreen extends StatefulWidget {
  const FeesScreen({super.key});

  @override
  State<FeesScreen> createState() => _FeesScreenState();
}

class _FeesScreenState extends State<FeesScreen> {
  bool _showPaid = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FeesProvider>().fetchFees();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(title: l10n.translate('fees')),
          Expanded(
            child: Consumer<FeesProvider>(
              builder: (context, provider, child) {
                return Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                      child: const ChildChip(),
                    ),
                    _yearFilter(provider, l10n),
                    Expanded(child: _content(provider, l10n)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _yearFilter(FeesProvider provider, AppLocalizations l10n) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      child: Row(
        children: [
          Text(
            l10n.translate('academic_year'),
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.mutedOf(context),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: DropdownButton<int>(
              value: provider.selectedYear,
              isExpanded: true,
              items: List.generate(5, (i) => DateTime.now().year - 2 + i)
                  .map(
                    (year) => DropdownMenuItem(
                      value: year,
                      child: Text(year.toString()),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) provider.setYear(value);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(FeesProvider provider, AppLocalizations l10n) {
    if (provider.isLoading) {
      return Padding(
        padding: EdgeInsets.all(16.w),
        child: LoadingShimmer.list(itemCount: 4),
      );
    }
    if (provider.errorMessage != null) {
      return ErrorState(
        message: provider.errorMessage!,
        onRetry: provider.retry,
      );
    }
    if (provider.isEmpty) {
      return EmptyState(
        icon: Icons.payments_outlined,
        message: l10n.translate('no_fee_records'),
        subMessage: l10n.translate('no_fee_records_year'),
      );
    }
    if (!provider.hasData) return const SizedBox.shrink();

    final studentProvider = context.watch<StudentProvider>();
    final selected = studentProvider.selectedStudent;
    var children = provider.data!.childrenFees;
    if (selected != null) {
      children = children
          .where((f) => f.studentId == selected.studentId)
          .toList();
    }

    final currentYear = DateTime.now().year;
    final currentMonth = DateTime.now().month;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: provider.fetchFees,
      child: ListView(
        padding: EdgeInsets.all(16.w),
        children: children.map((child) {
          var months = child.monthlyBreakdown;
          if (provider.data!.academicYear == currentYear) {
            months = months.take(currentMonth).toList();
          } else if (provider.data!.academicYear > currentYear) {
            months = [];
          }
          return _childFees(child, months, l10n);
        }).toList(),
      ),
    );
  }

  Widget _childFees(
    ChildFees child,
    List<MonthlyFee> months,
    AppLocalizations l10n,
  ) {
    final unpaid = months.where((m) => !m.isPaid).toList();
    final paid = months.where((m) => m.isPaid).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.translate('due_amount'),
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.mutedOf(context),
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                unpaid.isEmpty
                    ? l10n.translate('no_unpaid_fees')
                    : '${unpaid.length} ${l10n.translate('unpaid_months')}',
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w600,
                  color: unpaid.isEmpty ? AppColors.primary : AppColors.error,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                '${l10n.translate('paid')}: ৳${child.totalPaidYear}',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.mutedOf(context),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
        Text(
          l10n.translate('unpaid_months'),
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.mutedOf(context),
          ),
        ),
        SizedBox(height: 8.h),
        if (unpaid.isEmpty)
          Text(
            l10n.translate('no_unpaid_fees'),
            style: TextStyle(color: AppColors.mutedOf(context)),
          )
        else
          _monthList(unpaid, l10n, paid: false),
        SizedBox(height: 12.h),
        TextButton(
          onPressed: () => setState(() => _showPaid = !_showPaid),
          child: Text(
            _showPaid
                ? l10n.translate('show_less')
                : '${l10n.translate('paid_months')} (${paid.length})',
          ),
        ),
        if (_showPaid) _monthList(paid, l10n, paid: true),
      ],
    );
  }

  Widget _monthList(
    List<MonthlyFee> months,
    AppLocalizations l10n, {
    required bool paid,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < months.length; i++) ...[
            ListTile(
              title: Text(months[i].monthName),
              subtitle: Text(
                paid ? l10n.translate('paid') : l10n.translate('unpaid'),
              ),
              trailing: Text(
                '৳${months[i].paidAmount}',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: paid ? AppColors.primary : AppColors.error,
                ),
              ),
            ),
            if (i != months.length - 1) const Divider(height: 1),
          ],
        ],
      ),
    );
  }
}
