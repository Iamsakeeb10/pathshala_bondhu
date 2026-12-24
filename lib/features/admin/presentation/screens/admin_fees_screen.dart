import '../../../../shared/widgets/loading_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/custom_appbar.dart';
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
import '../widgets/admin_list_ui.dart';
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

class _AppBarMoreMenu extends StatelessWidget {
  const _AppBarMoreMenu({
    super.key,
    required this.tooltip,
    required this.itemBuilder,
    required this.onSelected,
    this.buttonSize,
    this.iconSize,
    this.menuGap = 8,
  });

  final String tooltip;
  final List<PopupMenuEntry<String>> Function(BuildContext context) itemBuilder;
  final ValueChanged<String> onSelected;
  final double? buttonSize;
  final double? iconSize;
  final double menuGap;

  Future<void> _showMenu(BuildContext context) async {
    final button = context.findRenderObject() as RenderBox?;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (button == null || overlay == null) return;
    final rect = Rect.fromPoints(
      button.localToGlobal(Offset.zero, ancestor: overlay),
      button.localToGlobal(
        button.size.bottomRight(Offset.zero),
        ancestor: overlay,
      ),
    );
    final value = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTRB(rect.left, rect.top, rect.right, rect.bottom + menuGap.h),
        Offset.zero & overlay.size,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      items: itemBuilder(context),
    );
    if (value != null && context.mounted) onSelected(value);
  }

  @override
  Widget build(BuildContext context) {
    final size = buttonSize ?? 40.w;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.surfaceOf(context),
        shape: CircleBorder(
          side: BorderSide(color: AppColors.borderOf(context)),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => _showMenu(context),
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(
              Icons.more_vert_rounded,
              size: iconSize ?? 20.sp,
              color: AppColors.inkOf(context),
            ),
          ),
        ),
      ),
    );
  }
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
  final _typesSearchController = TextEditingController();
  final _classFeesSearchController = TextEditingController();
  final _accountingSearchController = TextEditingController();
  final _monthlySearchFocus = FocusNode();
  final _duesSearchFocus = FocusNode();
  final _otherSearchFocus = FocusNode();
  final _typesSearchFocus = FocusNode();
  final _classFeesSearchFocus = FocusNode();
  final _accountingSearchFocus = FocusNode();
  final _accounting = AdminExpensesController();
  final _reportsKey = GlobalKey<AdminFeeReportsScreenState>();
  bool _reportReady = false;

  String _section = 'monthly';
  bool _showSearch = false;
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
    final sections = _sections;
    if (sections.isNotEmpty) {
      _sectionAdjusted = true;
      _section = sections.first;
    }
    _selectRequestedSection();
    _primeNavigationFilters();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (widget.navigationRequest != null) {
        await _applyNavigation();
      }
      await _initialize();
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
      // Apply the requested section before this update is painted.
      _selectRequestedSection();
      _primeNavigationFilters();
      WidgetsBinding.instance.addPostFrameCallback((_) => _applyNavigation());
    }
  }

  /// Selects the section named by the current navigation request so the first
  /// frame already shows that section.
  void _selectRequestedSection() {
    final request = widget.navigationRequest;
    if (request == null || request.tab != 'fees') return;
    final section = request.section;
    if (section == null || section == 'collect') return;
    if (_sections.contains(section)) {
      _section = section;
      _sectionAdjusted = true;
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
      if (request.refreshLists) {
        _monthlyInitialized = false;
        _duesInitialized = false;
        await _ensureSectionLoaded(_section, force: true);
      }
      return;
    }
    if (section != null && _sections.contains(section)) {
      if (section != _section) setState(() => _section = section);
      await _applyNavigationFilters(request);
      await _ensureSectionLoaded(section, force: request.refreshLists);
    }
  }

  /// Copies home-card accounting filters onto the shared controller before the
  /// income and expenses screen mounts.
  void _primeNavigationFilters() {
    final request = widget.navigationRequest;
    if (request == null || request.tab != 'fees') return;
    if (request.section != 'accounting') return;
    final month = request.month;
    final index = month == null
        ? -1
        : AdminExpensesController.monthNames.indexOf(month);
    _accounting
      ..tab = request.accountingTab ?? 'expenses'
      ..month = request.allPeriods || index < 0 ? null : index + 1
      ..year = request.allPeriods ? null : request.year;
  }

  /// Applies the period, status, and accounting tab sent from the home cards.
  Future<void> _applyNavigationFilters(AdminNavigationRequest request) async {
    if (!mounted) return;
    final now = DateTime.now();
    final currentMonth = adminMonthFromDate(now);
    switch (request.section) {
      case 'dues':
        if (request.allPeriods) {
          await _unpaidProvider.updateFilters(allPeriods: true);
        } else {
          await _unpaidProvider.updateFilters(
            month: request.month ?? currentMonth,
            year: request.year ?? now.year,
            allPeriods: false,
          );
        }
      case 'monthly':
        await _monthlyProvider.updateFilters(
          classId: _monthlyProvider.classId,
          status: request.status,
          month: request.allPeriods ? null : request.month,
          year: request.allPeriods ? null : request.year,
        );
      case 'accounting':
        await _accounting.applyFilters(
          tab: request.accountingTab ?? 'expenses',
          month: request.allPeriods ? null : request.month,
          year: request.allPeriods ? null : request.year,
        );
    }
  }

  @override
  void dispose() {
    _monthlySearchController.dispose();
    _duesSearchController.dispose();
    _otherSearchController.dispose();
    _typesSearchController.dispose();
    _classFeesSearchController.dispose();
    _accountingSearchController.dispose();
    _monthlySearchFocus.dispose();
    _duesSearchFocus.dispose();
    _otherSearchFocus.dispose();
    _typesSearchFocus.dispose();
    _classFeesSearchFocus.dispose();
    _accountingSearchFocus.dispose();
    _accounting.dispose();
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
          await Future.wait([
            _unpaidProvider.initialize(),
            _unpaidProvider.loadClasses(),
          ]);
        }
        break;
      case 'other':
        if (force || !_otherInitialized) {
          _otherInitialized = true;
          await Future.wait([
            _otherProvider.initialize(),
            _otherProvider.loadFilterOptions(),
          ]);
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
          await Future.wait([
            _classFeesProvider.initialize(),
            _classFeesProvider.loadClasses(),
          ]);
        }
        break;
    }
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

  Future<void> _openDueCollection(AdminMonthlyFee fee) async {
    while (_unpaidProvider.isLoadingMore) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      if (!mounted) return;
    }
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

  String _sectionTitle(AppLocalizations l10n, String section) {
    return l10n.translate(_sectionLabelKey(section));
  }

  TextEditingController _searchController(String section) {
    if (section == 'monthly') return _monthlySearchController;
    if (section == 'dues') return _duesSearchController;
    if (section == 'types') return _typesSearchController;
    if (section == 'class_fees') return _classFeesSearchController;
    if (section == 'accounting') return _accountingSearchController;
    return _otherSearchController;
  }

  FocusNode _searchFocus(String section) {
    if (section == 'monthly') return _monthlySearchFocus;
    if (section == 'dues') return _duesSearchFocus;
    if (section == 'types') return _typesSearchFocus;
    if (section == 'class_fees') return _classFeesSearchFocus;
    if (section == 'accounting') return _accountingSearchFocus;
    return _otherSearchFocus;
  }

  bool _supportsSearch(String section) =>
      section == 'monthly' ||
      section == 'dues' ||
      section == 'other' ||
      section == 'types' ||
      section == 'class_fees' ||
      section == 'accounting';

  void _toggleSearch(String section) {
    if (!_supportsSearch(section)) return;
    final next = !_showSearch;
    setState(() => _showSearch = next);
    if (!next) {
      FocusScope.of(context).unfocus();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _searchFocus(section).requestFocus();
    });
  }

  void _onSearchChanged(String section, String value) {
    if (section == 'monthly') {
      _monthlyProvider.setSearch(value);
    } else if (section == 'dues') {
      _unpaidProvider.setSearch(value);
    } else if (section == 'types') {
      _typesProvider.setSearch(value);
    } else if (section == 'class_fees') {
      _classFeesProvider.setSearch(value);
    } else if (section == 'accounting') {
      _accounting.setSearch(value);
    } else {
      _otherProvider.setSearch(value);
    }
  }

  List<AdminOption> _filterClasses(String section) {
    if (section == 'monthly') {
      return _monthlyProvider.classes.isNotEmpty
          ? _monthlyProvider.classes
          : _classesFromFees(_monthlyProvider.fees);
    }
    if (section == 'dues') return _unpaidProvider.classes;
    if (section == 'other') return _otherProvider.classes;
    if (section == 'class_fees') return _classFeesProvider.classes;
    return const [];
  }

  Future<void> _openFilters(
    AppLocalizations l10n,
    String activeSection,
    List<String> sections,
  ) async {
    if (_filterSheetOpen) return;
    _filterSheetOpen = true;
    // Load any missing filter options without delaying the sheet.
    _loadFilterOptions();
    final Future<_FeesFilterResult?> sheet;
    try {
      sheet = showAdminFilterSheet<_FeesFilterResult>(
        context: context,
        builder: (_) => ListenableBuilder(
          listenable: Listenable.merge([
            _monthlyProvider,
            _unpaidProvider,
            _otherProvider,
            _classFeesProvider,
            _accounting,
          ]),
          builder: (_, __) => _buildFilterSheet(activeSection, sections),
        ),
      );
    } catch (_) {
      _filterSheetOpen = false;
      rethrow;
    }
    final _FeesFilterResult? result;
    try {
      result = await sheet;
    } finally {
      _filterSheetOpen = false;
    }
    if (result == null || !mounted) return;
    await _applyFilterResult(result, activeSection);
  }

  bool _filterSheetOpen = false;

  void _loadFilterOptions() {
    Future.wait([
      if (_canViewDues && _unpaidProvider.classes.isEmpty)
        _unpaidProvider.loadClasses(),
      if (_canViewFinance &&
          (_otherProvider.classes.isEmpty || _otherProvider.feeTypes.isEmpty))
        _otherProvider.loadFilterOptions(),
      if (_canViewClassFees && _classFeesProvider.classes.isEmpty)
        _classFeesProvider.loadClasses(),
      if (_canViewMonthly && _monthlyProvider.classes.isEmpty)
        _monthlyProvider.loadClasses(),
      if (_canViewAccounting && _accounting.expenseTypes.isEmpty)
        _accounting.loadExpenseTypes(),
    ]).ignore();
  }

  Widget _buildFilterSheet(String activeSection, List<String> sections) {
    return _AdminFeesFilterSheet(
      sections: sections,
      initialSection: activeSection,
      initialStatus: switch (activeSection) {
        'types' => _typesProvider.status,
        'class_fees' => _classFeesProvider.status,
        _ => _monthlyProvider.status,
      },
      initialClassId: switch (activeSection) {
        'dues' => _unpaidProvider.classId,
        'other' => _otherProvider.classId,
        'class_fees' => _classFeesProvider.classId,
        _ => _monthlyProvider.classId,
      },
      initialMonth: switch (activeSection) {
        'dues' => _unpaidProvider.month,
        'other' => _otherProvider.month,
        'accounting' => _accounting.monthName,
        _ => _monthlyProvider.month,
      },
      initialYear: switch (activeSection) {
        'dues' => _unpaidProvider.year,
        'other' => _otherProvider.year,
        'accounting' => _accounting.year,
        _ => _monthlyProvider.year,
      },
      initialFeeType: _otherProvider.feeType,
      feeTypeOptions: _otherProvider.feeTypes,
      initialAccountingTab: _accounting.tab,
      showIncomeTab: _accounting.canViewIncome,
      initialExpenseType: _accounting.expenseType,
      expenseTypeOptions: _accounting.expenseTypes,
      classOptions: _filterClasses(activeSection),
      classesForSection: _filterClasses,
    );
  }

  Future<void> _applyFilterResult(
    _FeesFilterResult result,
    String activeSection,
  ) async {
    final sectionChanged = result.section != activeSection;
    if (sectionChanged) {
      setState(() {
        _section = result.section;
        _showSearch = false;
      });
      FocusScope.of(context).unfocus();
      await _ensureSectionLoaded(result.section);
    }
    if (!mounted) return;
    if (result.section == 'monthly') {
      await _monthlyProvider.updateFilters(
        classId: result.classId,
        status: result.status,
        month: result.month,
        year: result.year,
      );
    } else if (result.section == 'dues') {
      await _unpaidProvider.updateFilters(
        classId: result.classId,
        month: result.month,
        year: result.year,
        allPeriods: (result.month ?? '').trim().isEmpty,
      );
    } else if (result.section == 'other') {
      _otherProvider.updateFilters(
        classId: result.classId,
        month: result.month,
        year: result.year,
        feeType: result.feeType,
      );
    } else if (result.section == 'types') {
      _typesProvider.updateFilters(status: result.status);
    } else if (result.section == 'class_fees') {
      _classFeesProvider.updateFilters(
        classId: result.classId,
        status: result.status,
      );
    } else if (result.section == 'accounting') {
      await _accounting.applyFilters(
        tab: result.accountingTab,
        month: result.month,
        year: result.year,
        expenseType: result.expenseType,
      );
    }
  }

  Widget? _sectionFab(
    BuildContext context,
    AppLocalizations l10n,
    String section,
  ) {
    switch (section) {
      case 'monthly':
      case 'dues':
        if (!_canAddFees) return null;
        return AdminCircularFab(
          key: const ValueKey('admin_fees_collect_button'),
          tooltip: l10n.translate('admin_collect_fee'),
          onPressed: _openCollect,
        );
      case 'other':
        if (!_canAddFinance) return null;
        return AdminCircularFab(
          key: const ValueKey('admin_fees_other_button'),
          tooltip: l10n.translate('admin_new_other_fee'),
          onPressed: _openOtherForm,
        );
      case 'types':
        if (!AdminV1Flags.feeTypeForm || !_canAddFees) return null;
        return AdminCircularFab(
          key: const ValueKey('admin_fees_type_button'),
          tooltip: l10n.translate('admin_new_fee_type'),
          onPressed: _openTypeForm,
        );
      case 'class_fees':
        if (!AdminV1Flags.classFeeForm || !_canAddFees) return null;
        return AdminCircularFab(
          key: const ValueKey('admin_fees_class_fee_button'),
          tooltip: l10n.translate('admin_new_class_fee'),
          onPressed: _openClassFeeForm,
        );
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        _accounting,
        _otherProvider,
        _typesProvider,
        _classFeesProvider,
        _unpaidProvider,
        _monthlyProvider,
      ]),
      builder: (context, _) => _buildScreen(context),
    );
  }

  Widget _buildScreen(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sections = _sections;
    if (sections.isNotEmpty && !sections.contains(_section)) {
      _section = sections.first;
    }
    final activeSection = _section;
    final supportsSearch = _supportsSearch(activeSection);
    final hasActiveFilters = switch (activeSection) {
      'monthly' =>
        _monthlyProvider.classId != null ||
            _monthlyProvider.status != null ||
            _monthlyProvider.month != null ||
            _monthlyProvider.year != null,
      'dues' =>
        _unpaidProvider.classId != null ||
            _unpaidProvider.month != null ||
            _unpaidProvider.year != null,
      'other' => _otherProvider.hasFilters,
      'types' => _typesProvider.hasFilters,
      'class_fees' => _classFeesProvider.hasFilters,
      'accounting' => _accounting.hasFilters,
      _ => false,
    };
    final searchHint = activeSection == 'dues'
        ? l10n.translate('admin_search_dues')
        : l10n.translate('admin_search_fees');

    return _FinanceVisibility(
      visible: widget.session.canSeeFinance,
      child: Builder(
        builder: (context) {
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            floatingActionButton: sections.isEmpty
                ? null
                : _sectionFab(context, l10n, activeSection),
            body: Column(
              children: [
                CustomAppBar(
                  title: sections.isEmpty
                      ? l10n.translate('fees')
                      : _sectionTitle(l10n, activeSection),
                  subtitle: l10n.translate('admin_fees_subtitle'),
                  showBackButton: false,
                  leading: AdminDrawerScope.maybeOf(context) == null
                      ? null
                      : const AdminMenuButton(),
                  actions: [
                    if (supportsSearch)
                      AppBarCircleButton(
                        key: const ValueKey('admin_fees_search_button'),
                        icon: _showSearch
                            ? Icons.close_rounded
                            : Icons.search_rounded,
                        tooltip: l10n.translate('admin_search'),
                        onTap: () => _toggleSearch(activeSection),
                      ),
                    if (sections.length > 1 ||
                        activeSection == 'monthly' ||
                        activeSection == 'dues')
                      AdminFilterButton(
                        key: const ValueKey('admin_fees_filter_button'),
                        tooltip: l10n.translate('admin_filters'),
                        active: hasActiveFilters,
                        onTap: () =>
                            _openFilters(l10n, activeSection, sections),
                      ),
                    if (activeSection == 'accounting')
                      _AppBarMoreMenu(
                        key: const ValueKey('admin_expenses_more_button'),
                        tooltip: l10n.translate('admin_more_details'),
                        buttonSize: 40.w,
                        iconSize: 20.sp,
                        menuGap: 8,
                        onSelected: (value) {
                          if (value == 'share') {
                            _accounting.share(context, l10n);
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem<String>(
                            value: 'share',
                            enabled: _accounting.hasVisibleItems,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.share_outlined,
                                  size: 18.sp,
                                  color: AppColors.primary,
                                ),
                                SizedBox(width: 12.w),
                                Text(
                                  l10n.translate('admin_share_fee_list'),
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.inkOf(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    if (activeSection == 'reports' && _reportReady)
                      AppBarCircleButton(
                        key: const ValueKey('admin_reports_share_button'),
                        icon: Icons.ios_share_rounded,
                        tooltip: l10n.translate('admin_share_report'),
                        onTap: () => _reportsKey.currentState?.shareReport(),
                      ),
                    if (activeSection == 'dues' && _canRemind)
                      AppBarCircleButton(
                        key: const ValueKey('admin_dues_reminder_button'),
                        icon: Icons.send_rounded,
                        tooltip: l10n.translate('admin_send_reminder'),
                        onTap: () => _openReminder(
                          classId: _unpaidProvider.classId,
                          month: _unpaidProvider.month,
                          year: _unpaidProvider.year,
                          unpaid: _unpaidProvider.items,
                        ),
                      ),
                    if (activeSection == 'monthly')
                      ListenableBuilder(
                        listenable: _monthlyProvider,
                        builder: (context, _) {
                          final fees = _monthlyProvider.fees;
                          return _AppBarMoreMenu(
                            key: const ValueKey('admin_fees_more_button'),
                            tooltip: l10n.translate('admin_more_details'),
                            buttonSize: 40.w,
                            iconSize: 20.sp,
                            menuGap: 8,
                            onSelected: (value) {
                              if (value == 'share') {
                                _shareMonthlyFees(context, l10n, fees);
                              } else if (value == 'remind') {
                                _openReminder();
                              }
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem<String>(
                                value: 'share',
                                enabled: fees.isNotEmpty,
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.share_outlined,
                                      size: 18.sp,
                                      color: AppColors.primary,
                                    ),
                                    SizedBox(width: 12.w),
                                    Text(
                                      l10n.translate('admin_share_fee_list'),
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.inkOf(context),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_canRemind && _canViewFees)
                                PopupMenuItem<String>(
                                  key: const ValueKey(
                                    'admin_fees_reminder_button',
                                  ),
                                  value: 'remind',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.send_rounded,
                                        size: 18.sp,
                                        color: AppColors.primary,
                                      ),
                                      SizedBox(width: 12.w),
                                      Text(
                                        l10n.translate('admin_send_reminder'),
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.inkOf(context),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                  ],
                ),
                if (sections.isNotEmpty)
                  AdminCollapsibleSearch(
                    visible: _showSearch && supportsSearch,
                    controller: _searchController(activeSection),
                    focusNode: _searchFocus(activeSection),
                    hintText: searchHint,
                    onChanged: (value) =>
                        _onSearchChanged(activeSection, value),
                    isBusy: activeSection == 'monthly'
                        ? _monthlyProvider.isLoading
                        : activeSection == 'other'
                        ? _otherProvider.isLoading
                        : false,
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
          );
        },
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
          controller: _accounting,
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
        return AdminFeeReportsScreen(
          key: _reportsKey,
          session: widget.session,
          service: _service,
          embedded: true,
          onReportChanged: (ready) {
            if (!mounted || ready == _reportReady) return;
            setState(() => _reportReady = ready);
          },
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
    if (!provider.isInitialized && !provider.hasError) {
      return Center(child: LoadingShimmer.list());
    }
    if (provider.hasError && provider.isForbidden) {
      return ErrorState(
        message: localizeAdminError(context, provider.errorMessage!),
        onRetry: provider.retry,
      );
    }
    final fees = provider.fees;
    if (provider.isLoading && fees.isEmpty && !provider.hasError) {
      return Center(child: LoadingShimmer.list());
    }
    if (provider.hasError && fees.isEmpty) {
      return ErrorState(
        message: localizeAdminError(context, provider.errorMessage!),
        onRetry: provider.retry,
      );
    }
    if (fees.isEmpty && provider.isInitialized) {
      return Column(
        children: [
          _monthlySummary(context, provider, l10n),
          Expanded(
            child: EmptyState(
              icon: Icons.receipt_long_outlined,
              message: l10n.translate('admin_no_fees'),
              subMessage: l10n.translate('admin_no_fees_hint'),
            ),
          ),
        ],
      );
    }
    return Column(
      children: [
        _monthlySummary(context, provider, l10n),
        Expanded(
          child: RefreshIndicator(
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

  /// Current-month totals above the monthly fee list.
  Widget _monthlySummary(
    BuildContext context,
    AdminMonthlyFeesProvider provider,
    AppLocalizations l10n,
  ) {
    final summary = provider.monthSummary;
    final showListTotal =
        (summary == null && provider.fees.isNotEmpty) || provider.hasListFilter;
    if (summary == null && !showListTotal) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 4.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (summary != null) _monthlySummaryCard(context, summary, l10n),
          if (showListTotal) ...[
            if (summary != null) SizedBox(height: 8.h),
            Text(
              '${l10n.translate(provider.status == 'paid' ? 'admin_total_collected' : 'admin_total_fees')}: ${_visibleMoney(context, provider.collectedTotal)}',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.inkOf(context),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _monthlySummaryCard(
    BuildContext context,
    AdminMonthlyFeeMonthSummary summary,
    AppLocalizations l10n,
  ) {
    final monthLabel = _currentMonthSummaryLabel(l10n, summary.currentMonth);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(8.w, 8.h, 8.w, 8.h),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Column(
        children: [
          if (monthLabel.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.calendar_month_outlined,
                  size: 14.sp,
                  color: AppColors.inkOf(context),
                ),
                SizedBox(width: 4.w),
                Text(
                  monthLabel,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkOf(context),
                  ),
                ),
              ],
            ),
            SizedBox(height: 6.h),
          ],
          Row(
            children: [
              _monthlySummaryMetric(
                context,
                icon: Icons.account_balance_wallet_outlined,
                label: l10n.translate('admin_total_to_collect'),
                value: _visibleMoney(context, summary.totalToCollect),
                background: isDark
                    ? const Color(0xFF1C3148)
                    : const Color(0xFFEAF2FB),
                border: isDark
                    ? const Color(0xFF3D628C)
                    : const Color(0xFFB7D0EA),
                foreground: isDark
                    ? const Color(0xFFD6E8FF)
                    : const Color(0xFF1E4E86),
              ),
              SizedBox(width: 6.w),
              _monthlySummaryMetric(
                context,
                icon: Icons.payments_outlined,
                label: l10n.translate('admin_fee_collected'),
                value: _visibleMoney(context, summary.collected),
                background: isDark
                    ? const Color(0xFF1B3322)
                    : const Color(0xFFE7F4EA),
                border: isDark
                    ? const Color(0xFF3E6B48)
                    : const Color(0xFFB7D4BC),
                foreground: isDark
                    ? const Color(0xFFD4F0D8)
                    : const Color(0xFF1E5A2C),
              ),
              SizedBox(width: 6.w),
              _monthlySummaryMetric(
                context,
                icon: Icons.event_busy_outlined,
                label: l10n.translate('admin_still_due'),
                value: _visibleMoney(context, summary.stillDue),
                background: isDark
                    ? const Color(0xFF3A2422)
                    : const Color(0xFFFDECEA),
                border: isDark
                    ? const Color(0xFF8A4A44)
                    : const Color(0xFFF0C2BE),
                foreground: isDark
                    ? const Color(0xFFFFD4CF)
                    : const Color(0xFF9B2C24),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Row(
            children: [
              _monthlySummaryMetric(
                context,
                icon: Icons.sell_outlined,
                label: l10n.translate('admin_discount_given'),
                value: _visibleMoney(context, summary.discountTotal ?? 0),
                background: isDark
                    ? AppColors.surfaceDark
                    : AppColors.softGreenBg,
                border: AppColors.borderOf(context),
                foreground: AppColors.inkOf(context),
              ),
              SizedBox(width: 6.w),
              _monthlySummaryMetric(
                context,
                icon: Icons.receipt_long_outlined,
                label: l10n.translate('admin_fee_records_created'),
                value: '${summary.recordsCreated}',
                background: isDark
                    ? AppColors.surfaceDark
                    : AppColors.softGreenBg,
                border: AppColors.borderOf(context),
                foreground: AppColors.inkOf(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _monthlySummaryMetric(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color background,
    required Color border,
    required Color foreground,
  }) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: border),
        ),
        child: Column(
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
            ),
            SizedBox(height: 2.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 14.sp, color: foreground),
                SizedBox(width: 4.w),
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: foreground,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _currentMonthSummaryLabel(
    AppLocalizations l10n,
    String? currentMonth,
  ) {
    final raw = (currentMonth ?? '').trim();
    if (raw.isEmpty) return '';
    final parts = raw.split(RegExp(r'\s+'));
    if (parts.length < 2) return raw;
    return '${adminMonthLabel(l10n, parts.first)} ${parts.sublist(1).join(' ')}';
  }

  void _shareMonthlyFees(
    BuildContext context,
    AppLocalizations l10n,
    List<AdminMonthlyFee> fees,
  ) {
    if (fees.isEmpty) return;
    shareAdminText(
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

  Widget _duesBody(
    BuildContext context,
    AdminUnpaidFeesProvider provider,
    AppLocalizations l10n,
  ) {
    if (!provider.isInitialized && !provider.hasError) {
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
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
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
            ],
          ),
        ),
        Expanded(
          child: provider.isLoading && items.isEmpty && !provider.hasError
              ? Center(child: LoadingShimmer.list())
              : provider.hasError && items.isEmpty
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
                    itemCount: items.length + (provider.isLoadingMore ? 1 : 0),
                    separatorBuilder: (_, __) => SizedBox(height: 10.h),
                    itemBuilder: (context, index) {
                      if (index >= items.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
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
    final otherTotal = receipts.fold<num>(
      0,
      (sum, item) => sum + item.totalAmount,
    );
    return Column(
      children: [
        if (receipts.isNotEmpty)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${l10n.translate('admin_total')}: ${_visibleMoney(context, otherTotal)}',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkOf(context),
                ),
              ),
            ),
          ),
        Expanded(
          child:
              (!provider.isInitialized || provider.isLoading) &&
                  receipts.isEmpty &&
                  !provider.hasError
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
        Expanded(
          child:
              (!provider.isInitialized || provider.isLoading) &&
                  types.isEmpty &&
                  !provider.hasError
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
        Expanded(
          child:
              (!provider.isInitialized || provider.isLoading) &&
                  amounts.isEmpty &&
                  !provider.hasError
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
                      (receipt.studentName ?? '').trim().isEmpty
                          ? '—'
                          : receipt.studentName!.trim(),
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
                    '${receipt.feeItemCount} ${l10n.translate('admin_fee_items')}',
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

class _FeesFilterResult {
  final String section;
  final String? status;
  final String? classId;
  final String? month;
  final int? year;
  final String? feeType;
  final String accountingTab;
  final String? expenseType;

  const _FeesFilterResult({
    required this.section,
    this.status,
    this.classId,
    this.month,
    this.year,
    this.feeType,
    this.accountingTab = 'expenses',
    this.expenseType,
  });
}

class _AdminFeesFilterSheet extends StatefulWidget {
  final List<String> sections;
  final String initialSection;
  final String? initialStatus;
  final String? initialClassId;
  final String? initialMonth;
  final int? initialYear;
  final String? initialFeeType;
  final List<AdminFeeType> feeTypeOptions;
  final String initialAccountingTab;
  final bool showIncomeTab;
  final String? initialExpenseType;
  final List<AdminOption> expenseTypeOptions;
  final List<AdminOption> classOptions;
  final List<AdminOption> Function(String section) classesForSection;

  const _AdminFeesFilterSheet({
    required this.sections,
    required this.initialSection,
    this.initialStatus,
    this.initialClassId,
    this.initialMonth,
    this.initialYear,
    this.initialFeeType,
    this.feeTypeOptions = const [],
    this.initialAccountingTab = 'expenses',
    this.showIncomeTab = true,
    this.initialExpenseType,
    this.expenseTypeOptions = const [],
    required this.classOptions,
    required this.classesForSection,
  });

  @override
  State<_AdminFeesFilterSheet> createState() => _AdminFeesFilterSheetState();
}

class _AdminFeesFilterSheetState extends State<_AdminFeesFilterSheet> {
  late String _section;
  String? _status;
  String? _classId;
  String? _month;
  int? _year;
  String? _feeType;
  late String _accountingTab;
  String? _expenseType;

  @override
  void initState() {
    super.initState();
    _section = widget.initialSection;
    _status = widget.initialStatus;
    _classId = widget.initialClassId;
    _month = widget.initialMonth;
    _year = widget.initialYear;
    _feeType = widget.initialFeeType;
    _accountingTab = widget.initialAccountingTab;
    _expenseType = widget.initialExpenseType;
  }

  String _sectionLabel(AppLocalizations l10n, String section) {
    switch (section) {
      case 'monthly':
        return l10n.translate('admin_monthly_fees');
      case 'dues':
        return l10n.translate('admin_dues');
      case 'other':
        return l10n.translate('admin_other_fees');
      case 'accounting':
        return l10n.translate('admin_income_expenses');
      case 'types':
        return l10n.translate('admin_fee_types');
      case 'class_fees':
        return l10n.translate('admin_class_fees');
      default:
        return l10n.translate('admin_reports');
    }
  }

  bool get _showsClass =>
      _section == 'monthly' ||
      _section == 'dues' ||
      _section == 'other' ||
      _section == 'class_fees';

  bool get _showsPeriod =>
      _section == 'monthly' ||
      _section == 'dues' ||
      _section == 'other' ||
      _section == 'accounting';

  bool get _showsStatus =>
      _section == 'monthly' || _section == 'types' || _section == 'class_fees';

  bool get _hasFilters {
    if (_section == 'reports') return false;
    if (_section == 'accounting') {
      return _accountingTab != 'expenses' ||
          _month != null ||
          _year != null ||
          _expenseType != null;
    }
    return (_showsStatus && _status != null) ||
        (_showsClass && _classId != null) ||
        (_showsPeriod && (_month != null || _year != null)) ||
        (_section == 'other' && _feeType != null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final years = [for (var value = 2020; value <= 2099; value++) value];
    final classOptions = widget.classesForSection(_section);
    final hasSelectedClass = classOptions.any(
      (option) => option.id == _classId,
    );

    return AdminFilterSheetFrame(
      title: l10n.translate('admin_filters'),
      subtitle: _sectionLabel(l10n, _section),
      onClear: _hasFilters
          ? () => setState(() {
              _status = null;
              _classId = null;
              _month = null;
              _year = null;
              _feeType = null;
              _accountingTab = 'expenses';
              _expenseType = null;
            })
          : null,
      onApply: () => Navigator.of(context).pop(
        _FeesFilterResult(
          section: _section,
          status: _status,
          classId: _classId,
          month: _month,
          year: _year,
          feeType: _feeType,
          accountingTab: _accountingTab,
          expenseType: _expenseType,
        ),
      ),
      children: [
        if (widget.sections.length > 1) ...[
          AdminFilterSectionLabel(l10n.translate('admin_filter_section')),
          SizedBox(height: 8.h),
          AdminFilterChipWrap(
            children: [
              for (final section in widget.sections)
                AdminFilterChipOption(
                  key: ValueKey('admin_fees_filter_section_$section'),
                  label: _sectionLabel(l10n, section),
                  selected: _section == section,
                  onTap: () => setState(() {
                    if (_section == section) return;
                    _section = section;
                    _status = null;
                    _classId = null;
                    _month = null;
                    _year = null;
                    _feeType = null;
                    _expenseType = null;
                  }),
                ),
            ],
          ),
          SizedBox(height: 18.h),
        ],
        if (_section == 'accounting' && widget.showIncomeTab) ...[
          AdminFilterSectionLabel(l10n.translate('admin_income_expenses')),
          SizedBox(height: 8.h),
          AdminFilterChipWrap(
            children: [
              AdminFilterChipOption(
                key: const ValueKey('admin_expenses_filter_tab_expenses'),
                label: l10n.translate('admin_expenses'),
                selected: _accountingTab == 'expenses',
                onTap: () => setState(() => _accountingTab = 'expenses'),
              ),
              AdminFilterChipOption(
                key: const ValueKey('admin_expenses_filter_tab_income'),
                label: l10n.translate('admin_income'),
                selected: _accountingTab == 'income',
                onTap: () => setState(() => _accountingTab = 'income'),
              ),
            ],
          ),
          SizedBox(height: 18.h),
        ],
        if (_showsStatus) ...[
          AdminFilterSectionLabel(l10n.translate('admin_status')),
          SizedBox(height: 8.h),
          AdminFilterChipWrap(
            children: [
              for (final status
                  in _section == 'monthly'
                      ? const [null, 'paid', 'pending', 'cancelled']
                      : const [null, 'active', 'inactive'])
                AdminFilterChipOption(
                  label: status == null
                      ? l10n.translate('admin_all_status')
                      : adminFeeStatusLabel(l10n, status),
                  selected: _status == status,
                  onTap: () => setState(() => _status = status),
                ),
            ],
          ),
          SizedBox(height: 18.h),
        ],
        if (_section == 'other' && widget.feeTypeOptions.isNotEmpty) ...[
          AdminFilterSectionLabel(l10n.translate('admin_fee_type')),
          SizedBox(height: 8.h),
          AppSurfaceDropdown<String>(
            value: widget.feeTypeOptions.any((type) => type.id == _feeType)
                ? _feeType
                : '',
            hint: l10n.translate('admin_fee_type'),
            items: [
              DropdownMenuItem(
                value: '',
                child: Text(l10n.translate('admin_all_status')),
              ),
              for (final type in widget.feeTypeOptions)
                DropdownMenuItem(
                  value: type.id,
                  child: Text(type.name, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (value) => setState(() {
              final normalized = (value ?? '').trim();
              _feeType = normalized.isEmpty ? null : normalized;
            }),
          ),
          SizedBox(height: 18.h),
        ],
        if (_section == 'accounting' &&
            _accountingTab == 'expenses' &&
            widget.expenseTypeOptions.isNotEmpty) ...[
          AdminFilterSectionLabel(l10n.translate('admin_expense_type')),
          SizedBox(height: 8.h),
          AppSurfaceDropdown<String>(
            value:
                widget.expenseTypeOptions.any(
                  (option) => option.label == _expenseType,
                )
                ? _expenseType
                : '',
            hint: l10n.translate('admin_expense_type'),
            items: [
              DropdownMenuItem(
                value: '',
                child: Text(l10n.translate('admin_all_status')),
              ),
              for (final option in widget.expenseTypeOptions)
                DropdownMenuItem(
                  value: option.label,
                  child: Text(
                    option.label.isEmpty ? option.id : option.label,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) => setState(() {
              final normalized = (value ?? '').trim();
              _expenseType = normalized.isEmpty ? null : normalized;
            }),
          ),
          SizedBox(height: 18.h),
        ],
        if (_showsClass) ...[
          AdminFilterSectionLabel(l10n.translate('admin_class_batch')),
          SizedBox(height: 8.h),
          AppSurfaceDropdown<String>(
            value: hasSelectedClass ? _classId : '',
            hint: l10n.translate('admin_all_class_batches'),
            items: [
              DropdownMenuItem(
                value: '',
                child: Text(l10n.translate('admin_all_class_batches')),
              ),
              for (final option in classOptions)
                DropdownMenuItem(
                  value: option.id,
                  child: Text(
                    option.label.isEmpty ? option.id : option.label,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) => setState(() {
              final normalized = (value ?? '').trim();
              _classId = normalized.isEmpty ? null : normalized;
            }),
          ),
          if (_showsPeriod) SizedBox(height: 18.h),
        ],
        if (_showsPeriod) ...[
          Row(
            children: [
              Expanded(
                child: AppSurfaceDropdown<String>(
                  value: _month ?? '',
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
                  onChanged: (value) => setState(() {
                    final normalized = (value ?? '').trim();
                    _month = normalized.isEmpty ? null : normalized;
                  }),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: AppSurfaceDropdown<int>(
                  value: _year ?? 0,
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
                      setState(() => _year = value == 0 ? null : value),
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
        ],
      ],
    );
  }
}
