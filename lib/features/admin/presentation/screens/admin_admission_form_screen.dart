import '../../../../shared/widgets/loading_shimmer.dart';
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_search_field.dart';
import '../../../../shared/widgets/app_surface_dropdown.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../data/services/admin_parents_service.dart';
import '../../data/services/admin_students_service.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_parent.dart';
import '../../models/admin_student.dart';
import '../../models/admin_session.dart';
import '../../providers/admin_admission_form_provider.dart';
import '../../utils/admin_access_policy.dart';
import '../../utils/admin_module_access.dart';
import '../widgets/admin_form_widgets.dart';
import '../widgets/admin_list_ui.dart';

class AdminAdmissionFormScreen extends StatefulWidget {
  final AdminSession session;
  final String? admissionId;
  final AdminStudentsService? service;

  const AdminAdmissionFormScreen({
    super.key,
    required this.session,
    this.admissionId,
    this.service,
  });

  bool get isEdit => admissionId != null;

  @override
  State<AdminAdmissionFormScreen> createState() =>
      _AdminAdmissionFormScreenState();
}

class _AdminAdmissionFormScreenState extends State<AdminAdmissionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final AdminStudentsService _service;
  late final AdminAdmissionFormProvider _provider;

  final _nameController = TextEditingController();
  final _rollController = TextEditingController();
  final _dobController = TextEditingController();
  final _fatherNameController = TextEditingController();
  final _motherNameController = TextEditingController();
  final _fatherJobController = TextEditingController();
  final _motherJobController = TextEditingController();
  final _parentPhoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();
  final _admissionDateController = TextEditingController();

  final List<_FeeLine> _feeLines = [];
  String _studentMode = 'new';
  String _parentMode = 'new';
  String? _classId;
  String? _sessionId;
  String _gender = '';
  DateTime? _dateOfBirth;
  DateTime? _admissionDate;
  XFile? _pickedAvatar;
  String? _existingStudentId;
  String? _existingStudentLabel;
  String? _existingParentId;
  String? _existingParentLabel;
  bool _populatedAdmission = false;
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
    _service = widget.service ?? AdminStudentsService();
    _provider = AdminAdmissionFormProvider(service: _service);
    _provider.addListener(_populateAdmission);
    _provider.addListener(_selectDefaultSession);
    _admissionDate = DateTime.now();
    _admissionDateController.text = adminDateDisplay(
      adminIsoDate(_admissionDate!),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void didUpdateWidget(covariant AdminAdmissionFormScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.admissionId != widget.admissionId) {
      _populatedAdmission = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
  }

  @override
  void dispose() {
    _provider.removeListener(_populateAdmission);
    _provider.removeListener(_selectDefaultSession);
    _provider.dispose();
    _nameController.dispose();
    _rollController.dispose();
    _dobController.dispose();
    _fatherNameController.dispose();
    _motherNameController.dispose();
    _fatherJobController.dispose();
    _motherJobController.dispose();
    _parentPhoneController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    _admissionDateController.dispose();
    for (final line in _feeLines) {
      line.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    if (widget.isEdit) {
      await _provider.loadForEdit(widget.admissionId!);
    } else {
      await _provider.loadForCreate();
    }
  }

  bool _defaultSessionApplied = false;

  /// Selects the school's current session, matching the website admission form.
  void _selectDefaultSession() {
    if (!mounted || widget.isEdit || _defaultSessionApplied) return;
    if (!_provider.isInitialized || _provider.isLoading) return;
    final sessions = _provider.options.sessions;
    if (sessions.isEmpty) return;
    _defaultSessionApplied = true;
    if ((_sessionId ?? '').trim().isNotEmpty) return;

    final current = _provider.options.currentValues;
    final preferred = [
      current['current_session_id'],
      current['currentSessionId'],
      current['academic_session_id'],
    ].map((value) => value?.toString().trim() ?? '');

    String? selected;
    for (final id in preferred) {
      if (id.isEmpty) continue;
      if (sessions.any((option) => option.id.trim() == id)) {
        selected = id;
        break;
      }
    }
    if (selected == null) {
      for (final option in sessions) {
        final flag = option.raw['is_current'];
        if (flag == true || flag == 1 || flag == '1' || flag == 'true') {
          selected = option.id.trim();
          break;
        }
      }
    }
    if (selected == null || selected.isEmpty) return;
    setState(() => _sessionId = selected);
  }

  void _populateAdmission() {
    if (!mounted || !widget.isEdit || _populatedAdmission) return;
    final admission = _provider.admission;
    if (admission == null) return;
    _populatedAdmission = true;
    _existingStudentId = admission.studentId?.trim();
    _existingStudentLabel = (admission.studentName?.trim().isNotEmpty ?? false)
        ? admission.studentName!.trim()
        : _existingStudentId;
    _notesController.text = admission.notes?.trim() ?? '';
    final parsedDate = DateTime.tryParse(admission.admissionDate?.trim() ?? '');
    if (parsedDate != null) {
      _admissionDate = parsedDate;
      _admissionDateController.text = adminDateDisplay(
        adminIsoDate(parsedDate),
      );
    }
    for (final old in _feeLines) {
      old.dispose();
    }
    _feeLines.clear();
    for (final item in admission.feeItems) {
      final amount = item.amount;
      final amountText = amount == amount.roundToDouble()
          ? amount.toStringAsFixed(0)
          : amount.toStringAsFixed(2);
      _feeLines.add(
        _FeeLine(
          feeTypeId: item.feeTypeId?.trim(),
          feeTypeLabel: item.feeTypeName?.trim(),
          amountController: TextEditingController(text: amountText),
        ),
      );
    }
    if (_feeLines.isEmpty) {
      _feeLines.add(_FeeLine(amountController: TextEditingController()));
    }
    if (mounted) setState(() {});
  }

  Future<void> _pickAvatar() async {
    try {
      final picked = await pickAdminPhoto();
      if (picked != null && mounted) {
        setState(() => _pickedAvatar = picked);
      }
    } catch (_) {
      if (mounted) {
        showAdminSnack(
          context,
          AppLocalizations.of(context)!.translate('admin_unexpected_error'),
        );
      }
    }
  }

  Future<void> _pickDate({required bool birth}) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final existing = birth ? _dateOfBirth : _admissionDate;
    final birthLimit = birth ? yesterday : today;
    var initial =
        existing ??
        (birth
            ? DateTime(yesterday.year - 10, yesterday.month, yesterday.day)
            : today);
    if (initial.isAfter(birthLimit)) initial = birthLimit;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: birth ? DateTime(1900) : DateTime(2000),
      lastDate: birth ? yesterday : DateTime(today.year + 2, 12, 31),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (birth) {
        _dateOfBirth = picked;
        _dobController.text = adminDateDisplay(adminIsoDate(picked));
      } else {
        _admissionDate = picked;
        _admissionDateController.text = adminDateDisplay(adminIsoDate(picked));
      }
    });
  }

  Future<void> _pickStudent() async {
    final selected = await showAdminFilterSheet<AdminOption>(
      context: context,
      builder: (_) => ChangeNotifierProvider<AdminAdmissionFormProvider>.value(
        value: _provider,
        child: const _AdminStudentPickerSheet(),
      ),
    );
    if (selected == null || !mounted) return;
    setState(() {
      _existingStudentId = selected.id;
      _existingStudentLabel = selected.label;
    });
  }

  Future<void> _pickParent() async {
    final selected = await showAdminFilterSheet<AdminOption>(
      context: context,
      builder: (_) => _AdminParentPickerSheet(
        service: _service,
        initialOptions: _provider.options.parents,
      ),
    );
    if (selected == null || !mounted) return;
    setState(() {
      _existingParentId = selected.id;
      _existingParentLabel = selected.label;
    });
  }

  void _addFeeLine() {
    setState(() {
      _feeLines.add(_FeeLine(amountController: TextEditingController()));
    });
  }

  void _removeFeeLine(int index) {
    if (index < 0 || index >= _feeLines.length) return;
    setState(() {
      _feeLines.removeAt(index).dispose();
    });
  }

  List<Map<String, dynamic>>? _collectFeeItems(AppLocalizations l10n) {
    final items = <Map<String, dynamic>>[];
    for (final line in _feeLines) {
      final feeTypeId = line.feeTypeId?.trim() ?? '';
      if (feeTypeId.isEmpty) {
        showAdminSnack(context, l10n.translate('admin_fee_type_required'));
        return null;
      }
      final rawAmount = line.amountController.text.trim();
      final amount = num.tryParse(rawAmount);
      if (amount == null || amount < 0) {
        showAdminSnack(context, l10n.translate('admin_fee_amount_required'));
        return null;
      }
      items.add({'fee_type_id': feeTypeId, 'amount': amount});
    }
    return items;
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

  void _showSaveFailure() {
    final fieldErrors = _provider.fieldErrors;
    setState(() => _fieldErrors = fieldErrors);
    _formKey.currentState?.validate();
    if (fieldErrors.isEmpty) {
      showAdminSnack(
        context,
        localizeAdminError(
          context,
          _provider.saveError ??
              AppLocalizations.of(context)!.translate('admin_unexpected_error'),
        ),
      );
    }
  }

  Future<void> _performSave() async {
    final l10n = AppLocalizations.of(context)!;
    final isEdit = widget.isEdit;
    final policy = AdminAccessPolicy(widget.session);
    final allowed = isEdit
        ? canManageStudents(policy, AdminAction.edit)
        : canManageStudents(policy, AdminAction.create);
    if (!allowed) {
      showAdminSnack(context, l10n.translate('admin_permission_denied'));
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) {
      showAdminSnack(context, l10n.translate('admin_fill_required'));
      return;
    }
    if (isEdit) {
      final studentId = _existingStudentId?.trim() ?? '';
      if (studentId.isEmpty) {
        showAdminSnack(context, l10n.translate('admin_select_student'));
        return;
      }
      final feeItems = _collectFeeItems(l10n);
      if (feeItems == null) return;
      if (feeItems.isEmpty) {
        showAdminSnack(context, l10n.translate('admin_fee_type_required'));
        return;
      }
      if (_admissionDate == null) {
        showAdminSnack(
          context,
          l10n.translate('admin_admission_date_required'),
        );
        return;
      }
      final result = await _provider.submitEdit(
        studentId: studentId,
        admissionDate: adminIsoDate(_admissionDate!),
        notes: _notesController.text,
        feeItems: feeItems,
      );
      if (!mounted) return;
      if (result != null) {
        showAdminSnack(context, l10n.translate('admin_admission_saved'));
        Navigator.of(context).pop(true);
      } else {
        _showSaveFailure();
      }
      return;
    }

    final newStudent = _studentMode == 'new';
    if (newStudent && _provider.options.sessions.isEmpty) {
      showAdminSnack(context, l10n.translate('admin_no_session_for_admission'));
      return;
    }
    if (!newStudent && (_existingStudentId?.trim().isEmpty ?? true)) {
      showAdminSnack(context, l10n.translate('admin_select_student'));
      return;
    }
    if (newStudent &&
        _parentMode == 'existing' &&
        (_existingParentId?.trim().isEmpty ?? true)) {
      showAdminSnack(context, l10n.translate('admin_select_parent'));
      return;
    }
    final feeItems = _collectFeeItems(l10n);
    if (feeItems == null) return;
    if (!newStudent && feeItems.isEmpty) {
      showAdminSnack(context, l10n.translate('admin_admission_fee_required'));
      return;
    }
    if (feeItems.isNotEmpty && _admissionDate == null) {
      showAdminSnack(context, l10n.translate('admin_admission_date_required'));
      return;
    }
    if (newStudent &&
        feeItems.isNotEmpty &&
        _parentMode == 'new' &&
        _fatherNameController.text.trim().isEmpty) {
      setState(() => _showMoreDetails = true);
      showAdminSnack(context, l10n.translate('admin_father_name_required'));
      _formKey.currentState?.validate();
      return;
    }

    final enrollmentFields = <String, dynamic>{};
    if (newStudent) {
      enrollmentFields.addAll({
        'name': _nameController.text.trim(),
        'class_id': _classId?.trim(),
        'roll_no':
            int.tryParse(_rollController.text.trim()) ??
            _rollController.text.trim(),
        'academic_session_id': _sessionId?.trim(),
        'parent_mode': _parentMode,
        if (_gender.isNotEmpty) 'gender': _gender,
        if (_dateOfBirth != null) 'date_of_birth': adminIsoDate(_dateOfBirth!),
      });
      if (_parentMode == 'existing') {
        enrollmentFields['parent_id'] = _existingParentId?.trim();
      } else {
        if (_fatherNameController.text.trim().isNotEmpty) {
          enrollmentFields['father_name'] = _fatherNameController.text.trim();
        }
        if (_motherNameController.text.trim().isNotEmpty) {
          enrollmentFields['mother_name'] = _motherNameController.text.trim();
        }
        if (_fatherJobController.text.trim().isNotEmpty) {
          enrollmentFields['father_job'] = _fatherJobController.text.trim();
        }
        if (_motherJobController.text.trim().isNotEmpty) {
          enrollmentFields['mother_job'] = _motherJobController.text.trim();
        }
        if (_parentPhoneController.text.trim().isNotEmpty) {
          enrollmentFields['parent_phone'] = _parentPhoneController.text.trim();
        }
        if (_addressController.text.trim().isNotEmpty) {
          enrollmentFields['address'] = _addressController.text.trim();
        }
      }
    }
    MultipartFile? avatar;
    if (newStudent && _pickedAvatar != null) {
      avatar = await MultipartFile.fromFile(
        _pickedAvatar!.path,
        filename: _pickedAvatar!.name,
      );
    }

    final result = await _provider.submit(
      newStudent: newStudent,
      enrollmentFields: enrollmentFields,
      existingStudentId: _existingStudentId,
      admissionDate: _admissionDate == null
          ? ''
          : adminIsoDate(_admissionDate!),
      notes: _notesController.text,
      feeItems: feeItems,
      avatar: avatar,
    );
    if (!mounted) return;
    if (result == null) {
      _showSaveFailure();
      return;
    }
    if (result.hasCredentials) {
      await showAdminCredentialsSheet(context, result);
    } else if (newStudent) {
      final fallback = await _credentialsFromCreatedStudent(result);
      if (!mounted) return;
      if (fallback.hasCredentials) {
        await showAdminCredentialsSheet(context, fallback);
      }
    }
    if (!mounted) return;
    showAdminSnack(context, l10n.translate('admin_admission_saved'));
    Navigator.of(context).pop(true);
  }

  /// Builds the copy/share details when the create response omits `credentials`.
  ///
  /// The live response can be `{success, message, redirect_to}`, with the new
  /// student ID only inside the message. The student record and its parent then
  /// provide the login IDs that the credentials sheet can show.
  Future<AdminMutationResult> _credentialsFromCreatedStudent(
    AdminMutationResult result,
  ) async {
    final message = result.message?.trim() ?? '';
    final messageId = RegExp(
      r'(?:student\s*id|শিক্ষার্থী\s*আইডি)\s*[:：]?\s*([A-Za-z0-9-]+)',
      caseSensitive: false,
    ).firstMatch(message)?.group(1);

    String? studentLoginId = messageId;
    String? studentRecordId;
    String? parentRecordId = _parentMode == 'existing'
        ? _existingParentId?.trim()
        : null;
    String? parentLoginId;
    String? parentName;

    try {
      final query = (messageId ?? _nameController.text).trim();
      if (query.isNotEmpty) {
        final page = await _service.getStudents(
          search: query,
          status: 'current',
        );
        AdminStudent? match;
        for (final student in page.items) {
          if (messageId != null && student.displayId == messageId) {
            match = student;
            break;
          }
          if (match == null &&
              student.name.trim().toLowerCase() ==
                  _nameController.text.trim().toLowerCase()) {
            match = student;
          }
        }
        if (match != null) {
          studentRecordId = match.id;
          if (match.displayId.trim().isNotEmpty) {
            studentLoginId = match.displayId.trim();
          }
          if ((match.parentId ?? '').trim().isNotEmpty) {
            parentRecordId = match.parentId!.trim();
          }
          parentName = match.parentName;
        }
      }
    } catch (_) {
      // The success message can still provide the student ID.
    }

    if ((studentRecordId ?? '').isNotEmpty) {
      try {
        final detail = await _service.getStudent(studentRecordId!);
        if (detail.displayId.trim().isNotEmpty &&
            (studentLoginId ?? '').isEmpty) {
          studentLoginId = detail.displayId.trim();
        }
        final linkedParent = detail.parentId?.trim() ?? '';
        if (linkedParent.isNotEmpty) parentRecordId = linkedParent;
        parentName ??= detail.parentName;
        final parentRaw = detail.raw['parent'];
        if (parentRaw is Map) {
          final unique = parentRaw['parent_unique_id']?.toString().trim() ?? '';
          if (unique.isNotEmpty) parentLoginId = unique;
        }
        final nestedStudent = detail.raw['student'];
        if (nestedStudent is Map && nestedStudent['parent'] is Map) {
          final unique =
              (nestedStudent['parent'] as Map)['parent_unique_id']
                  ?.toString()
                  .trim() ??
              '';
          if (unique.isNotEmpty) parentLoginId = unique;
        }
      } catch (_) {
        // Keep the IDs already collected.
      }
    }

    if ((parentLoginId ?? '').isEmpty && (parentRecordId ?? '').isNotEmpty) {
      try {
        final parent = await AdminParentsService().getParent(parentRecordId!);
        if ((parent.parentUniqueId ?? '').trim().isNotEmpty) {
          parentLoginId = parent.parentUniqueId!.trim();
        } else if (parent.displayId.trim().isNotEmpty) {
          parentLoginId = parent.displayId.trim();
        }
        if (parent.displayName.trim().isNotEmpty) {
          parentName = parent.displayName.trim();
        }
      } catch (_) {
        if (_parentMode == 'existing' &&
            (_existingParentLabel ?? '').trim().isNotEmpty) {
          parentName ??= _existingParentLabel!.trim();
        }
      }
    }

    final credentials = <AdminCredential>[
      if ((studentLoginId ?? '').trim().isNotEmpty)
        AdminCredential(
          title: 'Student',
          fields: {
            'student_id': studentLoginId!.trim(),
            if (_nameController.text.trim().isNotEmpty)
              'name': _nameController.text.trim(),
          },
        ),
      if ((parentLoginId ?? '').trim().isNotEmpty ||
          (parentName ?? '').trim().isNotEmpty)
        AdminCredential(
          title: 'Parent',
          fields: {
            if ((parentLoginId ?? '').trim().isNotEmpty)
              'parent_id': parentLoginId!.trim(),
            if ((parentName ?? '').trim().isNotEmpty)
              'name': parentName!.trim(),
          },
        ),
    ];

    if (credentials.isEmpty && message.isNotEmpty) {
      credentials.add(AdminCredential(title: '', fields: {'message': message}));
    }

    return AdminMutationResult(
      message: result.message,
      id: result.id,
      credentials: credentials,
      payload: result.payload,
    );
  }

  List<DropdownMenuItem<String>> _optionItems(
    List<AdminOption> options,
    String? selectedId,
  ) {
    final byId = <String, AdminOption>{};
    for (final option in options) {
      if (option.id.trim().isEmpty) continue;
      byId.putIfAbsent(option.id.trim(), () => option);
    }
    final selected = selectedId?.trim() ?? '';
    if (selected.isNotEmpty && !byId.containsKey(selected)) {
      byId[selected] = AdminOption(id: selected, label: selected);
    }
    return [
      for (final option in byId.values)
        DropdownMenuItem<String>(
          value: option.id,
          child: Text(
            option.label.trim().isEmpty ? option.id : option.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AdminAdmissionFormProvider>.value(
      value: _provider,
      child: Consumer<AdminAdmissionFormProvider>(
        builder: (context, provider, _) {
          final l10n = AppLocalizations.of(context)!;
          final title = widget.isEdit
              ? l10n.translate('admin_edit_admission')
              : l10n.translate('admin_admission');
          final admissionName = provider.admission?.studentName?.trim();
          final subtitle = widget.isEdit
              ? (admissionName != null && admissionName.isNotEmpty
                    ? admissionName
                    : _existingStudentLabel?.trim())
              : null;
          final policy = AdminAccessPolicy(widget.session);
          final canSubmit = widget.isEdit
              ? canManageStudents(policy, AdminAction.edit)
              : canManageStudents(policy, AdminAction.create);

          Widget body;
          if ((widget.isEdit &&
                  provider.admission != null &&
                  provider.admission!.id !=
                      (widget.admissionId ?? '').trim()) ||
              ((provider.isLoading || !provider.isInitialized) &&
                  (provider.admission == null || !widget.isEdit))) {
            body = Padding(
              padding: EdgeInsets.all(16.w),
              child: LoadingShimmer.list(itemCount: 5),
            );
          } else if ((provider.hasError || provider.isForbidden) &&
              (provider.admission == null || !widget.isEdit)) {
            body = ErrorState(
              message: localizeAdminError(
                context,
                provider.errorMessage ??
                    l10n.translate('admin_unexpected_error'),
              ),
              onRetry: _load,
            );
          } else if (!canSubmit) {
            body = EmptyState(
              message: l10n.translate('admin_permission_denied'),
              icon: Icons.lock_outline_rounded,
            );
          } else {
            body = _form(context, l10n, provider);
          }

          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: Column(
              children: [
                CustomAppBar(title: title, subtitle: subtitle),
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
    AdminAdmissionFormProvider provider,
  ) {
    final isEdit = widget.isEdit;
    final newStudent = !isEdit && _studentMode == 'new';
    final classOptions = _optionItems(provider.options.classes, _classId);
    final sessionOptions = _optionItems(provider.options.sessions, _sessionId);
    final genderOptions = [
      DropdownMenuItem<String>(value: '', child: Text('—')),
      DropdownMenuItem(
        value: 'male',
        child: Text(l10n.translate('admin_male')),
      ),
      DropdownMenuItem(
        value: 'female',
        child: Text(l10n.translate('admin_female')),
      ),
      DropdownMenuItem(
        value: 'other',
        child: Text(l10n.translate('admin_other_gender')),
      ),
    ];
    final showAdmissionDetails = isEdit || _feeLines.isNotEmpty;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!isEdit) ...[
              AppSectionHeader(title: l10n.translate('admin_admit_student')),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: [
                  AppFilterChip(
                    label: l10n.translate('admin_new_student'),
                    selected: _studentMode == 'new',
                    onTap: () => setState(() => _studentMode = 'new'),
                  ),
                  AppFilterChip(
                    label: l10n.translate('admin_existing_student'),
                    selected: _studentMode == 'existing',
                    onTap: () => setState(() => _studentMode = 'existing'),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
            ],
            AppSectionHeader(title: l10n.translate('admin_student_details')),
            if (newStudent)
              AdminFormCard(
                children: [
                  AdminPhotoField(
                    picked: _pickedAvatar,
                    onPick: _pickAvatar,
                    onClear: () => setState(() => _pickedAvatar = null),
                  ),
                  SizedBox(height: 16.h),
                  CustomTextField(
                    label: l10n.translate('name'),
                    controller: _nameController,
                    validator: (value) {
                      final server = _serverError('name');
                      if (server != null) return server;
                      return (value?.trim().isEmpty ?? true)
                          ? l10n.translate('admin_name_required')
                          : null;
                    },
                  ),
                  SizedBox(height: 16.h),
                  AdminFormDropdown<String>(
                    label: l10n.translate('admin_class_batch'),
                    value: _classId?.isEmpty == true ? null : _classId,
                    items: classOptions,
                    hint: l10n.translate('select_class'),
                    onChanged: (value) => setState(() => _classId = value),
                    validator: (value) {
                      final server = _serverError('class_id');
                      if (server != null) return server;
                      return (value?.trim().isEmpty ?? true)
                          ? l10n.translate('admin_class_required')
                          : null;
                    },
                  ),
                  SizedBox(height: 16.h),
                  CustomTextField(
                    label: l10n.translate('roll'),
                    controller: _rollController,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      final server = _serverError('roll_no');
                      if (server != null) return server;
                      final parsed = int.tryParse(value?.trim() ?? '');
                      return parsed == null || parsed < 1
                          ? l10n.translate('admin_roll_required')
                          : null;
                    },
                  ),
                  SizedBox(height: 16.h),
                  if (provider.options.sessions.isEmpty)
                    Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: Text(
                        l10n.translate('admin_no_session_for_admission'),
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppColors.error,
                        ),
                      ),
                    )
                  else
                    AdminFormDropdown<String>(
                      label: l10n.translate('admin_session'),
                      value: _sessionId?.isEmpty == true ? null : _sessionId,
                      items: sessionOptions,
                      hint: l10n.translate('select_class_session'),
                      onChanged: (value) => setState(() => _sessionId = value),
                      validator: (value) {
                        final server = _serverError('academic_session_id');
                        if (server != null) return server;
                        return (value?.trim().isEmpty ?? true)
                            ? l10n.translate('admin_session_required')
                            : null;
                      },
                    ),
                  SizedBox(height: 16.h),
                  AdminFormDropdown<String>(
                    label: l10n.translate('admin_gender'),
                    value: _gender,
                    items: genderOptions,
                    onChanged: (value) => setState(() => _gender = value ?? ''),
                  ),
                  SizedBox(height: 16.h),
                  AdminDateInput(
                    label: l10n.translate('admin_date_of_birth'),
                    controller: _dobController,
                    onTap: () => _pickDate(birth: true),
                    validator: (value) {
                      final server = _serverError('date_of_birth');
                      if (server != null) return server;
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return null;
                      if (_dateOfBirth == null) {
                        return l10n.translate('admin_date_invalid');
                      }
                      final now = DateTime.now();
                      final today = DateTime(now.year, now.month, now.day);
                      if (!_dateOfBirth!.isBefore(today)) {
                        return l10n.translate('admin_birth_date_before_today');
                      }
                      return null;
                    },
                  ),
                ],
              )
            else
              _selectedStudentCard(context, l10n, isEdit: isEdit),
            if (newStudent) ...[
              AppSectionHeader(title: l10n.translate('admin_guardian_contact')),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: [
                  AppFilterChip(
                    label: l10n.translate('admin_existing_parent'),
                    selected: _parentMode == 'existing',
                    onTap: () => setState(() => _parentMode = 'existing'),
                  ),
                  AppFilterChip(
                    label: l10n.translate('admin_new_parent'),
                    selected: _parentMode == 'new',
                    onTap: () => setState(() => _parentMode = 'new'),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              if (_parentMode == 'existing')
                _selectedParentCard(context, l10n)
              else
                AdminFormCard(
                  children: [
                    CustomTextField(
                      label: l10n.translate('father_name'),
                      controller: _fatherNameController,
                      validator: (value) {
                        final server = _serverError('father_name');
                        if (server != null) return server;
                        if (_feeLines.isNotEmpty &&
                            (value?.trim().isEmpty ?? true)) {
                          return l10n.translate('admin_father_name_required');
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 4.h),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => setState(
                          () => _showMoreDetails = !_showMoreDetails,
                        ),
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
                      SizedBox(height: 16.h),
                      CustomTextField(
                        label: l10n.translate('father_job'),
                        controller: _fatherJobController,
                        validator: (_) => _serverError('father_job'),
                      ),
                      SizedBox(height: 16.h),
                      CustomTextField(
                        label: l10n.translate('mother_job'),
                        controller: _motherJobController,
                        validator: (_) => _serverError('mother_job'),
                      ),
                      SizedBox(height: 16.h),
                      CustomTextField(
                        label: l10n.translate('admin_parent_phone'),
                        controller: _parentPhoneController,
                        keyboardType: TextInputType.phone,
                        validator: (_) => _serverError('parent_phone'),
                      ),
                      SizedBox(height: 16.h),
                      CustomTextField(
                        label: l10n.translate('address'),
                        controller: _addressController,
                        validator: (_) => _serverError('address'),
                      ),
                    ],
                  ],
                ),
            ],
            AppSectionHeader(title: l10n.translate('admin_fee_items')),
            AdminFormCard(
              children: [
                Text(
                  l10n.translate(
                    (isEdit || !newStudent)
                        ? 'admin_existing_student_fee_hint'
                        : 'admin_fees_optional_hint',
                  ),
                  style: TextStyle(
                    fontSize: 12.sp,
                    height: 1.3,
                    color: AppColors.mutedOf(context),
                  ),
                ),
                for (var i = 0; i < _feeLines.length; i++) ...[
                  SizedBox(height: 12.h),
                  _feeLineRow(context, l10n, provider, i),
                ],
                SizedBox(height: 14.h),
                CustomButton(
                  key: const ValueKey('admin_add_fee_line'),
                  text: l10n.translate('admin_add_fee_line'),
                  icon: Icons.add_rounded,
                  isOutlined: true,
                  onPressed: _addFeeLine,
                ),
              ],
            ),
            if (showAdmissionDetails) ...[
              AppSectionHeader(
                title: l10n.translate('admin_admission_details'),
              ),
              AdminFormCard(
                children: [
                  AdminDateInput(
                    label: l10n.translate('admin_admission_date'),
                    controller: _admissionDateController,
                    onTap: () => _pickDate(birth: false),
                    validator: (value) {
                      final server = _serverError('admission_date');
                      if (server != null) return server;
                      if (isEdit || _feeLines.isNotEmpty) {
                        return _admissionDate == null
                            ? l10n.translate('admin_admission_date_required')
                            : null;
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16.h),
                  CustomTextField(
                    label: l10n.translate('admin_notes_optional'),
                    controller: _notesController,
                    maxLines: 3,
                    validator: (_) => _serverError('notes'),
                  ),
                ],
              ),
            ],
            SizedBox(height: 24.h),
            CustomButton(
              key: const ValueKey('admin_save_admission'),
              text: l10n.translate(
                isEdit ? 'save_changes' : 'admin_record_admission',
              ),
              icon: Icons.check_rounded,
              isLoading: provider.isSaving || _submitting,
              onPressed: provider.isSaving || _submitting ? () {} : _save,
            ),
          ],
        ),
      ),
    );
  }

  Widget _selectionCard(
    BuildContext context,
    AppLocalizations l10n, {
    required IconData icon,
    required Key pickKey,
    required String pickLabel,
    required String? selectedId,
    required String? selectedLabel,
    required VoidCallback onPick,
    required VoidCallback onClear,
    required bool canClear,
  }) {
    final selected = selectedId?.trim().isNotEmpty == true;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AdminFormCard(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 44.w,
              height: 44.w,
              decoration: BoxDecoration(
                color: isDark ? AppColors.borderDark : AppColors.lightSage,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: AppColors.primary, size: 22.sp),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                selected ? (selectedLabel ?? selectedId!) : pickLabel,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                  color: selected
                      ? AppColors.inkOf(context)
                      : AppColors.mutedOf(context),
                ),
              ),
            ),
            if (selected && canClear)
              IconButton(
                tooltip: l10n.translate('clear'),
                onPressed: onClear,
                icon: Icon(
                  Icons.close_rounded,
                  size: 20.sp,
                  color: AppColors.mutedOf(context),
                ),
              ),
          ],
        ),
        SizedBox(height: 12.h),
        CustomButton(
          key: pickKey,
          text: pickLabel,
          icon: Icons.search_rounded,
          isOutlined: true,
          onPressed: onPick,
        ),
      ],
    );
  }

  Widget _selectedStudentCard(
    BuildContext context,
    AppLocalizations l10n, {
    required bool isEdit,
  }) {
    return _selectionCard(
      context,
      l10n,
      icon: Icons.person_search_outlined,
      pickKey: const ValueKey('admin_pick_student'),
      pickLabel: l10n.translate('admin_select_student'),
      selectedId: _existingStudentId,
      selectedLabel: _existingStudentLabel,
      onPick: _pickStudent,
      canClear: !isEdit,
      onClear: () => setState(() {
        _existingStudentId = null;
        _existingStudentLabel = null;
      }),
    );
  }

  Widget _selectedParentCard(BuildContext context, AppLocalizations l10n) {
    return _selectionCard(
      context,
      l10n,
      icon: Icons.family_restroom_outlined,
      pickKey: const ValueKey('admin_pick_parent'),
      pickLabel: l10n.translate('admin_select_parent'),
      selectedId: _existingParentId,
      selectedLabel: _existingParentLabel,
      onPick: _pickParent,
      canClear: true,
      onClear: () => setState(() {
        _existingParentId = null;
        _existingParentLabel = null;
      }),
    );
  }

  List<DropdownMenuItem<String>> _feeTypeItems(String? selectedId) {
    final byId = <String, String>{};
    for (final option in _provider.options.feeTypes) {
      if (option.id.trim().isEmpty) continue;
      byId.putIfAbsent(
        option.id.trim(),
        () => option.label.trim().isEmpty ? option.id : option.label.trim(),
      );
    }
    final selected = selectedId?.trim() ?? '';
    if (selected.isNotEmpty && !byId.containsKey(selected)) {
      String? label;
      for (final item in _feeLines) {
        if (item.feeTypeId?.trim() == selected) {
          label = item.feeTypeLabel;
          break;
        }
      }
      byId[selected] = label ?? selected;
    }
    return [
      for (final entry in byId.entries)
        DropdownMenuItem<String>(
          value: entry.key,
          child: Text(
            entry.value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
    ];
  }

  Widget _feeLineRow(
    BuildContext context,
    AppLocalizations l10n,
    AdminAdmissionFormProvider provider,
    int index,
  ) {
    final line = _feeLines[index];
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.pageOf(context),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: AdminLabeledField(
                  label: l10n.translate('admin_fee_type'),
                  child: AppSurfaceDropdown<String>(
                    key: ValueKey('admin_fee_type_$index'),
                    value: line.feeTypeId?.trim().isEmpty ?? true
                        ? null
                        : line.feeTypeId!.trim(),
                    hint: l10n.translate('admin_fee_type'),
                    items: _feeTypeItems(line.feeTypeId),
                    onChanged: (value) {
                      setState(() {
                        line.feeTypeId = value;
                        for (final option in provider.options.feeTypes) {
                          if (option.id == value) {
                            line.feeTypeLabel = option.label;
                            break;
                          }
                        }
                      });
                    },
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Padding(
                padding: EdgeInsets.only(bottom: 2.h),
                child: IconButton(
                  key: ValueKey('admin_remove_fee_$index'),
                  tooltip: l10n.translate('admin_remove'),
                  onPressed: () => _removeFeeLine(index),
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                    size: 22.sp,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          AdminLabeledField(
            label: l10n.translate('admin_amount'),
            child: TextFormField(
              key: ValueKey('admin_fee_amount_$index'),
              controller: line.amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: InputDecoration(
                hintText: l10n.translate('admin_amount'),
                counterText: '',
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 16.h,
                ),
                filled: true,
                fillColor: Theme.of(context).inputDecorationTheme.fillColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeeLine {
  String? feeTypeId;
  String? feeTypeLabel;
  final TextEditingController amountController;

  _FeeLine({this.feeTypeId, this.feeTypeLabel, required this.amountController});

  void dispose() {
    amountController.dispose();
  }
}

class _AdminStudentPickerSheet extends StatefulWidget {
  const _AdminStudentPickerSheet();

  @override
  State<_AdminStudentPickerSheet> createState() =>
      _AdminStudentPickerSheetState();
}

class _AdminStudentPickerSheetState extends State<_AdminStudentPickerSheet> {
  final _controller = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AdminAdmissionFormProvider>().searchStudents('');
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) {
        context.read<AdminAdmissionFormProvider>().searchStudents(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<AdminAdmissionFormProvider>();
    final choices = provider.studentChoices;
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.72,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.translate('admin_select_student'),
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.inkOf(context),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: AppSearchField(
                controller: _controller,
                hintText: l10n.translate('admin_search_student'),
                onChanged: _onChanged,
                onClear: () => _onChanged(''),
                isBusy: provider.isLoadingStudents,
              ),
            ),
            SizedBox(height: 8.h),
            Expanded(
              child: provider.isLoadingStudents && choices.isEmpty
                  ? Center(child: LoadingShimmer.list())
                  : provider.studentSearchError != null && choices.isEmpty
                  ? ErrorState(
                      message: localizeAdminError(
                        context,
                        provider.studentSearchError,
                      ),
                      onRetry: () => provider.searchStudents(_controller.text),
                    )
                  : choices.isEmpty
                  ? EmptyState(
                      message: l10n.translate('admin_no_students'),
                      icon: Icons.person_search_outlined,
                    )
                  : ListView(
                      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                      children: [
                        if (provider.studentSearchError != null)
                          Padding(
                            padding: EdgeInsets.only(bottom: 8.h),
                            child: Text(
                              localizeAdminError(
                                context,
                                provider.studentSearchError,
                              ),
                              style: const TextStyle(color: AppColors.error),
                            ),
                          ),
                        AppGroupedCard(
                          children: [
                            for (final option in choices)
                              AppListRow(
                                key: ValueKey(
                                  'admin_student_option_${option.id}',
                                ),
                                icon: Icons.person_outline_rounded,
                                title: option.label,
                                subtitle: option.subtitle,
                                onTap: () => Navigator.of(context).pop(option),
                              ),
                          ],
                        ),
                        if (provider.studentsHaveMore) ...[
                          SizedBox(height: 12.h),
                          CustomButton(
                            text: l10n.translate('admin_load_more'),
                            isOutlined: true,
                            isLoading: provider.isLoadingMoreStudents,
                            onPressed: provider.loadMoreStudents,
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminParentPickerSheet extends StatefulWidget {
  final AdminStudentsService service;
  final List<AdminOption> initialOptions;

  const _AdminParentPickerSheet({
    required this.service,
    required this.initialOptions,
  });

  @override
  State<_AdminParentPickerSheet> createState() =>
      _AdminParentPickerSheetState();
}

class _AdminParentPickerSheetState extends State<_AdminParentPickerSheet> {
  final _controller = TextEditingController();
  List<AdminOption> _results = const [];
  bool _loading = false;
  String? _error;
  Timer? _debounce;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _results = widget.initialOptions;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _search('');
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) _search(value);
    });
  }

  Future<void> _search(String query) async {
    final generation = ++_generation;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final parents = await widget.service.searchParents(query);
      if (!mounted || generation != _generation) return;
      setState(() {
        _results = parents.map(_parentOption).toList(growable: false);
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loading = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loading = false;
        _error = AppLocalizations.of(
          context,
        )!.translate('admin_unexpected_error');
      });
    }
  }

  static AdminOption _parentOption(AdminParent parent) {
    final parts = [
      if (parent.displayId.trim().isNotEmpty) parent.displayId.trim(),
      if ((parent.phone ?? '').trim().isNotEmpty) parent.phone!.trim(),
      if ((parent.email ?? '').trim().isNotEmpty) parent.email!.trim(),
      if ((parent.address ?? '').trim().isNotEmpty) parent.address!.trim(),
    ];
    return AdminOption(
      id: parent.id,
      label: parent.displayName.trim().isEmpty
          ? parent.displayId
          : parent.displayName.trim(),
      subtitle: parts.isEmpty ? null : parts.join(' · '),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final results = _results;
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.72,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.translate('admin_select_parent'),
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.inkOf(context),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: AppSearchField(
                controller: _controller,
                hintText: l10n.translate('admin_search_parent_hint'),
                onChanged: _onChanged,
                onClear: () => _onChanged(''),
                isBusy: _loading,
              ),
            ),
            SizedBox(height: 8.h),
            Expanded(
              child: _loading && results.isEmpty
                  ? Center(child: LoadingShimmer.list())
                  : _error != null
                  ? ErrorState(
                      message: localizeAdminError(context, _error),
                      onRetry: () => _search(_controller.text),
                    )
                  : results.isEmpty
                  ? EmptyState(
                      message: l10n.translate('admin_no_parents'),
                      icon: Icons.family_restroom_outlined,
                    )
                  : ListView(
                      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                      children: [
                        AppGroupedCard(
                          children: [
                            for (final option in results)
                              AppListRow(
                                key: ValueKey(
                                  'admin_parent_option_${option.id}',
                                ),
                                icon: Icons.family_restroom_outlined,
                                title: option.label,
                                subtitle: option.subtitle,
                                onTap: () => Navigator.of(context).pop(option),
                              ),
                          ],
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
