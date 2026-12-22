import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/animated_dialog.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../data/services/admin_leave_service.dart';
import '../../models/admin_daily_work.dart';
import '../../models/admin_form_models.dart';
import '../widgets/admin_daily_widgets.dart';
import '../widgets/admin_form_widgets.dart';
import '../../utils/admin_v1_flags.dart';

/// Records leave for a student or teacher.
class AdminLeaveFormScreen extends StatefulWidget {
  final AdminLeaveService service;
  final String? initialStudentId;

  const AdminLeaveFormScreen({
    super.key,
    required this.service,
    this.initialStudentId,
  });

  @override
  State<AdminLeaveFormScreen> createState() => _AdminLeaveFormScreenState();
}

class _AdminLeaveFormScreenState extends State<AdminLeaveFormScreen> {
  AdminLeaveFormOptions _options = const AdminLeaveFormOptions();
  bool _loading = true;
  String? _loadError;
  bool _forbidden = false;
  String? _typesError;

  String _who = 'student';
  String? _classId;
  String? _personId;
  String? _typeId;
  DateTime? _start;
  DateTime? _end;
  bool _approve = false;
  final _reason = TextEditingController();

  List<AdminOption> _classStudents = const [];
  bool _studentsLoading = false;
  String? _studentsError;
  int _studentsGeneration = 0;

  bool _saving = false;
  String? _saveError;
  bool _uncertain = false;
  Map<String, List<String>> _fieldErrors = const {};
  final Map<String, String> _localErrors = {};

  @override
  void initState() {
    super.initState();
    _personId = widget.initialStudentId;
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final options = await widget.service.getCreateOptions();
      if (!mounted) return;
      final currentClass = _classId;
      final classId =
          (currentClass ?? '').isNotEmpty &&
              options.classes.any((item) => item.id == currentClass)
          ? currentClass
          : options.classes.isNotEmpty
          ? options.classes.first.id
          : null;
      setState(() {
        _options = options;
        _classId = classId;
        _typesError = options.typesError;
        _loading = false;
        _forbidden = false;
      });
      if (_who == 'student' && (classId ?? '').isNotEmpty) {
        await _loadClassStudents(classId!);
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = error.message;
        _forbidden = error.isForbidden;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = AdminApiHelperFallback.unexpected.message;
      });
    }
  }

  Future<void> _loadClassStudents(String classId) async {
    final generation = ++_studentsGeneration;
    setState(() {
      _studentsLoading = true;
      _studentsError = null;
      _classStudents = const [];
    });
    try {
      final students = await widget.service.getStudentsByClass(classId);
      if (!mounted || generation != _studentsGeneration) return;
      setState(() {
        _classStudents = students;
        _studentsLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted || generation != _studentsGeneration) return;
      setState(() {
        _studentsLoading = false;
        _studentsError = error.message;
      });
    } catch (_) {
      if (!mounted || generation != _studentsGeneration) return;
      setState(() {
        _studentsLoading = false;
        _studentsError = AdminApiHelperFallback.unexpected.message;
      });
    }
  }

  void _onClassChanged(String? value) {
    if (value == null || value.isEmpty || value == _classId) return;
    setState(() {
      _classId = value;
      _personId = widget.initialStudentId;
      _localErrors.remove('student_id');
    });
    _loadClassStudents(value);
  }

  Future<void> _retryTypes() async {
    try {
      final types = await widget.service.getTypes();
      if (!mounted) return;
      setState(() {
        _options = AdminLeaveFormOptions(
          students: _options.students,
          teachers: _options.teachers,
          classes: _options.classes,
          types: types,
        );
        _typesError = null;
      });
    } on ApiException catch (error) {
      if (mounted) setState(() => _typesError = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _typesError = AdminApiHelperFallback.unexpected.message);
      }
    }
  }

  List<AdminOption> get _people {
    final source = _who == 'teacher'
        ? _options.teachers
        : (_classId ?? '').isNotEmpty && _options.classes.isNotEmpty
        ? _classStudents
        : _options.students;
    final list = [...source];
    if (_who == 'student' &&
        widget.initialStudentId != null &&
        !list.any((item) => item.id == widget.initialStudentId)) {
      list.insert(
        0,
        AdminOption(
          id: widget.initialStudentId!,
          label: widget.initialStudentId!,
        ),
      );
    }
    return list;
  }

  Future<void> _pickDate(bool start) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: (start ? _start : _end) ?? _start ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (picked == null) return;
    setState(() {
      if (start) {
        _start = picked;
        if (_end != null && _end!.isBefore(picked)) _end = picked;
      } else {
        _end = picked;
      }
    });
  }

  bool _validate(AppLocalizations l10n) {
    _localErrors.clear();
    if ((_personId ?? '').isEmpty) {
      _localErrors[_who == 'teacher' ? 'teacher_id' : 'student_id'] = l10n
          .translate(
            _who == 'teacher' ? 'admin_select_teacher' : 'admin_select_student',
          );
    }
    if (_start == null) {
      _localErrors['start_date'] = l10n.translate('admin_start_date_required');
    }
    if (_end == null) {
      _localErrors['end_date'] = l10n.translate('admin_end_date_required');
    } else if (_start != null && _end!.isBefore(_start!)) {
      _localErrors['end_date'] = l10n.translate('admin_end_before_start');
    }
    final reason = _reason.text.trim();
    if (reason.isEmpty) {
      _localErrors['reason'] = l10n.translate('admin_reason_required');
    } else if (reason.length > 1000) {
      _localErrors['reason'] = l10n.translate('admin_reason_too_long');
    }
    setState(() {});
    return _localErrors.isEmpty;
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context)!;
    if (!_validate(l10n)) return;
    if (_approve) {
      final confirmed = await AnimatedDialog.show<bool>(
        context: context,
        title: l10n.translate('admin_approve_leave_title'),
        message: l10n.translate('admin_approve_leave_on_entry'),
        confirmText: l10n.translate('admin_approve'),
        cancelText: l10n.translate('cancel'),
        icon: Icons.event_available_outlined,
      );
      if (confirmed != true || !mounted) return;
    }
    setState(() {
      _saving = true;
      _saveError = null;
      _uncertain = false;
      _fieldErrors = const {};
    });
    try {
      final result = await widget.service.createLeave(
        who: _who,
        personId: _personId!,
        leaveTypeId: _typeId,
        startDate: adminIsoDate(_start!),
        endDate: adminIsoDate(_end!),
        reason: _reason.text.trim(),
        approve: _approve,
      );
      if (!mounted) return;
      showAdminSnack(
        context,
        result.message ?? l10n.translate('admin_leave_saved'),
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _fieldErrors = error.fieldErrors;
        _uncertain = error.isNetwork || error.isTimeout;
        _saveError = _uncertain
            ? l10n.translate('admin_leave_write_unconfirmed')
            : error.fieldErrors.isEmpty || error.isForbidden
            ? error.message
            : null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveError = AdminApiHelperFallback.unexpected.message;
      });
    }
  }

  String? _error(String field) =>
      _localErrors[field] ?? adminFirstFieldError(_fieldErrors, [field]);

  Widget _dateField(String label, DateTime? value, VoidCallback onTap) {
    return InkWell(
      onTap: _saving ? null : onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          suffixIcon: Icon(
            Icons.calendar_today_outlined,
            size: 18.sp,
            color: AppColors.mutedOf(context),
          ),
        ),
        child: Text(
          value == null ? '' : adminDateDisplay(adminIsoDate(value)),
          style: TextStyle(fontSize: 16.sp, color: AppColors.inkOf(context)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget body;
    if (_loading) {
      body = Padding(
        padding: EdgeInsets.all(16.w),
        child: LoadingShimmer.list(itemCount: 4),
      );
    } else if (_forbidden) {
      body = AdminForbiddenState(message: _loadError);
    } else if (_loadError != null) {
      body = ErrorState(
        message: localizeAdminError(context, _loadError),
        onRetry: _load,
      );
    } else {
      final types = _options.types
          .where((type) => type.appliesToWho(_who))
          .toList();
      final people = _people;
      body = ListView(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
        children: [
          AdminFormCard(
            children: [
              AdminLabeledField(
                label: l10n.translate('admin_leave_for'),
                child: Wrap(
                  spacing: 8.w,
                  children: [
                    AppFilterChip(
                      label: l10n.translate('admin_student'),
                      selected: _who == 'student',
                      onTap: () => setState(() {
                        _who = 'student';
                        _personId = widget.initialStudentId;
                        _typeId = null;
                      }),
                    ),
                    if (AdminV1Flags.teacherLeaveEntry)
                      AppFilterChip(
                        label: l10n.translate('admin_teacher'),
                        selected: _who == 'teacher',
                        onTap: () => setState(() {
                          _who = 'teacher';
                          _personId = null;
                          _typeId = null;
                        }),
                      ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
              if (_who == 'student' && _options.classes.isNotEmpty) ...[
                AdminFormDropdown<String>(
                  label: l10n.translate('admin_class'),
                  value: _options.classes.any((item) => item.id == _classId)
                      ? _classId
                      : null,
                  hint: l10n.translate('admin_select_class'),
                  items: [
                    for (final option in _options.classes)
                      DropdownMenuItem(
                        value: option.id,
                        child: Text(
                          option.label,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: _onClassChanged,
                ),
                SizedBox(height: 16.h),
              ],
              if (_who == 'student' && _studentsLoading)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: Center(
                    child: SizedBox(
                      width: 22.w,
                      height: 22.w,
                      child: const CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              else if (_who == 'student' && _studentsError != null)
                AdminInlineBanner(
                  message: localizeAdminError(context, _studentsError),
                  onRetry: () {
                    final classId = _classId;
                    if (classId != null && classId.isNotEmpty) {
                      _loadClassStudents(classId);
                    }
                  },
                )
              else if (people.isEmpty)
                AdminInlineBanner(
                  message: _who == 'teacher'
                      ? l10n.translate('admin_no_teachers_attendance')
                      : (_classId ?? '').isEmpty && _options.classes.isNotEmpty
                      ? l10n.translate('admin_select_class_first')
                      : l10n.translate('admin_no_students_found'),
                  onRetry: _who == 'student' && (_classId ?? '').isNotEmpty
                      ? () => _loadClassStudents(_classId!)
                      : _load,
                  icon: Icons.person_off_outlined,
                )
              else
                AdminFormDropdown<String>(
                  label: _who == 'teacher'
                      ? l10n.translate('admin_teacher')
                      : l10n.translate('admin_student'),
                  value: people.any((item) => item.id == _personId)
                      ? _personId
                      : null,
                  hint: _who == 'teacher'
                      ? l10n.translate('admin_select_teacher')
                      : l10n.translate('admin_select_student'),
                  items: [
                    for (final person in people)
                      DropdownMenuItem(
                        value: person.id,
                        child: Text(
                          person.label,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() => _personId = value),
                ),
              AdminFieldError(
                _error(_who == 'teacher' ? 'teacher_id' : 'student_id'),
              ),
              SizedBox(height: 16.h),
              if (_typesError != null)
                AdminInlineBanner(
                  message: localizeAdminError(context, _typesError),
                  onRetry: _retryTypes,
                ),
              if (types.isNotEmpty)
                AdminFormDropdown<String>(
                  label: l10n.translate('admin_leave_type_optional'),
                  value: types.any((type) => type.id == _typeId)
                      ? _typeId
                      : null,
                  hint: l10n.translate('admin_select_leave_type'),
                  items: [
                    for (final type in types)
                      DropdownMenuItem(
                        value: type.id,
                        child: Text(type.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (value) => setState(() => _typeId = value),
                ),
              AdminFieldError(_error('leave_type_id')),
              SizedBox(height: 16.h),
              _dateField(
                l10n.translate('admin_start_date'),
                _start,
                () => _pickDate(true),
              ),
              AdminFieldError(_error('start_date')),
              SizedBox(height: 16.h),
              _dateField(
                l10n.translate('admin_end_date'),
                _end,
                () => _pickDate(false),
              ),
              AdminFieldError(_error('end_date')),
              SizedBox(height: 16.h),
              CustomTextField(
                label: l10n.translate('admin_reason'),
                controller: _reason,
                maxLines: 4,
                maxLength: 1000,
              ),
              AdminFieldError(_error('reason')),
              SizedBox(height: 8.h),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.translate('admin_approve_immediately')),
                value: _approve,
                onChanged: _saving
                    ? null
                    : (value) => setState(() => _approve = value),
              ),
            ],
          ),
          if (_saveError != null) ...[
            SizedBox(height: 12.h),
            AdminInlineBanner(
              message: _uncertain
                  ? _saveError!
                  : localizeAdminError(context, _saveError),
              icon: Icons.error_outline,
            ),
          ],
          SizedBox(height: 20.h),
          CustomButton(
            text: l10n.translate('admin_save_leave'),
            isLoading: _saving,
            onPressed: _save,
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(title: l10n.translate('admin_enter_leave')),
          Expanded(child: body),
        ],
      ),
    );
  }
}
