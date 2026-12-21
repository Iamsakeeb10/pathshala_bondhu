import '../widgets/admin_form_widgets.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../app/theme/app_radius.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_list_row.dart'
    show AppGroupedCard, AppListRow;
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/dashboard_widgets.dart'
    show
        AppActionGrid,
        AppActionTile,
        AppMetricCard,
        AppSectionHeader,
        dashboardCardDecoration;
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../widgets/admin_dashboard_charts.dart';
import '../../models/admin_dashboard.dart';
import '../../models/admin_session.dart';
import '../../providers/admin_dashboard_provider.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_module_access.dart';
import '../../utils/admin_v1_access.dart';
import '../../utils/admin_navigation.dart';
import '../../utils/admin_role_label.dart';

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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void didUpdateWidget(covariant AdminHomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (jsonEncode(oldWidget.session.toJson()) !=
        jsonEncode(widget.session.toJson())) {
      _load();
    }
  }

  Future<void> _load({bool force = false}) async {
    if (!mounted) return;
    await context.read<AdminDashboardProvider>().load(
      session: widget.session,
      force: force,
    );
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
              onRefresh: () => _load(force: true),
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
                    ..._dashboardSections(context, l10n, admin, policy),
                    ..._shortcutSection(context, l10n, policy),
                    ..._moduleSection(context, l10n, policy),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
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
    final title = name.isEmpty ? greeting : '$greeting, $name';
    final schoolName = widget.session.school.name.trim();
    final dashboard = admin.dashboard;
    final today = dashboard?.todayLabel?.trim();
    final monthLabel = dashboard?.monthLabel?.trim();
    final subtitle = [
      today != null && today.isNotEmpty ? today : _shortDate(context),
      if (monthLabel != null && monthLabel.isNotEmpty) monthLabel,
      if (schoolName.isNotEmpty) schoolName else l10n.translate('admin_panel'),
      adminRoleLabel(l10n, widget.session),
    ].join(' · ');
    final logoUrl = widget.session.school.logoUrl?.trim();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.w, statusBarHeight + 14.h, 16.w, 10.h),
      color: AppColors.pageOf(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (logoUrl != null && logoUrl.isNotEmpty) ...[
            _schoolLogo(logoUrl),
            SizedBox(width: 10.w),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                    letterSpacing: -0.4,
                    color: AppColors.inkOf(context),
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  subtitle,
                  maxLines: 2,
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
            AppBarCircleButton(
              icon: Icons.notifications_outlined,
              tooltip: l10n.translate('admin_inbox'),
              onTap: () =>
                  widget.onOpenDestination?.call(AdminHomeDestination.inbox),
            ),
          ],
        ],
      ),
    );
  }

  Widget _schoolLogo(String url) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Image.network(
        url,
        width: 40.w,
        height: 40.w,
        fit: BoxFit.cover,
        errorBuilder: (context, _, __) => Container(
          width: 40.w,
          height: 40.w,
          color: AppColors.lightSage,
          child: Icon(
            Icons.school_outlined,
            size: 20.sp,
            color: AppColors.primary,
          ),
        ),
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
    final tiles = <AppActionTile>[
      if (attendanceAllowed)
        AppActionTile(
          icon: Icons.fact_check_outlined,
          label: l10n.translate('admin_take_attendance'),
          onTap: () =>
              widget.onOpenDestination?.call(AdminHomeDestination.attendance),
        ),
      if (canViewAdminQr(policy, AdminAction.view))
        AppActionTile(
          icon: Icons.qr_code_scanner_rounded,
          label: l10n.translate('admin_scan_qr'),
          onTap: () => widget.onOpenDestination?.call(AdminHomeDestination.qr),
        ),
      if (_canOpenFees(policy) && canManageFees(policy, AdminAction.create))
        AppActionTile(
          icon: Icons.payments_outlined,
          label: l10n.translate('admin_collect_fee'),
          onTap: () =>
              widget.onOpenDestination?.call(AdminHomeDestination.collectFee),
        ),
      if (_canOpenFees(policy))
        AppActionTile(
          icon: Icons.receipt_long_outlined,
          label: l10n.translate('admin_dues'),
          onTap: () =>
              widget.onOpenDestination?.call(AdminHomeDestination.dues),
        ),
      if (policy.canViewStudents &&
          canManageStudents(policy, AdminAction.create))
        AppActionTile(
          icon: Icons.person_add_alt_1_outlined,
          label: l10n.translate('admin_admit_student'),
          onTap: () => widget.onOpenDestination?.call(
            AdminHomeDestination.admissionForm,
          ),
        ),
      if (leavesAllowed)
        AppActionTile(
          icon: Icons.event_available_outlined,
          label: l10n.translate('admin_approve_leave'),
          onTap: () =>
              widget.onOpenDestination?.call(AdminHomeDestination.leaves),
        ),
      if (canViewNotifications(policy) &&
          canSendNotifications(policy, AdminAction.create))
        AppActionTile(
          icon: Icons.campaign_outlined,
          label: l10n.translate('admin_send_notice'),
          onTap: () =>
              widget.onOpenDestination?.call(AdminHomeDestination.sendNotice),
        ),
    ];
    if (tiles.isEmpty) return const [];
    return [
      SizedBox(height: 24.h),
      AppSectionHeader(title: l10n.translate('admin_shortcuts')),
      SizedBox(height: 12.h),
      AppActionGrid(tiles: tiles),
    ];
  }

  List<Widget> _moduleSection(
    BuildContext context,
    AppLocalizations l10n,
    AdminAccessPolicy policy,
  ) {
    final entries = <_HomeModuleEntry>[];
    void collect(List<AdminMenuItem> items) {
      for (final item in items) {
        if (item.isLink &&
            (item.label == null || item.label!.trim().isNotEmpty)) {
          final path = normalizeAdminPath(item.apiPath ?? '');
          if (_isV1VisibleModule(item, path, policy)) {
            entries.add(
              _HomeModuleEntry(
                item: item,
                destination: adminDestinationForPath(path),
                order: entries.length,
              ),
            );
          }
        }
        if (item.children.isNotEmpty) collect(item.children);
      }
    }

    collect(widget.session.menu);
    entries.sort((a, b) {
      final rank = _moduleRank(
        a.item,
        a.destination,
      ).compareTo(_moduleRank(b.item, b.destination));
      return rank != 0 ? rank : a.order.compareTo(b.order);
    });

    if (entries.isEmpty) return const [];

    return [
      SizedBox(height: 24.h),
      AppSectionHeader(title: l10n.translate('admin_your_modules')),
      SizedBox(height: 12.h),
      AppGroupedCard(
        children: [
          for (final entry in entries)
            Builder(
              builder: (context) {
                final destination = entry.destination;
                final allowed =
                    destination == null ||
                    _destinationAllowed(destination, policy);
                return AppListRow(
                  icon: _iconForMenu(entry.item),
                  title: entry.item.label ?? l10n.translate('not_available'),
                  trailing: allowed && destination != null
                      ? null
                      : const SizedBox.shrink(),
                  onTap: allowed && destination != null
                      ? () => widget.onOpenDestination?.call(destination)
                      : null,
                );
              },
            ),
        ],
      ),
    ];
  }

  bool _isV1VisibleModule(
    AdminMenuItem item,
    String path,
    AdminAccessPolicy policy,
  ) {
    final normalized = path.toLowerCase();
    if (normalized.isEmpty || _isExcludedModulePath(normalized)) return false;
    final feeLink =
        normalized.contains('/monthly-fees') ||
        normalized.contains('/fee-collection') ||
        normalized.contains('/fee-types') ||
        normalized.contains('/monthly-fee-amounts');
    if (policy.isRouteDenied(normalized) ||
        (!policy.isMenuLinkAllowed(normalized) &&
            !(feeLink && _canOpenFees(policy)))) {
      return false;
    }
    final destination = adminDestinationForPath(normalized);
    if (destination == null) return _isDashboardPath(normalized);
    return _destinationAllowed(destination, policy);
  }

  bool _isExcludedModulePath(String path) {
    if (path.contains('/online-exam')) return true;
    if (path.contains('/question-paper')) return true;
    if (path.contains('/transfer-certificate')) return true;
    if (path.contains('/staff-role') || path.contains('/staff-access')) {
      return true;
    }
    if (path.contains('/book-list') || path.contains('/promotion')) return true;
    if (path.contains('/subject') || path.contains('/academic-session')) {
      return true;
    }
    if (path.contains('/leaves/types') ||
        path.contains('/leaves/balances') ||
        path.contains('/leave-type')) {
      return true;
    }
    if (path.contains('/expense-type')) return true;
    if (path.contains('/semester') ||
        path.contains('/annual-result') ||
        path.contains('/marksheet') ||
        path.contains('/admit-card')) {
      return true;
    }
    if (path.contains('/school/profile')) return true;
    if (path.contains('/school-media') ||
        path.contains('/invoice-customizer') ||
        path.contains('/grade-system') ||
        path.contains('/grades') ||
        path.contains('/routines/settings') ||
        path.contains('/staff-account')) {
      return true;
    }
    if ((path.contains('/questions/') &&
            (path.endsWith('/create') || path.contains('/edit'))) ||
        (path.contains('/classes/') && path.contains('/edit')) ||
        (path.contains('/students/') && path.contains('/edit')) ||
        (path.contains('/admissions/') && path.contains('/edit'))) {
      return true;
    }
    if (path.contains('/diar') &&
        (path.endsWith('/create') || path.contains('/edit'))) {
      return true;
    }
    if ((path.contains('/fee-type') ||
            path.contains('/monthly-fee-amount') ||
            path.contains('/teachers') ||
            path.contains('/employees')) &&
        (path.endsWith('/create') ||
            path.contains('/edit') ||
            path.contains('/delete'))) {
      return true;
    }
    return false;
  }

  bool _isDashboardPath(String path) {
    return path == '/admin/dashboard' || path.endsWith('/dashboard');
  }

  int _moduleRank(AdminMenuItem item, AdminHomeDestination? destination) {
    final key = '${item.label ?? ''} ${item.apiPath ?? ''}'.toLowerCase();
    if (destination == AdminHomeDestination.qr) return 95;
    if (destination == AdminHomeDestination.studentAttendance ||
        destination == AdminHomeDestination.teacherAttendance ||
        destination == AdminHomeDestination.attendance ||
        key.contains('attendance')) {
      return 10;
    }
    if (destination == AdminHomeDestination.leaves || key.contains('leave')) {
      return 20;
    }
    if (destination == AdminHomeDestination.teachers ||
        key.contains('teacher')) {
      return 30;
    }
    if (destination == AdminHomeDestination.employees ||
        key.contains('employee')) {
      return 40;
    }
    if (destination == AdminHomeDestination.sendNotice ||
        destination == AdminHomeDestination.sentHistory ||
        destination == AdminHomeDestination.inbox ||
        key.contains('notice') ||
        key.contains('notification') ||
        key.contains('sms')) {
      return 50;
    }
    if (destination == AdminHomeDestination.exams) return 60;
    if (destination == AdminHomeDestination.routines ||
        destination == AdminHomeDestination.examRoutine) {
      return 70;
    }
    if (key.contains('exam') || key.contains('result')) return 60;
    if (destination == AdminHomeDestination.diary || key.contains('diary')) {
      return 75;
    }
    if (destination == AdminHomeDestination.classes ||
        key.contains('class') ||
        key.contains('batch')) {
      return 80;
    }
    if (destination == AdminHomeDestination.questions ||
        key.contains('question')) {
      return 85;
    }
    if (destination == AdminHomeDestination.incomeExpenses ||
        key.contains('expense') ||
        key.contains('finance') ||
        key.contains('income')) {
      return 90;
    }
    return 100;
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

  bool _destinationAllowed(
    AdminHomeDestination destination,
    AdminAccessPolicy policy,
  ) {
    switch (destination) {
      case AdminHomeDestination.students:
      case AdminHomeDestination.admissions:
      case AdminHomeDestination.admissionForm:
        return policy.canViewStudents;
      case AdminHomeDestination.parents:
        return policy.canViewParents;
      case AdminHomeDestination.monthlyFees:
      case AdminHomeDestination.dues:
      case AdminHomeDestination.feeTypes:
      case AdminHomeDestination.classFees:
      case AdminHomeDestination.reports:
      case AdminHomeDestination.collectFee:
        return _canOpenFees(policy);
      case AdminHomeDestination.otherFees:
        return policy.canViewIncomeExpense || policy.canViewFees;
      case AdminHomeDestination.profile:
        return true;
      case AdminHomeDestination.studentAttendance:
        return policy.canViewStudentAttendance;
      case AdminHomeDestination.teacherAttendance:
        return policy.canViewTeacherAttendance;
      case AdminHomeDestination.attendance:
        return policy.canViewStudentAttendance ||
            policy.canViewTeacherAttendance;
      case AdminHomeDestination.leaves:
        return policy.canViewLeaves;
      case AdminHomeDestination.sendNotice:
        return canViewNotifications(policy);
      case AdminHomeDestination.sentHistory:
        return canViewNotificationHistory(policy) ||
            canViewNotifications(policy);
      case AdminHomeDestination.inbox:
        return canOpenAdminInbox(policy);
      case AdminHomeDestination.classes:
        return canViewAdminClasses(policy, AdminAction.view);
      case AdminHomeDestination.teachers:
        return canViewAdminTeachers(policy, AdminAction.view);
      case AdminHomeDestination.employees:
        return canViewAdminEmployees(policy, AdminAction.view);
      case AdminHomeDestination.exams:
        return canViewAdminExams(policy, AdminAction.view);
      case AdminHomeDestination.qr:
        return canViewAdminQr(policy, AdminAction.view);
      case AdminHomeDestination.incomeExpenses:
        return canViewAdminExpenses(policy, AdminAction.view);
      case AdminHomeDestination.routines:
      case AdminHomeDestination.diary:
      case AdminHomeDestination.examRoutine:
        return canViewAdminRoutines(policy, AdminAction.view);
      case AdminHomeDestination.questions:
        return canViewAdminQuestions(policy, AdminAction.view);
    }
  }

  List<Widget> _dashboardSections(
    BuildContext context,
    AppLocalizations l10n,
    AdminDashboardProvider admin,
    AdminAccessPolicy policy,
  ) {
    if (admin.isForbidden) {
      return _forbiddenSections(context, l10n, admin, policy);
    }

    if (admin.isLoading && !admin.hasDashboard) {
      return [_dashboardShimmer()];
    }

    if (admin.hasError && !admin.hasDashboard) {
      return [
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
      ];
    }

    if (!admin.hasDashboard) {
      return [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 32.h),
          child: EmptyState(
            message: l10n.translate('admin_no_dashboard_data'),
            icon: Icons.dashboard_outlined,
          ),
        ),
      ];
    }

    final dashboard = admin.dashboard!;
    final canShowFinance =
        policy.canViewIncomeExpense && (dashboard.showFinance ?? true);
    final children = <Widget>[];
    void addSpacing() {
      if (children.isNotEmpty) children.add(SizedBox(height: 20.h));
    }

    if (admin.hasError) {
      children.add(_errorBanner(context, l10n, admin));
      children.add(SizedBox(height: 12.h));
    }

    final metrics = _metricCards(
      context,
      l10n,
      admin,
      policy,
      dashboard,
      canShowFinance,
    );
    if (metrics.isNotEmpty) {
      children.add(AppSectionHeader(title: l10n.translate('admin_overview')));
      children.add(SizedBox(height: 8.h));
      children.add(
        GridView.builder(
          shrinkWrap: true,
          primary: false,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10.h,
            crossAxisSpacing: 10.w,
            mainAxisExtent: 112.h,
          ),
          itemCount: metrics.length,
          itemBuilder: (context, index) => metrics[index],
        ),
      );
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

    final attention = _attentionCards(context, l10n, admin, policy, dashboard);
    if (attention.isNotEmpty) {
      addSpacing();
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

    final recent = admin.recentAdmissions;
    if (policy.canViewStudents && recent.isNotEmpty) {
      addSpacing();
      children.add(
        AppSectionHeader(title: l10n.translate('admin_recent_admissions')),
      );
      children.add(SizedBox(height: 8.h));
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
        GridView.builder(
          shrinkWrap: true,
          primary: false,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10.h,
            crossAxisSpacing: 10.w,
            mainAxisExtent: 112.h,
          ),
          itemCount: 6,
          itemBuilder: (context, index) =>
              LoadingShimmer(borderRadius: BorderRadius.circular(AppRadius.xl)),
        ),
        SizedBox(height: 20.h),
        Align(
          alignment: Alignment.centerLeft,
          child: LoadingShimmer(
            width: 110.w,
            height: 16.h,
            borderRadius: BorderRadius.circular(6.r),
          ),
        ),
        SizedBox(height: 8.h),
        LoadingShimmer(
          height: 130.h,
          width: double.infinity,
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
      ],
    );
  }

  List<Widget> _attentionCards(
    BuildContext context,
    AppLocalizations l10n,
    AdminDashboardProvider admin,
    AdminAccessPolicy policy,
    AdminDashboard dashboard,
  ) {
    final cards = <Widget>[];

    if (policy.canViewLeaves && admin.pendingLeaves != null) {
      final pending = admin.pendingLeaves!;
      cards.add(
        _alertCard(
          context,
          icon: Icons.event_busy_outlined,
          title: l10n.translate('admin_pending_leaves'),
          value: _count(pending),
          warning: pending > 0,
          actionLabel: l10n.translate('view_all'),
          onTap: () =>
              widget.onOpenDestination?.call(AdminHomeDestination.leaves),
        ),
      );
    }

    if (policy.canViewFees) {
      final unpaidCount = admin.unpaidFeesCount;
      final unpaidAmount = admin.unpaidFeesAmount;
      if (unpaidCount != null || unpaidAmount != null) {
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
        policy.canViewStudentAttendance && admin.todayStudentAttendance == null;
    final teacherMissing =
        policy.canViewTeacherAttendance && admin.todayTeacherAttendance == null;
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

  List<Widget> _forbiddenSections(
    BuildContext context,
    AppLocalizations l10n,
    AdminDashboardProvider admin,
    AdminAccessPolicy policy,
  ) {
    final children = <Widget>[
      Container(
        decoration: dashboardCardDecoration(context),
        padding: EdgeInsets.all(20.w),
        child: Column(
          children: [
            Icon(
              Icons.lock_outline_rounded,
              size: 40.sp,
              color: AppColors.mutedOf(context),
            ),
            SizedBox(height: 12.h),
            Text(
              l10n.translate('admin_access_denied'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.inkOf(context),
              ),
            ),
            if ((admin.errorMessage ?? '').trim().isNotEmpty) ...[
              SizedBox(height: 6.h),
              Text(
                localizeAdminError(context, admin.errorMessage!.trim()),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: AppColors.mutedOf(context),
                ),
              ),
            ],
          ],
        ),
      ),
    ];
    return children;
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

  List<Widget> _metricCards(
    BuildContext context,
    AppLocalizations l10n,
    AdminDashboardProvider admin,
    AdminAccessPolicy policy,
    AdminDashboard dashboard,
    bool canShowFinance,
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
        AppMetricCard(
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
      );
    }
    if (policy.canViewTeachers && admin.activeTeachers != null) {
      addCard(
        icon: Icons.school_outlined,
        label: l10n.translate('admin_active_teachers'),
        value: _count(admin.activeTeachers!),
      );
    }
    if (dashboard.totalClasses != null) {
      addCard(
        icon: Icons.class_outlined,
        label: l10n.translate('admin_classes_count'),
        value: _count(dashboard.totalClasses!),
        onTap: () =>
            widget.onOpenDestination?.call(AdminHomeDestination.classes),
      );
    }
    if (dashboard.totalSubjects != null) {
      addCard(
        icon: Icons.menu_book_outlined,
        label: l10n.translate('admin_subjects_count'),
        value: _count(dashboard.totalSubjects!),
      );
    }
    if (policy.canViewStudents && dashboard.newAdmissions != null) {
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
        onTap: () => widget.onOpenDestination?.call(AdminHomeDestination.exams),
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

    if (policy.canViewFees) {
      if (admin.todayFeesCollected != null) {
        addCard(
          icon: Icons.payments_outlined,
          label: l10n.translate('admin_fees_today'),
          value: _money(admin.todayFeesCollected!),
        );
      }
      if (admin.monthFeesCollected != null) {
        addCard(
          icon: Icons.account_balance_wallet_outlined,
          label: l10n.translate('admin_fees_this_month'),
          value: _money(admin.monthFeesCollected!),
        );
      }
    }

    if (canShowFinance) {
      if (admin.monthIncome != null) {
        addCard(
          icon: Icons.trending_up_rounded,
          label: l10n.translate('admin_income_month'),
          value: _money(admin.monthIncome!),
        );
      }
      if (admin.monthExpense != null) {
        addCard(
          icon: Icons.trending_down_rounded,
          label: l10n.translate('admin_expense_month'),
          value: _money(admin.monthExpense!),
          warning: true,
        );
      }
      if (admin.netBalance != null) {
        addCard(
          icon: Icons.account_balance_outlined,
          label: l10n.translate('admin_net_balance'),
          value: _money(admin.netBalance!),
          warning: admin.netBalance! < 0,
        );
      }
    }

    return cards;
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

  static String? _admissionSubtitle(AdminRecentAdmission admission) {
    final parts = [admission.className, admission.date]
        .whereType<String>()
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList(growable: false);
    return parts.isEmpty ? null : parts.join(' · ');
  }

  static IconData _iconForMenu(AdminMenuItem item) {
    final key = '${item.label ?? ''} ${item.icon ?? ''} ${item.apiPath ?? ''}'
        .toLowerCase();
    if (key.contains('student') || key.contains('admission')) {
      return Icons.groups_outlined;
    }
    if (key.contains('teacher') || key.contains('employee')) {
      return Icons.school_outlined;
    }
    if (key.contains('attendance')) return Icons.fact_check_outlined;
    if (key.contains('fee') || key.contains('due')) {
      return Icons.payments_outlined;
    }
    if (key.contains('expense') || key.contains('finance')) {
      return Icons.account_balance_outlined;
    }
    if (key.contains('leave')) return Icons.event_busy_outlined;
    if (key.contains('parent')) return Icons.family_restroom_outlined;
    if (key.contains('diary')) return Icons.menu_book_outlined;
    if (key.contains('routine')) return Icons.calendar_view_week_outlined;
    if (key.contains('exam') || key.contains('result')) {
      return Icons.assignment_outlined;
    }
    if (key.contains('notice') || key.contains('notification')) {
      return Icons.notifications_outlined;
    }
    if (key.contains('dashboard')) return Icons.dashboard_outlined;
    if (key.contains('profile') || key.contains('account')) {
      return Icons.person_outline;
    }
    return Icons.apps_outlined;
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

class _HomeModuleEntry {
  final AdminMenuItem item;
  final AdminHomeDestination? destination;
  final int order;

  const _HomeModuleEntry({
    required this.item,
    required this.destination,
    required this.order,
  });
}
