import '../../../../shared/widgets/loading_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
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

class AdminFeeTypeFormScreen extends StatefulWidget {
  final AdminSession session;
  final String? feeTypeId;
  final AdminFeesService? service;

  const AdminFeeTypeFormScreen({
    super.key,
    required this.session,
    this.feeTypeId,
    this.service,
  });

  @override
  State<AdminFeeTypeFormScreen> createState() => _AdminFeeTypeFormScreenState();
}

class _AdminFeeTypeFormScreenState extends State<AdminFeeTypeFormScreen> {
  late final AdminFeesService _service;
  late final AdminFeeTypeFormProvider _provider;
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isActive = true;
  bool _prefilled = false;
  bool _showMoreDetails = false;
  Map<String, List<String>> _fieldErrors = const {};

  String? _serverError(String field) {
    final errors = _fieldErrors[field];
    if (errors == null || errors.isEmpty) return null;
    return errors.first;
  }

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);
  bool get _isEditing =>
      widget.feeTypeId != null && widget.feeTypeId!.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminFeesService();
    _provider = AdminFeeTypeFormProvider(
      service: _service,
      feeTypeId: widget.feeTypeId,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _initialize());
  }

  @override
  void dispose() {
    _provider.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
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
    final name = current['name']?.toString() ?? '';
    final description = current['description']?.toString() ?? '';
    final active = current['is_active'];
    setState(() {
      _nameController.text = name;
      _descriptionController.text = description;
      if (description.trim().isNotEmpty) _showMoreDetails = true;
      if (active is bool) {
        _isActive = active;
      } else if (active is num) {
        _isActive = active != 0;
      } else if (active is String) {
        final normalized = active.toLowerCase();
        _isActive = normalized == '1' || normalized == 'true';
      }
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (_provider.isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final result = await _provider.save(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      isActive: _isActive,
    );
    if (!mounted) return;
    if (result != null) {
      showAdminSnack(
        context,
        result.message ?? l10n.translate('admin_fee_type_saved'),
      );
      Navigator.of(context).pop(true);
    } else {
      setState(() => _fieldErrors = _provider.fieldErrors);
      if (_fieldErrors.containsKey('description')) _showMoreDetails = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _formKey.currentState?.validate();
      });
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
    return ChangeNotifierProvider<AdminFeeTypeFormProvider>.value(
      value: _provider,
      child: Consumer<AdminFeeTypeFormProvider>(
        builder: (context, provider, _) {
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: Column(
              children: [
                CustomAppBar(
                  title: l10n.translate(
                    _isEditing ? 'admin_edit_fee_type' : 'admin_new_fee_type',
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
                                  CustomTextField(
                                    label: l10n.translate(
                                      'admin_fee_type_name',
                                    ),
                                    controller: _nameController,
                                    maxLength: 255,
                                    validator: (value) =>
                                        _serverError('name') ??
                                        ((value ?? '').trim().isEmpty
                                            ? l10n.translate(
                                                'admin_fee_type_name_required',
                                              )
                                            : null),
                                  ),
                                  SizedBox(height: 8.h),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: TextButton.icon(
                                      onPressed: () => setState(
                                        () => _showMoreDetails =
                                            !_showMoreDetails,
                                      ),
                                      icon: Icon(
                                        _showMoreDetails
                                            ? Icons.expand_less_rounded
                                            : Icons.expand_more_rounded,
                                      ),
                                      label: Text(
                                        l10n.translate('admin_more_details'),
                                      ),
                                    ),
                                  ),
                                  if (_showMoreDetails) ...[
                                    CustomTextField(
                                      label: l10n.translate(
                                        'admin_description_optional',
                                      ),
                                      controller: _descriptionController,
                                      maxLines: 3,
                                      validator: (_) =>
                                          _serverError('description'),
                                    ),
                                    SizedBox(height: 16.h),
                                  ],
                                  SizedBox(height: 16.h),
                                  AdminLabeledField(
                                    label: l10n.translate('admin_status'),
                                    child: Wrap(
                                      spacing: 8.w,
                                      children: [
                                        AppFilterChip(
                                          label: l10n.translate('admin_active'),
                                          selected: _isActive,
                                          onTap: () =>
                                              setState(() => _isActive = true),
                                        ),
                                        AppFilterChip(
                                          label: l10n.translate(
                                            'admin_inactive',
                                          ),
                                          selected: !_isActive,
                                          onTap: () =>
                                              setState(() => _isActive = false),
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
