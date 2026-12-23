import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_filter_chip.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../teacher_attendance/data/models/teacher_attendance_models.dart';
import '../../provider/teacher_diary_provider.dart';

class DiaryFilterSheet extends StatefulWidget {
  final List<TeacherClass> classes;
  final List<TeacherAcademicSession> sessions;
  final TeacherDiaryFilter initial;

  const DiaryFilterSheet({
    super.key,
    required this.classes,
    required this.sessions,
    required this.initial,
  });

  @override
  State<DiaryFilterSheet> createState() => _DiaryFilterSheetState();
}

class _DiaryFilterSheetState extends State<DiaryFilterSheet> {
  int? _classId;
  int? _sessionId;
  String? _status;
  DateTime? _fromDate;
  DateTime? _toDate;

  @override
  void initState() {
    super.initState();
    _classId = widget.initial.classId;
    _sessionId = widget.initial.academicSessionId;
    _status = widget.initial.status;
    _fromDate = widget.initial.fromDate;
    _toDate = widget.initial.toDate;
  }

  bool get _hasFilters =>
      _classId != null ||
      _sessionId != null ||
      (_status ?? '').isNotEmpty ||
      _fromDate != null ||
      _toDate != null;

  void _apply() {
    Navigator.of(context).pop(
      TeacherDiaryFilter(
        classId: _classId,
        academicSessionId: _sessionId,
        status: _status,
        fromDate: _fromDate,
        toDate: _toDate,
      ),
    );
  }

  Future<void> _pickDate(bool isFrom) async {
    final now = DateTime.now();
    final initial = isFrom
        ? (_fromDate ?? _toDate ?? now)
        : (_toDate ?? _fromDate ?? now);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isFrom) {
        _fromDate = picked;
        if (_toDate != null && _toDate!.isBefore(picked)) _toDate = picked;
      } else {
        _toDate = picked;
        if (_fromDate != null && _fromDate!.isAfter(picked)) _fromDate = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColors.borderOf(context),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Container(
                    width: 36.w,
                    height: 36.w,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(
                      Icons.tune_rounded,
                      size: 18.sp,
                      color: AppColors.primary,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      l10n.translate('admin_filters'),
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.inkOf(context),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.translate('close'),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close_rounded,
                      size: 20.sp,
                      color: AppColors.mutedOf(context),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              if (widget.classes.isNotEmpty) ...[
                _sectionLabel(l10n.translate('select_class')),
                SizedBox(height: 8.h),
                _chipWrap([
                  AppFilterChip(
                    label: l10n.translate('admin_all'),
                    selected: _classId == null,
                    onTap: () => setState(() => _classId = null),
                  ),
                  for (final item in widget.classes)
                    AppFilterChip(
                      label: item.name,
                      selected: _classId == item.id,
                      onTap: () => setState(() => _classId = item.id),
                    ),
                ]),
                SizedBox(height: 18.h),
              ],
              if (widget.sessions.isNotEmpty) ...[
                _sectionLabel(l10n.translate('academic_session')),
                SizedBox(height: 8.h),
                _chipWrap([
                  AppFilterChip(
                    label: l10n.translate('admin_all'),
                    selected: _sessionId == null,
                    onTap: () => setState(() => _sessionId = null),
                  ),
                  for (final item in widget.sessions)
                    AppFilterChip(
                      label: item.title,
                      selected: _sessionId == item.id,
                      onTap: () => setState(() => _sessionId = item.id),
                    ),
                ]),
                SizedBox(height: 18.h),
              ],
              _sectionLabel(l10n.translate('status')),
              SizedBox(height: 8.h),
              _chipWrap([
                AppFilterChip(
                  label: l10n.translate('admin_all'),
                  selected: (_status ?? '').isEmpty,
                  onTap: () => setState(() => _status = null),
                ),
                AppFilterChip(
                  label: l10n.translate('published'),
                  selected: _status == 'published',
                  onTap: () => setState(() => _status = 'published'),
                ),
                AppFilterChip(
                  label: l10n.translate('draft'),
                  selected: _status == 'draft',
                  onTap: () => setState(() => _status = 'draft'),
                ),
              ]),
              SizedBox(height: 18.h),
              _sectionLabel(l10n.translate('dates')),
              SizedBox(height: 8.h),
              Row(
                children: [
                  Expanded(
                    child: _dateField(
                      label: l10n.translate('from_date'),
                      value: _fromDate,
                      onTap: () => _pickDate(true),
                      onClear: () => setState(() => _fromDate = null),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: _dateField(
                      label: l10n.translate('to_date'),
                      value: _toDate,
                      onTap: () => _pickDate(false),
                      onClear: () => setState(() => _toDate = null),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 22.h),
              if (_hasFilters || widget.initial.isActive) ...[
                CustomButton(
                  text: l10n.translate('admin_clear_filters'),
                  isOutlined: true,
                  height: 48.h,
                  onPressed: () =>
                      Navigator.of(context).pop(const TeacherDiaryFilter()),
                ),
                SizedBox(height: 10.h),
              ],
              CustomButton(
                text: l10n.translate('admin_apply_filters'),
                height: 48.h,
                onPressed: _apply,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12.sp,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        color: AppColors.mutedOf(context),
      ),
    );
  }

  Widget _chipWrap(List<Widget> children) {
    return Wrap(spacing: 8.w, runSpacing: 8.h, children: children);
  }

  Widget _dateField({
    required String label,
    required DateTime? value,
    required VoidCallback onTap,
    required VoidCallback onClear,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.mutedOf(context),
          ),
        ),
        SizedBox(height: 6.h),
        Material(
          color: AppColors.surfaceOf(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
            side: BorderSide(color: AppColors.borderOf(context)),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 16.sp,
                    color: AppColors.mutedOf(context),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      value == null
                          ? l10n.translate('select_date')
                          : DateFormat('dd MMM yyyy').format(value),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                        color: value == null
                            ? AppColors.mutedOf(context)
                            : AppColors.inkOf(context),
                      ),
                    ),
                  ),
                  if (value != null)
                    GestureDetector(
                      onTap: onClear,
                      child: Icon(
                        Icons.close_rounded,
                        size: 16.sp,
                        color: AppColors.mutedOf(context),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
