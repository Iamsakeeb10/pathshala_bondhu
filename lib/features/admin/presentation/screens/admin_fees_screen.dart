import '../../../../shared/widgets/loading_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/app_search_field.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/app_surface_dropdown.dart';
import '../../models/admin_form_models.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../data/services/admin_fees_service.dart';
import '../../data/services/admin_v1_service.dart';
import '../../models/admin_fees.dart';
import '../../models/admin_session.dart';
import '../../providers/admin_fees_providers.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_module_access.dart';
import '../../utils/admin_navigation.dart';
import '../widgets/admin_drawer_scope.dart';
import '../widgets/admin_fee_widgets.dart';
import '../widgets/admin_menu_button.dart';
import '../widgets/admin_form_widgets.dart';
import 'admin_class_fee_form_screen.dart';
import 'admin_fee_collect_screen.dart';
import 'admin_fee_reminder_screen.dart';
import 'admin_fee_reports_screen.dart';
import 'admin_expenses_screen.dart';
import 'admin_fee_type_form_screen.dart';
import 'admin_monthly_fee_receipt_screen.dart';
import 'admin_other_fee_form_screen.dart';
import 'admin_other_fee_receipt_screen.dart';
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

class AdminFeesScreen extends StatefulWidget {
  final AdminSession session;
  final AdminFeesService? service;
  final AdminV1Service? v1Service;
  final AdminNavigationRequest? navigationRequest;

  const AdminFeesScreen({
    super.key,
    required this.session,
    this.service,
    this.v1Service,
    this.navigationRequest,
  });

  @override
  State<AdminFeesScreen> createState() => _AdminFeesScreenState();
}

class _AdminFeesScreenState extends State<AdminFeesScreen> {
  late final AdminFeesService _service;
  late final AdminMonthlyFeesProvider _monthlyProvider;
  late final AdminUnpaidFeesProvider _unpaidProvider;
  late final AdminOtherFeesProvider _otherProvider;
  late final AdminFeeTypesProvider _typesProvider;
  late final AdminClassFeesProvider _classFeesProvider;

  final _monthlySearchController = TextEditingController();
  final _duesSearchController = TextEditingController();
  final _otherSearchController = TextEditingController();

  String _section = 'monthly';
  bool _monthlyInitialized = false;
  bool _duesInitialized = false;
  bool _otherInitialized = false;
  bool _typesInitialized = false;
  bool _classFeesInitialized = false;
  bool _sectionAdjusted = false;
  int? _handledNavigation;

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);
  bool get _canViewFees =>
      _feeFeature &&
      _feePermission &&
      _menuContains(const [
        '/monthly-fees',
        '/fee-collection',
        '/fees',
        '/fee-types',
      ]);

  bool _routeVisible(String path) {
    return !_policy.isRouteDenied(path);
  }

  bool _hasFeature(List<String> names) {
    final features = widget.session.features
        .map(
          (feature) =>
              feature.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), ''),
        )
        .toSet();
    return names.any(
      (name) => features.contains(
        name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), ''),
      ),
    );
  }

  bool _menuContains(List<String> fragments) {
    final paths = <String>[];
    void collect(List<AdminMenuItem> items) {
      for (final item in items) {
        if (item.isLink) paths.add((item.apiPath ?? '').toLowerCase());
        collect(item.children);
      }
    }

    collect(widget.session.menu);
    if (paths.isEmpty) return true;
    return paths.any(
      (path) =>
          !_policy.isRouteDenied(path) &&
          fragments.any((fragment) => path.contains(fragment)),
    );
  }

  bool get _feeFeature =>
      _hasFeature(const ['fee_collection', 'Fee collection', 'fees']);
  bool get _financeFeature => _hasFeature(const [
    'expenses_finance',
    'Expenses & finance',
    'expenses',
    'finance',
  ]);
  bool get _feePermission => canManageFees(_policy, AdminAction.view);

  bool get _canViewMonthly =>
      _canViewFees && _routeVisible('/admin/monthly-fees');
  bool get _canViewDues =>
      _canViewFees && _routeVisible('/admin/monthly-fees/unpaid');
  bool get _canViewTypes => _canViewFees && _routeVisible('/admin/fee-types');
  bool get _canViewClassFees =>
      _canViewFees && _routeVisible('/admin/monthly-fee-amounts');
  bool get _canViewReports =>
      _canViewFees &&
      (_routeVisible('/admin/monthly-fees/class-report') ||
          _routeVisible('/admin/monthly-fees/student-report'));

  bool get _canAddFees =>
      _canViewFees && canManageFees(_policy, AdminAction.create);
  bool get _canEditFees =>
      _policy.canViewFees && canManageFees(_policy, AdminAction.edit);
  bool get _canViewFinance =>
      _policy.canSeeFinance &&
      _financeFeature &&
      canManageFinances(_policy, AdminAction.view) &&
      _menuContains(const ['/finances', '/expenses', '/income']) &&
      _routeVisible('/admin/finances');
  bool get _canViewAccounting =>
      _policy.canSeeFinance &&
      _financeFeature &&
      canManageFinances(_policy, AdminAction.view) &&
      _menuContains(const ['/finances', '/expenses', '/income']) &&
      (_routeVisible('/admin/finances') || _routeVisible('/admin/expenses'));
  bool get _canAddFinance =>
      _policy.canSeeFinance &&
      _feeFeature &&
      canManageFees(_policy, AdminAction.create) &&
      _routeVisible('/admin/fee-collections');
  bool get _canRemind =>
      _policy.canSeeFinance &&
      canSendNotifications(_policy, AdminAction.create) &&
      _routeVisible('/admin/notifications/send');

  List<String> get _sections {
    return [
      if (_canViewMonthly) 'monthly',
      if (_canViewDues) 'dues',
      if (_canViewFinance) 'other',
      if (_canViewAccounting) 'accounting',
      if (_canViewTypes) 'types',
      if (_canViewClassFees) 'class_fees',
      if (_canViewReports) 'reports',
    ];
  }

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminFeesService();
    _monthlyProvider = AdminMonthlyFeesProvider(service: _service);
    _unpaidProvider = AdminUnpaidFeesProvider(service: _service);
    _otherProvider = AdminOtherFeesProvider(service: _service);
    _typesProvider = AdminFeeTypesProvider(service: _service);
    _classFeesProvider = AdminClassFeesProvider(service: _service);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _initialize();
      await _applyNavigation();
    });
  }

  @override
  void didUpdateWidget(covariant AdminFeesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session.user.id != widget.session.user.id) {
      _sectionAdjusted = false;
      _initialize();
    }
    if (oldWidget.navigationRequest?.sequence !=
        widget.navigationRequest?.sequence) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _applyNavigation());
    }
  }

  Future<void> _applyNavigation() async {
    final request = widget.navigationRequest;
    if (!mounted || request == null || request.sequence == _handledNavigation) {
      return;
    }
    _handledNavigation = request.sequence;
    final section = request.section;
    if (section == 'collect') {
      if (_canAddFees && _canViewFees) await _openCollect();
      return;
    }
    if (section != null && _sections.contains(section)) {
      if (section != _section) setState(() => _section = section);
      await _ensureSectionLoaded(section);
    }
  }

  @override
  void dispose() {
    _monthlySearchController.dispose();
    _duesSearchController.dispose();
    _otherSearchController.dispose();
    _monthlyProvider.dispose();
    _unpaidProvider.dispose();
    _otherProvider.dispose();
    _typesProvider.dispose();
    _classFeesProvider.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    if (!mounted) return;
    final sections = _sections;
    if (sections.isEmpty) return;
    if (!_sectionAdjusted) {
      _sectionAdjusted = true;
      _section = sections.first;
    }
    await _ensureSectionLoaded(_section);
  }

  Future<void> _ensureSectionLoaded(
    String section, {
    bool force = false,
  }) async {
    if (!mounted) return;
    switch (section) {
      case 'monthly':
        if (force || !_monthlyInitialized) {
          _monthlyInitialized = true;
          await Future.wait([
            _monthlyProvider.initialize(),
            _monthlyProvider.loadClasses(),
          ]);
        }
        break;
      case 'dues':
        if (force || !_duesInitialized) {
          _duesInitialized = true;
          await _unpaidProvider.initialize();
        }
        break;
      case 'other':
        if (force || !_otherInitialized) {
          _otherInitialized = true;
          await _otherProvider.initialize();
        }
        break;
      case 'accounting':
        break;
      case 'types':
        if (force || !_typesInitialized) {
          _typesInitialized = true;
          await _typesProvider.initialize();
        }
        break;
      case 'class_fees':
        if (force || !_classFeesInitialized) {
          _classFeesInitialized = true;
          await _classFeesProvider.initialize();
        }
        break;
    }
  }

  Future<void> _selectSection(String section) async {
    if (section == _section) return;
    setState(() => _section = section);
    await _ensureSectionLoaded(section);
  }

  Future<void> _openCollect({
    String? feeId,
    AdminMonthlyFee? fee,
    String? month,
    int? year,
    String? studentId,
    String? classId,
    bool collectFromDues = false,
    List<AdminMonthlyFee> dueRecords = const [],
  }) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminFeeCollectScreen(
          session: widget.session,
          feeId: feeId,
          initialFee: fee,
          initialMonth: month,
          initialYear: year,
          initialStudentId: studentId,
          initialClassId: classId,
          service: _service,
          collectFromDues: collectFromDues,
          dueRecords: dueRecords,
        ),
      ),
    );
    if (changed == true && mounted) {
      _monthlyInitialized = false;
      _duesInitialized = false;
      await _ensureSectionLoaded(_section, force: true);
    }
  }

  Future<void> _openMonthlyReceipt(AdminMonthlyFee fee) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminMonthlyFeeReceiptScreen(
          session: widget.session,
          feeId: fee.id,
          initialFee: fee,
          service: _service,
        ),
      ),
    );
    if (!mounted) return;
    _monthlyInitialized = false;
    _duesInitialized = false;
    await _ensureSectionLoaded(_section, force: true);
  }

  Future<void> _openReminder({
    String? classId,
    String? month,
    int? year,
    List<AdminMonthlyFee> unpaid = const [],
  }) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminFeeReminderScreen(
          session: widget.session,
          initialClassId: classId,
          initialMonth: month,
          initialYear: year,
          unpaidFees: unpaid,
          service: _service,
        ),
      ),
    );
  }

  void _openDueCollection(AdminMonthlyFee fee) {
    final records = _unpaidProvider.allItems.where((item) {
      return item.studentId == fee.studentId &&
          (fee.paymentYear == null || item.paymentYear == fee.paymentYear);
    }).toList();
    _openCollect(
      fee: fee,
      month: fee.month,
      year: fee.paymentYear,
      studentId: fee.studentId,
      classId: fee.classId,
      collectFromDues: true,
      dueRecords: records.isEmpty ? [fee] : records,
    );
  }

  Future<void> _openOtherForm({
    String? financeId,
    AdminOtherFeeReceipt? receipt,
  }) async {
    final result = await Navigator.of(context).push<dynamic>(
      MaterialPageRoute(
        builder: (_) => AdminOtherFeeFormScreen(
          session: widget.session,
          financeId: financeId,
          initialReceipt: receipt,
          service: _service,
        ),
      ),
    );
    if (!mounted) return;
    _otherInitialized = false;
    await _ensureSectionLoaded(_section, force: true);
    if (result is String && result.isNotEmpty) {
      await _openOtherReceiptById(result);
    }
  }

  Future<void> _openOtherReceipt(AdminOtherFeeReceipt receipt) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminOtherFeeReceiptScreen(
          session: widget.session,
          financeId: receipt.id,
          initialReceipt: receipt,
          service: _service,
        ),
      ),
    );
    if (!mounted) return;
    _otherInitialized = false;
    await _ensureSectionLoaded(_section, force: true);
  }

  Future<void> _openOtherReceiptById(String id) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminOtherFeeReceiptScreen(
          session: widget.session,
          financeId: id,
          service: _service,
        ),
      ),
    );
    if (!mounted) return;
    _otherInitialized = false;
    await _ensureSectionLoaded(_section, force: true);
  }

  Future<void> _openTypeForm({String? feeTypeId}) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminFeeTypeFormScreen(
          session: widget.session,
          feeTypeId: feeTypeId,
          service: _service,
        ),
      ),
    );
    if (changed == true && mounted) {
      _typesInitialized = false;
      await _ensureSectionLoaded(_section, force: true);
    }
  }

  Future<void> _openClassFeeForm({String? amountId}) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AdminClassFeeFormScreen(
          session: widget.session,
          amountId: amountId,
          service: _service,
        ),
      ),
    );
    if (changed == true && mounted) {
      _classFeesInitialized = false;
      await _ensureSectionLoaded(_section, force: true);
    }
  }

  Future<void> _openReports() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            AdminFeeReportsScreen(session: widget.session, service: _service),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sections = _sections;
    if (sections.isNotEmpty && !sections.contains(_section)) {
      _section = sections.first;
    }
    return _FinanceVisibility(
      visible: widget.session.canSeeFinance,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Column(
          children: [
            Container(
              width: double.infinity,
              color: Theme.of(context).scaffoldBackgroundColor,
              padding: EdgeInsets.fromLTRB(
                16.w,
                MediaQuery.of(context).padding.top + 16.h,
                16.w,
                8.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (AdminDrawerScope.maybeOf(context) != null) ...[
                        const AdminMenuButton(),
                        SizedBox(width: 12.w),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.translate('fees'),
                              style: TextStyle(
                                fontSize: 22.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.inkOf(context),
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              l10n.translate('admin_fees_subtitle'),
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: AppColors.mutedOf(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (sections.isNotEmpty) ...[
                    SizedBox(height: 12.h),
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: [
                        if (_canAddFees)
                          AppFilterChip(
                            label: l10n.translate('admin_collect_fee'),
                            selected: false,
                            onTap: () => _openCollect(),
                          ),
                        if (_canRemind && _canViewFees)
                          AppFilterChip(
                            label: l10n.translate('admin_send_reminder'),
                            selected: false,
                            onTap: () => _openReminder(),
                          ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final section in sections) ...[
                            AppFilterChip(
                              label: l10n.translate(_sectionLabelKey(section)),
                              selected: _section == section,
                              onTap: () => _selectSection(section),
                            ),
                            SizedBox(width: 8.w),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: sections.isEmpty
                  ? EmptyState(
                      icon: Icons.lock_outline,
                      message: l10n.translate('admin_permission_denied'),
                    )
                  : _sectionBody(context, l10n),
            ),
          ],
        ),
      ),
    );
  }

  String _sectionLabelKey(String section) {
    switch (section) {
      case 'monthly':
        return 'admin_monthly_fees';
      case 'dues':
        return 'admin_dues';
      case 'other':
        return 'admin_other_fees';
      case 'accounting':
        return 'admin_income_expenses';
      case 'types':
        return 'admin_fee_types';
      case 'class_fees':
        return 'admin_class_fees';
      case 'reports':
      default:
        return 'admin_reports';
    }
  }

  Widget _sectionBody(BuildContext context, AppLocalizations l10n) {
    switch (_section) {
      case 'dues':
        return ChangeNotifierProvider<AdminUnpaidFeesProvider>.value(
          value: _unpaidProvider,
          child: Consumer<AdminUnpaidFeesProvider>(
            builder: (context, provider, _) =>
                _duesBody(context, provider, l10n),
          ),
        );
      case 'other':
        return ChangeNotifierProvider<AdminOtherFeesProvider>.value(
          value: _otherProvider,
          child: Consumer<AdminOtherFeesProvider>(
            builder: (context, provider, _) =>
                _otherBody(context, provider, l10n),
          ),
        );
      case 'accounting':
        return AdminExpensesScreen(
          session: widget.session,
          service: widget.v1Service,
          feesService: _service,
          embedded: true,
        );
      case 'types':
        return ChangeNotifierProvider<AdminFeeTypesProvider>.value(
          value: _typesProvider,
          child: Consumer<AdminFeeTypesProvider>(
            builder: (context, provider, _) =>
                _typesBody(context, provider, l10n),
          ),
        );
      case 'class_fees':
        return ChangeNotifierProvider<AdminClassFeesProvider>.value(
          value: _classFeesProvider,
          child: Consumer<AdminClassFeesProvider>(
            builder: (context, provider, _) =>
                _classFeesBody(context, provider, l10n),
          ),
        );
      case 'reports':
        return ListView(
          padding: EdgeInsets.all(16.w),
          children: [
            AdminFormCard(
              children: [
                Text(
                  l10n.translate('admin_reports'),
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkOf(context),
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  l10n.translate('admin_no_report_hint'),
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.mutedOf(context),
                  ),
                ),
                SizedBox(height: 16.h),
                CustomButton(
                  text: l10n.translate('admin_generate_report'),
                  icon: Icons.assessment_outlined,
                  onPressed: _openReports,
                ),
              ],
            ),
          ],
        );
      case 'monthly':
      default:
        return ChangeNotifierProvider<AdminMonthlyFeesProvider>.value(
          value: _monthlyProvider,
          child: Consumer<AdminMonthlyFeesProvider>(
            builder: (context, provider, _) =>
                _monthlyBody(context, provider, l10n),
          ),
        );
    }
  }

  Widget _monthlyBody(
    BuildContext context,
    AdminMonthlyFeesProvider provider,
    AppLocalizations l10n,
  ) {
    if (provider.isLoading && !provider.isInitialized) {
      return Center(child: LoadingShimmer.list());
    }
    if (provider.hasError && provider.isForbidden) {
      return ErrorState(
        message: localizeAdminError(context, provider.errorMessage!),
        onRetry: provider.retry,
      );
    }
    final fees = provider.fees;
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
          child: AppSearchField(
            controller: _monthlySearchController,
            hintText: l10n.translate('admin_search_fees'),
            isBusy: provider.isLoading,
            onChanged: (value) {
              provider.setSearch(value);
            },
            onClear: () {
              _monthlySearchController.clear();
              provider.setSearch('');
            },
          ),
        ),
        SizedBox(
          height: 36.h,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            children: [
              for (final status in const [
                null,
                'paid',
                'pending',
                'cancelled',
              ]) ...[
                AppFilterChip(
                  label: status == null
                      ? l10n.translate('admin_all_status')
                      : adminFeeStatusLabel(l10n, status),
                  selected: provider.status == status,
                  onTap: () => provider.setStatusFilter(status),
                ),
                SizedBox(width: 8.w),
              ],
            ],
          ),
        ),
        _feeFilters(
          l10n,
          classes: provider.classes.isNotEmpty
              ? provider.classes
              : _classesFromFees(fees),
          classId: provider.classId,
          month: provider.month,
          year: provider.year,
          onClass: provider.setClassFilter,
          onMonth: provider.setMonthFilter,
          onYear: provider.setYearFilter,
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: fees.isEmpty
                ? null
                : () => shareAdminText(
                    context,
                    [
                      l10n.translate('admin_monthly_fees'),
                      for (final fee in fees)
                        [
                          fee.studentName ?? '',
                          fee.className ?? '',
                          '${adminMonthLabel(l10n, fee.month)} ${fee.paymentYear ?? ''}',
                          _visibleMoney(context, fee.payable),
                          adminFeeStatusLabel(l10n, fee.status),
                        ].where((part) => part.trim().isNotEmpty).join(' · '),
                    ].join('\n'),
                    copiedMessage: l10n.translate('admin_fee_list_copied'),
                  ),
            icon: const Icon(Icons.share_outlined, size: 16),
            label: Text(l10n.translate('admin_share_fee_list')),
          ),
        ),
        Expanded(
          child: provider.hasError && fees.isEmpty
              ? ErrorState(
                  message: localizeAdminError(context, provider.errorMessage!),
                  onRetry: provider.retry,
                )
              : fees.isEmpty && provider.isInitialized
              ? EmptyState(
                  icon: Icons.receipt_long_outlined,
                  message: l10n.translate('admin_no_fees'),
                  subMessage: l10n.translate('admin_no_fees_hint'),
                )
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: provider.refresh,
                  child: ListView.separated(
                    padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 96.h),
                    itemCount: fees.length + (provider.hasMore ? 1 : 0),
                    separatorBuilder: (_, __) => SizedBox(height: 10.h),
                    itemBuilder: (context, index) {
                      if (index >= fees.length) {
                        return Center(
                          child: TextButton(
                            onPressed: provider.isLoadingMore
                                ? null
                                : provider.loadMore,
                            child: Text(
                              l10n.translate(
                                provider.isLoadingMore
                                    ? 'admin_loading_more'
                                    : 'admin_load_more',
                              ),
                            ),
                          ),
                        );
                      }
                      return _MonthlyFeeTile(
                        fee: fees[index],
                        onTap: () => _openMonthlyReceipt(fees[index]),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  List<AdminOption> _classesFromFees(List<AdminMonthlyFee> fees) {
    final seen = <String>{};
    return [
      for (final fee in fees)
        if ((fee.classId ?? '').isNotEmpty && seen.add(fee.classId!))
          AdminOption(id: fee.classId!, label: fee.className ?? fee.classId!),
    ];
  }

  Widget _feeFilters(
    AppLocalizations l10n, {
    required List<AdminOption> classes,
    required String? classId,
    required String? month,
    required int? year,
    required ValueChanged<String?> onClass,
    required ValueChanged<String?> onMonth,
    required ValueChanged<int?> onYear,
  }) {
    final years = [for (var value = 2020; value <= 2099; value++) value];
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
      child: Column(
        children: [
          AppSurfaceDropdown<String>(
            value: classId ?? '',
            hint: l10n.translate('admin_all_class_batches'),
            items: [
              DropdownMenuItem(
                value: '',
                child: Text(l10n.translate('admin_all_class_batches')),
              ),
              for (final option in classes)
                DropdownMenuItem(
                  value: option.id,
                  child: Text(option.label, overflow: TextOverflow.ellipsis),
                ),
              if (classId != null &&
                  classId.isNotEmpty &&
                  !classes.any((option) => option.id == classId))
                DropdownMenuItem(value: classId, child: Text(classId)),
            ],
            onChanged: (value) => onClass((value ?? '').isEmpty ? null : value),
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: AppSurfaceDropdown<String>(
                  value: month ?? '',
                  hint: l10n.translate('admin_all_months'),
                  items: [
                    DropdownMenuItem(
                      value: '',
                      child: Text(l10n.translate('admin_all_months')),
                    ),
                    for (final value in kAdminFeeMonths)
                      DropdownMenuItem(
                        value: value,
                        child: Text(adminMonthLabel(l10n, value)),
                      ),
                  ],
                  onChanged: (value) =>
                      onMonth((value ?? '').isEmpty ? null : value),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: AppSurfaceDropdown<int>(
                  value: year ?? 0,
                  hint: l10n.translate('admin_all_years'),
                  items: [
                    DropdownMenuItem(
                      value: 0,
                      child: Text(l10n.translate('admin_all_years')),
                    ),
                    for (final value in years)
                      DropdownMenuItem(value: value, child: Text('$value')),
                  ],
                  onChanged: (value) =>
                      onYear(value == null || value == 0 ? null : value),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _duesBody(
    BuildContext context,
    AdminUnpaidFeesProvider provider,
    AppLocalizations l10n,
  ) {
    if (provider.isLoading && !provider.isInitialized) {
      return Center(child: LoadingShimmer.list());
    }
    if (provider.hasError && provider.isForbidden) {
      return ErrorState(
        message: localizeAdminError(context, provider.errorMessage!),
        onRetry: provider.refresh,
      );
    }
    final items = provider.items;
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
          child: AppSearchField(
            controller: _duesSearchController,
            hintText: l10n.translate('admin_search_dues'),
            isBusy: provider.isLoading,
            onChanged: provider.setSearch,
            onClear: () {
              _duesSearchController.clear();
              provider.setSearch('');
            },
          ),
        ),
        _feeFilters(
          l10n,
          classes: provider.classes,
          classId: provider.classId,
          month: provider.month,
          year: provider.year,
          onClass: provider.setClassFilter,
          onMonth: provider.setMonthFilter,
          onYear: provider.setYearFilter,
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${l10n.translate('admin_dues_total')}: ${_visibleMoney(context, provider.totalDue)}',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.error,
                  ),
                ),
              ),
              if (_canRemind)
                TextButton.icon(
                  onPressed: () => _openReminder(
                    classId: provider.classId,
                    month: provider.month,
                    year: provider.year,
                    unpaid: provider.items,
                  ),
                  icon: const Icon(Icons.send_rounded, size: 16),
                  label: Text(l10n.translate('admin_send_reminder')),
                ),
            ],
          ),
        ),
        Expanded(
          child: provider.hasError && items.isEmpty
              ? ErrorState(
                  message: localizeAdminError(context, provider.errorMessage!),
                  onRetry: provider.refresh,
                )
              : items.isEmpty && provider.isInitialized
              ? EmptyState(
                  icon: Icons.check_circle_outline,
                  message: l10n.translate('admin_no_dues'),
                  subMessage: l10n.translate('admin_no_dues_hint'),
                )
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: provider.refresh,
                  child: ListView.separated(
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 96.h),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => SizedBox(height: 10.h),
                    itemBuilder: (context, index) {
                      final fee = items[index];
                      return _MonthlyFeeTile(
                        fee: fee,
                        onTap: _canAddFees
                            ? () => _openDueCollection(fee)
                            : () => _openMonthlyReceipt(fee),
                        trailingLabel: l10n.translate('admin_collect_fee'),
                        due: true,
                        onCall: (fee.parentPhone ?? '').trim().isEmpty
                            ? null
                            : () => openAdminPhone(
                                context,
                                fee.parentPhone,
                                l10n.translate('admin_call_unavailable'),
                                l10n.translate('admin_call_failed'),
                              ),
                        onTrailingTap: _canAddFees
                            ? () => _openDueCollection(fee)
                            : null,
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _otherBody(
    BuildContext context,
    AdminOtherFeesProvider provider,
    AppLocalizations l10n,
  ) {
    final receipts = provider.filteredReceipts;
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
          child: Row(
            children: [
              Expanded(
                child: AppSearchField(
                  controller: _otherSearchController,
                  hintText: l10n.translate('admin_search_fees'),
                  isBusy: provider.isLoading,
                  onChanged: provider.setSearch,
                  onClear: () {
                    _otherSearchController.clear();
                    provider.setSearch('');
                  },
                ),
              ),
              if (_canAddFinance) ...[
                SizedBox(width: 8.w),
                IconButton.filled(
                  tooltip: l10n.translate('admin_new_other_fee'),
                  onPressed: () => _openOtherForm(),
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: provider.isLoading && !provider.isInitialized
              ? Center(child: LoadingShimmer.list())
              : provider.hasError && provider.isForbidden && receipts.isEmpty
              ? ErrorState(
                  message: localizeAdminError(context, provider.errorMessage!),
                  onRetry: provider.retry,
                )
              : provider.hasError && receipts.isEmpty
              ? ErrorState(
                  message: localizeAdminError(context, provider.errorMessage!),
                  onRetry: provider.retry,
                )
              : receipts.isEmpty && provider.isInitialized
              ? EmptyState(
                  icon: Icons.receipt_outlined,
                  message: l10n.translate('admin_no_other_fees'),
                  subMessage: l10n.translate('admin_no_other_fees_hint'),
                )
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: provider.refresh,
                  child: ListView.separated(
                    padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 96.h),
                    itemCount: receipts.length + (provider.hasMore ? 1 : 0),
                    separatorBuilder: (_, __) => SizedBox(height: 10.h),
                    itemBuilder: (context, index) {
                      if (index >= receipts.length) {
                        return Center(
                          child: TextButton(
                            onPressed: provider.isLoadingMore
                                ? null
                                : provider.loadMore,
                            child: Text(
                              l10n.translate(
                                provider.isLoadingMore
                                    ? 'admin_loading_more'
                                    : 'admin_load_more',
                              ),
                            ),
                          ),
                        );
                      }
                      final receipt = receipts[index];
                      return _OtherReceiptTile(
                        receipt: receipt,
                        onTap: () => _openOtherReceipt(receipt),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _typesBody(
    BuildContext context,
    AdminFeeTypesProvider provider,
    AppLocalizations l10n,
  ) {
    final types = provider.feeTypes;
    return Column(
      children: [
        if (AdminV1Flags.feeTypeForm && _canAddFees)
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 4.h),
            child: Align(
              alignment: Alignment.centerRight,
              child: CustomButton(
                text: l10n.translate('admin_new_fee_type'),
                icon: Icons.add_rounded,
                width: 180.w,
                height: 42.h,
                onPressed: () => _openTypeForm(),
              ),
            ),
          ),
        Expanded(
          child: provider.isLoading && !provider.isInitialized
              ? Center(child: LoadingShimmer.list())
              : provider.hasError && types.isEmpty
              ? ErrorState(
                  message: localizeAdminError(context, provider.errorMessage!),
                  onRetry: provider.refresh,
                )
              : types.isEmpty && provider.isInitialized
              ? EmptyState(
                  icon: Icons.category_outlined,
                  message: l10n.translate('admin_no_fee_types'),
                  subMessage: l10n.translate('admin_no_fee_types_hint'),
                )
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: provider.refresh,
                  child: ListView.separated(
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 96.h),
                    itemCount: types.length,
                    separatorBuilder: (_, __) => SizedBox(height: 10.h),
                    itemBuilder: (context, index) {
                      final type = types[index];
                      return _SimpleTile(
                        title: type.name,
                        subtitle: type.description,
                        badge: AdminFeeStatusBadge(
                          status: type.isActive ? 'active' : 'inactive',
                        ),
                        onTap: AdminV1Flags.feeTypeForm && _canEditFees
                            ? () => _openTypeForm(feeTypeId: type.id)
                            : null,
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _classFeesBody(
    BuildContext context,
    AdminClassFeesProvider provider,
    AppLocalizations l10n,
  ) {
    final amounts = provider.amounts;
    return Column(
      children: [
        if (AdminV1Flags.classFeeForm && _canAddFees)
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 4.h),
            child: Align(
              alignment: Alignment.centerRight,
              child: CustomButton(
                text: l10n.translate('admin_new_class_fee'),
                icon: Icons.add_rounded,
                width: 200.w,
                height: 42.h,
                onPressed: () => _openClassFeeForm(),
              ),
            ),
          ),
        Expanded(
          child: provider.isLoading && !provider.isInitialized
              ? Center(child: LoadingShimmer.list())
              : provider.hasError && amounts.isEmpty
              ? ErrorState(
                  message: localizeAdminError(context, provider.errorMessage!),
                  onRetry: provider.refresh,
                )
              : amounts.isEmpty && provider.isInitialized
              ? EmptyState(
                  icon: Icons.class_outlined,
                  message: l10n.translate('admin_no_class_fees'),
                  subMessage: l10n.translate('admin_no_class_fees_hint'),
                )
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: provider.refresh,
                  child: ListView.separated(
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 96.h),
                    itemCount: amounts.length,
                    separatorBuilder: (_, __) => SizedBox(height: 10.h),
                    itemBuilder: (context, index) {
                      final amount = amounts[index];
                      return _SimpleTile(
                        title: amount.className ?? '—',
                        subtitle: _visibleMoney(context, amount.amount),
                        badge: AdminFeeStatusBadge(
                          status: amount.isActive ? 'active' : 'inactive',
                        ),
                        onTap: AdminV1Flags.classFeeForm && _canEditFees
                            ? () => _openClassFeeForm(amountId: amount.id)
                            : null,
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}

class _MonthlyFeeTile extends StatelessWidget {
  final AdminMonthlyFee fee;
  final VoidCallback onTap;
  final String? trailingLabel;
  final VoidCallback? onTrailingTap;
  final bool due;
  final VoidCallback? onCall;

  const _MonthlyFeeTile({
    required this.fee,
    required this.onTap,
    this.trailingLabel,
    this.onTrailingTap,
    this.due = false,
    this.onCall,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final month = adminMonthLabel(l10n, fee.month);
    final period = '$month ${fee.paymentYear ?? ''}'.trim();
    return Material(
      color: AppColors.surfaceOf(context),
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: AppColors.borderOf(context)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fee.studentName ?? '—',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkOf(context),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      [
                        if ((fee.className ?? '').isNotEmpty) fee.className!,
                        if (period.isNotEmpty) period,
                      ].join(' · '),
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.mutedOf(context),
                      ),
                    ),
                    if ((fee.parentPhone ?? '').isNotEmpty) ...[
                      SizedBox(height: 2.h),
                      Text(
                        fee.parentPhone!,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.mutedOf(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _visibleMoney(context, fee.payable),
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: due ? AppColors.error : AppColors.inkOf(context),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  AdminFeeStatusBadge(status: fee.status),
                  if (onCall != null)
                    IconButton(
                      tooltip: l10n.translate('admin_call_guardian'),
                      onPressed: onCall,
                      icon: const Icon(Icons.call_outlined),
                    ),
                  if (trailingLabel != null && onTrailingTap != null) ...[
                    SizedBox(height: 4.h),
                    TextButton(
                      onPressed: onTrailingTap,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(horizontal: 6.w),
                        minimumSize: Size(0, 28.h),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        trailingLabel!,
                        style: TextStyle(fontSize: 11.sp),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OtherReceiptTile extends StatelessWidget {
  final AdminOtherFeeReceipt receipt;
  final VoidCallback onTap;

  const _OtherReceiptTile({required this.receipt, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Material(
      color: AppColors.surfaceOf(context),
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: AppColors.borderOf(context)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      receipt.studentName ?? '—',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkOf(context),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      [
                        if ((receipt.className ?? '').isNotEmpty)
                          receipt.className!,
                        if ((receipt.date ?? '').isNotEmpty)
                          adminDateDisplay(receipt.date),
                      ].join(' · '),
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.mutedOf(context),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _visibleMoney(context, receipt.totalAmount),
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.inkOf(context),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '${receipt.feeLines.length} ${l10n.translate('admin_fee_items')}',
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppColors.mutedOf(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SimpleTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget badge;
  final VoidCallback? onTap;

  const _SimpleTile({
    required this.title,
    this.subtitle,
    required this.badge,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceOf(context),
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: AppColors.borderOf(context)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkOf(context),
                      ),
                    ),
                    if ((subtitle ?? '').trim().isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.mutedOf(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              badge,
            ],
          ),
        ),
      ),
    );
  }
}
