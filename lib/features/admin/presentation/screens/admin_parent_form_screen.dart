import '../../../../shared/widgets/loading_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../data/services/admin_parents_service.dart';
import '../../models/admin_parent.dart';
import '../../models/admin_session.dart';
import '../../providers/admin_parent_form_provider.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_module_access.dart';
import '../widgets/admin_form_widgets.dart';

class AdminParentFormScreen extends StatefulWidget {
  final String? parentId;
  final AdminSession session;
  final AdminParentsService? service;

  const AdminParentFormScreen({
    super.key,
    this.parentId,
    required this.session,
    this.service,
  });

  bool get isEdit => parentId != null;

  @override
  State<AdminParentFormScreen> createState() => _AdminParentFormScreenState();
}

class _AdminParentFormScreenState extends State<AdminParentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final AdminParentsService _service;
  late final AdminParentFormProvider _provider;

  final _fatherNameController = TextEditingController();
  final _motherNameController = TextEditingController();
  final _fatherJobController = TextEditingController();
  final _motherJobController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _populatedId;
  bool _submitting = false;
  bool _showMoreDetails = false;
  Map<String, List<String>> _fieldErrors = const {};

  String? _serverError(String field) {
    final errors = _fieldErrors[field];
    if (errors == null || errors.isEmpty) return null;
    return errors.first;
  }

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminParentsService();
    _provider = AdminParentFormProvider(service: _service);
    _provider.addListener(_populate);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void didUpdateWidget(covariant AdminParentFormScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.parentId != widget.parentId) {
      _populatedId = null;
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
  }

  @override
  void dispose() {
    _provider.removeListener(_populate);
    _provider.dispose();
    _fatherNameController.dispose();
    _motherNameController.dispose();
    _fatherJobController.dispose();
    _motherJobController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    if (widget.isEdit) {
      await _provider.loadForEdit(widget.parentId!);
    } else {
      await _provider.loadForCreate();
    }
  }

  void _populate() {
    if (!mounted || !widget.isEdit) return;
    final parent = _provider.parent;
    if (parent == null || _populatedId == parent.id) return;
    _populatedId = parent.id;
    _fatherNameController.text = parent.fatherName?.trim() ?? '';
    _motherNameController.text = parent.motherName?.trim() ?? '';
    _fatherJobController.text = parent.fatherJob?.trim() ?? '';
    _motherJobController.text = parent.motherJob?.trim() ?? '';
    _phoneController.text = parent.phone?.trim() ?? '';
    _emailController.text = parent.email?.trim() ?? '';
    _addressController.text = parent.address?.trim() ?? '';
  }

  static String? _trimmedOrNull(TextEditingController controller) {
    final value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  Future<void> _save() async {
    if (_submitting || _provider.isSaving) return;
    _submitting = true;
    setState(() => _fieldErrors = const {});
    try {
      await _performSave();
    } finally {
      _submitting = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _performSave() async {
    final l10n = AppLocalizations.of(context)!;
    final policy = AdminAccessPolicy(widget.session);
    final allowed = widget.isEdit
        ? canManageParents(policy, AdminAction.edit)
        : canManageParents(policy, AdminAction.create);
    if (!allowed) {
      showAdminSnack(context, l10n.translate('admin_permission_denied'));
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) {
      showAdminSnack(context, l10n.translate('admin_fill_required'));
      return;
    }
    final fields = <String, dynamic>{
      if (widget.isEdit || _trimmedOrNull(_fatherNameController) != null)
        'father_name': _fatherNameController.text.trim(),
      if (widget.isEdit || _trimmedOrNull(_motherNameController) != null)
        'mother_name': _motherNameController.text.trim(),
      if (widget.isEdit || _trimmedOrNull(_fatherJobController) != null)
        'father_job': _fatherJobController.text.trim(),
      if (widget.isEdit || _trimmedOrNull(_motherJobController) != null)
        'mother_job': _motherJobController.text.trim(),
      'parent_phone': _trimmedOrNull(_phoneController),
      if (widget.isEdit || _trimmedOrNull(_addressController) != null)
        'address': _addressController.text.trim(),
      if (!widget.isEdit && _trimmedOrNull(_emailController) != null)
        'email': _trimmedOrNull(_emailController),
      if (_trimmedOrNull(_passwordController) != null)
        'password': _trimmedOrNull(_passwordController),
    };
    final result = await _provider.save(fields: fields);
    if (!mounted) return;
    if (result != null) {
      if (!widget.isEdit && result.hasCredentials) {
        await showAdminCredentialsSheet(context, result);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } else if (_provider.saveIgnored) {
      return;
    } else {
      final errors = _provider.fieldErrors;
      setState(() {
        _fieldErrors = errors;
        if (errors.keys.any(
          (key) => const {
            'mother_name',
            'father_job',
            'mother_job',
            'address',
            'email',
            'password',
          }.contains(key),
        )) {
          _showMoreDetails = true;
        }
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _formKey.currentState?.validate();
      });
      if (errors.isEmpty) {
        showAdminSnack(
          context,
          localizeAdminError(
            context,
            _provider.saveError ?? l10n.translate('admin_unexpected_error'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AdminParentFormProvider>.value(
      value: _provider,
      child: Consumer<AdminParentFormProvider>(
        builder: (context, provider, _) {
          final l10n = AppLocalizations.of(context)!;
          final parent = provider.parent;
          final title = l10n.translate(
            widget.isEdit ? 'admin_edit_parent' : 'admin_add_parent',
          );

          Widget body;
          if ((widget.isEdit &&
                  parent != null &&
                  parent.id != (widget.parentId ?? '').trim()) ||
              ((provider.isLoading || !provider.isInitialized) &&
                  (parent == null || !widget.isEdit))) {
            body = Center(child: LoadingShimmer.list());
          } else if ((provider.hasError || provider.isForbidden) &&
              parent == null) {
            body = ErrorState(
              message: localizeAdminError(
                context,
                provider.errorMessage ??
                    l10n.translate('admin_unexpected_error'),
              ),
              onRetry: _load,
            );
          } else {
            body = _form(context, l10n, provider, parent);
          }

          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: Column(
              children: [
                CustomAppBar(
                  title: title,
                  subtitle: parent?.displayName.trim().isNotEmpty == true
                      ? parent!.displayName.trim()
                      : null,
                ),
                Expanded(child: body),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _form(
    BuildContext context,
    AppLocalizations l10n,
    AdminParentFormProvider provider,
    AdminParent? parent,
  ) {
    final isEdit = widget.isEdit;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 28.h),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AdminFormCard(
              children: [
                CustomTextField(
                  label: l10n.translate('father_name'),
                  controller: _fatherNameController,
                  validator: (_) => _serverError('father_name'),
                ),
                SizedBox(height: 14.h),
                CustomTextField(
                  label: l10n.translate('admin_parent_phone'),
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    final server = _serverError('parent_phone');
                    if (server != null) return server;
                    return (value?.trim().isEmpty ?? true)
                        ? l10n.translate('admin_parent_phone_required')
                        : null;
                  },
                ),
                if (!isEdit) ...[
                  SizedBox(height: 14.h),
                  CustomTextField(
                    label: l10n.translate('admin_parent_password'),
                    hint: l10n.translate('admin_parent_password_hint'),
                    controller: _passwordController,
                    obscureText: true,
                    validator: (value) {
                      final server = _serverError('password');
                      if (server != null) return server;
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) {
                        return l10n.translate('password_required');
                      }
                      if (text.length < 6) {
                        return l10n.translate('admin_password_min_6');
                      }
                      return null;
                    },
                  ),
                ],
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
                    label: l10n.translate('mother_name'),
                    controller: _motherNameController,
                    validator: (_) => _serverError('mother_name'),
                  ),
                  SizedBox(height: 14.h),
                  CustomTextField(
                    label: l10n.translate('father_job'),
                    controller: _fatherJobController,
                    validator: (_) => _serverError('father_job'),
                  ),
                  SizedBox(height: 14.h),
                  CustomTextField(
                    label: l10n.translate('mother_job'),
                    controller: _motherJobController,
                    validator: (_) => _serverError('mother_job'),
                  ),
                  if (!isEdit) ...[
                    SizedBox(height: 14.h),
                    CustomTextField(
                      label: l10n.translate('admin_parent_email'),
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        final server = _serverError('email');
                        if (server != null) return server;
                        final email = value?.trim() ?? '';
                        if (email.isEmpty) return null;
                        final valid = RegExp(
                          r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                        ).hasMatch(email);
                        return valid ? null : l10n.translate('email_invalid');
                      },
                    ),
                  ],
                  SizedBox(height: 14.h),
                  CustomTextField(
                    label: l10n.translate('address'),
                    controller: _addressController,
                    maxLines: 2,
                    validator: (_) => _serverError('address'),
                  ),
                  if (isEdit) ...[
                    SizedBox(height: 14.h),
                    CustomTextField(
                      label: l10n.translate('admin_parent_password'),
                      hint: l10n.translate('admin_parent_password_hint'),
                      controller: _passwordController,
                      obscureText: true,
                      validator: (value) {
                        final server = _serverError('password');
                        if (server != null) return server;
                        final text = value?.trim() ?? '';
                        if (text.isEmpty) return null;
                        if (text.length < 6) {
                          return l10n.translate('admin_password_min_6');
                        }
                        return null;
                      },
                    ),
                  ],
                ],
              ],
            ),
            SizedBox(height: 16.h),
            CustomButton(
              text: l10n.translate(isEdit ? 'save_changes' : 'save'),
              icon: Icons.check_rounded,
              isLoading: provider.isSaving || _submitting,
              onPressed: provider.isSaving || _submitting ? () {} : _save,
            ),
          ],
        ),
      ),
    );
  }
}
