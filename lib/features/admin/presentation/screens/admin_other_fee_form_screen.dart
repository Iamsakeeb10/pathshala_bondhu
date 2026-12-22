import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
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
import '../widgets/admin_form_widgets.dart';
import '../widgets/admin_fee_widgets.dart';
import 'admin_other_fee_receipt_screen.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../widgets/admin_list_ui.dart';

class _FeeLineDraft {
  String? feeTypeId;
  final TextEditingController amountController;

  _FeeLineDraft({this.feeTypeId, String amount = ''})
    : amountController = TextEditingController(text: amount);
}

class AdminOtherFeeFormScreen extends StatefulWidget {
  final AdminSession session;
  final String? financeId;
  final AdminOtherFeeReceipt? initialReceipt;
  final AdminFeesService? service;

  const AdminOtherFeeFormScreen({
    super.key,
    required this.session,
    this.financeId,
    this.initialReceipt,
    this.service,
  });

  @override
  State<AdminOtherFeeFormScreen> createState() =>
      _AdminOtherFeeFormScreenState();
}

class _AdminOtherFeeFormScreenState extends State<AdminOtherFeeFormScreen> {
  late final AdminFeesService _service;
  late final AdminOtherFeeFormProvider _provider;
  final _formKey = GlobalKey<FormState>();

  String? _classId;
  String? _studentId;
  String _date = adminIsoDate(DateTime.now());
  final List<_FeeLineDraft> _lines = [];
  List<AdminOption> _students = const [];
  bool _prefilled = false;
  bool _isReady = false;
  bool _linesUnavailable = false;
  Map<String, List<String>> _fieldErrors = const {};

  String? _serverError(String field) {
    final errors = _fieldErrors[field];
    if (errors != null && errors.isNotEmpty) return errors.first;
    for (final entry in _fieldErrors.entries) {
      if (entry.key.startsWith('$field.') && entry.value.isNotEmpty) {
        return entry.value.first;
      }
    }
    return null;
  }

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);
  bool get _isEditing =>
      widget.financeId != null && widget.financeId!.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminFeesService();
    _provider = AdminOtherFeeFormProvider(
      service: _service,
      financeId: widget.financeId,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _initialize());
  }

  @override
  void dispose() {
    _provider.dispose();
    for (final line in _lines) {
      line.amountController.dispose();
    }
    super.dispose();
  }

  Future<void> _initialize() async {
    if (!mounted) return;
    await _provider.initialize();
    if (!mounted) return;
    try {
      await _applyPrefill();
    } catch (_) {
      // Keep the form usable with an empty fee line when prefill fails.
    } finally {
      _markReady();
    }
  }

  void _markReady() {
    if (!mounted || _isReady) return;
    setState(() {
      if (_lines.isEmpty) _lines.add(_FeeLineDraft());
      _isReady = true;
    });
  }

  String? _stringValue(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  Future<void> _applyPrefill() async {
    if (_prefilled) return;
    _prefilled = true;
    var existing = widget.initialReceipt ?? _provider.existing;
    if (_isEditing) {
      existing = await _loadReceiptGroup(existing);
    }
    final options = _provider.options;
    final current = options?.currentValues ?? const <String, dynamic>{};
    final classId = existing?.classId ?? _stringValue(current['class_id']);
    final studentId =
        existing?.studentId ?? _stringValue(current['student_id']);
    final date = existing?.date ?? _stringValue(current['date']);
    var fees = existing?.feeLines ?? const <AdminFeeLine>[];
    if (fees.isEmpty) fees = options?.currentFees ?? const [];
    _linesUnavailable = _isEditing && fees.isEmpty;

    if (fees.isNotEmpty) {
      for (final line in fees) {
        var feeTypeId = line.feeTypeId;
        final types = options?.feeTypes ?? const <AdminOption>[];
        if ((feeTypeId == null || !types.any((type) => type.id == feeTypeId)) &&
            (line.feeTypeName ?? '').trim().isNotEmpty) {
          final name = line.feeTypeName!.trim().toLowerCase();
          for (final type in types) {
            if (type.label.trim().toLowerCase() == name) {
              feeTypeId = type.id;
              break;
            }
          }
        }
        _lines.add(
          _FeeLineDraft(
            feeTypeId: feeTypeId,
            amount: line.amount == line.amount.roundToDouble()
                ? line.amount.toStringAsFixed(0)
                : line.amount.toString(),
          ),
        );
      }
    } else {
      _lines.add(_FeeLineDraft());
    }

    setState(() {
      _classId = classId;
      _studentId = studentId;
      _date = _isoDate(date) ?? _date;
      _students = options?.students ?? const [];
      _isReady = true;
    });

    if (classId != null && classId.isNotEmpty) {
      await _provider.loadStudents(classId);
      if (mounted && _provider.students.isNotEmpty) {
        setState(() => _students = _provider.students);
      }
    }
  }

  String? _isoDate(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final parsed = DateTime.tryParse(value.trim());
    if (parsed == null) {
      return value.trim().length >= 10
          ? value.trim().substring(0, 10)
          : value.trim();
    }
    return adminIsoDate(parsed);
  }

  Future<AdminOtherFeeReceipt?> _loadReceiptGroup(
    AdminOtherFeeReceipt? existing,
  ) async {
    final records = <AdminOtherFeeReceipt>[];
    if (existing != null) records.add(existing);
    final detail = _provider.existing;
    if (detail != null) {
      final index = records.indexWhere((record) => record.id == detail.id);
      if (index == -1) {
        records.add(detail);
      } else if (records[index].feeLines.isEmpty &&
          detail.feeLines.isNotEmpty) {
        records[index] = detail;
      }
    }
    final target = existing ?? detail;
    if (target == null) return null;
    try {
      var page = 1;
      var hasMore = true;
      while (hasMore && page <= 50) {
        final result = await _service.getFinances(page: page);
        for (final record in result.items) {
          if (record.groupKey == target.groupKey &&
              !records.any((item) => item.id == record.id)) {
            records.add(record);
          }
        }
        hasMore = result.hasMore;
        page++;
      }
    } catch (_) {
      // The opened receipt remains available when the list cannot be loaded.
    }
    final grouped = AdminOtherFeeReceipt.groupByStudentAndDate(records);
    if (grouped.isEmpty) return target;
    return grouped.firstWhere(
      (receipt) => receipt.groupKey == target.groupKey,
      orElse: () => target,
    );
  }

  Future<String?> _findUpdatedReceiptId(String studentId, String date) async {
    try {
      var page = 1;
      var hasMore = true;
      final matches = <AdminOtherFeeReceipt>[];
      while (hasMore && page <= 50) {
        final result = await _service.getFinances(page: page);
        for (final record in result.items) {
          if (record.studentId == studentId && _isoDate(record.date) == date) {
            matches.add(record);
          }
        }
        hasMore = result.hasMore;
        page++;
      }
      if (matches.isEmpty) return null;
      final grouped = AdminOtherFeeReceipt.groupByStudentAndDate(matches);
      return grouped.first.id;
    } catch (_) {
      return null;
    }
  }

  Future<void> _onClassChanged(String? classId) async {
    if (classId == null || classId.isEmpty) return;
    setState(() {
      _classId = classId;
      _studentId = null;
      _students = const [];
    });
    await _provider.loadStudents(classId);
    if (!mounted) return;
    setState(() => _students = _provider.students);
  }

  Future<void> _pickDate() async {
    final initial = DateTime.tryParse(_date) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _date = adminIsoDate(picked));
    }
  }

  Future<void> _save(AppLocalizations l10n) async {
    if (_provider.isSaving) return;
    setState(() => _fieldErrors = const {});
    if (_linesUnavailable) {
      showAdminSnack(context, l10n.translate('admin_fee_lines_unavailable'));
      return;
    }
    if (_classId == null || _classId!.isEmpty) {
      showAdminSnack(context, l10n.translate('admin_class_required'));
      return;
    }
    if (_studentId == null || _studentId!.isEmpty) {
      showAdminSnack(context, l10n.translate('admin_student_required'));
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final lines = <AdminFeeLine>[];
    for (final line in _lines) {
      if (line.feeTypeId == null || line.feeTypeId!.isEmpty) {
        showAdminSnack(context, l10n.translate('admin_fee_type_required'));
        return;
      }
      final amount = num.tryParse(
        line.amountController.text.replaceAll(',', '').trim(),
      );
      if (amount == null || amount < 0) {
        showAdminSnack(context, l10n.translate('admin_fee_amount_required'));
        return;
      }
      lines.add(AdminFeeLine(feeTypeId: line.feeTypeId, amount: amount));
    }
    if (lines.isEmpty) {
      showAdminSnack(context, l10n.translate('admin_fee_line_required'));
      return;
    }
    final result = await _provider.save(
      classId: _classId!,
      studentId: _studentId!,
      date: _isoDate(_date) ?? _date,
      fees: lines,
    );
    if (!mounted) return;
    if (result != null) {
      var receiptId = _otherFeeReceiptId(result);
      if (_isEditing) {
        receiptId =
            await _findUpdatedReceiptId(
              _studentId!,
              _isoDate(_date) ?? _date,
            ) ??
            receiptId;
      }
      if (!mounted) return;
      await _showSavedOtherReceipt(l10n, result, receiptId);
      if (mounted) Navigator.of(context).pop(receiptId ?? true);
    } else {
      setState(() => _fieldErrors = _provider.fieldErrors);
      _formKey.currentState?.validate();
      if (_fieldErrors.isEmpty && _provider.saveError != null) {
        showAdminSnack(
          context,
          localizeAdminError(context, _provider.saveError),
        );
      }
    }
  }

  String? _otherFeeReceiptId(AdminMutationResult result) {
    final payload = result.payload;
    for (final key in const ['finance_id', 'receipt_id']) {
      final value = payload[key]?.toString().trim() ?? '';
      if (value.isNotEmpty) return value;
    }
    for (final key in const ['finance', 'receipt']) {
      final nested = payload[key];
      if (nested is Map) {
        final value = nested['id']?.toString().trim() ?? '';
        if (value.isNotEmpty) return value;
      }
    }
    for (final key in const ['finances', 'records', 'ids']) {
      final nested = payload[key];
      if (nested is List && nested.isNotEmpty) {
        final first = nested.first;
        if (first is Map) {
          final value = first['id']?.toString().trim() ?? '';
          if (value.isNotEmpty) return value;
        } else if (first != null) {
          final value = first.toString().trim();
          if (value.isNotEmpty) return value;
        }
      }
    }
    final id = result.id?.trim() ?? '';
    return id.isEmpty ? null : id;
  }

  Future<void> _showSavedOtherReceipt(
    AppLocalizations l10n,
    AdminMutationResult result,
    String? receiptId,
  ) async {
    await guardAdminBottomSheet(
      () => showModalBottomSheet<void>(
        context: context,
        backgroundColor: AppColors.surfaceOf(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        builder: (sheetContext) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 24.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  result.message?.trim().isNotEmpty == true
                      ? result.message!.trim()
                      : l10n.translate('admin_other_fee_saved'),
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkOf(sheetContext),
                  ),
                ),
                if (receiptId != null) ...[
                  SizedBox(height: 16.h),
                  CustomButton(
                    text: l10n.translate('admin_view_receipt'),
                    icon: Icons.receipt_long_outlined,
                    onPressed: () {
                      Navigator.of(sheetContext).push<void>(
                        MaterialPageRoute(
                          builder: (_) => AdminOtherFeeReceiptScreen(
                            session: widget.session,
                            financeId: receiptId,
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
                      try {
                        final receipt = await _service.getFinance(receiptId);
                        final grouped = await _loadReceiptGroup(receipt);
                        if (!sheetContext.mounted) return;
                        await shareAdminText(
                          sheetContext,
                          otherFeeShareText(
                            l10n,
                            grouped ?? receipt,
                            widget.session.school.name,
                            showAmounts: widget.session.canSeeFinance,
                          ),
                          copiedMessage: l10n.translate(
                            'admin_fee_receipt_copied',
                          ),
                        );
                      } catch (error) {
                        if (!sheetContext.mounted) return;
                        showAdminSnack(
                          sheetContext,
                          localizeAdminError(sheetContext, error.toString()),
                        );
                      }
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
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canAdd = _isEditing
        ? _policy.canSeeFinance &&
              _policy.canViewIncomeExpense &&
              canManageFinances(_policy, AdminAction.edit)
        : _policy.canSeeFinance &&
              _policy.canViewFees &&
              canManageFees(_policy, AdminAction.create);
    return ChangeNotifierProvider<AdminOtherFeeFormProvider>.value(
      value: _provider,
      child: Consumer<AdminOtherFeeFormProvider>(
        builder: (context, provider, _) {
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: Column(
              children: [
                CustomAppBar(
                  title: l10n.translate(
                    _isEditing ? 'admin_edit_other_fee' : 'admin_new_other_fee',
                  ),
                ),
                Expanded(
                  child: !provider.isInitialized && !provider.hasError
                      ? Center(child: LoadingShimmer.list())
                      : provider.hasError && provider.options == null
                      ? ErrorState(
                          message: localizeAdminError(
                            context,
                            provider.errorMessage ??
                                l10n.translate('admin_unexpected_error'),
                          ),
                          onRetry: () async {
                            setState(() {
                              _prefilled = false;
                              _isReady = false;
                            });
                            await provider.retry();
                            try {
                              await _applyPrefill();
                            } catch (_) {
                              // Keep the form usable with an empty fee line.
                            } finally {
                              _markReady();
                            }
                          },
                        )
                      : !_isReady
                      ? Center(child: LoadingShimmer.list())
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
    AdminOtherFeeFormProvider provider,
    AppLocalizations l10n,
  ) {
    final classes = provider.options?.classes ?? const <AdminOption>[];
    final feeTypes = [...?provider.options?.feeTypes];
    for (final line in _lines) {
      final id = line.feeTypeId;
      if (id != null &&
          id.isNotEmpty &&
          !feeTypes.any((item) => item.id == id)) {
        feeTypes.add(AdminOption(id: id, label: id));
      }
    }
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
                onChanged: _onClassChanged,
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
                onChanged: (value) => setState(() => _studentId = value),
                validator: (value) =>
                    _serverError('student_id') ??
                    (value == null || value.isEmpty
                        ? l10n.translate('admin_student_required')
                        : null),
              ),
              SizedBox(height: 16.h),
              AdminLabeledField(
                label: l10n.translate('admin_date'),
                child: OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(adminDateDisplay(_date)),
                ),
              ),
              if (_serverError('date') != null)
                Padding(
                  padding: EdgeInsets.only(top: 6.h),
                  child: Text(
                    _serverError('date')!,
                    style: TextStyle(fontSize: 12.sp, color: AppColors.error),
                  ),
                ),
              if (_linesUnavailable)
                Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: Text(
                    l10n.translate('admin_fee_lines_unavailable'),
                    style: TextStyle(fontSize: 12.sp, color: AppColors.error),
                  ),
                ),
              SizedBox(height: 20.h),
              Row(
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 18.sp,
                    color: AppColors.primary,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    l10n.translate('admin_fee_items'),
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.inkOf(context),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Divider(
                      height: 1,
                      color: AppColors.borderOf(context),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Column(
                children: [
                  for (var index = 0; index < _lines.length; index++)
                    Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: AdminFormDropdown<String>(
                              label: l10n.translate('admin_fee_type'),
                              value: _lines[index].feeTypeId,
                              hint: l10n.translate('admin_fee_type'),
                              items: feeTypes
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
                              onChanged: (value) => setState(
                                () => _lines[index].feeTypeId = value,
                              ),
                              validator: (value) =>
                                  _serverError('fees.$index.fee_type_id') ??
                                  (value == null || value.isEmpty
                                      ? l10n.translate(
                                          'admin_fee_type_required',
                                        )
                                      : null),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          SizedBox(
                            width: 120.w,
                            child: CustomTextField(
                              label: l10n.translate('admin_amount'),
                              controller: _lines[index].amountController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              validator: (value) {
                                final server = _serverError(
                                  'fees.$index.amount',
                                );
                                if (server != null) return server;
                                final amount = num.tryParse(
                                  (value ?? '').replaceAll(',', '').trim(),
                                );
                                if (amount == null || amount < 0) {
                                  return l10n.translate(
                                    'admin_amount_required',
                                  );
                                }
                                return null;
                              },
                            ),
                          ),
                          if (_lines.length > 1)
                            IconButton(
                              tooltip: l10n.translate('admin_remove'),
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () {
                                final removed = _lines.removeAt(index);
                                removed.amountController.dispose();
                                setState(() {});
                              },
                            ),
                        ],
                      ),
                    ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () {
                        setState(() => _lines.add(_FeeLineDraft()));
                      },
                      icon: const Icon(Icons.add_rounded),
                      label: Text(l10n.translate('admin_add_fee_line')),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 20.h),
          CustomButton(
            text: l10n.translate('save'),
            icon: Icons.check_rounded,
            isLoading: provider.isSaving,
            onPressed: () => _save(l10n),
          ),
        ],
      ),
    );
  }
}
