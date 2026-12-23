import '../widgets/admin_form_widgets.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../app/theme/app_radius.dart';
import '../../../notifications/providers/notification_provider.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_list_row.dart'
    show AppGroupedCard, AppListRow;
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/dashboard_widgets.dart'
    show AppSectionHeader, dashboardCardDecoration;
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/notification_permission_banner.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../widgets/admin_dashboard_charts.dart';
import '../widgets/admin_drawer_scope.dart';
import '../widgets/admin_menu_button.dart';
import '../../models/admin_dashboard.dart';
import '../../models/admin_session.dart';
import '../../providers/admin_dashboard_provider.dart';
import '../../providers/admin_session_provider.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_drawer_menu.dart';
import '../../utils/admin_module_access.dart';
import '../../utils/admin_v1_access.dart';
import '../../utils/admin_navigation.dart';

class AdminHomeScreen extends StatefulWidget {
  final AdminSession session;
  final void Function(AdminHomeDestination destination)? onOpenDestination;
  final void Function(String? admissionId)? onOpenAdmission;

  const AdminHomeScreen({
    super.key,
    required this.session,
    this.onOpenDestination,
    this.onOpenAdmission,
  });

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  bool _moreOverviewOpen = false;
  bool _moreOverviewChoiceMade = false;
  bool _classesShownAbove = false;
  bool _admissionsShownInMonth = false;

  /// Local preference for whether “More overview” is expanded.
  /// Stored per account so one user’s choice does not change another’s.
  String get _moreOverviewKey =>
      'admin_more_overview_open_${widget.session.user.id}_${widget.session.school.id}';

  /// Staff and other restricted accounts have fewer sections above this one,
  /// so the overview starts expanded until the user chooses otherwise.
  bool get _moreOverviewOpenByDefault => widget.session.access != null;

  @override
  void initState() {
    super.initState();
    _moreOverviewOpen = _moreOverviewOpenByDefault;
    _restoreMoreOverview();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _load();
      _loadUnreadCount();
    });
  }

  @override
  void didUpdateWidget(covariant AdminHomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (jsonEncode(oldWidget.session.toJson()) !=
        jsonEncode(widget.session.toJson())) {
      _load();
    }
    if (oldWidget.session.user.id != widget.session.user.id ||
        oldWidget.session.school.id != widget.session.school.id) {
      _moreOverviewChoiceMade = false;
      _moreOverviewOpen = _moreOverviewOpenByDefault;
      _restoreMoreOverview();
    }
  }

  Future<void> _restoreMoreOverview() async {
    final key = _moreOverviewKey;
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getBool(key);
      if (!mounted || _moreOverviewChoiceMade || key != _moreOverviewKey) {
        return;
      }
      if (saved != null && saved != _moreOverviewOpen) {
        setState(() => _moreOverviewOpen = saved);
      }
    } catch (_) {
      // Keep the default when local storage cannot be read.
    }
  }

  Future<void> _toggleMoreOverview() async {
    final open = !_moreOverviewOpen;
    setState(() {
      _moreOverviewOpen = open;
      _moreOverviewChoiceMade = true;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_moreOverviewKey, open);
    } catch (_) {
      // The section still follows the choice for this visit.
    }
  }

  /// Reloads the current plan features, then reloads the dashboard.
  Future<void> _refreshHome() async {
    AdminSession? session = widget.session;
    try {
      final admin = context.read<AdminSessionProvider>();
      await admin.refreshSession();
      session = admin.session ?? session;
    } on ProviderNotFoundException {
      // The dashboard can still refresh when the session provider is absent.
    }
    if (!mounted || session == null) return;
    await context.read<AdminDashboardProvider>().load(
      session: session,
      force: true,
    );
  }

  Future<void> _load({bool force = false}) async {
    if (!mounted) return;
    await context.read<AdminDashboardProvider>().load(
      session: widget.session,
      force: force,
    );
  }

  void _loadUnreadCount() {
    if (!mounted) return;
    if (!canOpenAdminInbox(AdminAccessPolicy(widget.session))) return;
    final notifications = _notificationProvider(context);
    notifications?.fetchUnreadCount();
  }

  NotificationProvider? _notificationProvider(BuildContext context) {
    try {
      return context.read<NotificationProvider>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final admin = context.watch<AdminDashboardProvider>();
    final policy = AdminAccessPolicy(widget.session);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          _header(context, l10n, admin),
          Expanded(
            child: AppRefreshable(
              onRefresh: _refreshHome,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (admin.isLoading && admin.hasDashboard)
                      Padding(
                        padding: EdgeInsets.only(bottom: 8.h),
                        child: LinearProgressIndicator(
                          minHeight: 2.h,
                          color: AppColors.primary,
                          backgroundColor: AppColors.borderOf(context),
                        ),
                      ),
                    ..._body(context, l10n, admin, policy),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _body(
    BuildContext context,
    AppLocalizations l10n,
    AdminDashboardProvider admin,
    AdminAccessPolicy policy,
  ) {
    final children = <Widget>[const NotificationPermissionBanner()];

    if (admin.isForbidden) {
      children.addAll(_shortcutSection(context, l10n, policy));
      return children;
    }

    final dashboardReady = admin.hasDashboard;
    if (dashboardReady && admin.hasError) {
      children.add(_errorBanner(context, l10n, admin));
      children.add(SizedBox(height: 12.h));
    }

    if ((admin.isLoading || !admin.isInitialized) && !admin.hasDashboard) {
      children.add(_dashboardShimmer());
    }

    if (dashboardReady) {
      final today = _todayCards(context, l10n, admin, policy);
      if (today.isNotEmpty) {
        children.add(
          AppSectionHeader(title: l10n.translate('admin_today_overview')),
        );
        children.add(SizedBox(height: 12.h));
        children.add(_metricGrid(today));
      }

      final attention = _attentionCards(
        context,
        l10n,
        admin,
        policy,
        admin.dashboard!,
      );
      if (attention.isNotEmpty) {
        if (today.isNotEmpty) children.add(SizedBox(height: 24.h));
        children.add(
          AppSectionHeader(title: l10n.translate('admin_needs_attention')),
        );
        children.add(SizedBox(height: 8.h));
        for (var i = 0; i < attention.length; i++) {
          children.add(
            Padding(
              padding: EdgeInsets.only(
                bottom: i == attention.length - 1 ? 0 : 10.h,
              ),
              child: attention[i],
            ),
          );
        }
        children.add(SizedBox(height: 8.h));
      }

      final fees = _feeCards(context, l10n, admin, policy);
      if (fees.isNotEmpty) {
        if (today.isNotEmpty || attention.isNotEmpty) {
          children.add(SizedBox(height: 24.h));
        }
        children.add(
          AppSectionHeader(title: l10n.translate('admin_fees_overview')),
        );
        children.add(SizedBox(height: 12.h));
        children.add(_metricGrid(fees));
      }
    }

    final shortcuts = _shortcutSection(context, l10n, policy);
    if (shortcuts.isNotEmpty) {
      children.addAll(shortcuts);
    }

    if ((admin.isLoading || !admin.isInitialized) && !admin.hasDashboard) {
      return children;
    }

    if (admin.hasError && !admin.hasDashboard) {
      children.add(SizedBox(height: 12.h));
      children.add(
        SizedBox(
          height: 300.h,
          child: ErrorState(
            message: localizeAdminError(
              context,
              admin.errorMessage ?? l10n.translate('admin_unexpected_error'),
            ),
            onRetry: _load,
          ),
        ),
      );
      return children;
    }

    if (!admin.hasDashboard) {
      if (shortcuts.isEmpty) {
        children.add(
          Padding(
            padding: EdgeInsets.symmetric(vertical: 32.h),
            child: EmptyState(
              message: l10n.translate('admin_no_dashboard_data'),
              icon: Icons.dashboard_outlined,
            ),
          ),
        );
      }
      return children;
    }

    final dashboard = admin.dashboard!;
    final canShowFinance =
        policy.canViewIncomeExpense && (dashboard.showFinance ?? true);

    final month = _monthCards(context, l10n, admin, policy, canShowFinance);
    if (month.isNotEmpty) {
      children.add(SizedBox(height: 24.h));
      children.add(AppSectionHeader(title: l10n.translate('admin_this_month')));
      children.add(SizedBox(height: 12.h));
      children.add(_metricGrid(month));
    }

    final overview = _moreOverview(
      context,
      l10n,
      admin,
      policy,
      dashboard,
      canShowFinance,
    );
    if (overview.isNotEmpty) {
      children.add(SizedBox(height: 8.h));
      children.add(_moreOverviewSection(context, l10n, overview));
    }

    final recent = admin.recentAdmissions;
    if (policy.canViewStudents && recent.isNotEmpty) {
      children.add(SizedBox(height: 24.h));
      children.add(
        AppSectionHeader(title: l10n.translate('admin_recent_admissions')),
      );
      children.add(SizedBox(height: 12.h));
      children.add(
        AppGroupedCard(
          children: [
            for (final admission in recent.take(5))
              AppListRow(
                icon: Icons.person_add_alt_1_outlined,
                title: admission.name,
                subtitle: _admissionSubtitle(admission),
                onTap: () => widget.onOpenAdmission?.call(admission.id),
              ),
          ],
        ),
      );
    }

    if (children.isEmpty) {
      children.add(
        Padding(
          padding: EdgeInsets.symmetric(vertical: 32.h),
          child: EmptyState(
            message: l10n.translate('admin_no_dashboard_data'),
            icon: Icons.dashboard_outlined,
          ),
        ),
      );
    }
    return children;
  }

  String _greeting(AppLocalizations l10n) {
    final now = DateTime.now();
    if (now.weekday == DateTime.friday || now.weekday == DateTime.saturday) {
      return l10n.translate('greeting_weekend');
    }
    final hour = now.hour;
    if (hour < 12) return l10n.translate('greeting_morning');
    if (hour < 17) return l10n.translate('greeting_afternoon');
    return l10n.translate('greeting_evening');
  }

  String _shortDate(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    try {
      return DateFormat.MMMEd(locale).format(DateTime.now());
    } catch (_) {
      return DateFormat.MMMEd().format(DateTime.now());
    }
  }

  Widget _header(
    BuildContext context,
    AppLocalizations l10n,
    AdminDashboardProvider admin,
  ) {
    final statusBarHeight = MediaQuery.of(context).padding.top;
    final name = widget.session.user.name.trim();
    final greeting = _greeting(l10n);
    final schoolName = widget.session.school.name.trim();
    final today = admin.dashboard?.todayLabel?.trim();
    final dateLabel = today != null && today.isNotEmpty
        ? today
        : _shortDate(context);
    final subtitle = schoolName.isNotEmpty
        ? schoolName
        : l10n.translate('admin_panel');
    final showMenu = AdminDrawerScope.maybeOf(context) != null;

    NotificationProvider? notifications;
    try {
      notifications = context.watch<NotificationProvider>();
    } on ProviderNotFoundException {
      notifications = null;
    }
    final unread = notifications?.unreadCount ?? 0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.w, statusBarHeight + 14.h, 16.w, 10.h),
      color: AppColors.pageOf(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (showMenu) ...[const AdminMenuButton(), SizedBox(width: 10.w)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (name.isNotEmpty) ...[
                  Row(
                    children: [
                      Text(
                        greeting,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.mutedOf(context),
                          height: 1.2,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        '·',
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.mutedOf(context),
                          height: 1.2,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          dateLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.mutedOf(context),
                            height: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 1.h),
                ],
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name.isEmpty ? greeting : name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                          letterSpacing: -0.3,
                          color: AppColors.inkOf(context),
                        ),
                      ),
                    ),
                    if (name.isEmpty) ...[
                      SizedBox(width: 6.w),
                      Text(
                        '·',
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.mutedOf(context),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        dateLabel,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.mutedOf(context),
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    color: AppColors.mutedOf(context),
                  ),
                ),
              ],
            ),
          ),
          if (canOpenAdminInbox(AdminAccessPolicy(widget.session))) ...[
            SizedBox(width: 8.w),
            BadgeAction(
              icon: Icons.notifications_outlined,
              count: unread,
              tooltip: l10n.translate('admin_inbox'),
              onTap: () =>
                  widget.onOpenDestination?.call(AdminHomeDestination.inbox),
            ),
          ],
        ],
      ),
    );
  }

  bool _hasAnyFeature(AdminAccessPolicy policy, List<String> names) {
    if (policy.session.features.isEmpty) return true;
    return policy.features.matchesAny(names);
  }

  List<Widget> _shortcutSection(
    BuildContext context,
    AppLocalizations l10n,
    AdminAccessPolicy policy,
  ) {
    final attendanceAllowed =
        (policy.canViewStudentAttendance || policy.canViewTeacherAttendance) &&
        _hasAnyFeature(policy, const [
          'student_attendance',
          'smart_attendance',
          'teacher_attendance',
        ]);
    final leavesAllowed =
        policy.canViewLeaves &&
        _hasAnyFeature(policy, const ['leave_management', 'leaves']);
    final tiles = <_AdminShortcutTile>[
      if (attendanceAllowed)
        _AdminShortcutTile(
          icon: Icons.fact_check_outlined,
          label: l10n.translate('admin_take_attendance'),
          onTap: () =>
              widget.onOpenDestination?.call(AdminHomeDestination.attendance),
        ),
      if (canViewAdminQr(policy, AdminAction.view))
        _AdminShortcutTile(
          icon: Icons.qr_code_scanner_rounded,
          label: l10n.translate('admin_scan_qr'),
          onTap: () => widget.onOpenDestination?.call(AdminHomeDestination.qr),
        ),
      if (_canOpenFees(policy) && canManageFees(policy, AdminAction.create))
        _AdminShortcutTile(
          icon: Icons.payments_outlined,
          label: l10n.translate('admin_collect_fee'),
          onTap: () =>
              widget.onOpenDestination?.call(AdminHomeDestination.collectFee),
        ),
      if (_canOpenFees(policy))
        _AdminShortcutTile(
          icon: Icons.receipt_long_outlined,
          label: l10n.translate('admin_dues'),
          onTap: () =>
              widget.onOpenDestination?.call(AdminHomeDestination.dues),
        ),
      if (policy.canViewStudents &&
          canManageStudents(policy, AdminAction.create))
        _AdminShortcutTile(
          icon: Icons.person_add_alt_1_outlined,
          label: l10n.translate('admin_admit_student'),
          onTap: () => widget.onOpenDestination?.call(
            AdminHomeDestination.admissionForm,
          ),
        ),
      if (leavesAllowed)
        _AdminShortcutTile(
          icon: Icons.event_available_outlined,
          label: l10n.translate('admin_approve_leave'),
          onTap: () =>
              widget.onOpenDestination?.call(AdminHomeDestination.leaves),
        ),
      if (canViewStudentProgress(policy))
        _AdminShortcutTile(
          icon: Icons.insights_outlined,
          label: l10n.translate('admin_student_progress'),
          onTap: () => widget.onOpenDestination?.call(
            AdminHomeDestination.studentProgress,
          ),
        ),
      if (canViewNotifications(policy) &&
          canSendNotifications(policy, AdminAction.create))
        _AdminShortcutTile(
          icon: Icons.campaign_outlined,
          label: l10n.translate('admin_send_notice'),
          onTap: () =>
              widget.onOpenDestination?.call(AdminHomeDestination.sendNotice),
        ),
    ];
    if (tiles.isEmpty) return const [];
    return [
      SizedBox(height: 16.h),
      AppSectionHeader(title: l10n.translate('admin_shortcuts')),
      SizedBox(height: 12.h),
      _shortcutGrid(tiles),
    ];
  }

  bool _canOpenFees(AdminAccessPolicy policy) {
    if (!canManageFees(policy, AdminAction.view)) return false;
    if (policy.isRouteDenied('/admin/monthly-fees') &&
        policy.isRouteDenied('/admin/monthly-fees/unpaid')) {
      return false;
    }
    final features = widget.session.features
        .map(
          (feature) =>
              feature.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), ''),
        )
        .toSet();
    return const {'feecollection', 'fees'}.any(features.contains);
  }

  Widget _dashboardShimmer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 2.h, bottom: 10.h),
          child: Align(
            alignment: Alignment.centerLeft,
            child: LoadingShimmer(
              width: 96.w,
              height: 16.h,
              borderRadius: BorderRadius.circular(6.r),
            ),
          ),
        ),
        _metricGrid([
          for (var i = 0; i < 4; i++)
            LoadingShimmer(
              height: 112.h,
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
        ]),
      ],
    );
  }

  Widget _shortcutGrid(List<Widget> tiles) {
    final rows = <Widget>[];
    for (var i = 0; i < tiles.length; i += 2) {
      final hasSecond = i + 1 < tiles.length;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: tiles[i]),
              SizedBox(width: 12.w),
              Expanded(
                child: hasSecond ? tiles[i + 1] : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
      if (i + 2 < tiles.length) rows.add(SizedBox(height: 12.h));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }

  Widget _metricGrid(List<Widget> cards) {
    final rows = <Widget>[];
    for (var i = 0; i < cards.length; i += 2) {
      final hasSecond = i + 1 < cards.length;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: cards[i]),
              SizedBox(width: 10.w),
              Expanded(
                child: hasSecond ? cards[i + 1] : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
      if (i + 2 < cards.length) rows.add(SizedBox(height: 10.h));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }

  Widget _moreOverviewSection(
    BuildContext context,
    AppLocalizations l10n,
    List<Widget> content,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            onTap: _toggleMoreOverview,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: 32.h),
              child: Row(
                children: [
                  Expanded(
                    child: AppSectionHeader(
                      title: l10n.translate('admin_more_overview'),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _moreOverviewOpen ? 0.5 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: Icon(
                      Icons.expand_more_rounded,
                      color: AppColors.mutedOf(context),
                      size: 24.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          curve: Curves.easeOut,
          child: _moreOverviewOpen
              ? Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: content,
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  List<Widget> _moreOverview(
    BuildContext context,
    AppLocalizations l10n,
    AdminDashboardProvider admin,
    AdminAccessPolicy policy,
    AdminDashboard dashboard,
    bool canShowFinance,
  ) {
    final children = <Widget>[];
    void addSpacing() {
      if (children.isNotEmpty) children.add(SizedBox(height: 20.h));
    }

    final secondary = <Widget>[];
    void addCard({
      required IconData icon,
      required String label,
      required String value,
      VoidCallback? onTap,
    }) {
      secondary.add(
        _HomeMetricCard(icon: icon, label: label, value: value, onTap: onTap),
      );
    }

    if (dashboard.totalClasses != null && !_classesShownAbove) {
      addCard(
        icon: Icons.class_outlined,
        label: l10n.translate('admin_classes_count'),
        value: _count(dashboard.totalClasses!),
        onTap: canViewAdminClasses(policy, AdminAction.view)
            ? () => widget.onOpenDestination?.call(AdminHomeDestination.classes)
            : null,
      );
    }
    if (dashboard.totalSubjects != null) {
      addCard(
        icon: Icons.menu_book_outlined,
        label: l10n.translate('admin_subjects_count'),
        value: _count(dashboard.totalSubjects!),
      );
    }
    if (policy.canViewStudents &&
        dashboard.newAdmissions != null &&
        !_admissionsShownInMonth) {
      addCard(
        icon: Icons.person_add_alt_1_outlined,
        label: l10n.translate('admin_new_admissions'),
        value: _count(dashboard.newAdmissions!),
        onTap: () =>
            widget.onOpenDestination?.call(AdminHomeDestination.admissions),
      );
    }
    if (dashboard.upcomingExams != null) {
      addCard(
        icon: Icons.quiz_outlined,
        label: l10n.translate('admin_upcoming_exams'),
        value: _count(dashboard.upcomingExams!),
        onTap: canViewAdminExams(policy, AdminAction.view)
            ? () => widget.onOpenDestination?.call(AdminHomeDestination.exams)
            : null,
      );
    }
    if (secondary.isNotEmpty) {
      children.add(_metricGrid(secondary));
    }

    final showStudentRate =
        policy.canViewStudentAttendance &&
        dashboard.studentAttendanceRate != null;
    final showTeacherRate =
        policy.canViewTeacherAttendance &&
        dashboard.teacherAttendanceRate != null;
    if (showStudentRate || showTeacherRate) {
      addSpacing();
      children.add(
        AppSectionHeader(title: l10n.translate('admin_attendance_rates')),
      );
      children.add(SizedBox(height: 8.h));
      children.add(
        AdminAttendanceRatesCard(
          studentRate: dashboard.studentAttendanceRate,
          teacherRate: dashboard.teacherAttendanceRate,
          studentLabel: l10n.translate('admin_student_attendance_rate'),
          teacherLabel: l10n.translate('admin_teacher_attendance_rate'),
          showStudent: showStudentRate,
          showTeacher: showTeacherRate,
        ),
      );
    }

    if (canShowFinance && dashboard.financialTrend.isNotEmpty) {
      addSpacing();
      children.add(
        AppSectionHeader(title: l10n.translate('admin_financial_trend')),
      );
      children.add(SizedBox(height: 8.h));
      children.add(
        AdminFinancialTrendChart(
          points: dashboard.financialTrend,
          incomeLabel: l10n.translate('admin_income_legend'),
          expenseLabel: l10n.translate('admin_expense_legend'),
        ),
      );
    }

    if (policy.canViewStudents && dashboard.admissionsTrend.isNotEmpty) {
      addSpacing();
      children.add(
        AppSectionHeader(title: l10n.translate('admin_admissions_trend')),
      );
      children.add(SizedBox(height: 8.h));
      children.add(
        AdminAdmissionsTrendChart(points: dashboard.admissionsTrend),
      );
    }

    if (canViewAdminClasses(policy, AdminAction.view) &&
        admin.classSummaries.isNotEmpty) {
      addSpacing();
      children.add(
        AppSectionHeader(title: l10n.translate('admin_students_per_class')),
      );
      children.add(SizedBox(height: 8.h));
      children.add(AdminClassBars(classes: admin.classSummaries));
    }

    if (dashboard.recentUsers.isNotEmpty) {
      addSpacing();
      children.add(
        AppSectionHeader(title: l10n.translate('admin_recently_joined')),
      );
      children.add(SizedBox(height: 8.h));
      children.add(
        AppGroupedCard(
          children: [
            for (final user in dashboard.recentUsers.take(5))
              AppListRow(
                icon: Icons.person_outline,
                title: user.name,
                subtitle: _recentUserSubtitle(user),
                trailing: const SizedBox.shrink(),
                onTap: null,
              ),
          ],
        ),
      );
    }

    return children;
  }

  List<Widget> _attentionCards(
    BuildContext context,
    AppLocalizations l10n,
    AdminDashboardProvider admin,
    AdminAccessPolicy policy,
    AdminDashboard dashboard,
  ) {
    final cards = <Widget>[];

    if (policy.canViewLeaves &&
        admin.pendingLeaves != null &&
        admin.pendingLeaves! > 0) {
      cards.add(
        _alertCard(
          context,
          icon: Icons.event_busy_outlined,
          title: l10n.translate('admin_pending_leaves'),
          value: _count(admin.pendingLeaves!),
          warning: true,
          actionLabel: l10n.translate('view_all'),
          onTap: () =>
              widget.onOpenDestination?.call(AdminHomeDestination.leaves),
        ),
      );
    }

    if (policy.canViewFees) {
      final unpaidCount = admin.unpaidFeesCount;
      final unpaidAmount = admin.unpaidFeesAmount;
      final hasUnpaid =
          (unpaidCount != null && unpaidCount > 0) ||
          (unpaidAmount != null && unpaidAmount > 0);
      if (hasUnpaid) {
        cards.add(
          _alertCard(
            context,
            icon: Icons.receipt_long_outlined,
            title: l10n.translate('admin_unpaid_fees'),
            value: unpaidCount != null ? _count(unpaidCount) : null,
            caption: unpaidAmount != null ? _money(unpaidAmount) : null,
            warning: true,
            actionLabel: l10n.translate('view_all'),
            onTap: () =>
                widget.onOpenDestination?.call(AdminHomeDestination.dues),
          ),
        );
      }
    }

    final studentMissing =
        policy.canViewStudentAttendance && admin.studentAttendanceNotTaken;
    final teacherMissing =
        policy.canViewTeacherAttendance && admin.teacherAttendanceNotTaken;
    if (studentMissing || teacherMissing) {
      cards.add(
        _alertCard(
          context,
          icon: Icons.fact_check_outlined,
          title: l10n.translate('admin_attendance_not_taken'),
          caption: l10n.translate('admin_attendance_prompt'),
          actionLabel: l10n.translate('admin_take_attendance'),
          onTap: () =>
              widget.onOpenDestination?.call(AdminHomeDestination.attendance),
        ),
      );
    }

    return cards;
  }

  Widget _alertCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? value,
    String? caption,
    String? actionLabel,
    VoidCallback? onTap,
    bool warning = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconBg = warning
        ? (isDark ? AppColors.borderDark : AppColors.warningContainer)
        : (isDark ? AppColors.borderDark : AppColors.lightSage);
    final iconColor = warning
        ? (isDark ? AppColors.warmWhite : AppColors.onWarningContainer)
        : AppColors.primary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Ink(
          decoration: dashboardCardDecoration(context),
          padding: EdgeInsets.fromLTRB(12.w, 10.h, 8.w, 10.h),
          child: Row(
            children: [
              Container(
                width: 34.w,
                height: 34.w,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, size: 17.sp, color: iconColor),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkOf(context),
                        height: 1.2,
                      ),
                    ),
                    if (value != null || caption != null) ...[
                      SizedBox(height: 2.h),
                      Row(
                        children: [
                          if (value != null)
                            Text(
                              value,
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.inkOf(context),
                              ),
                            ),
                          if (value != null && caption != null)
                            SizedBox(width: 8.w),
                          if (caption != null)
                            Flexible(
                              child: Text(
                                caption,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: warning
                                      ? AppColors.onWarningContainerOf(context)
                                      : AppColors.mutedOf(context),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (actionLabel != null)
                TextButton(
                  onPressed: onTap,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    minimumSize: Size(0, 32.h),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                  child: Text(
                    actionLabel,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static String? _recentUserSubtitle(AdminRecentUser user) {
    final parts = [user.role, user.joined]
        .whereType<String>()
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList(growable: false);
    return parts.isEmpty ? null : parts.join(' · ');
  }

  Widget _errorBanner(
    BuildContext context,
    AppLocalizations l10n,
    AdminDashboardProvider admin,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.warningContainerOf(context),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 8.w, 8.h),
      child: Row(
        children: [
          Icon(
            Icons.cloud_off_outlined,
            size: 18.sp,
            color: AppColors.onWarningContainerOf(context),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              localizeAdminError(context, admin.errorMessage ?? ''),
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.onWarningContainerOf(context),
              ),
            ),
          ),
          TextButton(
            onPressed: admin.isLoading ? null : () => _load(force: true),
            child: Text(
              l10n.translate('retry'),
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.onWarningContainerOf(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _todayCards(
    BuildContext context,
    AppLocalizations l10n,
    AdminDashboardProvider admin,
    AdminAccessPolicy policy,
  ) {
    final cards = <Widget>[];
    void addCard({
      required IconData icon,
      required String label,
      required String value,
      String? caption,
      bool warning = false,
      VoidCallback? onTap,
    }) {
      cards.add(
        _HomeMetricCard(
          icon: icon,
          label: label,
          value: value,
          caption: caption,
          warning: warning,
          onTap: onTap,
        ),
      );
    }

    if (policy.canViewStudents && admin.activeStudents != null) {
      addCard(
        icon: Icons.groups_outlined,
        label: l10n.translate('admin_active_students'),
        value: _count(admin.activeStudents!),
        onTap: () =>
            widget.onOpenDestination?.call(AdminHomeDestination.students),
      );
    }
    if (policy.canViewTeachers && admin.activeTeachers != null) {
      addCard(
        icon: Icons.school_outlined,
        label: l10n.translate('admin_active_teachers'),
        value: _count(admin.activeTeachers!),
        onTap:
            adminDrawerDestinationAllowed(AdminHomeDestination.teachers, policy)
            ? () =>
                  widget.onOpenDestination?.call(AdminHomeDestination.teachers)
            : null,
      );
    }

    final studentAttendance = admin.todayStudentAttendance;
    if (policy.canViewStudentAttendance &&
        studentAttendance != null &&
        studentAttendance.hasValue) {
      final value = _attendanceValue(studentAttendance);
      if (value != null) {
        addCard(
          icon: Icons.fact_check_outlined,
          label: l10n.translate('admin_student_attendance_today'),
          value: value,
          caption: _attendanceCaption(studentAttendance, l10n),
          onTap: () => widget.onOpenDestination?.call(
            AdminHomeDestination.studentAttendance,
          ),
        );
      }
    }

    final teacherAttendance = admin.todayTeacherAttendance;
    if (policy.canViewTeacherAttendance &&
        teacherAttendance != null &&
        teacherAttendance.hasValue) {
      final value = _attendanceValue(teacherAttendance);
      if (value != null) {
        addCard(
          icon: Icons.how_to_reg_outlined,
          label: l10n.translate('admin_teacher_attendance_today'),
          value: value,
          caption: _attendanceCaption(teacherAttendance, l10n),
          onTap: () => widget.onOpenDestination?.call(
            AdminHomeDestination.teacherAttendance,
          ),
        );
      }
    }

    if (policy.canViewFees && admin.todayFeesCollected != null) {
      addCard(
        icon: Icons.payments_outlined,
        label: l10n.translate('admin_fees_today'),
        value: _money(admin.todayFeesCollected!),
        onTap: _canOpenFees(policy)
            ? () => widget.onOpenDestination?.call(
                AdminHomeDestination.monthlyFees,
              )
            : null,
      );
    }

    _classesShownAbove = false;
    if (cards.isNotEmpty && cards.length.isOdd) {
      final pendingLeaves = admin.pendingLeaves;
      final dashboard = admin.dashboard;
      final pendingShownInAttention =
          policy.canViewLeaves && (pendingLeaves ?? 0) > 0;
      if (policy.canViewLeaves &&
          pendingLeaves != null &&
          !pendingShownInAttention) {
        addCard(
          icon: Icons.event_busy_outlined,
          label: l10n.translate('admin_pending_leaves'),
          value: _count(pendingLeaves),
          warning: pendingLeaves > 0,
          onTap: () =>
              widget.onOpenDestination?.call(AdminHomeDestination.leaves),
        );
      } else if (dashboard?.totalClasses != null) {
        _classesShownAbove = true;
        addCard(
          icon: Icons.class_outlined,
          label: l10n.translate('admin_classes_count'),
          value: _count(dashboard!.totalClasses!),
          onTap: canViewAdminClasses(policy, AdminAction.view)
              ? () =>
                    widget.onOpenDestination?.call(AdminHomeDestination.classes)
              : null,
        );
      }
    }

    return cards;
  }

  List<Widget> _feeCards(
    BuildContext context,
    AppLocalizations l10n,
    AdminDashboardProvider admin,
    AdminAccessPolicy policy,
  ) {
    if (!policy.canViewFees) return const [];
    final cards = <Widget>[];
    void addCard({
      required IconData icon,
      required String label,
      required String value,
      String? caption,
      bool warning = false,
      VoidCallback? onTap,
    }) {
      cards.add(
        _HomeMetricCard(
          icon: icon,
          label: label,
          value: value,
          caption: caption,
          warning: warning,
          onTap: onTap,
        ),
      );
    }

    final openFees = _canOpenFees(policy)
        ? () => widget.onOpenDestination?.call(AdminHomeDestination.monthlyFees)
        : null;
    void openDues() =>
        widget.onOpenDestination?.call(AdminHomeDestination.dues);

    final totalCollected = admin.totalCollected;
    final totalDue = admin.totalDue;
    if (totalCollected != null || totalDue != null) {
      addCard(
        icon: Icons.savings_outlined,
        label: l10n.translate('admin_total_collected'),
        value: totalCollected != null ? _money(totalCollected) : '—',
        caption: _collectedBreakdown(l10n, admin),
        onTap: openFees,
      );
      addCard(
        icon: Icons.receipt_long_outlined,
        label: l10n.translate('admin_total_due_all_time'),
        value: totalDue != null ? _money(totalDue) : '—',
        warning: (totalDue ?? 0) > 0,
        onTap: openDues,
      );
    }

    final monthCollected = admin.monthFeesCollected;
    final monthDue = admin.monthFeesDue;
    final unpaidCount = admin.unpaidFeesCount;
    if (monthCollected != null || monthDue != null || unpaidCount != null) {
      addCard(
        icon: Icons.account_balance_wallet_outlined,
        label: l10n.translate('admin_fees_this_month'),
        value: monthCollected != null ? _money(monthCollected) : '—',
        onTap: openFees,
      );
      addCard(
        icon: Icons.event_busy_outlined,
        label: l10n.translate('admin_due_this_month'),
        value: monthDue != null
            ? _money(monthDue)
            : (unpaidCount != null ? _count(unpaidCount) : '—'),
        caption: monthDue != null && unpaidCount != null
            ? '${_count(unpaidCount)} ${l10n.translate('admin_unpaid_fee_records')}'
            : null,
        warning: (monthDue ?? 0) > 0 || (unpaidCount ?? 0) > 0,
        onTap: openDues,
      );
    }
    return cards;
  }

  List<Widget> _monthCards(
    BuildContext context,
    AppLocalizations l10n,
    AdminDashboardProvider admin,
    AdminAccessPolicy policy,
    bool canShowFinance,
  ) {
    final cards = <Widget>[];
    void addCard({
      required IconData icon,
      required String label,
      required String value,
      bool warning = false,
      VoidCallback? onTap,
    }) {
      cards.add(
        _HomeMetricCard(
          icon: icon,
          label: label,
          value: value,
          warning: warning,
          onTap: onTap,
        ),
      );
    }

    if (canShowFinance) {
      final openFinance = canViewAdminExpenses(policy, AdminAction.view)
          ? () => widget.onOpenDestination?.call(
              AdminHomeDestination.incomeExpenses,
            )
          : null;
      if (admin.monthIncome != null) {
        addCard(
          icon: Icons.trending_up_rounded,
          label: l10n.translate('admin_income_month'),
          value: _money(admin.monthIncome!),
          onTap: openFinance,
        );
      }
      if (admin.monthExpense != null) {
        addCard(
          icon: Icons.trending_down_rounded,
          label: l10n.translate('admin_expense_month'),
          value: _money(admin.monthExpense!),
          warning: true,
          onTap: openFinance,
        );
      }
      if (admin.netBalance != null) {
        addCard(
          icon: Icons.account_balance_outlined,
          label: l10n.translate('admin_net_balance'),
          value: _money(admin.netBalance!),
          warning: admin.netBalance! < 0,
          onTap: openFinance,
        );
      }
    }

    _admissionsShownInMonth = false;
    if (cards.isNotEmpty && cards.length.isOdd) {
      final dashboard = admin.dashboard;
      final monthlyAdmissions = dashboard == null
          ? null
          : _admissionsThisMonth(dashboard);
      final admissions = monthlyAdmissions ?? dashboard?.newAdmissions;
      if (policy.canViewStudents && admissions != null) {
        _admissionsShownInMonth = true;
        addCard(
          icon: Icons.person_add_alt_1_outlined,
          label: l10n.translate('admin_new_admissions'),
          value: _count(admissions),
          onTap: () =>
              widget.onOpenDestination?.call(AdminHomeDestination.admissions),
        );
      } else if (dashboard?.totalClasses != null && !_classesShownAbove) {
        _classesShownAbove = true;
        addCard(
          icon: Icons.class_outlined,
          label: l10n.translate('admin_classes_count'),
          value: _count(dashboard!.totalClasses!),
          onTap: canViewAdminClasses(policy, AdminAction.view)
              ? () =>
                    widget.onOpenDestination?.call(AdminHomeDestination.classes)
              : null,
        );
      }
    }

    return cards;
  }

  /// Admissions recorded for the dashboard month, from the admissions trend.
  static int? _admissionsThisMonth(AdminDashboard dashboard) {
    final trend = dashboard.admissionsTrend;
    if (trend.isEmpty) return null;

    final reference = _referenceMonth(dashboard);
    if (reference != null) {
      for (final point in trend.reversed) {
        if (_monthNumber(point.month) == reference) return point.count;
      }
    }
    return trend.last.count;
  }

  static int? _referenceMonth(AdminDashboard dashboard) {
    final month = dashboard.month?.trim();
    if (month != null && month.isNotEmpty) {
      final match = RegExp(r'^(\d{4})-(\d{1,2})').firstMatch(month);
      if (match != null) return int.tryParse(match.group(2)!);
      final named = _monthNumber(month);
      if (named != null) return named;
    }
    final label = dashboard.monthLabel;
    if (label != null) {
      final named = _monthNumber(label);
      if (named != null) return named;
    }
    return DateTime.now().month;
  }

  static int? _monthNumber(String value) {
    const names = [
      'jan',
      'feb',
      'mar',
      'apr',
      'may',
      'jun',
      'jul',
      'aug',
      'sep',
      'oct',
      'nov',
      'dec',
    ];
    final normalized = value.trim().toLowerCase();
    final numeric = RegExp(
      r'(?:^|\D)(\d{4})-(\d{1,2})(?:\D|$)',
    ).firstMatch(normalized);
    if (numeric != null) {
      final month = int.tryParse(numeric.group(2)!);
      if (month != null && month >= 1 && month <= 12) return month;
    }
    for (var i = 0; i < names.length; i++) {
      if (RegExp('\\b${names[i]}').hasMatch(normalized)) return i + 1;
    }
    return null;
  }

  static String? _attendanceValue(AdminAttendanceSummary summary) {
    if (summary.present != null && summary.total != null) {
      return '${summary.present}/${summary.total}';
    }
    if (summary.count != null) return _count(summary.count!);
    if (summary.present != null) return _count(summary.present!);
    if (summary.percentage != null) return '${_number(summary.percentage!)}%';
    return null;
  }

  static String? _attendanceCaption(
    AdminAttendanceSummary summary,
    AppLocalizations l10n,
  ) {
    final present = l10n.translate('admin_present');
    if (summary.percentage != null &&
        summary.present != null &&
        summary.total != null) {
      return '${_number(summary.percentage!)}% $present';
    }
    return present;
  }

  static String? _collectedBreakdown(
    AppLocalizations l10n,
    AdminDashboardProvider admin,
  ) {
    final parts = <String>[];
    final tuition = admin.tuitionCollected;
    if (tuition != null) {
      parts.add('${l10n.translate('admin_monthly_fees')}: ${_money(tuition)}');
    }
    final admission = admin.admissionCollected;
    if (admission != null) {
      parts.add(
        '${l10n.translate('admin_admission_fees')}: ${_money(admission)}',
      );
    }
    final other = admin.otherCollected;
    if (other != null) {
      parts.add('${l10n.translate('admin_other_fees')}: ${_money(other)}');
    }
    return parts.isEmpty ? null : parts.join(' · ');
  }

  static String? _admissionSubtitle(AdminRecentAdmission admission) {
    final parts = [admission.className, admission.date]
        .whereType<String>()
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList(growable: false);
    return parts.isEmpty ? null : parts.join(' · ');
  }

  static String _count(int value) =>
      NumberFormat.decimalPattern('en').format(value);

  static String _money(num value) {
    return '৳${NumberFormat('#,##0.##', 'en').format(value)}';
  }

  static String _number(num value) {
    return NumberFormat('#,##0.##', 'en').format(value);
  }
}

/// Admin shortcut tile whose label can use two lines.
class _AdminShortcutTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _AdminShortcutTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Ink(
          decoration: dashboardCardDecoration(context),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: 84.h),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 11.h),
              child: Row(
                children: [
                  Container(
                    width: 38.w,
                    height: 38.w,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.borderDark
                          : AppColors.lightSage,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Icon(icon, size: 19.sp, color: AppColors.primary),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkOf(context),
                        height: 1.25,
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

/// Metric card that grows with its text so long labels can use two lines.
class _HomeMetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? caption;
  final bool warning;
  final VoidCallback? onTap;

  const _HomeMetricCard({
    required this.icon,
    required this.label,
    required this.value,
    this.caption,
    this.warning = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconBg = warning
        ? (isDark ? AppColors.borderDark : AppColors.warningContainer)
        : (isDark ? AppColors.borderDark : AppColors.lightSage);
    final iconColor = warning
        ? (isDark ? AppColors.warmWhite : AppColors.onWarningContainer)
        : AppColors.primary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Ink(
          decoration: dashboardCardDecoration(context),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: 112.h),
            child: Padding(
              padding: EdgeInsets.all(10.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    width: 30.w,
                    height: 30.w,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(icon, size: 16.sp, color: iconColor),
                  ),
                  SizedBox(height: 10.h),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.inkOf(context),
                          height: 1.1,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.mutedOf(context),
                          height: 1.2,
                        ),
                      ),
                      if (caption != null) ...[
                        SizedBox(height: 1.h),
                        Text(
                          caption!,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5.sp,
                            color: AppColors.mutedOf(context),
                          ),
                        ),
                      ],
                    ],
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
