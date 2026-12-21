import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../data/services/admin_leave_service.dart';
import '../../models/admin_daily_work.dart';
import '../../models/admin_session.dart';
import '../../providers/admin_leave_providers.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_module_access.dart';
import '../widgets/admin_daily_widgets.dart';
import '../widgets/admin_form_widgets.dart';
import '../../utils/admin_v1_flags.dart';
import 'admin_leave_detail_screen.dart';
import 'admin_leave_form_screen.dart';

class AdminLeaveScreen extends StatefulWidget {
  final AdminSession session;
  final String initialStatus;
  final String? initialStudentId;
  final String? initialStudentName;
  final AdminLeaveService? service;

  const AdminLeaveScreen({
    super.key,
    required this.session,
    this.initialStatus = 'pending',
    this.initialStudentId,
    this.initialStudentName,
    this.service,
  });

  @override
  State<AdminLeaveScreen> createState() => _AdminLeaveScreenState();
}

class _AdminLeaveScreenState extends State<AdminLeaveScreen> {
  late final AdminLeaveService _service;
  late final AdminLeaveListProvider _list;
  late final AdminLeaveBalanceProvider _balances;
  String _section = 'requests';
  bool _changed = false;

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminLeaveService();
    _list = AdminLeaveListProvider(
      service: _service,
      status: widget.initialStudentId != null ? 'all' : widget.initialStatus,
      who: widget.initialStudentId != null ? 'student' : 'all',
      studentId: widget.initialStudentId,
    );
    _balances = AdminLeaveBalanceProvider(service: _service);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _list.load();
    });
  }

  @override
  void dispose() {
    _list.dispose();
    _balances.dispose();
    super.dispose();
  }

  Future<void> _open(AdminLeave leave) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminLeaveDetailScreen(
          leave: leave,
          service: _service,
          canDecide: canManageLeaves(_policy, AdminAction.edit),
        ),
      ),
    );
    if (changed == true && mounted) {
      _changed = true;
      await _list.load();
      if (_section == 'balances') await _balances.load();
    }
  }

  Future<void> _enter() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminLeaveFormScreen(
          service: _service,
          initialStudentId: widget.initialStudentId,
        ),
      ),
    );
    if (saved == true && mounted) {
      _changed = true;
      await _list.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final allowed = _policy.canViewLeaves;
    final canAdd = canManageLeaves(_policy, AdminAction.create);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        floatingActionButton: allowed && canAdd && _section == 'requests'
            ? FloatingActionButton.extended(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                onPressed: _enter,
                icon: const Icon(Icons.add),
                label: Text(l10n.translate('admin_enter_leave')),
              )
            : null,
        body: Column(
          children: [
            CustomAppBar(
              title: l10n.translate('admin_leave_requests'),
              subtitle: widget.initialStudentName,
              onBackPressed: () => Navigator.of(context).pop(_changed),
            ),
            Expanded(
              child: !allowed
                  ? const AdminForbiddenState()
                  : Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 0),
                          child: AppFilterChipRow(
                            children: [
                              AppFilterChip(
                                label: l10n.translate('admin_leave_requests'),
                                selected: _section == 'requests',
                                onTap: () =>
                                    setState(() => _section = 'requests'),
                              ),
                              if (AdminV1Flags.leaveBalances)
                                AppFilterChip(
                                  label: l10n.translate('admin_leave_balances'),
                                  selected: _section == 'balances',
                                  onTap: () {
                                    setState(() => _section = 'balances');
                                    if (!_balances.isInitialized) {
                                      _balances.load();
                                    }
                                  },
                                ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: _section == 'balances'
                              ? ChangeNotifierProvider.value(
                                  value: _balances,
                                  child: Consumer<AdminLeaveBalanceProvider>(
                                    builder: (context, provider, _) =>
                                        _balanceBody(l10n, provider),
                                  ),
                                )
                              : ChangeNotifierProvider.value(
                                  value: _list,
                                  child: Consumer<AdminLeaveListProvider>(
                                    builder: (context, provider, _) =>
                                        _listBody(l10n, provider),
                                  ),
                                ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _listBody(AppLocalizations l10n, AdminLeaveListProvider list) {
    final visible = list.visibleItems;
    final filtered =
        list.status != 'all' ||
        list.who != 'all' ||
        (list.studentId ?? '').isNotEmpty;
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
          child: AppFilterChipRow(
            children: [
              for (final status in const [
                'all',
                'pending',
                'approved',
                'rejected',
                'cancelled',
              ])
                AppFilterChip(
                  label: status == 'all'
                      ? l10n.translate('admin_all')
                      : adminStatusLabel(l10n, status),
                  selected: list.status == status,
                  onTap: () {
                    if (list.status == status) return;
                    list.status = status;
                    list.items = const [];
                    list.load();
                  },
                ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
          child: AppFilterChipRow(
            children: [
              for (final who in const ['all', 'student', 'teacher'])
                AppFilterChip(
                  label: who == 'all'
                      ? l10n.translate('admin_students_and_teachers')
                      : who == 'student'
                      ? l10n.translate('admin_students')
                      : l10n.translate('admin_teachers'),
                  selected: list.who == who,
                  onTap: () {
                    if (list.who == who) return;
                    list.who = who;
                    list.items = const [];
                    list.load();
                  },
                ),
            ],
          ),
        ),
        Expanded(
          child:
              visible.isEmpty &&
                  list.hasMore &&
                  list.isInitialized &&
                  list.errorMessage == null
              ? Center(
                  child: AdminLoadMoreFooter(
                    loading: list.isLoadingMore || list.isLoading,
                    error: list.loadMoreError,
                    hasMore: true,
                    onLoadMore: () => list.load(more: true),
                  ),
                )
              : AdminAsyncBody(
                  loading: list.isLoading,
                  hasData: list.items.isNotEmpty,
                  forbidden: list.isForbidden,
                  error: list.errorMessage,
                  empty: visible.isEmpty,
                  filteredEmpty: filtered && visible.isEmpty,
                  emptyMessage: l10n.translate('admin_no_leave_requests'),
                  emptyIcon: Icons.event_busy_outlined,
                  onRetry: list.load,
                  onClearFilters: () {
                    list.status = 'all';
                    list.who = 'all';
                    list.studentId = null;
                    list.items = const [];
                    list.load();
                  },
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification.metrics.extentAfter < 200 &&
                          list.hasMore &&
                          !list.isLoadingMore &&
                          list.loadMoreError == null) {
                        list.load(more: true);
                      }
                      return false;
                    },
                    child: AppRefreshable(
                      onRefresh: list.load,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 96.h),
                        child: Column(
                          children: [
                            if (list.errorMessage != null)
                              Padding(
                                padding: EdgeInsets.only(bottom: 8.h),
                                child: AdminInlineBanner(
                                  message: localizeAdminError(
                                    context,
                                    list.errorMessage,
                                  ),
                                  onRetry: list.load,
                                ),
                              ),
                            if (list.isLoading && list.items.isNotEmpty)
                              LinearProgressIndicator(
                                minHeight: 2.h,
                                color: AppColors.primary,
                              ),
                            AppGroupedCard(
                              children: [
                                for (final leave in visible)
                                  AppListRow(
                                    icon: leave.who == 'teacher'
                                        ? Icons.school_outlined
                                        : Icons.person_outline,
                                    title: leave.personName.isEmpty
                                        ? l10n.translate('not_available')
                                        : leave.personName,
                                    subtitle:
                                        [
                                              if (leave.who == 'teacher')
                                                l10n.translate('admin_teacher')
                                              else if (leave.who == 'student')
                                                l10n.translate('admin_student'),
                                              if ((leave.typeName ?? '')
                                                  .isNotEmpty)
                                                leave.typeName!,
                                              [
                                                if ((leave.startDate ?? '')
                                                    .isNotEmpty)
                                                  adminDateDisplay(
                                                    leave.startDate,
                                                  ),
                                                if ((leave.endDate ?? '')
                                                        .isNotEmpty &&
                                                    leave.endDate !=
                                                        leave.startDate)
                                                  adminDateDisplay(
                                                    leave.endDate,
                                                  ),
                                              ].join(' – '),
                                            ]
                                            .where((item) => item.isNotEmpty)
                                            .join(' · '),
                                    trailing: AdminStatusLabel(
                                      status: leave.status,
                                    ),
                                    onTap: () => _open(leave),
                                  ),
                              ],
                            ),
                            AdminLoadMoreFooter(
                              loading: list.isLoadingMore,
                              error: list.loadMoreError,
                              hasMore: list.hasMore,
                              onLoadMore: () => list.load(more: true),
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

  Widget _balanceBody(
    AppLocalizations l10n,
    AdminLeaveBalanceProvider balances,
  ) {
    return AdminAsyncBody(
      loading: balances.isLoading,
      hasData: balances.items.isNotEmpty,
      forbidden: balances.isForbidden,
      error: balances.errorMessage,
      empty: balances.items.isEmpty,
      emptyMessage: l10n.translate('admin_no_leave_balances'),
      emptyIcon: Icons.balance_outlined,
      onRetry: balances.load,
      child: AppRefreshable(
        onRefresh: balances.load,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
          child: Column(
            children: [
              if (balances.errorMessage != null)
                Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: AdminInlineBanner(
                    message: localizeAdminError(context, balances.errorMessage),
                    onRetry: balances.load,
                  ),
                ),
              for (final balance in balances.items) ...[
                Container(
                  width: double.infinity,
                  decoration: adminCard(context),
                  padding: EdgeInsets.all(12.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        balance.name.isEmpty
                            ? l10n.translate('not_available')
                            : balance.name,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.inkOf(context),
                        ),
                      ),
                      if ((balance.typeName ?? '').isNotEmpty ||
                          (balance.who ?? '').isNotEmpty)
                        Text(
                          [
                            if (balance.who == 'student')
                              l10n.translate('admin_student'),
                            if (balance.who == 'teacher')
                              l10n.translate('admin_teacher'),
                            if ((balance.typeName ?? '').isNotEmpty)
                              balance.typeName!,
                          ].join(' · '),
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppColors.mutedOf(context),
                          ),
                        ),
                      SizedBox(height: 8.h),
                      Wrap(
                        spacing: 12.w,
                        runSpacing: 4.h,
                        children: [
                          if (balance.used != null)
                            Text(
                              '${l10n.translate('admin_leave_used')}: ${balance.used}',
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: AppColors.inkOf(context),
                              ),
                            ),
                          if (balance.remaining != null)
                            Text(
                              '${l10n.translate('admin_leave_remaining')}: ${balance.remaining}',
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          if (balance.allowed != null)
                            Text(
                              '${l10n.translate('admin_leave_allowed')}: ${balance.allowed}',
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: AppColors.mutedOf(context),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.h),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
