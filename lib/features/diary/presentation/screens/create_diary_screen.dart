import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/localization/ui_message_localizer.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../../teacher_attendance/data/models/teacher_attendance_models.dart';
import '../../data/models/teacher_diary_model.dart';
import '../../provider/teacher_diary_provider.dart';

class CreateDiaryScreen extends StatefulWidget {
  final TeacherDiary? diary;
  final int? diaryId;
  const CreateDiaryScreen({super.key, this.diary, this.diaryId});

  @override
  State<CreateDiaryScreen> createState() => _CreateDiaryScreenState();
}

class _CreateDiaryScreenState extends State<CreateDiaryScreen> {
  final _formKey = GlobalKey<FormState>();

  // Selections
  TeacherClass? _selectedClass;
  TeacherAcademicSession? _selectedSession;
  DiarySubject? _selectedSubject;
  String _status = 'published'; // Default

  // Date Controllers
  final TextEditingController _diaryDateController = TextEditingController();
  final TextEditingController _submissionDateController =
      TextEditingController();

  // Text Controllers
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  DateTime? _selectedDiaryDate;
  DateTime? _selectedSubmissionDate;

  TeacherDiary? _diary;
  bool _isEditing = false;
  bool _loadingDiary = false;

  @override
  void initState() {
    super.initState();
    _diary = widget.diary;
    _isEditing = _diary != null || widget.diaryId != null;

    if (_diary != null) {
      _populateFields();
    } else if (widget.diaryId == null) {
      _setDefaultDates();
    } else {
      _loadingDiary = true;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final provider = context.read<TeacherDiaryProvider>();
      if (provider.classes.isEmpty || provider.sessions.isEmpty) {
        await provider.fetchMetadata();
      }
      if (!mounted) return;

      if (_diary == null && widget.diaryId != null) {
        final loaded = await provider.getDiary(widget.diaryId!);
        if (!mounted) return;
        setState(() {
          _diary = loaded;
          _loadingDiary = false;
          if (loaded != null) {
            _isEditing = true;
            _populateFields();
          } else {
            _isEditing = false;
            _setDefaultDates();
          }
        });
      }
      if (!mounted) return;
      if (!_isEditing) {
        _autoSelectSession();
      } else {
        _matchSelections();
      }
    });
  }

  void _setDefaultDates() {
    _selectedDiaryDate = DateTime.now();
    _diaryDateController.text = DateFormat(
      'yyyy-MM-dd',
    ).format(_selectedDiaryDate!);
    _selectedSubmissionDate = DateTime.now();
    _submissionDateController.text = DateFormat(
      'yyyy-MM-dd',
    ).format(_selectedSubmissionDate!);
  }

  void _populateFields() {
    final diary = _diary;
    if (diary == null) return;
    _titleController.text = diary.title;
    _descriptionController.text = diary.description ?? '';
    _status = diary.status;

    if (diary.diaryDate != null) {
      try {
        _selectedDiaryDate = DateTime.parse(diary.diaryDate!);
        _diaryDateController.text = DateFormat(
          'yyyy-MM-dd',
        ).format(_selectedDiaryDate!);
      } catch (_) {}
    }
    _selectedDiaryDate ??= DateTime.now();
    if (_diaryDateController.text.isEmpty) {
      _diaryDateController.text = DateFormat(
        'yyyy-MM-dd',
      ).format(_selectedDiaryDate!);
    }

    if (diary.submissionDate != null) {
      try {
        _selectedSubmissionDate = DateTime.parse(diary.submissionDate!);
        _submissionDateController.text = DateFormat(
          'yyyy-MM-dd',
        ).format(_selectedSubmissionDate!);
      } catch (_) {}
    }
    _selectedSubmissionDate ??= DateTime.now();
    if (_submissionDateController.text.isEmpty) {
      _submissionDateController.text = DateFormat(
        'yyyy-MM-dd',
      ).format(_selectedSubmissionDate!);
    }
  }

  void _matchSelections() {
    if (!mounted || _diary == null) return;
    final provider = context.read<TeacherDiaryProvider>();
    final diary = _diary!;

    setState(() {
      if (diary.classId != null && provider.classes.isNotEmpty) {
        try {
          _selectedClass = provider.classes.firstWhere(
            (c) => c.id == diary.classId,
          );
        } catch (_) {}
      }

      if (diary.academicSessionId != null && provider.sessions.isNotEmpty) {
        try {
          _selectedSession = provider.sessions.firstWhere(
            (s) => s.id == diary.academicSessionId,
          );
        } catch (_) {}
      }

      if (diary.subjectId != null) {
        final subjects = provider.subjectsForClass(
          diary.classId ?? _selectedClass?.id,
        );
        try {
          _selectedSubject = subjects.firstWhere(
            (s) => s.id == diary.subjectId,
          );
        } catch (_) {
          try {
            _selectedSubject = provider.subjects.firstWhere(
              (s) => s.id == diary.subjectId,
            );
          } catch (_) {}
        }
      }
    });
  }

  void _autoSelectSession() {
    if (!mounted) return;
    final provider = context.read<TeacherDiaryProvider>();
    if (provider.currentSession != null) {
      setState(() => _selectedSession = provider.currentSession);
      return;
    }
    if (provider.sessions.isNotEmpty) {
      try {
        setState(() {
          _selectedSession = provider.sessions.firstWhere(
            (s) => s.isCurrent == '1',
          );
        });
      } catch (_) {
        if (provider.sessions.isNotEmpty) {
          setState(() {
            _selectedSession = provider.sessions.first;
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _diaryDateController.dispose();
    _submissionDateController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isDiaryDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isDiaryDate
          ? (_selectedDiaryDate ?? DateTime.now())
          : (_selectedSubmissionDate ?? DateTime.now()),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(
              context,
            ).colorScheme.copyWith(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        if (isDiaryDate) {
          _selectedDiaryDate = picked;
          _diaryDateController.text = DateFormat('yyyy-MM-dd').format(picked);
        } else {
          _selectedSubmissionDate = picked;
          _submissionDateController.text = DateFormat(
            'yyyy-MM-dd',
          ).format(picked);
        }
      });
    }
  }

  Future<void> _submitDiary() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedClass == null ||
          _selectedSession == null ||
          _selectedSubject == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(
                context,
              )!.translate('please_select_class_session_subject'),
            ),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.r),
            ),
          ),
        );
        return;
      }

      final diaryData = {
        "class_id": _selectedClass!.id,
        "academic_session_id": _selectedSession!.id,
        "subject_id": _selectedSubject!.id,
        "diary_date": _diaryDateController.text,
        "submission_date": _submissionDateController.text,
        "title": _titleController.text,
        "description": _descriptionController.text,
        "status": _status,
      };

      try {
        if (_isEditing && _diary != null) {
          await context.read<TeacherDiaryProvider>().updateDiary(
            _diary!.id,
            diaryData,
          );
        } else {
          await context.read<TeacherDiaryProvider>().createDiary(diaryData);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _isEditing
                    ? AppLocalizations.of(
                        context,
                      )!.translate('diary_updated_successfully')
                    : AppLocalizations.of(
                        context,
                      )!.translate('diary_created_successfully'),
              ),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
          );
          context.pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(localizeUiMessage(context, e.toString())),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_loadingDiary || (_isEditing && _diary == null)) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Column(
          children: [
            CustomAppBar(
              title: l10n.translate('edit_diary'),
              showBackButton: true,
            ),
            Expanded(
              child: LoadingShimmer.alignedList(itemCount: 6, itemHeight: 56),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      body: Column(
        children: [
          CustomAppBar(
            title: _isEditing
                ? l10n.translate('edit_diary')
                : l10n.translate('create_diary'),
            showBackButton: true,
          ),
          Expanded(
            child: Consumer<TeacherDiaryProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading && provider.classes.isEmpty) {
                  return LoadingShimmer.alignedList(
                    itemCount: 6,
                    itemHeight: 56,
                  );
                }

                final availableSubjects = provider.subjectsForClass(
                  _selectedClass?.id,
                );

                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    16.w,
                    16.w,
                    16.w,
                    24.h + MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFormHeader(),
                        if (provider.errorMessage != null) ...[
                          SizedBox(height: 16.h),
                          _buildErrorMessage(provider.errorMessage!),
                        ],
                        SizedBox(height: 24.h),
                        _buildFormCard(
                          title: l10n.translate('basic_information'),
                          icon: Icons.info_outline_rounded,
                          children: [
                            _buildDropdown<TeacherClass>(
                              label: l10n.translate('select_class'),
                              value: _selectedClass,
                              items: provider.classes,
                              hint: l10n.translate('choose_class'),
                              icon: Icons.class_outlined,
                              onChanged: (val) {
                                final subjects = provider.subjectsForClass(
                                  val?.id,
                                );
                                setState(() {
                                  _selectedClass = val;
                                  if (_selectedSubject != null &&
                                      !subjects.any(
                                        (s) => s.id == _selectedSubject!.id,
                                      )) {
                                    _selectedSubject = null;
                                  }
                                });
                              },
                              itemLabel: (item) => item.name,
                            ),
                            SizedBox(height: 16.h),
                            _buildDropdown<DiarySubject>(
                              label: l10n.translate('subject'),
                              value:
                                  availableSubjects.any(
                                    (s) => s.id == _selectedSubject?.id,
                                  )
                                  ? _selectedSubject
                                  : null,
                              items: availableSubjects,
                              hint: availableSubjects.isEmpty
                                  ? l10n.translate('no_subjects_available')
                                  : l10n.translate('choose_subject'),
                              icon: Icons.book_outlined,
                              onChanged:
                                  _selectedClass == null ||
                                      availableSubjects.isEmpty
                                  ? null
                                  : (val) =>
                                        setState(() => _selectedSubject = val),
                              itemLabel: (item) => item.name,
                            ),
                            if (availableSubjects.isEmpty &&
                                _selectedClass != null &&
                                !provider.isLoading) ...[
                              SizedBox(height: 8.h),
                              Text(
                                l10n.translate('no_subjects_assigned'),
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: AppColors.warning,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                            SizedBox(height: 16.h),
                            _buildDropdown<TeacherAcademicSession>(
                              label: l10n.translate('academic_session'),
                              value: _selectedSession,
                              items: provider.sessions,
                              hint: l10n.translate('choose_session'),
                              icon: Icons.school_outlined,
                              onChanged: (val) =>
                                  setState(() => _selectedSession = val),
                              itemLabel: (item) => item.title,
                            ),
                          ],
                        ),
                        SizedBox(height: 16.h),
                        _buildFormCard(
                          title: l10n.translate('dates'),
                          icon: Icons.calendar_today_outlined,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    label: l10n.translate('diary_date'),
                                    hint: l10n.translate('select_date'),
                                    controller: _diaryDateController,
                                    readOnly: true,
                                    onTap: () => _selectDate(context, true),
                                    suffixIcon: Icon(
                                      Icons.calendar_today,
                                      size: 20.sp,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: CustomTextField(
                                    label: l10n.translate('submission_date'),
                                    hint: l10n.translate('select_date'),
                                    controller: _submissionDateController,
                                    readOnly: true,
                                    onTap: () => _selectDate(context, false),
                                    suffixIcon: Icon(
                                      Icons.event,
                                      size: 20.sp,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 16.h),
                        _buildFormCard(
                          title: l10n.translate('content'),
                          icon: Icons.description_outlined,
                          children: [
                            CustomTextField(
                              label: l10n.translate('title'),
                              hint: l10n.translate('enter_topic_chapter'),
                              controller: _titleController,
                              prefixIcon: Icon(
                                Icons.title_rounded,
                                color: AppColors.primary,
                                size: 20.sp,
                              ),
                              validator: (v) => v?.isEmpty == true
                                  ? l10n.translate('title_required')
                                  : null,
                            ),
                            SizedBox(height: 16.h),
                            CustomTextField(
                              label: l10n.translate('description'),
                              hint: l10n.translate(
                                'enter_detailed_description',
                              ),
                              controller: _descriptionController,
                              maxLines: 5,
                              validator: (v) => v?.isEmpty == true
                                  ? l10n.translate('description_required')
                                  : null,
                            ),
                          ],
                        ),
                        SizedBox(height: 16.h),
                        _buildFormCard(
                          title: l10n.translate('status'),
                          icon: Icons.toggle_on_outlined,
                          children: [_buildStatusSelector()],
                        ),
                        SizedBox(height: 32.h),
                        _buildSubmitButton(provider),
                        SizedBox(height: 24.h),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormHeader() {
    final l10n = AppLocalizations.of(context)!;
    return Text(
      _isEditing
          ? l10n.translate('update_diary_info')
          : l10n.translate('create_new_diary'),
      style: TextStyle(fontSize: 14.sp, color: AppColors.mutedOf(context)),
    );
  }

  Widget _buildErrorMessage(String message) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.error.withOpacity(0.3), width: 1.2),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: AppColors.error,
            size: 20.sp,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              localizeUiMessage(context, message),
              style: TextStyle(
                fontSize: 13.sp,
                color: AppColors.error,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: dashboardCardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(icon, size: 18.sp, color: AppColors.primary),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color:
                        Theme.of(context).textTheme.titleLarge?.color ??
                        AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T? value,
    required List<T> items,
    required String hint,
    required IconData icon,
    Function(T?)? onChanged,
    required String Function(T) itemLabel,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16.sp, color: AppColors.primary),
            SizedBox(width: 6.w),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color:
                      Theme.of(context).textTheme.titleMedium?.color ??
                      AppColors.textPrimary,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16.r)),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              color: AppColors.surfaceOf(context),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: AppColors.borderOf(context)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<T>(
                value: value,
                hint: Text(
                  hint,
                  style: TextStyle(
                    color: AppColors.mutedOf(context),
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                isExpanded: true,
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.mutedOf(context),
                  size: 24.sp,
                ),
                items: items.map((T item) {
                  return DropdownMenuItem<T>(
                    value: item,
                    child: Text(
                      itemLabel(item),
                      style: TextStyle(
                        fontSize: 14.sp,
                        color:
                            Theme.of(context).textTheme.bodyLarge?.color ??
                            AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusSelector() {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(
          child: _statusChoice(
            selected: _status == 'published',
            label: l10n.translate('published'),
            color: AppColors.primary,
            onTap: () => setState(() => _status = 'published'),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _statusChoice(
            selected: _status == 'draft',
            label: l10n.translate('draft'),
            color: AppColors.mutedGreenGray,
            onTap: () => setState(() => _status = 'draft'),
          ),
        ),
      ],
    );
  }

  Widget _statusChoice({
    required bool selected,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.12)
              : AppColors.surfaceOf(context),
          border: Border.all(
            color: selected ? color : AppColors.borderOf(context),
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15.sp,
            fontWeight: FontWeight.w600,
            color: selected ? color : AppColors.mutedOf(context),
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton(TeacherDiaryProvider provider) {
    final l10n = AppLocalizations.of(context)!;
    return GradientButton(
      text: _isEditing
          ? l10n.translate('update_diary')
          : l10n.translate('publish_diary'),
      onPressed: provider.isLoading ? null : _submitDiary,
      isLoading: provider.isLoading,
    );
  }
}
