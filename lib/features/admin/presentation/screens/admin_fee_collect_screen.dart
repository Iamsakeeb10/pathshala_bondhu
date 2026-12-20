import '../../../../shared/widgets/loading_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../data/services/admin_fees_service.dart';
import '../../models/admin_fees.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_session.dart';
import '../../providers/admin_fees_providers.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_module_access.dart';
import '../widgets/admin_fee_widgets.dart';
import '../widgets/admin_form_widgets.dart';
import 'admin_monthly_fee_receipt_screen.dart';

class AdminFeeCollectScreen extends StatefulWidget {
  final AdminSession session;
  final String? feeId;
  final AdminMonthlyFee? initialFee;
  final String? initialMonth;
  final int? initialYear;
  final String? initialStudentId;
  final String? initialClassId;
  final AdminFeesService? service;
  final bool collectFromDues;
  final List<AdminMonthlyFee> dueRecords;

  const AdminFeeCollectScreen({
    super.key,
    required this.session,
    this.feeId,
    this.initialFee,
    this.initialMonth,
    this.initialYear,
    this.initialStudentId,
    this.initialClassId,
    this.service,
    this.collectFromDues = false,
    this.dueRecords = const [],
  });

  @override
  State<AdminFeeCollectScreen> createState() => _AdminFeeCollectScreenState();
}

class _AdminFeeCollectScreenState extends State<AdminFeeCollectScreen> {
  late final AdminFeesService _service;
  late final AdminMonthlyFeeFormProvider _provider;
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _discountController = TextEditingController();
  final _notesController = TextEditingController();

  String? _classId;
  String? _studentId;
  int _year = DateTime.now().year;
  final Set<String> _months = {};
  String _status = 'paid';
  String? _paidDate;
  List<AdminOption> _students = const [];
  bool _prefilled = false;
  bool _savingBatch = false;
  final Set<String> _paidMonths = {};
  final Map<String, String> _pendingIds = {};
  final List<String> _savedReceiptIds = [];
  String? _partialMessage;
  int _historyGeneration = 0;
  Map<String, List<String>> _fieldErrors = const {};
  bool _showMoreDetails = false;

  String? _serverError(String field) {
    final errors = _fieldErrors[field];
    if (errors == null || errors.isEmpty) return null;
    return errors.first;
  }

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);
  bool get _isEditing =>
      !widget.collectFromDues &&
      widget.feeId != null &&
      widget.feeId!.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminFeesService();
    _provider = AdminMonthlyFeeFormProvider(
      service: _service,
      feeId: widget.feeId,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _initialize());
  }

  @override
  void dispose() {
    _provider.dispose();
    _amountController.dispose();
    _discountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    if (!mounted) return;
    await _provider.initialize();
    if (!mounted) return;
    await _applyPrefill();
  }

  Future<void> _applyPrefill() async {
    if (_prefilled) return;
    _prefilled = true;
    final options = _provider.options;
    final existing = widget.initialFee ?? _provider.existing;
    final current = options?.currentValues ?? const <String, dynamic>{};

    final classId =
        widget.initialClassId ??
        existing?.classId ??
        _stringValue(current['class_id']);
    final studentId =
        widget.initialStudentId ??
        existing?.studentId ??
        _stringValue(current['student_id']);
    final amount = existing?.amount ?? _numberValue(current['amount']);
    final month =
        existing?.month ??
        widget.initialMonth ??
        _stringValue(current['month']);
    final year =
        existing?.paymentYear ??
        widget.initialYear ??
        _intValue(current['payment_year']) ??
        _intValue(current['year']) ??
        DateTime.now().year;
    final discount =
        existing?.discount ?? _numberValue(current['discount']) ?? 0;
    final status =
        existing?.status ?? _stringValue(current['status']) ?? 'paid';
    final paidDate = existing?.paidDate ?? _stringValue(current['paid_date']);
    final notes = existing?.notes ?? _stringValue(current['notes']);

    final resolvedStatus =
        const ['pending', 'paid', 'cancelled'].contains(status)
        ? status
        : 'paid';
    setState(() {
      _classId = classId;
      _studentId = studentId;
      _year = year;
      final canonical = _canonicalMonth(month);
      if (canonical != null) _months.add(canonical);
      _status = resolvedStatus;
      _paidDate =
          paidDate ??
          (resolvedStatus == 'paid' ? adminIsoDate(DateTime.now()) : null);
      _amountController.text = amount == null ? '' : _formatNumber(amount);
      _discountController.text = discount == 0 ? '' : _formatNumber(discount);
      _notesController.text = notes ?? '';
      if (discount != 0 || (notes ?? '').trim().isNotEmpty) {
        _showMoreDetails = true;
      }
      _students = options?.students ?? const [];
    });

    if (widget.collectFromDues) {
      final records = widget.dueRecords.isEmpty && widget.initialFee != null
          ? [widget.initialFee!]
          : widget.dueRecords;
      setState(() {
        for (final fee in records) {
          final month = _canonicalMonth(fee.month);
          if (month == null) continue;
          if ((fee.paymentYear ?? _year) != _year) continue;
          if (fee.isPaid) {
            _paidMonths.add(month);
            _months.remove(month);
          } else if (fee.id.isNotEmpty) {
            _pendingIds[month] = fee.id;
            _months.add(month);
          } else {
            _months.add(month);
          }
        }
      });
    }
    await _loadStudentHistory();

    if (classId != null && classId.isNotEmpty) {
      if (amount == null) {
        final classAmount = await _provider.lookupClassAmount(classId);
        if (mounted && classAmount != null) {
          setState(() => _amountController.text = _formatNumber(classAmount));
        }
      }
      final students = await _provider.loadStudentsByClass(classId);
      if (mounted) {
        setState(() {
          if (students.isNotEmpty) {
            _students = students;
          } else if (_students.isEmpty) {
            _students = options?.students ?? const [];
          }
        });
      }
    }
  }

  String? _canonicalMonth(String? value) {
    final text = value?.trim().toLowerCase() ?? '';
    if (text.isEmpty) return null;
    for (final month in kAdminFeeMonths) {
      if (month.toLowerCase() == text) return month;
    }
    final number = int.tryParse(text);
    if (number != null && number >= 1 && number <= 12) {
      return kAdminFeeMonths[number - 1];
    }
    return null;
  }

  Future<void> _loadStudentHistory() async {
    final studentId = _studentId?.trim() ?? '';
    if (studentId.isEmpty || _isEditing) return;
    if (!canManageFees(_policy, AdminAction.view)) return;
    final generation = ++_historyGeneration;
    final year = _year;
    try {
      final report = await _service.getStudentFeeReport(
        studentId: studentId,
        year: year,
      );
      if (!mounted ||
          generation != _historyGeneration ||
          studentId != _studentId ||
          year != _year) {
        return;
      }
      final paid = <String>{};
      final pending = <String, String>{};
      for (final row in report.rows) {
        final month = _canonicalMonth(row.month ?? row.label);
        if (month == null) continue;
        if (row.isPaid) paid.add(month);
        final id =
            row.raw['id']?.toString() ??
            row.raw['monthly_fee_id']?.toString() ??
            '';
        if (!row.isPaid && id.isNotEmpty && row.raw.containsKey('status')) {
          pending[month] = id;
        }
      }
      setState(() {
        _paidMonths
          ..clear()
          ..addAll(paid);
        _pendingIds.addAll(pending);
        _months.removeAll(paid);
      });
    } catch (_) {
      // History is optional. Saving still relies on the server uniqueness check.
    }
  }

  String? _stringValue(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  num? _numberValue(dynamic value) {
    if (value is num) return value;
    if (value == null) return null;
    return num.tryParse(value.toString().replaceAll(',', '').trim());
  }

  int? _intValue(dynamic value) => _numberValue(value)?.toInt();

  String _formatNumber(num value) {
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toString();
  }

  Future<void> _onClassChanged(String? classId) async {
    if (classId == null || classId.isEmpty) return;
    setState(() {
      _classId = classId;
      _studentId = null;
      _students = const [];
    });
    final amount = await _provider.lookupClassAmount(classId);
    if (!mounted) return;
    if (amount != null && _amountController.text.trim().isEmpty) {
      _amountController.text = _formatNumber(amount);
    }
    final students = await _provider.loadStudentsByClass(classId);
    if (!mounted) return;
    setState(() {
      _students = students.isNotEmpty
          ? students
          : (_provider.options?.students ?? const []);
    });
  }

  Future<void> _pickPaidDate() async {
    final now = DateTime.now();
    final initial = DateTime.tryParse(_paidDate ?? '') ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _paidDate = adminIsoDate(picked));
    }
  }

  void _appendPaymentMethod(String method) {
    var current = _notesController.text;
    for (final existing in const ['Cash', 'bKash', 'Nagad']) {
      current = current.replaceAll(
        RegExp('(^|\\s·\\s)$existing(?=\\s·\\s|\$)'),
        '',
      );
    }
    current = current
        .replaceAll(RegExp(r'^\s*·\s*|\s*·\s*$'), '')
        .replaceAll(RegExp(r'\s*·\s*·\s*'), ' · ')
        .trim();
    final next = current.isEmpty ? method : '$current · $method';
    _notesController.text = next;
  }

  Future<void> _save() async {
    if (_savingBatch || _provider.isSaving) return;
    setState(() => _fieldErrors = const {});
    final l10n = AppLocalizations.of(context)!;
    if (_classId == null || _classId!.isEmpty) {
      showAdminSnack(context, l10n.translate('admin_class_required'));
      return;
    }
    if (_studentId == null || _studentId!.isEmpty) {
      showAdminSnack(context, l10n.translate('admin_student_required'));
      return;
    }
    if (_months.isEmpty) {
      showAdminSnack(
        context,
        l10n.translate('admin_select_at_least_one_month'),
      );
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = _numberValue(_amountController.text);
    if (amount == null || amount < 0) {
      showAdminSnack(context, l10n.translate('admin_amount_required'));
      return;
    }
    final discount = _numberValue(_discountController.text) ?? 0;
    if (discount < 0 || discount > amount) {
      showAdminSnack(context, l10n.translate('admin_discount_invalid'));
      return;
    }
    if (_status == 'paid' && (_paidDate ?? '').trim().isEmpty) {
      showAdminSnack(context, l10n.translate('admin_paid_date_required'));
      return;
    }
    final selected = kAdminFeeMonths
        .where(
          (month) => _months.contains(month) && !_paidMonths.contains(month),
        )
        .toList();
    if (selected.isEmpty) {
      showAdminSnack(
        context,
        l10n.translate('admin_select_at_least_one_month'),
      );
      return;
    }
    setState(() {
      _savingBatch = true;
      _partialMessage = null;
    });
    final saved = <String>[];
    String? failedMonth;
    AdminMutationResult? lastResult;
    for (final month in selected) {
      final pendingId = _isEditing ? null : _pendingIds[month];
      final result = await _provider.save(
        studentId: _studentId!,
        year: _year,
        month: month,
        amount: amount,
        discount: discount,
        status: widget.collectFromDues ? 'paid' : _status,
        paidDate: (widget.collectFromDues || _status == 'paid')
            ? (_paidDate ?? adminIsoDate(DateTime.now()))
            : null,
        notes: _notesController.text,
        updateId: pendingId,
      );
      if (result == null) {
        failedMonth = month;
        _fieldErrors = _provider.fieldErrors;
        if (_fieldErrors.containsKey('discount') ||
            _fieldErrors.containsKey('notes')) {
          _showMoreDetails = true;
        }
        break;
      }
      saved.add(month);
      lastResult = result;
      final receiptId = _receiptId(result);
      if (receiptId != null) _savedReceiptIds.add(receiptId);
      if (_isEditing) break;
    }
    if (!mounted) return;
    if (failedMonth != null) {
      final unsent = selected
          .where((month) => !saved.contains(month) && month != failedMonth)
          .toList();
      final details = <String>[
        if (saved.isNotEmpty)
          '${l10n.translate('admin_saved_months')}: ${saved.map((month) => adminMonthLabel(l10n, month)).join(', ')}',
        '${l10n.translate('admin_failed_month')}: ${adminMonthLabel(l10n, failedMonth)}',
        if (unsent.isNotEmpty)
          '${l10n.translate('admin_unsent_months')}: ${unsent.map((month) => adminMonthLabel(l10n, month)).join(', ')}',
        if ((_provider.saveError ?? '').trim().isNotEmpty)
          localizeAdminError(context, _provider.saveError),
      ];
      setState(() {
        _savingBatch = false;
        _months.removeAll(saved);
        for (final month in saved) {
          _pendingIds.remove(month);
        }
        _partialMessage = details.join('\n');
      });
      _formKey.currentState?.validate();
      return;
    }
    setState(() => _savingBatch = false);
    if (lastResult != null) {
      await _showSavedReceipt(l10n, lastResult);
      if (mounted) Navigator.of(context).pop(true);
    }
  }

  String? _receiptId(AdminMutationResult result) {
    final payload = result.payload;
    for (final key in const ['monthly_fee_id', 'finance_id', 'receipt_id']) {
      final value = payload[key]?.toString().trim() ?? '';
      if (value.isNotEmpty) return value;
    }
    for (final key in const ['monthly_fee', 'finance', 'receipt']) {
      final nested = payload[key];
      if (nested is Map) {
        final value = nested['id']?.toString().trim() ?? '';
        if (value.isNotEmpty) return value;
      }
    }
    final id = result.id?.trim() ?? '';
    return id.isEmpty ? null : id;
  }

  Future<void> _showSavedReceipt(
    AppLocalizations l10n,
    AdminMutationResult result,
  ) async {
    final ids = [..._savedReceiptIds];
    if (ids.isEmpty) {
      final id = _receiptId(result);
      if (id != null) ids.add(id);
    }
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceOf(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 24.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  result.message?.trim().isNotEmpty == true
                      ? result.message!.trim()
                      : l10n.translate('admin_fee_saved'),
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkOf(sheetContext),
                  ),
                ),
                if (ids.isNotEmpty) ...[
                  SizedBox(height: 16.h),
                  CustomButton(
                    text: l10n.translate('admin_view_receipt'),
                    icon: Icons.receipt_long_outlined,
                    onPressed: () async {
                      await Navigator.of(sheetContext).push<void>(
                        MaterialPageRoute(
                          builder: (_) => AdminMonthlyFeeReceiptScreen(
                            session: widget.session,
                            feeId: ids.last,
                            service: _service,
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 8.h),
                  CustomButton(
                    text: l10n.translate('admin_share_receipt'),
                    icon: Icons.share_outlined,
                    isOutlined: true,
                    onPressed: () async {
                      final lines = <String>[];
                      for (final id in ids) {
                        try {
                          final fee = await _service.getMonthlyFee(id);
                          lines.add(
                            monthlyFeeShareText(
                              l10n,
                              fee,
                              widget.session.school.name,
                              showAmounts: widget.session.canSeeFinance,
                            ),
                          );
                        } catch (_) {}
                      }
                      if (!sheetContext.mounted) return;
                      if (lines.isEmpty) {
                        showAdminSnack(
                          sheetContext,
                          l10n.translate('admin_unexpected_error'),
                        );
                        return;
                      }
                      await shareAdminText(
                        sheetContext,
                        lines.join('\n\n'),
                        copiedMessage: l10n.translate(
                          'admin_fee_receipt_copied',
                        ),
                      );
                    },
                  ),
                ],
                SizedBox(height: 8.h),
                TextButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: Text(l10n.translate('done')),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canAdd = _isEditing
        ? canManageFees(_policy, AdminAction.edit)
        : canManageFees(_policy, AdminAction.create);
    return ChangeNotifierProvider<AdminMonthlyFeeFormProvider>.value(
      value: _provider,
      child: Consumer<AdminMonthlyFeeFormProvider>(
        builder: (context, provider, _) {
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: Column(
              children: [
                CustomAppBar(
                  title: l10n.translate(
                    _isEditing ? 'admin_edit_fee' : 'admin_record_fee',
                  ),
                ),
                Expanded(
                  child: provider.isLoading && !provider.isInitialized
                      ? Center(child: LoadingShimmer.list())
                      : provider.hasError && provider.options == null
                      ? ErrorState(
                          message: localizeAdminError(
                            context,
                            provider.errorMessage ??
                                l10n.translate('admin_unexpected_error'),
                          ),
                          onRetry: () async {
                            _prefilled = false;
                            await provider.retry();
                            await _applyPrefill();
                          },
                        )
                      : !canAdd
                      ? EmptyState(
                          icon: Icons.lock_outline,
                          message: l10n.translate('admin_permission_denied'),
                        )
                      : _form(context, provider, l10n),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _form(
    BuildContext context,
    AdminMonthlyFeeFormProvider provider,
    AppLocalizations l10n,
  ) {
    final classes = provider.options?.classes ?? const <AdminOption>[];
    final years = [for (var year = 2020; year <= 2099; year++) year];
    if (!years.contains(_year)) years.add(_year);
    years.sort();
    return Form(
      key: _formKey,
      child: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
        children: [
          AdminFormCard(
            children: [
              AdminFormDropdown<String>(
                label: l10n.translate('admin_class_batch'),
                value: _classId,
                hint: l10n.translate('admin_select_class'),
                items: classes
                    .map(
                      (option) => DropdownMenuItem<String>(
                        value: option.id,
                        child: Text(
                          option.label,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(growable: false),
                onChanged: (value) => _onClassChanged(value),
                validator: (value) =>
                    _serverError('class_id') ??
                    (value == null || value.isEmpty
                        ? l10n.translate('admin_class_required')
                        : null),
              ),
              SizedBox(height: 16.h),
              AdminFormDropdown<String>(
                label: l10n.translate('admin_student'),
                value: _studentId,
                hint: l10n.translate('admin_select_student'),
                items: _students
                    .map(
                      (option) => DropdownMenuItem<String>(
                        value: option.id,
                        child: Text(
                          option.subtitle == null
                              ? option.label
                              : '${option.label} · ${option.subtitle}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(growable: false),
                onChanged: (value) {
                  setState(() {
                    _studentId = value;
                    _paidMonths.clear();
                    _pendingIds.clear();
                  });
                  _loadStudentHistory();
                },
                validator: (value) =>
                    _serverError('student_id') ??
                    (value == null || value.isEmpty
                        ? l10n.translate('admin_student_required')
                        : null),
              ),
              if (_classId != null &&
                  _classId!.isNotEmpty &&
                  _students.isEmpty &&
                  !provider.isLoadingForm)
                Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: Text(
                    l10n.translate('admin_no_students_found'),
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.mutedOf(context),
                    ),
                  ),
                ),
              SizedBox(height: 16.h),
              AdminFormDropdown<int>(
                label: l10n.translate('admin_payment_year'),
                value: _year,
                items: years
                    .map(
                      (year) => DropdownMenuItem<int>(
                        value: year,
                        child: Text('$year'),
                      ),
                    )
                    .toList(growable: false),
                validator: (_) =>
                    _serverError('payment_year') ?? _serverError('year'),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _year = value);
                    _pendingIds.clear();
                    _loadStudentHistory();
                  }
                },
              ),
              SizedBox(height: 16.h),
              AdminLabeledField(
                label: l10n.translate('admin_select_months'),
                child: Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: [
                    for (final month in kAdminFeeMonths)
                      AppFilterChip(
                        label: adminMonthLabel(l10n, month),
                        selected: _months.contains(month),
                        onTap: () {
                          if (_paidMonths.contains(month) && !_isEditing) {
                            showAdminSnack(
                              context,
                              l10n.translate('admin_month_already_paid'),
                            );
                            return;
                          }
                          setState(() {
                            if (_isEditing) {
                              _months
                                ..clear()
                                ..add(month);
                            } else if (_months.contains(month)) {
                              _months.remove(month);
                            } else {
                              _months.add(month);
                            }
                          });
                        },
                      ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
              CustomTextField(
                label: l10n.translate('admin_amount'),
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  final amount = _numberValue(value);
                  final server = _serverError('amount');
                  if (server != null) return server;
                  if (amount == null || amount < 0) {
                    return l10n.translate('admin_amount_required');
                  }
                  return null;
                },
              ),
              SizedBox(height: 16.h),
              AdminLabeledField(
                label: l10n.translate('admin_monthly_fee_status'),
                child: Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: [
                    for (final status in const ['paid', 'pending', 'cancelled'])
                      AppFilterChip(
                        label: adminFeeStatusLabel(l10n, status),
                        selected: _status == status,
                        onTap: () {
                          setState(() {
                            _status = status;
                            if (status == 'paid' && _paidDate == null) {
                              _paidDate = adminIsoDate(DateTime.now());
                            }
                          });
                        },
                      ),
                  ],
                ),
              ),
              if (_status == 'paid') ...[
                SizedBox(height: 16.h),
                AdminLabeledField(
                  label: l10n.translate('admin_paid_date'),
                  child: OutlinedButton.icon(
                    onPressed: _pickPaidDate,
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(
                      (_paidDate ?? '').isEmpty
                          ? l10n.translate('admin_date')
                          : adminDateDisplay(_paidDate),
                    ),
                  ),
                ),
              ],
              SizedBox(height: 16.h),
              AdminLabeledField(
                label: l10n.translate('admin_payment_method'),
                child: Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: [
                    for (final entry in const [
                      ('admin_cash', 'Cash'),
                      ('admin_bkash', 'bKash'),
                      ('admin_nagad', 'Nagad'),
                    ])
                      AppFilterChip(
                        label: l10n.translate(entry.$1),
                        selected: _notesController.text.contains(entry.$2),
                        onTap: () {
                          setState(() => _appendPaymentMethod(entry.$2));
                        },
                      ),
                  ],
                ),
              ),
              SizedBox(height: 8.h),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () =>
                      setState(() => _showMoreDetails = !_showMoreDetails),
                  icon: Icon(
                    _showMoreDetails
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                  ),
                  label: Text(l10n.translate('admin_more_details')),
                ),
              ),
              if (_showMoreDetails) ...[
                CustomTextField(
                  label: l10n.translate('admin_discount'),
                  controller: _discountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  hint: '0',
                  validator: (value) {
                    final server = _serverError('discount');
                    if (server != null) return server;
                    if ((value ?? '').trim().isEmpty) return null;
                    final discount = _numberValue(value);
                    final amount = _numberValue(_amountController.text);
                    if (discount == null ||
                        discount < 0 ||
                        (amount != null && discount > amount)) {
                      return l10n.translate('admin_discount_invalid');
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16.h),
                CustomTextField(
                  label: l10n.translate('admin_notes_optional'),
                  hint: l10n.translate('admin_fee_notes_hint'),
                  controller: _notesController,
                  maxLines: 2,
                  maxLength: 500,
                  validator: (_) => _serverError('notes'),
                ),
              ],
              for (final field in const ['month', 'status', 'paid_date'])
                if (_serverError(field) != null)
                  Padding(
                    padding: EdgeInsets.only(top: 8.h),
                    child: Text(
                      _serverError(field)!,
                      style: TextStyle(fontSize: 12.sp, color: AppColors.error),
                    ),
                  ),
            ],
          ),
          if (_partialMessage != null) ...[
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: AppColors.warningContainerOf(context),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                _partialMessage!,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: AppColors.onWarningContainerOf(context),
                ),
              ),
            ),
          ],
          SizedBox(height: 20.h),
          CustomButton(
            text: l10n.translate('save'),
            icon: Icons.check_rounded,
            isLoading: provider.isSaving || _savingBatch,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
