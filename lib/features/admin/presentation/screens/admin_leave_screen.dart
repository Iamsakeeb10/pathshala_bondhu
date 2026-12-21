import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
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
import '../widgets/admin_list_ui.dart';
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

  Future<void> _openFilters(AppLocalizations l10n) async {
    final sections = <String>[
      'requests',
      if (AdminV1Flags.leaveBalances) 'balances',
    ];
    final result = await showAdminFilterSheet<_LeaveFilterResult>(
      context: context,
      builder: (_) => _AdminLeaveFilterSheet(
        sections: sections,
        initialSection: _section,
        initialStatus: _list.status,
        initialWho: _list.who,
      ),
    );
    if (result == null || !mounted) return;
    final sectionChanged = result.section != _section;
    if (sectionChanged) {
      setState(() => _section = result.section);
      if (result.section == 'balances' && !_balances.isInitialized) {
        _balances.load();
      }
    }
    if (result.section == 'requests') {
      if (result.status != _list.status || result.who != _list.who) {
        _list.status = result.status;
        _list.who = result.who;
        _list.items = const [];
        await _list.load();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final allowed = _policy.canViewLeaves;
    final canAdd = canManageLeaves(_policy, AdminAction.create);
    final defaultStatus = widget.initialStudentId != null
        ? 'all'
        : widget.initialStatus;
    final defaultWho = widget.initialStudentId != null ? 'student' : 'all';
    final hasActiveFilters =
        _list.status != defaultStatus || _list.who != defaultWho;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        floatingActionButton: allowed && canAdd && _section == 'requests'
            ? AdminCircularFab(
                key: const ValueKey('admin_leave_add_button'),
                tooltip: l10n.translate('admin_enter_leave'),
                onPressed: _enter,
              )
            : null,
        body: Column(
          children: [
            CustomAppBar(
              title: l10n.translate(
                _section == 'balances'
                    ? 'admin_leave_balances'
                    : 'admin_leave_requests',
              ),
              subtitle: widget.initialStudentName,
              onBackPressed: () => Navigator.of(context).pop(_changed),
              actions: [
                if (allowed)
                  AdminFilterButton(
                    key: const ValueKey('admin_leave_filter_button'),
                    tooltip: l10n.translate('admin_filters'),
                    active: _section == 'requests' && hasActiveFilters,
                    onTap: () => _openFilters(l10n),
                  ),
              ],
            ),
            Expanded(
              child: !allowed
                  ? const AdminForbiddenState()
                  : _section == 'balances'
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
                  loading: list.isLoading || !list.isInitialized,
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
      loading: balances.isLoading || !balances.isInitialized,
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

class _LeaveFilterResult {
  final String section;
  final String status;
  final String who;

  const _LeaveFilterResult({
    required this.section,
    required this.status,
    required this.who,
  });
}

class _AdminLeaveFilterSheet extends StatefulWidget {
  final List<String> sections;
  final String initialSection;
  final String initialStatus;
  final String initialWho;

  const _AdminLeaveFilterSheet({
    required this.sections,
    required this.initialSection,
    required this.initialStatus,
    required this.initialWho,
  });

  @override
  State<_AdminLeaveFilterSheet> createState() => _AdminLeaveFilterSheetState();
}

class _AdminLeaveFilterSheetState extends State<_AdminLeaveFilterSheet> {
  late String _section;
  late String _status;
  late String _who;

  @override
  void initState() {
    super.initState();
    _section = widget.initialSection;
    _status = widget.initialStatus;
    _who = widget.initialWho;
  }

  bool get _hasFilters =>
      _section == 'requests' && (_status != 'all' || _who != 'all');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AdminFilterSheetFrame(
      title: l10n.translate('admin_filters'),
      onClear: _hasFilters
          ? () => setState(() {
              _status = 'all';
              _who = 'all';
            })
          : null,
      onApply: () => Navigator.of(
        context,
      ).pop(_LeaveFilterResult(section: _section, status: _status, who: _who)),
      children: [
        if (widget.sections.length > 1) ...[
          AdminFilterSectionLabel(l10n.translate('admin_filter_section')),
          SizedBox(height: 8.h),
          AdminFilterChipWrap(
            children: [
              for (final section in widget.sections)
                AdminFilterChipOption(
                  key: ValueKey('admin_leave_filter_section_$section'),
                  label: l10n.translate(
                    section == 'balances'
                        ? 'admin_leave_balances'
                        : 'admin_leave_requests',
                  ),
                  selected: _section == section,
                  onTap: () => setState(() => _section = section),
                ),
            ],
          ),
          SizedBox(height: 18.h),
        ],
        if (_section == 'requests') ...[
          AdminFilterSectionLabel(l10n.translate('admin_status')),
          SizedBox(height: 8.h),
          AdminFilterChipWrap(
            children: [
              for (final status in const [
                'all',
                'pending',
                'approved',
                'rejected',
                'cancelled',
              ])
                AdminFilterChipOption(
                  label: status == 'all'
                      ? l10n.translate('admin_all')
                      : adminStatusLabel(l10n, status),
                  selected: _status == status,
                  onTap: () => setState(() => _status = status),
                ),
            ],
          ),
          SizedBox(height: 18.h),
          AdminFilterSectionLabel(l10n.translate('admin_leave_for')),
          SizedBox(height: 8.h),
          AdminFilterChipWrap(
            children: [
              for (final who in const ['all', 'student', 'teacher'])
                AdminFilterChipOption(
                  label: who == 'all'
                      ? l10n.translate('admin_students_and_teachers')
                      : who == 'student'
                      ? l10n.translate('admin_students')
                      : l10n.translate('admin_teachers'),
                  selected: _who == who,
                  onTap: () => setState(() => _who = who),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
