import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../data/services/admin_v1_service.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_session.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_error_utils.dart';
import '../../utils/admin_v1_access.dart';
import '../widgets/admin_daily_widgets.dart';
import '../widgets/admin_form_widgets.dart';

class AdminTeacherFormScreen extends StatefulWidget {
  final AdminSession session;
  final AdminV1Service? service;
  final String? teacherId;

  const AdminTeacherFormScreen({
    super.key,
    required this.session,
    this.service,
    this.teacherId,
  });

  @override
  State<AdminTeacherFormScreen> createState() => _AdminTeacherFormScreenState();
}

class _AdminTeacherFormScreenState extends State<AdminTeacherFormScreen> {
  late final AdminV1Service _service;
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _department = TextEditingController();
  final _specialization = TextEditingController();
  final _hireDate = TextEditingController();
  final _bio = TextEditingController();
  XFile? _avatar;
  DateTime? _hireDateValue;
  bool _loading = true;
  bool _forbidden = false;
  bool _saving = false;
  bool _showMore = false;
  bool _obscurePassword = true;
  String? _error;
  Map<String, List<String>> _fieldErrors = const {};

  AdminAccessPolicy get _policy => AdminAccessPolicy(widget.session);
  bool get _isEditing => (widget.teacherId ?? '').trim().isNotEmpty;
  bool get _canCreate => canViewAdminTeachers(_policy, AdminAction.create);
  bool get _canEdit => canViewAdminTeachers(_policy, AdminAction.edit);
  bool get _canSave => _isEditing ? _canEdit : _canCreate;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AdminV1Service();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _department.dispose();
    _specialization.dispose();
    _hireDate.dispose();
    _bio.dispose();
    super.dispose();
  }

  String? _serverError(String field) {
    final errors = _fieldErrors[field];
    if (errors == null || errors.isEmpty) return null;
    return errors.first;
  }

  Future<void> _load() async {
    if (!_canSave) {
      setState(() {
        _loading = false;
        _forbidden = true;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _forbidden = false;
    });
    try {
      if (_isEditing) {
        final teacher = await _service.getTeacherEditOptions(
          widget.teacherId!.trim(),
        );
        if (!mounted) return;
        _name.text = teacher.name;
        _email.text = teacher.email ?? '';
        _department.text = teacher.department ?? '';
        _specialization.text = teacher.raw['specialization']?.toString() ?? '';
        _bio.text = teacher.raw['bio']?.toString() ?? '';
        final hire = (teacher.joiningDate ?? '').trim();
        if (hire.isNotEmpty) {
          _hireDateValue = DateTime.tryParse(hire);
          _hireDate.text = adminDateDisplay(hire);
        }
        _showMore =
            _department.text.trim().isNotEmpty ||
            _specialization.text.trim().isNotEmpty ||
            _bio.text.trim().isNotEmpty ||
            hire.isNotEmpty;
      } else {
        await _service.getTeacherCreateOptions();
      }
      if (!mounted) return;
      setState(() => _loading = false);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _forbidden = isAdminApiForbidden(error);
        _error = adminErrorText(error);
        _loading = false;
      });
    }
  }

  Future<void> _pickPhoto() async {
    try {
      final picked = await pickAdminPhoto();
      if (picked != null && mounted) setState(() => _avatar = picked);
    } catch (_) {
      if (!mounted) return;
      showAdminSnack(
        context,
        AppLocalizations.of(context)!.translate('admin_unexpected_error'),
      );
    }
  }

  Future<void> _pickHireDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _hireDateValue ?? now,
      firstDate: DateTime(now.year - 40),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _hireDateValue = picked;
      _hireDate.text = adminDateDisplay(adminIsoDate(picked));
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (_saving) return;
    if (!_canSave) {
      showAdminSnack(context, l10n.translate('admin_permission_denied'));
      return;
    }
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _saving = true;
      _fieldErrors = const {};
    });
    try {
      MultipartFile? avatar;
      if (_avatar != null) {
        avatar = await MultipartFile.fromFile(
          _avatar!.path,
          filename: _avatar!.name,
        );
      }
      final result = _isEditing
          ? await _service.updateTeacher(
              id: widget.teacherId!.trim(),
              name: _name.text.trim(),
              email: _email.text.trim(),
              password: _password.text.trim().isEmpty
                  ? null
                  : _password.text.trim(),
              department: _department.text.trim(),
              specialization: _specialization.text.trim(),
              hireDate: _hireDateValue == null
                  ? null
                  : adminIsoDate(_hireDateValue!),
              bio: _bio.text.trim(),
              avatar: avatar,
            )
          : await _service.createTeacher(
              name: _name.text.trim(),
              email: _email.text.trim(),
              password: _password.text,
              department: _department.text.trim(),
              specialization: _specialization.text.trim(),
              hireDate: _hireDateValue == null
                  ? null
                  : adminIsoDate(_hireDateValue!),
              bio: _bio.text.trim(),
              avatar: avatar,
            );
      if (!mounted) return;
      if (!_isEditing) {
        final credentials = result.hasCredentials
            ? result
            : AdminMutationResult(
                message: result.message,
                credentials: [
                  AdminCredential(
                    title: _name.text.trim(),
                    fields: {
                      'email': _email.text.trim(),
                      if ((result.message ?? '').trim().isNotEmpty)
                        'message': result.message!.trim(),
                    },
                  ),
                ],
              );
        await showAdminCredentialsSheet(context, credentials);
        if (!mounted) return;
      }
      showAdminSnack(
        context,
        result.message ??
            l10n.translate(
              _isEditing ? 'admin_teacher_updated' : 'admin_teacher_created',
            ),
      );
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _fieldErrors = error is ApiException ? error.fieldErrors : const {};
        if (_fieldErrors.keys.any(
          (key) => const {
            'department',
            'specialization',
            'hire_date',
            'bio',
            'avatar',
          }.contains(key),
        )) {
          _showMore = true;
        }
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _formKey.currentState?.validate();
      });
      if (_fieldErrors.isEmpty) {
        showAdminSnack(
          context,
          localizeAdminError(context, adminErrorText(error)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate(
              _isEditing ? 'admin_edit_teacher' : 'admin_add_teacher',
            ),
          ),
          Expanded(
            child: _loading
                ? Center(child: LoadingShimmer.list())
                : _forbidden
                ? const AdminForbiddenState()
                : _error != null
                ? ErrorState(
                    message: localizeAdminError(context, _error),
                    onRetry: _load,
                  )
                : Form(
                    key: _formKey,
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                      children: [
                        AdminFormCard(
                          children: [
                            CustomTextField(
                              label: '${l10n.translate('admin_name')} *',
                              controller: _name,
                              maxLength: 255,
                              validator: (value) =>
                                  _serverError('name') ??
                                  ((value ?? '').trim().isEmpty
                                      ? l10n.translate(
                                          'admin_teacher_name_required',
                                        )
                                      : null),
                            ),
                            SizedBox(height: 12.h),
                            CustomTextField(
                              label: '${l10n.translate('admin_email')} *',
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                final server = _serverError('email');
                                if (server != null) return server;
                                final email = (value ?? '').trim();
                                if (email.isEmpty) {
                                  return l10n.translate(
                                    'admin_teacher_email_required',
                                  );
                                }
                                if (!email.contains('@') ||
                                    !email.contains('.')) {
                                  return l10n.translate(
                                    'admin_teacher_email_invalid',
                                  );
                                }
                                return null;
                              },
                            ),
                            SizedBox(height: 12.h),
                            CustomTextField(
                              label: _isEditing
                                  ? l10n.translate(
                                      'admin_teacher_password_optional',
                                    )
                                  : '${l10n.translate('password')} *',
                              controller: _password,
                              obscureText: _obscurePassword,
                              suffixIcon: IconButton(
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: AppColors.mutedOf(context),
                                ),
                              ),
                              validator: (value) {
                                final server = _serverError('password');
                                if (server != null) return server;
                                final password = value ?? '';
                                if (_isEditing && password.isEmpty) {
                                  return null;
                                }
                                if (password.length < 6) {
                                  return l10n.translate(
                                    'admin_teacher_password_required',
                                  );
                                }
                                if (_isEditing &&
                                    !RegExp(r'^\d+$').hasMatch(password)) {
                                  return l10n.translate(
                                    'admin_teacher_password_digits',
                                  );
                                }
                                return null;
                              },
                            ),
                            SizedBox(height: 12.h),
                            OutlinedButton.icon(
                              onPressed: _pickPhoto,
                              icon: const Icon(Icons.photo_outlined),
                              label: Text(
                                _avatar == null
                                    ? l10n.translate('admin_choose_photo')
                                    : l10n.translate('admin_photo_selected'),
                              ),
                            ),
                            if (_serverError('avatar') != null)
                              Text(
                                _serverError('avatar')!,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: AppColors.error,
                                ),
                              ),
                            SizedBox(height: 8.h),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton.icon(
                                onPressed: () =>
                                    setState(() => _showMore = !_showMore),
                                icon: Icon(
                                  _showMore
                                      ? Icons.expand_less_rounded
                                      : Icons.expand_more_rounded,
                                ),
                                label: Text(
                                  l10n.translate('admin_more_details'),
                                ),
                              ),
                            ),
                            if (_showMore) ...[
                              CustomTextField(
                                label: l10n.translate('admin_department'),
                                controller: _department,
                                validator: (_) => _serverError('department'),
                              ),
                              SizedBox(height: 12.h),
                              CustomTextField(
                                label: l10n.translate('specialization'),
                                controller: _specialization,
                                validator: (_) =>
                                    _serverError('specialization'),
                              ),
                              SizedBox(height: 12.h),
                              AdminDateInput(
                                label: l10n.translate(
                                  'admin_hire_date_optional',
                                ),
                                controller: _hireDate,
                                onTap: _pickHireDate,
                                validator: (_) => _serverError('hire_date'),
                              ),
                              SizedBox(height: 12.h),
                              CustomTextField(
                                label: l10n.translate('admin_bio_optional'),
                                controller: _bio,
                                maxLines: 3,
                                validator: (_) => _serverError('bio'),
                              ),
                            ],
                          ],
                        ),
                        SizedBox(height: 20.h),
                        CustomButton(
                          text: l10n.translate('save'),
                          icon: Icons.check_rounded,
                          isLoading: _saving,
                          onPressed: _save,
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
