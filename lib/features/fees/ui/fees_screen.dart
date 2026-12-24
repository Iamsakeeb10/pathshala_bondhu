import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/utils/selected_child.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/app_surface_dropdown.dart';
import '../../../../shared/widgets/child_chip.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../students/provider/student_provider.dart';
import '../data/models/fees_models.dart';
import '../parent_fee_dues.dart';
import '../provider/fees_provider.dart';

class FeesScreen extends StatefulWidget {
  const FeesScreen({super.key});

  @override
  State<FeesScreen> createState() => _FeesScreenState();
}

class _FeesScreenState extends State<FeesScreen> {
  bool _showPaid = false;
  bool _waitingForInitialLoad = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await context.read<FeesProvider>().fetchFees();
      } finally {
        if (mounted) setState(() => _waitingForInitialLoad = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('fees'),
            subtitle: selectedChildName(context),
          ),
          Expanded(
            child: Consumer<FeesProvider>(
              builder: (context, provider, child) {
                return Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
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
            child: AppSurfaceDropdown<int>(
              value: provider.selectedYear,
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
    Future<void> refresh() => provider.fetchFees();

    if (!provider.hasData &&
        (_waitingForInitialLoad || provider.isLoading) &&
        provider.errorMessage == null) {
      return LoadingShimmer.alignedList(itemCount: 4);
    }
    if (provider.errorMessage != null && !provider.hasData) {
      return AppRefreshable(
        onRefresh: refresh,
        child: ErrorState(
          message: provider.errorMessage!,
          onRetry: provider.retry,
        ),
      );
    }
    if (provider.isEmpty) {
      return AppRefreshable(
        onRefresh: refresh,
        child: EmptyState(
          icon: Icons.payments_outlined,
          message: l10n.translate('no_fee_records'),
          subMessage: l10n.translate('no_fee_records_year'),
        ),
      );
    }
    if (!provider.hasData) {
      return AppRefreshable(
        onRefresh: refresh,
        child: EmptyState(
          icon: Icons.payments_outlined,
          message: l10n.translate('no_fee_records'),
        ),
      );
    }

    final studentProvider = context.watch<StudentProvider>();
    final selected = studentProvider.selectedStudent;
    final children = recordsForSelectedChild(
      records: provider.data!.childrenFees,
      selected: selected,
      studentIdOf: (child) => child.studentId,
    );

    if (children.isEmpty) {
      return AppRefreshable(
        onRefresh: refresh,
        child: EmptyState(
          icon: Icons.payments_outlined,
          message: l10n.translate('no_child_records'),
        ),
      );
    }

    final classFees = parentClassFeesFrom(provider.data!.childrenFees);
    final year = provider.data!.academicYear;

    return Column(
      children: [
        if (provider.isLoading)
          LinearProgressIndicator(
            minHeight: 2.h,
            color: AppColors.primary,
            backgroundColor: AppColors.borderOf(context),
          ),
        Expanded(
          child: AppRefreshable(
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
              children: children.map((child) {
                final student =
                    studentForFeeChild(child, studentProvider.students) ??
                    selected;
                return _childFees(
                  child,
                  summarizeParentFees(
                    child: child,
                    student: student,
                    year: year,
                    classFees: classFees,
                  ),
                  l10n,
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _childFees(
    ChildFees child,
    ParentFeeSummary summary,
    AppLocalizations l10n,
  ) {
    final unpaid = summary.unpaid;
    final paid = summary.paid;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.w),
          decoration: dashboardCardDecoration(context),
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
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w700,
                  color: unpaid.isEmpty ? AppColors.primary : AppColors.error,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                '${l10n.translate('paid')}: ৳${child.totalPaidYear}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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
            fontSize: 13.sp,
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
        Align(
          alignment: Alignment.centerLeft,
          child: AppFilterChip(
            label: _showPaid
                ? l10n.translate('show_less')
                : '${l10n.translate('paid_months')} (${paid.length})',
            selected: _showPaid,
            onTap: () => setState(() => _showPaid = !_showPaid),
          ),
        ),
        if (_showPaid) ...[
          SizedBox(height: 12.h),
          _monthList(paid, l10n, paid: true),
        ],
      ],
    );
  }

  Widget _monthList(
    List<ParentFeeMonth> months,
    AppLocalizations l10n, {
    required bool paid,
  }) {
    if (months.isEmpty) {
      return Text(
        l10n.translate('no_fee_records'),
        style: TextStyle(color: AppColors.mutedOf(context)),
      );
    }

    return Container(
      decoration: dashboardCardDecoration(context),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < months.length; i++) ...[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          months[i].monthName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.inkOf(context),
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          paid
                              ? l10n.translate('paid')
                              : l10n.translate('unpaid'),
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: AppColors.mutedOf(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (paid) ...[
                    SizedBox(width: 12.w),
                    Text(
                      '৳${months[i].amount}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (i != months.length - 1)
              Divider(height: 1, color: AppColors.borderOf(context)),
          ],
        ],
      ),
    );
  }
}
