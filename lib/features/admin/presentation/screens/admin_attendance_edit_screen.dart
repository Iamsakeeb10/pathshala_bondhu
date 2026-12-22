import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../data/services/admin_attendance_service.dart';
import '../../models/admin_daily_work.dart';
import '../widgets/admin_daily_widgets.dart';
import '../widgets/admin_form_widgets.dart';

/// Corrects the status of one saved student or teacher attendance record.
class AdminAttendanceEditScreen extends StatefulWidget {
  final String attendanceId;
  final bool teacher;
  final AdminAttendanceService service;
  final AdminAttendanceEntry? initial;

  const AdminAttendanceEditScreen({
    super.key,
    required this.attendanceId,
    required this.teacher,
    required this.service,
    this.initial,
  });

  @override
  State<AdminAttendanceEditScreen> createState() =>
      _AdminAttendanceEditScreenState();
}

class _AdminAttendanceEditScreenState extends State<AdminAttendanceEditScreen> {
  AdminAttendanceEntry? _entry;
  bool _loading = true;
  String? _loadError;
  bool _forbidden = false;
  bool _notFound = false;
  bool _saving = false;
  String? _saveError;
  bool _uncertain = false;
  Map<String, List<String>> _fieldErrors = const {};
  String _status = 'present';
  String? _checkIn;
  String? _checkOut;
  late final TextEditingController _remarks;

  List<String> get _statuses => const ['present', 'absent', 'late', 'leave'];

  @override
  void initState() {
    super.initState();
    _remarks = TextEditingController(text: widget.initial?.remarks ?? '');
    _entry = widget.initial;
    _apply(widget.initial);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _remarks.dispose();
    super.dispose();
  }

  void _apply(AdminAttendanceEntry? entry) {
    if (entry == null) return;
    if (_statuses.contains(entry.status)) _status = entry.status;
    _checkIn = entry.checkIn;
    _checkOut = entry.checkOut;
    if ((entry.remarks ?? '').isNotEmpty) _remarks.text = entry.remarks!;
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
      _notFound = false;
    });
    try {
      final entry = widget.teacher
          ? await widget.service.getTeacherEdit(widget.attendanceId)
          : await widget.service.getStudentEdit(widget.attendanceId);
      if (!mounted) return;
      setState(() {
        _entry = entry;
        _apply(entry);
        _loading = false;
        _forbidden = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = error.message;
        _forbidden = error.isForbidden;
        _notFound = error.kind == ApiErrorKind.notFound;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = AdminApiHelperFallback.unexpected.message;
      });
    }
  }

  Future<void> _pickTime({required bool checkIn}) async {
    final current = adminTimeTo24Hour(checkIn ? _checkIn : _checkOut);
    final parts = (current ?? '').split(':');
    final initial = TimeOfDay(
      hour: parts.length == 2 ? int.tryParse(parts[0]) ?? 8 : 8,
      minute: parts.length == 2 ? int.tryParse(parts[1]) ?? 0 : 0,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null || !mounted) return;
    final value =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    setState(() {
      if (checkIn) {
        _checkIn = value;
      } else {
        _checkOut = value;
      }
    });
  }

  String? _timeValidation(AppLocalizations l10n) {
    if (!widget.teacher) return null;
    if ((_status == 'present' || _status == 'late') &&
        (_checkIn ?? '').isEmpty) {
      return l10n.translate('admin_check_in_required');
    }
    if ((_checkIn ?? '').isNotEmpty &&
        (_checkOut ?? '').isNotEmpty &&
        _checkOut!.compareTo(_checkIn!) <= 0) {
      return l10n.translate('admin_check_out_after_check_in');
    }
    return null;
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context)!;
    final timeError = _timeValidation(l10n);
    if (timeError != null) {
      setState(() => _saveError = timeError);
      return;
    }
    if (_remarks.text.trim().length > 500) {
      setState(() => _saveError = l10n.translate('admin_remarks_too_long'));
      return;
    }
    setState(() {
      _saving = true;
      _saveError = null;
      _uncertain = false;
      _fieldErrors = const {};
    });
    try {
      final result = widget.teacher
          ? await widget.service.updateTeacherRecord(
              widget.attendanceId,
              status: _status,
              checkIn: _checkIn,
              checkOut: _checkOut,
              remarks: _remarks.text,
            )
          : await widget.service.updateStudentRecord(
              widget.attendanceId,
              status: _status,
              remarks: _remarks.text,
            );
      if (!mounted) return;
      showAdminSnack(
        context,
        result.message ?? l10n.translate('admin_attendance_updated'),
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _fieldErrors = error.fieldErrors;
        _uncertain = error.isNetwork || error.isTimeout;
        _notFound = error.kind == ApiErrorKind.notFound;
        _saveError = _uncertain
            ? l10n.translate('admin_write_unconfirmed')
            : _notFound
            ? l10n.translate('admin_record_unavailable')
            : error.fieldErrors.isEmpty
            ? error.message
            : null;
        if (error.isForbidden) _saveError = error.message;
      });
      if (_uncertain && mounted) {
        try {
          final latest = widget.teacher
              ? await widget.service.getTeacherEdit(widget.attendanceId)
              : await widget.service.getStudentEdit(widget.attendanceId);
          if (mounted && latest.status == _status) {
            setState(() {
              _saveError = l10n.translate('admin_write_unconfirmed_saved');
            });
          }
        } catch (_) {
          // Keep the entered values and the unconfirmed message.
        }
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveError = AdminApiHelperFallback.unexpected.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget body;
    if (_loading && _entry == null) {
      body = Padding(
        padding: EdgeInsets.all(16.w),
        child: LoadingShimmer.list(itemCount: 3),
      );
    } else if (_notFound && _entry == null) {
      body = ErrorState(
        message: l10n.translate('admin_record_unavailable'),
        onRetry: () => Navigator.of(context).pop(),
        icon: Icons.search_off_rounded,
      );
    } else if (_forbidden && _entry == null) {
      body = AdminForbiddenState(message: _loadError);
    } else if (_loadError != null && _entry == null) {
      body = ErrorState(
        message: localizeAdminError(context, _loadError),
        onRetry: _load,
      );
    } else {
      body = ListView(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
        children: [
          if (_loadError != null) ...[
            AdminInlineBanner(
              message: localizeAdminError(context, _loadError),
              onRetry: _load,
            ),
            SizedBox(height: 12.h),
          ],
          AdminFormCard(
            children: [
              Text(
                (_entry?.name ?? '').isEmpty
                    ? l10n.translate('not_available')
                    : _entry!.name,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkOf(context),
                ),
              ),
              if ((_entry?.date ?? '').isNotEmpty) ...[
                SizedBox(height: 4.h),
                Text(
                  adminDateDisplay(_entry!.date),
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.mutedOf(context),
                  ),
                ),
              ],
              SizedBox(height: 16.h),
              AdminLabeledField(
                label: l10n.translate('admin_attendance_status'),
                child: Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: [
                    for (final status in _statuses)
                      AppFilterChip(
                        label: adminStatusLabel(l10n, status),
                        selected: _status == status,
                        onTap: _saving
                            ? () {}
                            : () => setState(() => _status = status),
                      ),
                  ],
                ),
              ),
              AdminFieldError(
                adminFirstFieldError(_fieldErrors, const ['status']),
              ),
              if (widget.teacher) ...[
                SizedBox(height: 16.h),
                Row(
                  children: [
                    Expanded(
                      child: _timeField(
                        l10n.translate('admin_check_in'),
                        _checkIn,
                        () => _pickTime(checkIn: true),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: _timeField(
                        l10n.translate('admin_check_out'),
                        _checkOut,
                        () => _pickTime(checkIn: false),
                      ),
                    ),
                  ],
                ),
                AdminFieldError(
                  adminFirstFieldError(_fieldErrors, const [
                    'check_in_time',
                    'check_out_time',
                  ]),
                ),
              ],
              SizedBox(height: 16.h),
              CustomTextField(
                label: l10n.translate('admin_remarks'),
                controller: _remarks,
                maxLines: 3,
                maxLength: 500,
              ),
              AdminFieldError(
                adminFirstFieldError(_fieldErrors, const ['remarks']),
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
              onRetry: _notFound ? () => Navigator.of(context).pop() : null,
            ),
          ],
          SizedBox(height: 20.h),
          CustomButton(
            text: l10n.translate('admin_save_changes'),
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
          CustomAppBar(
            title: l10n.translate('admin_correct_attendance'),
            subtitle: _entry?.name,
          ),
          Expanded(child: body),
        ],
      ),
    );
  }

  Widget _timeField(String label, String? value, VoidCallback onTap) {
    return InkWell(
      onTap: _saving ? null : onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          suffixIcon: const Icon(Icons.schedule_outlined),
        ),
        child: Text(
          value == null || value.isEmpty ? '--:--' : adminTimeDisplay(value),
        ),
      ),
    );
  }
}
