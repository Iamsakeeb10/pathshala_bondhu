import '../../../../shared/widgets/loading_shimmer.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../data/services/admin_students_service.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_session.dart';
import '../../models/admin_student.dart';
import '../../providers/admin_student_edit_provider.dart';
import '../widgets/admin_form_widgets.dart';

class AdminStudentEditScreen extends StatefulWidget {
  final String studentId;
  final AdminSession session;
  final AdminStudentsService? service;

  const AdminStudentEditScreen({
    super.key,
    required this.studentId,
    required this.session,
    this.service,
  });

  @override
  State<AdminStudentEditScreen> createState() => _AdminStudentEditScreenState();
}

class _AdminStudentEditScreenState extends State<AdminStudentEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final AdminStudentsService _service;
  late final AdminStudentEditProvider _provider;

  final _nameController = TextEditingController();
  final _rollController = TextEditingController();
  final _dobController = TextEditingController();
  String? _classId;
  String? _sessionId;
  String _gender = '';
  DateTime? _dateOfBirth;
  XFile? _pickedAvatar;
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
    _service = widget.service ?? AdminStudentsService();
    _provider = AdminStudentEditProvider(service: _service);
    _provider.addListener(_populateForm);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void didUpdateWidget(covariant AdminStudentEditScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.studentId != widget.studentId) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load(force: true));
    }
  }

  @override
  void dispose() {
    _provider.removeListener(_populateForm);
    _provider.dispose();
    _nameController.dispose();
    _rollController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Future<void> _load({bool force = false}) async {
    if (!mounted) return;
    await _provider.load(widget.studentId, force: force);
  }

  void _populateForm() {
    final student = _provider.student;
    if (!mounted || student == null || _populatedId == student.id) return;
    final current = _provider.options.currentValues;
    _nameController.text = _text(current['name']) ?? student.name;
    _rollController.text =
        _text(current['roll_no']) ?? student.rollNo?.trim() ?? '';
    _classId = _text(current['class_id']) ?? student.classId?.trim() ?? '';
    _sessionId =
        _text(current['academic_session_id']) ??
        student.academicSessionId?.trim() ??
        '';
    _gender = (_text(current['gender']) ?? student.gender?.trim() ?? '')
        .toLowerCase();
    if (!const ['male', 'female', 'other'].contains(_gender)) _gender = '';
    final dobText = _text(current['date_of_birth']) ?? student.dateOfBirth;
    _dateOfBirth = DateTime.tryParse(dobText?.trim() ?? '');
    _dobController.text = _dateOfBirth == null
        ? (dobText?.trim() ?? '')
        : adminDateDisplay(adminIsoDate(_dateOfBirth!));
    _populatedId = student.id;
  }

  static String? _text(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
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

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    var initial =
        _dateOfBirth ??
        DateTime(yesterday.year - 10, yesterday.month, yesterday.day);
    if (initial.isAfter(yesterday)) initial = yesterday;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: yesterday,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _dateOfBirth = picked;
      _dobController.text = adminDateDisplay(adminIsoDate(picked));
    });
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
    if (!(_formKey.currentState?.validate() ?? false)) {
      showAdminSnack(context, l10n.translate('admin_fill_required'));
      return;
    }
    final fields = <String, dynamic>{
      'name': _nameController.text.trim(),
      'class_id': _classId?.trim(),
      'roll_no':
          int.tryParse(_rollController.text.trim()) ??
          _rollController.text.trim(),
      'academic_session_id': _sessionId?.trim(),
      if (_gender.trim().isNotEmpty) 'gender': _gender.trim(),
      if (_dateOfBirth != null) 'date_of_birth': adminIsoDate(_dateOfBirth!),
    };
    MultipartFile? avatar;
    if (_pickedAvatar != null) {
      avatar = await MultipartFile.fromFile(
        _pickedAvatar!.path,
        filename: _pickedAvatar!.name,
      );
    }
    final result = await _provider.save(fields: fields, avatar: avatar);
    if (!mounted) return;
    if (result != null) {
      Navigator.of(context).pop(true);
    } else if (!_provider.saveIgnored) {
      setState(() => _fieldErrors = _provider.fieldErrors);
      _formKey.currentState?.validate();
      if (_fieldErrors.isEmpty) {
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

  List<DropdownMenuItem<String>> _optionItems(
    List<AdminOption> options,
    String? selectedId,
    String? selectedLabel,
  ) {
    final byId = <String, AdminOption>{};
    for (final option in options) {
      if (option.id.trim().isEmpty) continue;
      byId.putIfAbsent(option.id.trim(), () => option);
    }
    final selected = selectedId?.trim() ?? '';
    if (selected.isNotEmpty && !byId.containsKey(selected)) {
      byId[selected] = AdminOption(
        id: selected,
        label: (selectedLabel?.trim().isNotEmpty ?? false)
            ? selectedLabel!.trim()
            : selected,
      );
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
    return ChangeNotifierProvider<AdminStudentEditProvider>.value(
      value: _provider,
      child: Consumer<AdminStudentEditProvider>(
        builder: (context, provider, _) {
          final l10n = AppLocalizations.of(context)!;
          final student = provider.student;
          final title = l10n.translate('admin_edit_student');

          Widget body;
          if ((student != null && student.id != widget.studentId.trim()) ||
              ((provider.isLoading || !provider.isInitialized) &&
                  student == null)) {
            body = Center(child: LoadingShimmer.list());
          } else if ((provider.hasError || provider.isForbidden) &&
              student == null) {
            body = ErrorState(
              message: localizeAdminError(
                context,
                provider.errorMessage ??
                    l10n.translate('admin_unexpected_error'),
              ),
              onRetry: () => _load(force: true),
            );
          } else if (student == null) {
            body = ErrorState(
              message: l10n.translate('admin_no_students'),
              onRetry: () => _load(force: true),
            );
          } else {
            body = _form(context, l10n, provider, student);
          }

          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: Column(
              children: [
                CustomAppBar(
                  title: title,
                  subtitle: student?.name.trim().isNotEmpty == true
                      ? student!.name.trim()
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
    AdminStudentEditProvider provider,
    AdminStudent student,
  ) {
    final current = provider.options.currentValues;
    final classOptions = _optionItems(
      provider.options.classes,
      _classId,
      _text(current['class_name']) ?? student.className,
    );
    final sessionOptions = _optionItems(
      provider.options.sessions,
      _sessionId,
      _text(current['session_name']) ?? student.sessionName,
    );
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

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 28.h),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AdminFormCard(
              children: [
                AdminPhotoField(
                  imageUrl: student.avatarUrl,
                  picked: _pickedAvatar,
                  onPick: _pickAvatar,
                  onClear: () => setState(() => _pickedAvatar = null),
                ),
                SizedBox(height: 16.h),
                CustomTextField(
                  label: l10n.translate('name'),
                  controller: _nameController,
                  validator: (value) => (value?.trim().isEmpty ?? true)
                      ? l10n.translate('admin_name_required')
                      : null,
                ),
                SizedBox(height: 14.h),
                AdminFormDropdown<String>(
                  label: l10n.translate('admin_class_batch'),
                  value: _classId?.isEmpty == true ? null : _classId,
                  items: classOptions,
                  hint: l10n.translate('select_class'),
                  onChanged: (value) => setState(() => _classId = value),
                  validator: (value) => (value?.trim().isEmpty ?? true)
                      ? l10n.translate('admin_class_required')
                      : null,
                ),
                SizedBox(height: 14.h),
                CustomTextField(
                  label: l10n.translate('roll'),
                  controller: _rollController,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final parsed = int.tryParse(value?.trim() ?? '');
                    return parsed == null || parsed < 1
                        ? l10n.translate('admin_roll_required')
                        : null;
                  },
                ),
                SizedBox(height: 14.h),
                AdminFormDropdown<String>(
                  label: l10n.translate('admin_session'),
                  value: _sessionId?.isEmpty == true ? null : _sessionId,
                  items: sessionOptions,
                  hint: l10n.translate('select'),
                  onChanged: (value) => setState(() => _sessionId = value),
                  validator: (value) => (value?.trim().isEmpty ?? true)
                      ? l10n.translate('admin_session_required')
                      : null,
                ),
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
                  AdminFormDropdown<String>(
                    label: l10n.translate('admin_gender'),
                    value: _gender,
                    items: genderOptions,
                    onChanged: (value) => setState(() => _gender = value ?? ''),
                    validator: (_) => _serverError('gender'),
                  ),
                  SizedBox(height: 14.h),
                  AdminDateInput(
                    label: l10n.translate('admin_date_of_birth'),
                    controller: _dobController,
                    onTap: _pickDate,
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
                  if (_dateOfBirth != null ||
                      _dobController.text.trim().isNotEmpty)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => setState(() {
                          _dateOfBirth = null;
                          _dobController.clear();
                        }),
                        child: Text(l10n.translate('clear')),
                      ),
                    ),
                ],
              ],
            ),
            SizedBox(height: 16.h),
            CustomButton(
              text: l10n.translate('save_changes'),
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
