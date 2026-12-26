import '../../../../shared/widgets/loading_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../app/providers/language_provider.dart';
import '../../../../app/router/app_router.dart';
import '../../../../app/theme/providers/auth_provider.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_bottom_nav.dart';
import '../../../../shared/widgets/animated_dialog.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/dashboard_header.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../core/services/logout_service.dart';
import '../../utils/admin_drawer_menu.dart';
import '../widgets/admin_drawer_scope.dart';
import '../widgets/admin_navigation_drawer.dart';
import '../../data/services/admin_fees_service.dart';
import '../../data/services/admin_students_service.dart';
import '../../models/admin_session.dart';
import '../../providers/admin_session_provider.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_module_access.dart';
import '../../utils/admin_navigation.dart';
import '../../utils/admin_v1_access.dart';
import '../widgets/admin_form_widgets.dart';
import '../../providers/admin_dashboard_provider.dart';
import 'admin_admission_form_screen.dart';
import 'admin_admission_receipt_screen.dart';
import 'admin_attendance_screen.dart';
import 'admin_fee_collect_screen.dart';
import 'admin_classes_screen.dart';
import 'admin_sessions_screen.dart';
import 'admin_subjects_screen.dart';
import 'admin_exams_screen.dart';
import 'admin_fees_screen.dart';
import 'admin_home_screen.dart';
import 'admin_inbox_screen.dart';
import 'admin_leave_screen.dart';
import 'admin_notices_screen.dart';
import 'admin_profile_screen.dart';
import 'admin_qr_screen.dart';
import 'admin_questions_screen.dart';
import 'admin_routines_screen.dart';
import 'admin_student_progress_screen.dart';
import 'admin_staff_list_screen.dart';
import 'admin_students_screen.dart';

class AdminShellScreen extends StatefulWidget {
  final AdminFeesService? feesService;

  const AdminShellScreen({super.key, this.feesService});

  @override
  State<AdminShellScreen> createState() => _AdminShellScreenState();
}

class _AdminShellScreenState extends State<AdminShellScreen>
    with WidgetsBindingObserver {
  int _currentIndex = 0;
  String _currentTabKey = 'home';
  bool _handlingExpiry = false;
  AdminNavigationRequest? _navigationRequest;
  int _navigationSequence = 0;
  bool _pushWarningShown = false;
  AdminSessionProvider? _sessionProvider;
  LanguageProvider? _languageProvider;
  String? _languageCode;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String? _expandedGroupId;
  bool _expansionChosen = false;
  AdminHomeDestination? _currentDestination;
  String? _drawerAccountKey;
  final Set<String> _mountedTabKeys = {'home'};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    final provider = _sessionProvider;
    if (provider == null || provider.session == null) return;
    provider.refreshSession();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final provider = context.read<AdminSessionProvider>();
    if (!identical(provider, _sessionProvider)) {
      _sessionProvider?.removeListener(_onSessionChanged);
      _sessionProvider = provider;
      provider.addListener(_onSessionChanged);
    }
    final language = context.read<LanguageProvider>();
    if (!identical(language, _languageProvider)) {
      _languageProvider?.removeListener(_onLanguageChanged);
      _languageProvider = language;
      _languageCode = language.currentLocale.languageCode;
      language.addListener(_onLanguageChanged);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sessionProvider?.removeListener(_onSessionChanged);
    _languageProvider?.removeListener(_onLanguageChanged);
    super.dispose();
  }

  void _onLanguageChanged() {
    final code = _languageProvider?.currentLocale.languageCode;
    if (code == null || code == _languageCode) return;
    _languageCode = code;
    final session = _sessionProvider;
    if (session == null || session.session == null) return;
    session.refreshSession();
  }

  Future<void> _bootstrap() async {
    if (!mounted) return;
    final provider = context.read<AdminSessionProvider>();
    if (!provider.isLoading) {
      await provider.initialize();
    }
    if (!mounted) return;
    if (provider.isSessionExpired) {
      await _handleExpired();
    }
  }

  void _onSessionChanged() {
    final provider = _sessionProvider;
    if (provider != null && provider.isSessionExpired) {
      _handleExpired();
    }
    _showPushWarning();
  }

  void _showPushWarning() {
    final provider = _sessionProvider;
    if (provider == null || !mounted || _pushWarningShown) return;
    if (provider.deviceTokenWarning == null &&
        provider.deviceTokenResult?.shouldReport != true) {
      return;
    }
    final warning = provider.takeDeviceTokenWarning();
    if (warning == null) return;
    _pushWarningShown = true;
    final l10n = AppLocalizations.of(context);
    final message = warning.trim().isEmpty
        ? (l10n?.translate('admin_push_token_failed') ??
              'Push notifications could not be enabled.')
        : localizeAdminError(context, warning);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) showAdminSnack(context, message);
    });
  }

  Future<void> _openPushed(Widget page) async {
    final session = _sessionProvider?.session;
    await Navigator.of(
      context,
    ).push<Object?>(MaterialPageRoute(builder: (_) => page));
    if (!mounted || session == null) return;
    await context.read<AdminDashboardProvider>().load(
      session: _sessionProvider?.session ?? session,
      force: true,
    );
  }

  bool _openDailyDestination(AdminHomeDestination destination) {
    final session = _sessionProvider?.session;
    if (session == null) return true;
    final policy = AdminAccessPolicy(session);
    switch (destination) {
      case AdminHomeDestination.studentAttendance:
        _openPushed(
          AdminAttendanceScreen(
            session: session,
            initialKind: AdminAttendanceKind.student,
          ),
        );
        return true;
      case AdminHomeDestination.teacherAttendance:
        _openPushed(
          AdminAttendanceScreen(
            session: session,
            initialKind: AdminAttendanceKind.teacher,
          ),
        );
        return true;
      case AdminHomeDestination.attendance:
        _openPushed(
          AdminAttendanceScreen(
            session: session,
            initialKind: policy.canViewStudentAttendance
                ? AdminAttendanceKind.student
                : AdminAttendanceKind.teacher,
          ),
        );
        return true;
      case AdminHomeDestination.leaves:
        _openPushed(AdminLeaveScreen(session: session));
        return true;
      case AdminHomeDestination.sendNotice:
        _openPushed(
          AdminNoticesScreen(
            session: session,
            historyOnly: !canSendNotifications(policy, AdminAction.create),
          ),
        );
        return true;
      case AdminHomeDestination.sentHistory:
        _openPushed(AdminNoticesScreen(session: session, historyOnly: true));
        return true;
      case AdminHomeDestination.classes:
        if (!canViewAdminClasses(policy, AdminAction.view)) return false;
        _openPushed(AdminClassesScreen(session: session));
        return true;
      case AdminHomeDestination.sessions:
        if (!canViewAdminSessions(policy, AdminAction.view)) return false;
        _openPushed(AdminSessionsScreen(session: session));
        return true;
      case AdminHomeDestination.subjects:
        if (!canViewAdminClasses(policy, AdminAction.view)) return false;
        _openPushed(AdminSubjectsScreen(session: session));
        return true;
      case AdminHomeDestination.teachers:
        if (!canViewAdminTeachers(policy, AdminAction.view)) return false;
        _openPushed(
          AdminStaffListScreen(session: session, kind: AdminStaffKind.teacher),
        );
        return true;
      case AdminHomeDestination.employees:
        if (!canViewAdminEmployees(policy, AdminAction.view)) return false;
        _openPushed(
          AdminStaffListScreen(session: session, kind: AdminStaffKind.employee),
        );
        return true;
      case AdminHomeDestination.exams:
        if (!canViewAdminExams(policy, AdminAction.view)) return false;
        _openPushed(AdminExamsScreen(session: session));
        return true;
      case AdminHomeDestination.qr:
        if (!canViewAdminQr(policy, AdminAction.view)) return false;
        _openPushed(AdminQrScreen(session: session));
        return true;
      case AdminHomeDestination.routines:
        if (!canViewAdminRoutines(policy, AdminAction.view)) return false;
        _openPushed(AdminRoutinesScreen(session: session));
        return true;
      case AdminHomeDestination.diary:
        if (!canViewAdminRoutines(policy, AdminAction.view)) return false;
        _openPushed(AdminRoutinesScreen(session: session, initialTab: 'diary'));
        return true;
      case AdminHomeDestination.examRoutine:
        if (!canViewAdminRoutines(policy, AdminAction.view)) return false;
        _openPushed(AdminRoutinesScreen(session: session, initialTab: 'exam'));
        return true;
      case AdminHomeDestination.questions:
        if (!canViewAdminQuestions(policy, AdminAction.view)) return false;
        _openPushed(AdminQuestionsScreen(session: session));
        return true;
      case AdminHomeDestination.studentProgress:
        if (!canViewStudentProgress(policy)) return false;
        _openPushed(AdminStudentProgressScreen(session: session));
        return true;
      case AdminHomeDestination.inbox:
        _openPushed(AdminInboxScreen(session: session));
        return true;
      default:
        return false;
    }
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  void _closeDrawer() {
    final scaffold = _scaffoldKey.currentState;
    if (scaffold?.isDrawerOpen ?? false) scaffold!.closeDrawer();
  }

  Future<void> _logoutFromDrawer() async {
    _closeDrawer();
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await AnimatedDialog.show<bool>(
      context: context,
      title: l10n.translate('logout'),
      message: l10n.translate('are_you_sure_logout'),
      icon: Icons.logout_rounded,
      iconColor: AppColors.error,
      confirmText: l10n.translate('logout'),
      cancelText: l10n.translate('cancel'),
      isDestructive: true,
      confirmColor: AppColors.error,
      onConfirm: () => Navigator.of(context).pop(true),
      onCancel: () => Navigator.of(context).pop(false),
    );
    if (confirmed == true && mounted) {
      await LogoutService.logout(context);
    }
  }

  String? _initialExpandedGroup(
    List<AdminDrawerNode> nodes,
    String currentTab,
  ) {
    if (_expansionChosen) {
      if (_expandedGroupId == null) return null;
      if (nodes.any((node) => node.id == _expandedGroupId)) {
        return _expandedGroupId;
      }
    }
    final destination = _currentDestination;
    if (destination != null) {
      for (final node in nodes) {
        if (node.isExpandable && node.containsDestination(destination)) {
          return node.id;
        }
      }
    }
    final AdminDrawerGroup? tabGroup = switch (currentTab) {
      'students' => AdminDrawerGroup.people,
      'fees' => AdminDrawerGroup.fees,
      _ => null,
    };
    if (tabGroup != null) {
      for (final node in nodes) {
        if (node.isExpandable && node.group == tabGroup) return node.id;
      }
    }
    for (final node in nodes) {
      if (node.isExpandable && node.group == AdminDrawerGroup.daily) {
        return node.id;
      }
    }
    return null;
  }

  bool _openPushedDestination(
    AdminHomeDestination destination, {
    String? admissionId,
  }) {
    final session = _sessionProvider?.session;
    if (session == null) return false;
    final policy = AdminAccessPolicy(session);
    final receiptId = admissionId?.trim() ?? '';
    if (destination == AdminHomeDestination.admissionForm &&
        canManageStudents(policy, AdminAction.create)) {
      _openAdmissionPage(
        AdminAdmissionFormScreen(
          session: session,
          service: AdminStudentsService(),
        ),
        tab: 'students',
        section: null,
      );
      return true;
    }
    if (destination == AdminHomeDestination.admissions &&
        receiptId.isNotEmpty) {
      _openAdmissionPage(
        AdminAdmissionReceiptScreen(
          admissionId: receiptId,
          session: session,
          service: AdminStudentsService(),
        ),
        tab: 'students',
        section: null,
      );
      return true;
    }
    if (destination == AdminHomeDestination.collectFee &&
        _canOpenCollect(session)) {
      _openCollectPage(session, tab: 'fees', section: 'collect');
      return true;
    }
    return false;
  }

  void _openDestination(
    AdminHomeDestination destination, {
    String? admissionId,
    String? month,
    int? year,
    String? status,
    String? accountingTab,
    bool allPeriods = false,
  }) {
    if (_openPushedDestination(destination, admissionId: admissionId)) return;
    setState(() => _currentDestination = destination);
    if (_openDailyDestination(destination)) return;
    final tabs = _sessionProvider?.session == null
        ? const <_AdminTab>[]
        : _tabs(_sessionProvider!.session!, AppLocalizations.of(context)!);
    String tab;
    String? section;
    switch (destination) {
      case AdminHomeDestination.students:
        tab = 'students';
        section = 'students';
      case AdminHomeDestination.admissions:
        tab = 'students';
        section = 'admissions';
      case AdminHomeDestination.parents:
        tab = 'students';
        section = 'parents';
      case AdminHomeDestination.admissionForm:
        tab = 'students';
        section = 'students';
      case AdminHomeDestination.monthlyFees:
        tab = 'fees';
        section = 'monthly';
      case AdminHomeDestination.dues:
        tab = 'fees';
        section = 'dues';
      case AdminHomeDestination.otherFees:
        tab = 'fees';
        section = 'other';
      case AdminHomeDestination.incomeExpenses:
        tab = 'fees';
        section = 'accounting';
      case AdminHomeDestination.feeTypes:
        tab = 'fees';
        section = 'types';
      case AdminHomeDestination.classFees:
        tab = 'fees';
        section = 'class_fees';
      case AdminHomeDestination.reports:
        tab = 'fees';
        section = 'reports';
      case AdminHomeDestination.collectFee:
        tab = 'fees';
        section = 'collect';
      case AdminHomeDestination.profile:
        tab = 'profile';
      case AdminHomeDestination.studentAttendance:
      case AdminHomeDestination.teacherAttendance:
      case AdminHomeDestination.attendance:
      case AdminHomeDestination.leaves:
      case AdminHomeDestination.sendNotice:
      case AdminHomeDestination.sentHistory:
      case AdminHomeDestination.classes:
      case AdminHomeDestination.sessions:
      case AdminHomeDestination.subjects:
      case AdminHomeDestination.teachers:
      case AdminHomeDestination.employees:
      case AdminHomeDestination.exams:
      case AdminHomeDestination.qr:
      case AdminHomeDestination.routines:
      case AdminHomeDestination.diary:
      case AdminHomeDestination.examRoutine:
      case AdminHomeDestination.questions:
      case AdminHomeDestination.studentProgress:
      case AdminHomeDestination.inbox:
        return;
    }
    final index = tabs.indexWhere((item) => item.key == tab);
    if (index < 0) return;

    setState(() {
      _currentIndex = index;
      _currentTabKey = tab;
      _navigationSequence++;
      _navigationRequest = AdminNavigationRequest(
        tab: tab,
        section: section,
        admissionId: admissionId,
        openAdmissionForm: false,
        sequence: _navigationSequence,
        month: month,
        year: year,
        status: status,
        accountingTab: accountingTab,
        allPeriods: allPeriods,
      );
    });
  }

  /// Matches the collect permission used by [AdminFeesScreen].
  bool _canOpenCollect(AdminSession session) {
    final policy = AdminAccessPolicy(session);
    final features = session.features
        .map(
          (feature) =>
              feature.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), ''),
        )
        .toSet();
    final feeFeature = const ['fee_collection', 'Fee collection', 'fees'].any(
      (name) => features.contains(
        name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), ''),
      ),
    );
    final paths = <String>[];
    void collect(List<AdminMenuItem> items) {
      for (final item in items) {
        if (item.isLink) paths.add((item.apiPath ?? '').toLowerCase());
        collect(item.children);
      }
    }

    collect(session.menu);
    const fragments = [
      '/monthly-fees',
      '/fee-collection',
      '/fees',
      '/fee-types',
    ];
    final menuContains =
        paths.isEmpty ||
        paths.any(
          (path) =>
              !policy.isRouteDenied(path) &&
              fragments.any((fragment) => path.contains(fragment)),
        );
    final canViewFees =
        feeFeature && canManageFees(policy, AdminAction.view) && menuContains;
    return canViewFees && canManageFees(policy, AdminAction.create);
  }

  Future<void> _openAdmissionPage(
    Widget page, {
    required String tab,
    required String? section,
  }) async {
    final changed = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => page));
    if (!mounted) return;
    if (changed == true) {
      setState(() {
        _navigationSequence++;
        _navigationRequest = AdminNavigationRequest(
          tab: tab,
          section: section,
          refreshLists: true,
          sequence: _navigationSequence,
        );
      });
    }
    final session = _sessionProvider?.session;
    if (session != null) {
      await context.read<AdminDashboardProvider>().load(
        session: session,
        force: true,
      );
    }
  }

  Future<void> _openCollectPage(
    AdminSession session, {
    required String tab,
    required String? section,
  }) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminFeeCollectScreen(
          session: session,
          service: widget.feesService ?? AdminFeesService(),
        ),
      ),
    );
    if (!mounted) return;
    if (changed == true) {
      setState(() {
        _navigationSequence++;
        _navigationRequest = AdminNavigationRequest(
          tab: tab,
          section: section,
          refreshLists: true,
          sequence: _navigationSequence,
        );
      });
    }
    await context.read<AdminDashboardProvider>().load(
      session: _sessionProvider?.session ?? session,
      force: true,
    );
  }

  Future<void> _handleExpired() async {
    if (_handlingExpiry || !mounted) return;
    _handlingExpiry = true;
    try {
      final auth = context.read<AuthProvider>();
      if (auth.isAuthenticated) {
        await auth.forceLogout();
      }
    } catch (_) {}
    if (mounted) {
      context.go(AppRouter.login);
    }
  }

  Future<void> _retry() async {
    final provider = context.read<AdminSessionProvider>();
    await provider.initialize();
    if (mounted && provider.isSessionExpired) {
      await _handleExpired();
    }
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminSessionProvider>();
    final l10n = AppLocalizations.of(context)!;
    final session = admin.session;

    if (session == null) {
      if (LogoutService.isLoggingOut.value) {
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        );
      }
      if (admin.hasError && admin.isInitialized && !admin.isLoading) {
        return _messageScaffold(
          l10n,
          ErrorState(
            message: localizeAdminError(
              context,
              admin.errorMessage ?? l10n.translate('admin_session_unavailable'),
            ),
            onRetry: _retry,
          ),
        );
      }
      return _loadingScaffold();
    }

    final tabs = _tabs(session, l10n);
    var clampedIndex = tabs.indexWhere((tab) => tab.key == _currentTabKey);
    if (clampedIndex < 0) {
      // The selected tab is no longer available, for example after the plan
      // stopped including Fees. Return to Home.
      clampedIndex = 0;
      _currentIndex = 0;
      _currentTabKey = 'home';
      _currentDestination = null;
    } else if (clampedIndex != _currentIndex) {
      _currentIndex = clampedIndex;
    }

    final accountKey = '${session.user.id}|${session.school.id}';
    if (_drawerAccountKey != accountKey) {
      _drawerAccountKey = accountKey;
      _expandedGroupId = null;
      _expansionChosen = false;
      _currentDestination = null;
      _mountedTabKeys
        ..clear()
        ..add('home');
    }
    final drawerNodes = buildAdminDrawerMenu(session);
    final currentTab = tabs[clampedIndex].key;
    _mountedTabKeys.add(currentTab);
    final expandedGroupId = _initialExpandedGroup(drawerNodes, currentTab);

    return AdminDrawerScope(
      openDrawer: _openDrawer,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        drawer: AdminNavigationDrawer(
          session: session,
          nodes: drawerNodes,
          expandedGroupId: expandedGroupId,
          currentDestination: _currentDestination,
          homeSelected: currentTab == 'home' && _currentDestination == null,
          profileSelected: currentTab == 'profile',
          currentTab: currentTab,
          onExpandedGroupChanged: (id) {
            setState(() {
              _expandedGroupId = id;
              _expansionChosen = true;
            });
          },
          onOpenDestination: _openDestination,
          onOpenHome: () {
            setState(() {
              _currentIndex = 0;
              _currentTabKey = 'home';
              _currentDestination = null;
            });
          },
          onClose: _closeDrawer,
          onLogout: _logoutFromDrawer,
        ),
        body: Column(
          children: [
            if (admin.errorMessage != null) _syncBanner(context, admin, l10n),
            Expanded(
              child: IndexedStack(
                index: clampedIndex,
                children: [
                  for (final tab in tabs)
                    KeyedSubtree(
                      key: ValueKey(tab.key),
                      child: _mountedTabKeys.contains(tab.key)
                          ? tab.page
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: AppBottomNav(
          selectedIndex: clampedIndex,
          onSelected: (index) => setState(() {
            _currentIndex = index;
            if (index >= 0 && index < tabs.length) {
              _currentTabKey = tabs[index].key;
            }
            _currentDestination = null;
          }),
          items: [
            for (final tab in tabs)
              AppBottomNavItem(icon: tab.icon, label: tab.label),
          ],
        ),
      ),
    );
  }

  Widget _loadingScaffold() {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: DashboardHeaderLayout(
        header: const DashboardHeaderSkeleton(),
        bodyBuilder: (context, topInset) {
          return ListView(
            padding: EdgeInsets.fromLTRB(16.w, 8.h + topInset, 16.w, 24.h),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: LoadingShimmer(
                  width: 150.w,
                  height: 16.h,
                  borderRadius: BorderRadius.circular(6.r),
                ),
              ),
              SizedBox(height: 12.h),
              for (var i = 0; i < 2; i++) ...[
                Row(
                  children: [
                    Expanded(
                      child: LoadingShimmer(
                        height: 112.h,
                        borderRadius: BorderRadius.circular(18.r),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: LoadingShimmer(
                        height: 112.h,
                        borderRadius: BorderRadius.circular(18.r),
                      ),
                    ),
                  ],
                ),
                if (i == 0) SizedBox(height: 10.h),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _messageScaffold(AppLocalizations l10n, Widget child) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('admin_panel'),
            showBackButton: false,
          ),
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _syncBanner(
    BuildContext context,
    AdminSessionProvider admin,
    AppLocalizations l10n,
  ) {
    final error = admin.errorMessage == null
        ? ''
        : localizeAdminError(context, admin.errorMessage);
    final message = admin.isUsingCachedSession
        ? '${l10n.translate('admin_showing_saved_data')} $error'.trim()
        : error;

    return Container(
      width: double.infinity,
      color: AppColors.warningContainerOf(context),
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 8.w, 8.h),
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
              message,
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.onWarningContainerOf(context),
              ),
            ),
          ),
          TextButton(
            onPressed: admin.isLoading ? null : _retry,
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

  List<_AdminTab> _tabs(AdminSession session, AppLocalizations l10n) {
    final policy = AdminAccessPolicy(session);
    final canViewStudentsArea = policy.canViewStudents || policy.canViewParents;
    final canOpenFeeArea =
        policy.canViewFees ||
        policy.canViewIncomeExpense ||
        (canManageFees(policy, AdminAction.view) &&
            !policy.isRouteDenied('/admin/monthly-fees') &&
            session.features.any(
              (feature) =>
                  const {'fee_collection', 'feecollection', 'fees'}.contains(
                    feature.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), ''),
                  ),
            ));
    return [
      _AdminTab(
        key: 'home',
        label: l10n.translate('home'),
        icon: Icons.home_outlined,
        page: AdminHomeScreen(
          session: session,
          onOpenDestination:
              (destination, {month, year, status, accountingTab, allPeriods}) =>
                  _openDestination(
                    destination,
                    month: month,
                    year: year,
                    status: status,
                    accountingTab: accountingTab,
                    allPeriods: allPeriods ?? false,
                  ),
          onOpenAdmission: (id) => _openDestination(
            AdminHomeDestination.admissions,
            admissionId: id,
          ),
        ),
      ),
      if (canViewStudentsArea)
        _AdminTab(
          key: 'students',
          label: l10n.translate('students'),
          icon: Icons.groups_outlined,
          page: AdminStudentsScreen(
            session: session,
            navigationRequest: _navigationRequest?.tab == 'students'
                ? _navigationRequest
                : null,
          ),
        ),
      if (canOpenFeeArea)
        _AdminTab(
          key: 'fees',
          label: l10n.translate('fees'),
          icon: Icons.payments_outlined,
          page: AdminFeesScreen(
            session: session,
            service: widget.feesService,
            navigationRequest: _navigationRequest?.tab == 'fees'
                ? _navigationRequest
                : null,
          ),
        ),
      _AdminTab(
        key: 'profile',
        label: l10n.translate('profile'),
        icon: Icons.person_outline,
        page: const AdminProfileScreen(),
      ),
    ];
  }
}

class _AdminTab {
  final String key;
  final String label;
  final IconData icon;
  final Widget page;

  const _AdminTab({
    required this.key,
    required this.label,
    required this.icon,
    required this.page,
  });
}
