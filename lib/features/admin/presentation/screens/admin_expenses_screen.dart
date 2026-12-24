import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/app_surface_dropdown.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../data/services/admin_fees_service.dart';
import '../../data/services/admin_v1_service.dart';
import '../../models/admin_fees.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_session.dart';
import '../../models/admin_v1_models.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_error_utils.dart';
import '../../utils/admin_v1_access.dart';
import '../widgets/admin_daily_widgets.dart';
import '../widgets/admin_fee_widgets.dart';
import '../widgets/admin_form_widgets.dart';
import '../widgets/admin_list_ui.dart';

/// Filter and search state for income and expenses, shared with the fees
/// screen app bar when this screen is embedded there.
class AdminExpensesController extends ChangeNotifier {
  String tab = 'expenses';
  int? month;
  int? year;
  String? expenseType;
  String search = '';
  bool canViewIncome = true;
  List<AdminOption> expenseTypes = const [];
  List<AdminExpense> visibleExpenses = const [];
  List<AdminCollectedFee> visibleIncome = const [];

  static const List<String> monthNames = [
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

  String? get monthName => month == null || month! < 1 || month! > 12
      ? null
      : monthNames[month! - 1];

  bool get hasFilters =>
      tab != 'expenses' ||
      month != null ||
      year != null ||
      (expenseType ?? '').isNotEmpty;

  bool get hasVisibleItems =>
      tab == 'income' ? visibleIncome.isNotEmpty : visibleExpenses.isNotEmpty;

  Future<void> Function({
    required String tab,
    String? month,
    int? year,
    String? expenseType,
  })?
  _apply;

  Future<void> Function()? _loadTypes;

  void setSearch(String value) {
    final next = value.trim();
    if (next == search) return;
    search = next;
    notifyListeners();
  }

  Future<void> applyFilters({
    required String tab,
    String? month,
    int? year,
    String? expenseType,
  }) async {
    final index = month == null ? -1 : monthNames.indexOf(month);
    this.tab = tab;
    this.month = index < 0 ? null : index + 1;
    this.year = year;
    this.expenseType = (expenseType ?? '').trim().isEmpty
        ? null
        : expenseType!.trim();
    notifyListeners();
    if (kDebugMode) {
      debugPrint(
        '[AdminIncome] apply tab=$tab month=${this.month} year=$year '
        'mounted=${_apply != null}',
      );
    }
    await _apply?.call(
      tab: tab,
      month: index < 0 ? null : '${index + 1}',
      year: year,
      expenseType: expenseType,
    );
  }

  Future<void> loadExpenseTypes() async {
    await _loadTypes?.call();
  }

  void refresh() => notifyListeners();

  void share(BuildContext context, AppLocalizations l10n) {
    final income = tab == 'income';
    final lines = <String>[
      l10n.translate(income ? 'admin_income' : 'admin_expenses'),
      if (income)
        for (final item in visibleIncome)
          [
            item.studentName ?? '',
            item.className ?? '',
            adminDateDisplay(item.date),
            adminMoney(item.amount),
          ].where((part) => part.trim().isNotEmpty).join(' · ')
      else
        for (final item in visibleExpenses)
          [
            item.expenseType ?? '',
            adminDateDisplay(item.date),
            adminMoney(item.amount),
          ].where((part) => part.trim().isNotEmpty).join(' · '),
    ];
    if (lines.length <= 1) return;
    shareAdminText(
      context,
      lines.join('\n'),
      copiedMessage: l10n.translate('admin_fee_list_copied'),
    );
  }
}

class AdminExpensesScreen extends StatefulWidget {
  final AdminSession session;
  final AdminV1Service? service;
  final AdminFeesService? feesService;
  final bool embedded;
  final AdminExpensesController? controller;

  const AdminExpensesScreen({
    super.key,
    required this.session,
    this.service,
    this.feesService,
    this.embedded = false,
    this.controller,
  });

  @override
  State<AdminExpensesScreen> createState() => _AdminExpensesScreenState();
}

class _AdminExpensesScreenState extends State<AdminExpensesScreen> {
  late final AdminV1Service _service;
  late final AdminFeesService _feesService;
  late final AdminExpensesController _controller;
  late final bool _ownsController;
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  bool _showSearch = false;
  String _tab = 'expenses';
  int? _month;
  int? _year;
  String? _expenseType;

  int _expensesRequest = 0;
  int _incomeRequest = 0;
  bool _expensesLoading = true;
  bool _expensesForbidden = false;
  String? _expensesError;
  List<AdminExpense> _expenses = const [];
  num? _expensesServerTotal;

  bool _incomeLoading = false;
  bool _incomeLoaded = false;
  bool _incomeForbidden = false;
  String? _incomeError;
  List<AdminCollectedFee> _income = const [];
  num? _incomeServerTotal;

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);
  bool get _canManageExpenses =>
      canViewAdminExpenses(_policy, AdminAction.view) &&
      (canViewAdminExpenses(_policy, AdminAction.create) ||
          canViewAdminExpenses(_policy, AdminAction.edit));
  bool get _canEdit => canViewAdminExpenses(_policy, AdminAction.edit);
  bool get _canViewIncome => _policy.canViewIncomeExpense;

  List<AdminExpense> get _visibleExpenses {
    final query = _controller.search.toLowerCase();
    final type = (_expenseType ?? '').trim().toLowerCase();
    return _expenses
        .where((expense) {
          if (!_matchesPeriod(expense.date)) return false;
          if (type.isNotEmpty &&
              (expense.expenseType ?? '').trim().toLowerCase() != type) {
            return false;
          }
          if (query.isEmpty) return true;
          return [
            expense.expenseType ?? '',
            expense.description ?? '',
            expense.date ?? '',
            expense.amount.toString(),
            _expensePerson(expense),
          ].join(' ').toLowerCase().contains(query);
        })
        .toList(growable: false);
  }

  List<AdminCollectedFee> get _visibleIncome {
    final query = _controller.search.toLowerCase();
    return _income
        .where((item) {
          if (query.isEmpty) return true;
          return [
            item.studentName ?? '',
            item.className ?? '',
            item.date ?? '',
            item.month ?? '',
            item.source,
            item.amount.toString(),
          ].join(' ').toLowerCase().contains(query);
        })
        .toList(growable: false);
  }

  String _collectedSourceLabel(AppLocalizations l10n, String source) {
    switch (source) {
      case 'monthly':
        return l10n.translate('admin_monthly_fees');
      case 'admission':
        return l10n.translate('admin_admission_fees');
      default:
        return l10n.translate('admin_other_fees');
    }
  }

  String? get _monthName {
    final month = _month;
    if (month == null || month < 1 || month > 12) return null;
    return AdminExpensesController.monthNames[month - 1];
  }

  String _expensePerson(AdminExpense expense) {
    final teacher = expense.raw['teacher'];
    if (teacher is String && teacher.trim().isNotEmpty) return teacher.trim();
    if (teacher is Map) {
      final name = teacher['name']?.toString().trim() ?? '';
      if (name.isNotEmpty) return name;
    }
    final employee = expense.raw['employee'];
    if (employee is String && employee.trim().isNotEmpty) {
      return employee.trim();
    }
    if (employee is Map) {
      return employee['name']?.toString().trim() ?? '';
    }
    return '';
  }

  void _syncController() {
    _controller
      ..tab = _tab
      ..month = _month
      ..year = _year
      ..expenseType = _expenseType
      ..canViewIncome = _canViewIncome
      ..visibleExpenses = _visibleExpenses
      ..visibleIncome = _visibleIncome;
  }

  Future<void> _applyControllerFilters({
    required String tab,
    String? month,
    int? year,
    String? expenseType,
  }) async {
    if (!mounted) return;
    final nextMonth = int.tryParse(month ?? '');
    final nextType = (expenseType ?? '').trim().isEmpty
        ? null
        : expenseType!.trim();
    final tabChanged = tab != _tab;
    final changed =
        tabChanged ||
        nextMonth != _month ||
        year != _year ||
        nextType != _expenseType;
    setState(() {
      _tab = tab;
      _month = nextMonth;
      _year = year;
      _expenseType = nextType;
      _syncController();
    });
    if (changed) await _loadExpenses();
    if (tab == 'income' && (!_incomeLoaded || changed)) {
      await _loadIncome();
    }
    if (mounted) {
      _syncController();
      _controller.refresh();
    }
  }

  Future<void> _loadExpenseTypes() async {
    if (_controller.expenseTypes.isNotEmpty) return;
    try {
      final options = await _service.getExpenseCreateOptions();
      _controller.expenseTypes = options.types;
    } catch (_) {}
  }

  bool _matchesPeriod(String? raw) {
    if (_month == null && _year == null) return true;
    final parsed = parseAdminFeeDate(raw);
    if (parsed == null) return false;
    if (_year != null && parsed.year != _year) return false;
    if (_month != null && parsed.month != _month) return false;
    return true;
  }

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminV1Service();
    _feesService = widget.feesService ?? AdminFeesService();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? AdminExpensesController();
    _tab = _controller.tab;
    _month = _controller.month;
    _year = _controller.year;
    _expenseType = _controller.expenseType;
    _controller
      .._apply = _applyControllerFilters
      .._loadTypes = _loadExpenseTypes;
    _controller.addListener(_onControllerChanged);
    _syncController();
    _loadExpenses();
    if (_tab == 'income') _loadIncome();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    if (identical(_controller._apply, _applyControllerFilters)) {
      _controller._apply = null;
    }
    _controller._loadTypes = null;
    if (_ownsController) _controller.dispose();
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _loadExpenses() async {
    final request = ++_expensesRequest;
    if (!canViewAdminExpenses(_policy, AdminAction.view)) {
      setState(() {
        _expensesLoading = false;
        _expensesForbidden = true;
      });
      return;
    }
    setState(() {
      _expensesLoading = true;
      _expensesError = null;
      _expensesForbidden = false;
      _expenses = const [];
    });
    try {
      final items = <AdminExpense>[];
      var page = 1;
      var hasMore = true;
      num? serverTotal;
      final month = _month;
      final year = _year;
      final type = _expenseType;
      while (hasMore && page <= 50) {
        final result = await _service.getExpenses(
          month: month,
          year: year,
          type: type,
          page: page,
        );
        if (!mounted || request != _expensesRequest) return;
        serverTotal ??= result.amountTotal;
        items.addAll(result.items);
        hasMore =
            result.hasMore && result.items.isNotEmpty && result.page >= page;
        page++;
      }
      if (!mounted || request != _expensesRequest) return;
      setState(() {
        _expenses = items;
        _expensesServerTotal = serverTotal;
        _expensesLoading = false;
      });
      if (kDebugMode) {
        debugPrint(
          '[AdminMoney] expenses loaded month=$_month year=$_year '
          'rows=${items.length} serverTotal=$serverTotal',
        );
      }
    } catch (error) {
      if (!mounted || request != _expensesRequest) return;
      setState(() {
        _expensesForbidden = isAdminApiForbidden(error);
        _expensesError = adminErrorText(error);
        _expensesLoading = false;
      });
    }
  }

  Future<void> _loadIncome() async {
    final request = ++_incomeRequest;
    final month = _monthName;
    final year = _year;
    setState(() {
      _incomeLoading = true;
      _incomeError = null;
      _incomeForbidden = false;
    });
    try {
      final items = <AdminCollectedFee>[];
      final ids = <String>{};
      var page = 1;
      var hasMore = true;
      num? serverTotal;
      while (hasMore && page <= 50) {
        final result = await _feesService.getCollectedFees(
          month: month,
          year: year,
          page: page,
        );
        if (!mounted || request != _incomeRequest) return;
        serverTotal ??= result.totalCollected;
        for (final item in result.items) {
          if (ids.add(item.rowKey)) items.add(item);
        }
        final loadedAll =
            result.totalCount != null && items.length >= result.totalCount!;
        hasMore =
            !loadedAll &&
            (result.hasMore ||
                (result.totalCount != null &&
                    items.length < result.totalCount!)) &&
            result.items.isNotEmpty &&
            result.page >= page;
        page++;
      }
      if (kDebugMode) {
        debugPrint(
          '[AdminMoney] income collected=${items.length}/$serverTotal '
          'filter month=$month year=$year tab=$_tab',
        );
      }
      if (!mounted || request != _incomeRequest) return;
      setState(() {
        _income = items;
        _incomeServerTotal = serverTotal;
        _incomeLoaded = true;
        _incomeLoading = false;
      });
    } catch (error) {
      if (!mounted || request != _incomeRequest) return;
      setState(() {
        _incomeForbidden = isAdminApiForbidden(error);
        _incomeError = adminErrorText(error);
        _incomeLoaded = true;
        _incomeLoading = false;
      });
    }
  }

  Future<void> _openFilters(AppLocalizations l10n) async {
    final showIncomeTab = _canViewIncome;
    final result = await showAdminFilterSheet<_ExpenseFilterResult>(
      context: context,
      builder: (_) => _AdminExpensesFilterSheet(
        initialTab: _tab,
        initialMonth: _month,
        initialYear: _year,
        showIncomeTab: showIncomeTab,
      ),
    );
    if (result == null || !mounted) return;
    final tabChanged = result.tab != _tab;
    final filtersChanged = result.month != _month || result.year != _year;
    setState(() {
      _tab = result.tab;
      _month = result.month;
      _year = result.year;
    });
    if (result.tab == 'income') {
      if (!_incomeLoaded || filtersChanged || tabChanged) await _loadIncome();
    } else if (tabChanged || filtersChanged) {
      await _loadExpenses();
    }
  }

  Future<void> _openForm({AdminExpense? expense}) async {
    final saved = await guardAdminBottomSheet(
      () => showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        builder: (_) => AdminAsyncSheet<AdminExpenseOptions>(
          load: () => expense == null
              ? _service.getExpenseCreateOptions()
              : _service.getExpenseEditOptions(expense.id),
          closeOnError: true,
          onError: (error) {
            if (!mounted) return;
            showAdminSnack(
              context,
              localizeAdminError(context, adminErrorText(error)),
            );
          },
          builder: (_, options) => _ExpenseFormSheet(
            service: _service,
            isEdit: expense != null,
            options: options,
            expense: expense,
          ),
        ),
      ),
    );
    if (saved != true || !mounted) return;
    final l10n = AppLocalizations.of(context)!;
    showAdminSnack(
      context,
      l10n.translate(
        expense == null ? 'admin_expense_created' : 'admin_expense_updated',
      ),
    );
    await _loadExpenses();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    _syncController();
    final hasActiveFilters = _controller.hasFilters;
    final content = Column(
      children: [
        if (!widget.embedded)
          AdminCollapsibleSearch(
            visible: _showSearch,
            controller: _searchController,
            focusNode: _searchFocus,
            hintText: l10n.translate('admin_search'),
            onChanged: _controller.setSearch,
          ),
        _summary(l10n),
        Expanded(
          child: _tab == 'income' ? _incomeBody(l10n) : _expensesBody(l10n),
        ),
      ],
    );
    return Scaffold(
      backgroundColor: widget.embedded
          ? Colors.transparent
          : Theme.of(context).scaffoldBackgroundColor,
      floatingActionButton: _tab == 'expenses' && _canManageExpenses
          ? AdminCircularFab(
              key: const ValueKey('admin_expenses_add_button'),
              tooltip: l10n.translate('admin_add_expense'),
              onPressed: () => _openForm(),
            )
          : null,
      body: Column(
        children: [
          if (!widget.embedded)
            CustomAppBar(
              title: l10n.translate(
                _tab == 'income' ? 'admin_income' : 'admin_income_expenses',
              ),
              actions: [
                AppBarCircleButton(
                  key: const ValueKey('admin_expenses_search_button'),
                  icon: _showSearch
                      ? Icons.close_rounded
                      : Icons.search_rounded,
                  tooltip: l10n.translate('admin_search'),
                  onTap: () {
                    setState(() => _showSearch = !_showSearch);
                    if (!_showSearch) {
                      _searchController.clear();
                      _controller.setSearch('');
                      FocusScope.of(context).unfocus();
                    }
                  },
                ),
                AdminFilterButton(
                  key: const ValueKey('admin_expenses_filter_button'),
                  tooltip: l10n.translate('admin_filters'),
                  active: hasActiveFilters,
                  onTap: () => _openFilters(l10n),
                ),
                AppBarCircleButton(
                  key: const ValueKey('admin_expenses_share_button'),
                  icon: Icons.share_outlined,
                  tooltip: l10n.translate('admin_share_fee_list'),
                  onTap: () => _controller.share(context, l10n),
                ),
              ],
            ),
          Expanded(child: content),
        ],
      ),
    );
  }

  Widget _summary(AppLocalizations l10n) {
    final income = _tab == 'income';
    final loaded = income ? _incomeLoaded : !_expensesLoading;
    final blocked = income
        ? (_incomeForbidden || _incomeError != null)
        : (_expensesForbidden || _expensesError != null);
    if (!loaded || blocked) return const SizedBox.shrink();
    final count = income ? _visibleIncome.length : _visibleExpenses.length;
    if (count == 0) return const SizedBox.shrink();
    final searching = _controller.search.trim().isNotEmpty;
    final total = income
        ? (!searching && _incomeServerTotal != null
              ? _incomeServerTotal!
              : _visibleIncome.fold<num>(0, (sum, item) => sum + item.amount))
        : (!searching && _expensesServerTotal != null
              ? _expensesServerTotal!
              : _visibleExpenses.fold<num>(
                  0,
                  (sum, item) => sum + item.amount,
                ));
    final label = l10n.translate(
      income ? 'admin_total_income' : 'admin_total_expenses',
    );
    final color = income ? AppColors.success : AppColors.error;
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 8.h),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: AppColors.surfaceOf(context),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.borderOf(context)),
        ),
        child: Row(
          children: [
            Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                income ? Icons.savings_outlined : Icons.receipt_long_outlined,
                size: 20.sp,
                color: color,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$label: ${_money(total)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.inkOf(context),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.mutedOf(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _money(num value) {
    if (!widget.session.canSeeFinance) return '—';
    return adminMoney(value);
  }

  Widget _expensesBody(AppLocalizations l10n) {
    final items = _visibleExpenses;
    return AdminAsyncBody(
      loading: _expensesLoading,
      hasData: items.isNotEmpty,
      forbidden: _expensesForbidden,
      error: _expensesError,
      empty: items.isEmpty,
      emptyMessage: l10n.translate('admin_no_expenses'),
      emptyIcon: Icons.receipt_long_outlined,
      onRetry: _loadExpenses,
      child: AppRefreshable(
        onRefresh: _loadExpenses,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 96.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_expensesError != null)
                Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: AdminInlineBanner(
                    message: localizeAdminError(context, _expensesError),
                    onRetry: _loadExpenses,
                  ),
                ),
              for (var index = 0; index < items.length; index++) ...[
                if (index > 0) SizedBox(height: 10.h),
                _FinanceTile(
                  icon: Icons.receipt_long_outlined,
                  iconColor: AppColors.error,
                  title: [
                    if ((items[index].expenseType ?? '').trim().isNotEmpty)
                      items[index].expenseType!.trim(),
                    if ((items[index].description ?? '').trim().isNotEmpty)
                      items[index].description!.trim(),
                  ].join(' · ').ifEmpty(l10n.translate('admin_expense')),
                  subtitle: [
                    if (_expensePerson(items[index]).isNotEmpty)
                      _expensePerson(items[index]),
                    if ((items[index].date ?? '').trim().isNotEmpty)
                      adminDateDisplay(items[index].date),
                  ].join(' · '),
                  amount: _money(items[index].amount),
                  onTap: _canEdit
                      ? () => _openForm(expense: items[index])
                      : null,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _incomeBody(AppLocalizations l10n) {
    if (!_incomeLoaded && _canViewIncome) {
      return AdminAsyncBody(
        loading: true,
        hasData: false,
        forbidden: false,
        error: null,
        empty: false,
        emptyMessage: l10n.translate('admin_no_income'),
        onRetry: _loadIncome,
        child: const SizedBox.shrink(),
      );
    }
    final items = _visibleIncome;
    return AdminAsyncBody(
      loading: _incomeLoading,
      hasData: items.isNotEmpty,
      forbidden: _incomeForbidden,
      error: _incomeError,
      empty: items.isEmpty,
      emptyMessage: l10n.translate('admin_no_income'),
      emptyIcon: Icons.savings_outlined,
      onRetry: _loadIncome,
      child: AppRefreshable(
        onRefresh: _loadIncome,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 96.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_incomeError != null)
                Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: AdminInlineBanner(
                    message: localizeAdminError(context, _incomeError),
                    onRetry: _loadIncome,
                  ),
                ),
              for (var index = 0; index < items.length; index++) ...[
                if (index > 0) SizedBox(height: 10.h),
                _FinanceTile(
                  icon: Icons.savings_outlined,
                  iconColor: AppColors.success,
                  title: (items[index].studentName ?? '').trim().isEmpty
                      ? l10n.translate('admin_income')
                      : items[index].studentName!.trim(),
                  subtitle: [
                    _collectedSourceLabel(l10n, items[index].source),
                    if ((items[index].className ?? '').trim().isNotEmpty)
                      items[index].className!.trim(),
                    if ((items[index].month ?? '').trim().isNotEmpty)
                      items[index].month!.trim(),
                    if ((items[index].date ?? '').trim().isNotEmpty)
                      adminDateDisplay(items[index].date),
                  ].join(' · '),
                  amount: _money(items[index].amount),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

extension on String {
  String ifEmpty(String fallback) => trim().isEmpty ? fallback : this;
}

class _FinanceTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String amount;
  final VoidCallback? onTap;

  const _FinanceTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.amount,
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
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(icon, size: 20.sp, color: iconColor),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkOf(context),
                      ),
                    ),
                    if (subtitle.trim().isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
              Text(
                amount,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.inkOf(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpenseFormSheet extends StatefulWidget {
  final AdminV1Service service;
  final bool isEdit;
  final AdminExpenseOptions options;
  final AdminExpense? expense;

  const _ExpenseFormSheet({
    required this.service,
    required this.isEdit,
    required this.options,
    this.expense,
  });

  @override
  State<_ExpenseFormSheet> createState() => _ExpenseFormSheetState();
}

class _ExpenseFormSheetState extends State<_ExpenseFormSheet> {
  late final TextEditingController _amount;
  late final TextEditingController _date;
  late final TextEditingController _description;
  String? _typeId;
  String? _teacherId;
  String? _employeeId;
  bool _saving = false;
  String? _error;

  Map<String, dynamic> get _current => widget.options.currentValues;

  @override
  void initState() {
    super.initState();
    final current = _current;
    final expense = widget.expense;
    _amount = TextEditingController(
      text:
          _firstValue(current, const [
            'amount',
            'expense_amount',
          ])?.toString() ??
          (expense != null ? expense.amount.toString() : ''),
    );
    _date = TextEditingController(
      text:
          _firstValue(current, const ['date', 'expense_date'])?.toString() ??
          expense?.date ??
          adminIsoDate(DateTime.now()),
    );
    _description = TextEditingController(
      text:
          _firstValue(current, const ['description', 'note'])?.toString() ??
          expense?.description ??
          '',
    );
    final type =
        _firstValue(current, const [
          'expense_type_id',
          'expense_type',
          'type_id',
        ])?.toString() ??
        expense?.expenseType;
    _typeId = _matchOption(widget.options.types, type);
    _teacherId = _matchOption(
      widget.options.teachers,
      _firstValue(current, const ['teacher_id'])?.toString() ??
          expense?.teacherId,
    );
    _employeeId = _matchOption(
      widget.options.employees,
      _firstValue(current, const ['employee_id'])?.toString() ??
          expense?.employeeId,
    );
  }

  static dynamic _firstValue(Map<String, dynamic> source, List<String> keys) {
    for (final key in keys) {
      final value = source[key];
      if (value != null && value.toString().trim().isNotEmpty) return value;
    }
    return null;
  }

  static String? _matchOption(List<AdminOption> options, String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) return null;
    for (final option in options) {
      if (option.id == raw || option.label == raw) return option.id;
    }
    return null;
  }

  @override
  void dispose() {
    _amount.dispose();
    _date.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final current = DateTime.tryParse(_date.text.trim()) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(current.year - 5),
      lastDate: DateTime(current.year + 2),
    );
    if (picked == null) return;
    setState(() => _date.text = adminIsoDate(picked));
  }

  String get _typeLabel =>
      _typeId == null ? '' : _typeName(_typeId!).trim().toLowerCase();

  bool get _isTeacherSalary => _typeLabel == 'teacher salary';

  bool get _isStaffSalary =>
      _typeLabel == 'staff salary' || _typeLabel == 'employee salary';

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final amount = num.tryParse(_amount.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _error = l10n.translate('admin_enter_valid_amount'));
      return;
    }
    if (_date.text.trim().isEmpty) {
      setState(() => _error = l10n.translate('admin_date_required'));
      return;
    }
    if (widget.options.types.isNotEmpty && (_typeId ?? '').isEmpty) {
      setState(() => _error = l10n.translate('admin_select_expense_type'));
      return;
    }
    if (_isTeacherSalary && (_teacherId ?? '').isEmpty) {
      setState(() => _error = l10n.translate('admin_select_teacher'));
      return;
    }
    if (_isStaffSalary && (_employeeId ?? '').isEmpty) {
      setState(() => _error = l10n.translate('admin_select_employee'));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final fields = <String, dynamic>{
      'amount': amount,
      'date': _date.text.trim(),
      if (_description.text.trim().isNotEmpty)
        'description': _description.text.trim(),
      if ((_typeId ?? '').isNotEmpty) 'expense_type': _typeName(_typeId!),
      if (_isTeacherSalary) 'teacher_id': _idValue(_teacherId!),
      if (_isStaffSalary) 'employee_id': _idValue(_employeeId!),
    };
    try {
      if (widget.isEdit && widget.expense != null) {
        await widget.service.updateExpense(widget.expense!.id, fields);
      } else {
        await widget.service.createExpense(fields);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = adminErrorText(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, viewInsets + 24.h),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.translate(
                widget.isEdit ? 'admin_edit_expense' : 'admin_add_expense',
              ),
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.inkOf(context),
              ),
            ),
            SizedBox(height: 16.h),
            if (_error != null)
              Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: AdminInlineBanner(
                  message: localizeAdminError(context, _error),
                ),
              ),
            TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.translate('admin_amount'),
              ),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _date,
              readOnly: true,
              onTap: _pickDate,
              decoration: InputDecoration(
                labelText: l10n.translate('admin_date'),
                suffixIcon: const Icon(Icons.calendar_today_outlined),
              ),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _description,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: l10n.translate('admin_description'),
              ),
            ),
            if (widget.options.types.isNotEmpty) ...[
              SizedBox(height: 12.h),
              DropdownButtonFormField<String>(
                value: _typeId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.translate('admin_expense_type'),
                ),
                items: [
                  for (final option in widget.options.types)
                    DropdownMenuItem(
                      value: option.id,
                      child: Text(
                        option.label.isEmpty ? option.id : option.label,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) => setState(() => _typeId = value),
              ),
            ],
            if ((_isTeacherSalary || _teacherId != null) &&
                widget.options.teachers.isNotEmpty) ...[
              SizedBox(height: 12.h),
              DropdownButtonFormField<String>(
                value: _teacherId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.translate('admin_teacher'),
                ),
                items: [
                  for (final option in widget.options.teachers)
                    DropdownMenuItem(
                      value: option.id,
                      child: Text(
                        option.label.isEmpty ? option.id : option.label,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) => setState(() => _teacherId = value),
              ),
            ],
            if ((_isStaffSalary || _employeeId != null) &&
                widget.options.employees.isNotEmpty) ...[
              SizedBox(height: 12.h),
              DropdownButtonFormField<String>(
                value: _employeeId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.translate('admin_employee'),
                ),
                items: [
                  for (final option in widget.options.employees)
                    DropdownMenuItem(
                      value: option.id,
                      child: Text(
                        option.label.isEmpty ? option.id : option.label,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) => setState(() => _employeeId = value),
              ),
            ],
            SizedBox(height: 20.h),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(l10n.translate('save')),
            ),
          ],
        ),
      ),
    );
  }

  String _typeName(String id) {
    for (final option in widget.options.types) {
      if (option.id != id) continue;
      final label = option.label.trim();
      return label.isNotEmpty ? label : id;
    }
    return id;
  }

  static Object _idValue(String id) => int.tryParse(id) ?? id;
}

class _ExpenseFilterResult {
  final String tab;
  final int? month;
  final int? year;

  const _ExpenseFilterResult({required this.tab, this.month, this.year});
}

class _AdminExpensesFilterSheet extends StatefulWidget {
  final String initialTab;
  final int? initialMonth;
  final int? initialYear;
  final bool showIncomeTab;

  const _AdminExpensesFilterSheet({
    required this.initialTab,
    this.initialMonth,
    this.initialYear,
    required this.showIncomeTab,
  });

  @override
  State<_AdminExpensesFilterSheet> createState() =>
      _AdminExpensesFilterSheetState();
}

class _AdminExpensesFilterSheetState extends State<_AdminExpensesFilterSheet> {
  late String _tab;
  int? _month;
  int? _year;

  @override
  void initState() {
    super.initState();
    _tab = widget.showIncomeTab ? widget.initialTab : 'expenses';
    _month = widget.initialMonth;
    _year = widget.initialYear;
  }

  bool get _hasFilters => _tab != 'expenses' || _month != null || _year != null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final years = [for (var value = 2020; value <= 2099; value++) value];
    return AdminFilterSheetFrame(
      title: l10n.translate('admin_filters'),
      onClear: _hasFilters
          ? () => setState(() {
              _tab = 'expenses';
              _month = null;
              _year = null;
            })
          : null,
      onApply: () => Navigator.of(
        context,
      ).pop(_ExpenseFilterResult(tab: _tab, month: _month, year: _year)),
      children: [
        if (widget.showIncomeTab) ...[
          AdminFilterSectionLabel(l10n.translate('admin_filter_section')),
          SizedBox(height: 8.h),
          AdminFilterChipWrap(
            children: [
              AdminFilterChipOption(
                key: const ValueKey('admin_expenses_filter_tab_expenses'),
                label: l10n.translate('admin_expenses'),
                selected: _tab == 'expenses',
                onTap: () => setState(() => _tab = 'expenses'),
              ),
              AdminFilterChipOption(
                key: const ValueKey('admin_expenses_filter_tab_income'),
                label: l10n.translate('admin_income'),
                selected: _tab == 'income',
                onTap: () => setState(() => _tab = 'income'),
              ),
            ],
          ),
          SizedBox(height: 18.h),
        ],
        AdminFilterSectionLabel(l10n.translate('admin_month')),
        SizedBox(height: 8.h),
        AppSurfaceDropdown<int>(
          value: _month ?? 0,
          hint: l10n.translate('admin_all_months'),
          items: [
            DropdownMenuItem(
              value: 0,
              child: Text(l10n.translate('admin_all_months')),
            ),
            for (var month = 1; month <= 12; month++)
              DropdownMenuItem(
                value: month,
                child: Text(adminMonthLabel(l10n, kAdminFeeMonths[month - 1])),
              ),
          ],
          onChanged: (value) =>
              setState(() => _month = value == 0 ? null : value),
        ),
        SizedBox(height: 18.h),
        AdminFilterSectionLabel(l10n.translate('admin_year')),
        SizedBox(height: 8.h),
        AppSurfaceDropdown<int>(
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
      ],
    );
  }
}
