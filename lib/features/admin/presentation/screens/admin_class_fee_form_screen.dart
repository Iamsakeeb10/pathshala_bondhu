import '../../../../shared/widgets/loading_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/widgets/animated_dialog.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../data/services/admin_fees_service.dart';
import '../../models/admin_session.dart';
import '../../providers/admin_fees_providers.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_module_access.dart';
import '../widgets/admin_form_widgets.dart';

class AdminClassFeeFormScreen extends StatefulWidget {
  final AdminSession session;
  final String? amountId;
  final String? lockedClassId;
  final String? lockedClassName;
  final AdminFeesService? service;

  const AdminClassFeeFormScreen({
    super.key,
    required this.session,
    this.amountId,
    this.lockedClassId,
    this.lockedClassName,
    this.service,
  });

  @override
  State<AdminClassFeeFormScreen> createState() =>
      _AdminClassFeeFormScreenState();
}

class _AdminClassFeeFormScreenState extends State<AdminClassFeeFormScreen> {
  late final AdminFeesService _service;
  late final AdminClassFeeFormProvider _provider;
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  String? _classId;
  String _status = 'active';
  num? _originalAmount;
  bool _prefilled = false;
  Map<String, List<String>> _fieldErrors = const {};

  String? _serverError(String field) {
    final errors = _fieldErrors[field];
    if (errors == null || errors.isEmpty) return null;
    return errors.first;
  }

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);
  bool get _isEditing => widget.amountId != null && widget.amountId!.isNotEmpty;
  bool get _classLocked => (widget.lockedClassId ?? '').trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminFeesService();
    _provider = AdminClassFeeFormProvider(
      service: _service,
      amountId: widget.amountId,
    );
    final locked = widget.lockedClassId?.trim();
    if (locked != null && locked.isNotEmpty) _classId = locked;
    WidgetsBinding.instance.addPostFrameCallback((_) => _initialize());
  }

  @override
  void dispose() {
    _provider.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    await _provider.initialize();
    _prefill();
  }

  void _prefill() {
    if (_prefilled) return;
    _prefilled = true;
    final current = _provider.options?.currentValues;
    if (current == null || current.isEmpty) return;
    final amount = current['amount'];
    final status = current['status']?.toString().toLowerCase();
    setState(() {
      _classId = (widget.lockedClassId ?? '').trim().isNotEmpty
          ? widget.lockedClassId!.trim()
          : current['class_id']?.toString();
      _status = status == 'inactive' ? 'inactive' : 'active';
      if (amount is num) {
        _originalAmount = amount;
        _amountController.text = amount == amount.roundToDouble()
            ? amount.toStringAsFixed(0)
            : amount.toString();
      } else if (amount != null) {
        _originalAmount = num.tryParse(amount.toString());
        _amountController.text = amount.toString();
      }
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (_provider.isSaving) return;
    if (_classId == null || _classId!.isEmpty) {
      showAdminSnack(context, l10n.translate('admin_class_required'));
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = num.tryParse(
      _amountController.text.replaceAll(',', '').trim(),
    );
    if (amount == null || amount < 0) {
      showAdminSnack(
        context,
        l10n.translate('admin_monthly_fee_amount_required'),
      );
      return;
    }
    if (_isEditing && (_originalAmount == null || amount != _originalAmount)) {
      final confirmed = await AnimatedDialog.show<bool>(
        context: context,
        title: l10n.translate('admin_confirm_class_fee_title'),
        message: l10n.translate('admin_confirm_class_fee_message'),
        icon: Icons.payments_outlined,
        confirmText: l10n.translate('confirm'),
        cancelText: l10n.translate('cancel'),
      );
      if (confirmed != true || !mounted) return;
    }
    final result = await _provider.save(
      classId: _classId!,
      amount: amount,
      status: _status,
    );
    if (!mounted) return;
    if (result != null) {
      showAdminSnack(
        context,
        result.message ?? l10n.translate('admin_class_fee_saved'),
      );
      Navigator.of(context).pop(true);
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final policy = _policy;
    final canSave = canManageFees(
      policy,
      _isEditing ? AdminAction.edit : AdminAction.create,
    );
    return ChangeNotifierProvider<AdminClassFeeFormProvider>.value(
      value: _provider,
      child: Consumer<AdminClassFeeFormProvider>(
        builder: (context, provider, _) {
          final classes = provider.options?.classes ?? const [];
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: Column(
              children: [
                CustomAppBar(
                  title: l10n.translate(
                    _isEditing ? 'admin_edit_class_fee' : 'admin_new_class_fee',
                  ),
                  subtitle: (widget.lockedClassName ?? '').trim().isEmpty
                      ? null
                      : widget.lockedClassName!.trim(),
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
                            _prefilled = false;
                            await provider.retry();
                            _prefill();
                          },
                        )
                      : !canSave
                      ? EmptyState(
                          icon: Icons.lock_outline,
                          message: l10n.translate('admin_permission_denied'),
                        )
                      : Form(
                          key: _formKey,
                          child: ListView(
                            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                            children: [
                              AdminFormCard(
                                children: [
                                  if (_classLocked)
                                    AdminLabeledField(
                                      label: l10n.translate(
                                        'admin_class_batch',
                                      ),
                                      child: Text(
                                        (widget.lockedClassName ?? '')
                                                .trim()
                                                .isEmpty
                                            ? (_classId ?? '')
                                            : widget.lockedClassName!.trim(),
                                      ),
                                    )
                                  else
                                    AdminFormDropdown<String>(
                                      label: l10n.translate(
                                        'admin_class_batch',
                                      ),
                                      value: _classId,
                                      hint: l10n.translate(
                                        'admin_select_class',
                                      ),
                                      items: classes
                                          .map(
                                            (option) =>
                                                DropdownMenuItem<String>(
                                                  value: option.id,
                                                  child: Text(
                                                    option.label,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                          )
                                          .toList(growable: false),
                                      onChanged: (value) =>
                                          setState(() => _classId = value),
                                      validator: (value) =>
                                          _serverError('class_id') ??
                                          (value == null || value.isEmpty
                                              ? l10n.translate(
                                                  'admin_class_required',
                                                )
                                              : null),
                                    ),
                                  SizedBox(height: 16.h),
                                  CustomTextField(
                                    label: l10n.translate(
                                      'admin_monthly_fee_amount',
                                    ),
                                    controller: _amountController,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    validator: (value) {
                                      final amount = num.tryParse(
                                        (value ?? '')
                                            .replaceAll(',', '')
                                            .trim(),
                                      );
                                      final server = _serverError('amount');
                                      if (server != null) return server;
                                      if (amount == null || amount < 0) {
                                        return l10n.translate(
                                          'admin_monthly_fee_amount_required',
                                        );
                                      }
                                      return null;
                                    },
                                  ),
                                  SizedBox(height: 16.h),
                                  AdminLabeledField(
                                    label: l10n.translate('admin_status'),
                                    child: Wrap(
                                      spacing: 8.w,
                                      children: [
                                        AppFilterChip(
                                          label: l10n.translate('admin_active'),
                                          selected: _status == 'active',
                                          onTap: () => setState(
                                            () => _status = 'active',
                                          ),
                                        ),
                                        AppFilterChip(
                                          label: l10n.translate(
                                            'admin_inactive',
                                          ),
                                          selected: _status == 'inactive',
                                          onTap: () => setState(
                                            () => _status = 'inactive',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 20.h),
                              CustomButton(
                                text: l10n.translate('save'),
                                icon: Icons.check_rounded,
                                isLoading: provider.isSaving,
                                onPressed: _save,
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
