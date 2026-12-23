import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/providers/auth_provider.dart';
import '../../../shared/localization/app_localizations.dart';
import '../../../shared/localization/ui_message_localizer.dart';
import '../../../shared/utils/app_colors.dart';
import '../../../shared/widgets/animated_dialog.dart';
import '../../../shared/widgets/app_refreshable.dart';
import '../../../shared/widgets/app_list_row.dart'
    show AppGroupedCard, AppListRow;
import '../../../shared/widgets/custom_appbar.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/dashboard_widgets.dart' show AppSectionHeader;
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../../auth/data/services/plan_feature_service.dart';
import '../../teacher_attendance/provider/teacher_attendance_provider.dart';
import '../../teacher_attendance/ui/widgets/class_selection_bottom_sheet.dart';
import '../models/progress_models.dart';
import '../provider/teacher_progress_provider.dart';
import '../utils/progress_format.dart';
import 'widgets/progress_widgets.dart';

/// Teacher rating sheet for one class.
class TeacherProgressScreen extends StatefulWidget {
  final int? classId;
  final String? className;

  const TeacherProgressScreen({super.key, this.classId, this.className});

  @override
  State<TeacherProgressScreen> createState() => _TeacherProgressScreenState();
}

class _TeacherProgressScreenState extends State<TeacherProgressScreen> {
  bool _waitingForInitialLoad = true;
  int? _classId;
  String? _className;

  @override
  void initState() {
    super.initState();
    _classId = widget.classId;
    _className = widget.className;
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    if (_classId == null) {
      await _pickClass();
    } else {
      await _load();
    }
    if (mounted) setState(() => _waitingForInitialLoad = false);
  }

  Future<void> _pickClass({bool confirmChange = false}) async {
    if (confirmChange && !await _confirmDiscard()) return;
    if (!mounted) return;
    final attendance = context.read<TeacherAttendanceProvider>();
    if (attendance.classes.isEmpty) {
      await attendance.fetchInitialData();
    }
    if (!mounted) return;
    if (attendance.classes.isEmpty) return;
    if (attendance.classes.length == 1) {
      setState(() {
        _classId = attendance.classes.first.id;
        _className = attendance.classes.first.name;
      });
      await _load();
      return;
    }
    await ClassSelectionBottomSheet.show(
      context,
      onConfirmed: (selectedClass, _) {
        setState(() {
          _classId = selectedClass.id;
          _className = selectedClass.name;
        });
        _load();
      },
    );
  }

  Future<void> _load({DateTime? date}) async {
    final classId = _classId;
    if (classId == null) return;
    await context.read<TeacherProgressProvider>().load(
      classId: classId,
      date: date,
    );
  }

  Future<bool> _confirmDiscard() async {
    final provider = context.read<TeacherProgressProvider>();
    if (!provider.hasUnsavedChanges) return true;
    final l10n = AppLocalizations.of(context)!;
    final result = await AnimatedDialog.show<bool>(
      context: context,
      title: l10n.translate('progress_unsaved_title'),
      message: l10n.translate('progress_unsaved_message'),
      confirmText: l10n.translate('admin_discard'),
      cancelText: l10n.translate('cancel'),
      isDestructive: true,
      icon: Icons.warning_amber_rounded,
    );
    if (result == true) provider.clearDrafts();
    return result == true;
  }

  Future<void> _changeDate() async {
    if (!await _confirmDiscard() || !mounted) return;
    final provider = context.read<TeacherProgressProvider>();
    final picked = await pickProgressDate(context, initial: provider.date);
    if (picked == null || !mounted) return;
    await _load(date: picked);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.read<TeacherProgressProvider>();
    final saved = await provider.save();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            saved
                ? l10n.translate('progress_saved')
                : localizeUiMessage(
                    context,
                    provider.saveError ??
                        l10n.translate('progress_save_failed'),
                  ),
          ),
          backgroundColor: saved ? AppColors.success : AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _openStudent(TeacherProgressRow row) async {
    final provider = context.read<TeacherProgressProvider>();
    final draft = provider.draftFor(row);
    final result = await showModalBottomSheet<TeacherProgressDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surfaceOf(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => _StudentRatingSheet(
        row: row,
        criteria: provider.sheet?.criteria ?? const [],
        initial: draft,
      ),
    );
    if (result == null || !mounted) return;
    provider.updateDraft(row.student.id, result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<TeacherProgressProvider>();

    return PopScope(
      canPop: !provider.hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard() && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Column(
          children: [
            CustomAppBar(
              title: l10n.translate('student_progress'),
              subtitle: _className,
              onBackPressed: () async {
                if (await _confirmDiscard() && context.mounted) {
                  Navigator.of(context).pop();
                }
              },
              actions: [
                AppBarCircleButton(
                  key: const ValueKey('teacher_progress_class_button'),
                  icon: Icons.class_outlined,
                  tooltip: l10n.translate('choose_class'),
                  onTap: () => _pickClass(confirmChange: true),
                ),
                AppBarCircleButton(
                  key: const ValueKey('teacher_progress_date_button'),
                  icon: Icons.calendar_today_outlined,
                  tooltip: l10n.translate('progress_pick_date'),
                  onTap: _changeDate,
                ),
              ],
            ),
            Expanded(child: _body(l10n, auth, provider)),
          ],
        ),
      ),
    );
  }

  Widget _body(
    AppLocalizations l10n,
    AuthProvider auth,
    TeacherProgressProvider provider,
  ) {
    if (!auth.isPlanFeatureAvailable(PlanFeature.studentProgress) &&
        auth.planFeatureMessage(PlanFeature.studentProgress) != null) {
      return EmptyState(
        icon: Icons.lock_outline,
        message:
            auth.planFeatureMessage(PlanFeature.studentProgress) ??
            l10n.translate('progress_feature_unavailable'),
      );
    }

    final loading = _waitingForInitialLoad || provider.isLoading;
    if (loading && provider.sheet == null) {
      return LoadingShimmer.alignedList(itemCount: 5, itemHeight: 72);
    }
    if (_classId == null && !loading) {
      return EmptyState(
        icon: Icons.class_outlined,
        message: l10n.translate('choose_class'),
        onAction: _pickClass,
        actionLabel: l10n.translate('choose_class'),
      );
    }
    if (provider.error != null && provider.sheet == null) {
      return AppRefreshable(
        onRefresh: _load,
        child: ErrorState(
          message: provider.error!,
          onRetry: _load,
          icon: Icons.wifi_off_rounded,
        ),
      );
    }

    final students = provider.sheet?.students ?? const <TeacherProgressRow>[];
    if (students.isEmpty) {
      return AppRefreshable(
        onRefresh: _load,
        child: EmptyState(
          icon: Icons.groups_outlined,
          message: l10n.translate('admin_no_students_in_class'),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: AppRefreshable(
            onRefresh: () async {
              if (!await _confirmDiscard() || !mounted) return;
              await _load();
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
              children: [
                if (provider.sheet != null && provider.isLoading)
                  Padding(
                    padding: EdgeInsets.only(bottom: 8.h),
                    child: LinearProgressIndicator(
                      minHeight: 2.h,
                      color: AppColors.primary,
                      backgroundColor: AppColors.borderOf(context),
                    ),
                  ),
                if (provider.error != null && provider.sheet != null)
                  Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: Text(
                      localizeUiMessage(context, provider.error),
                      style: TextStyle(fontSize: 12.sp, color: AppColors.error),
                    ),
                  ),
                if (students.every((row) => !provider.isRated(row))) ...[
                  ProgressEmptyCard(
                    subtitle: l10n.translate('teacher_progress_hint'),
                  ),
                  SizedBox(height: 16.h),
                ],
                AppSectionHeader(
                  title: l10n.translate('progress_top_students'),
                ),
                SizedBox(height: 12.h),
                ProgressToppersList(
                  toppers: provider.toppers?.toppers ?? const [],
                ),
                SizedBox(height: 16.h),
                AppSectionHeader(
                  title: l10n.translate('progress_rate_students'),
                  trailing: '${students.length}',
                ),
                SizedBox(height: 12.h),
                AppGroupedCard(
                  children: [
                    for (final row in students)
                      AppListRow(
                        icon: Icons.person_outline,
                        title: row.student.name,
                        subtitle:
                            '${l10n.translate('roll')} ${row.student.rollNo ?? '--'} · ${provider.isRated(row) ? l10n.translate('progress_score') : l10n.translate('progress_not_rated')}',
                        trailing: Text(
                          provider.isRated(row)
                              ? progressPercentLabel(
                                  l10n,
                                  provider.scoreFor(row),
                                )
                              : l10n.translate('progress_not_rated'),
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: provider.isRated(row)
                                ? AppColors.inkOf(context)
                                : AppColors.mutedOf(context),
                          ),
                        ),
                        onTap: () => _openStudent(row),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
            child: Opacity(
              opacity: provider.hasUnsavedChanges || provider.isSaving
                  ? 1
                  : 0.45,
              child: CustomButton(
                key: const ValueKey('teacher_progress_save_button'),
                text: l10n.translate('save'),
                isLoading: provider.isSaving,
                onPressed: provider.hasUnsavedChanges && !provider.isSaving
                    ? _save
                    : () {},
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StudentRatingSheet extends StatefulWidget {
  final TeacherProgressRow row;
  final List<ProgressCriterion> criteria;
  final TeacherProgressDraft initial;

  const _StudentRatingSheet({
    required this.row,
    required this.criteria,
    required this.initial,
  });

  @override
  State<_StudentRatingSheet> createState() => _StudentRatingSheetState();
}

class _StudentRatingSheetState extends State<_StudentRatingSheet> {
  late Map<String, num> _scores;
  late final TextEditingController _note;
  String? _noteError;

  @override
  void initState() {
    super.initState();
    _scores = Map<String, num>.from(widget.initial.scores);
    _note = TextEditingController(text: widget.initial.note);
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _setScore(String key, num value) {
    setState(() {
      if (value < 0) {
        _scores.remove(key);
      } else {
        _scores[key] = value.clamp(0, 10);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h + bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors.borderOf(context),
                  borderRadius: BorderRadius.circular(100.r),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              widget.row.student.name,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.inkOf(context),
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              '${l10n.translate('roll')} ${widget.row.student.rollNo ?? '--'}',
              style: TextStyle(
                fontSize: 13.sp,
                color: AppColors.mutedOf(context),
              ),
            ),
            SizedBox(height: 16.h),
            for (final criterion in widget.criteria) ...[
              _CriterionStepper(
                label: progressCriterionLabel(l10n, criterion),
                value: _scores[criterion.key],
                onChanged: (value) => _setScore(criterion.key, value),
              ),
              SizedBox(height: 10.h),
            ],
            TextField(
              controller: _note,
              maxLength: 500,
              maxLines: 3,
              inputFormatters: [LengthLimitingTextInputFormatter(500)],
              decoration: InputDecoration(
                labelText: l10n.translate('progress_note'),
                hintText: l10n.translate('progress_note_hint'),
                errorText: _noteError,
              ),
            ),
            SizedBox(height: 8.h),
            CustomButton(
              text: l10n.translate('progress_clear_rating'),
              isOutlined: true,
              onPressed: () {
                Navigator.of(
                  context,
                ).pop(const TeacherProgressDraft(cleared: true));
              },
            ),
            SizedBox(height: 8.h),
            CustomButton(
              text: l10n.translate('save'),
              onPressed: () {
                if (_note.text.trim().length > 500) {
                  setState(() {
                    _noteError = l10n.translate('admin_note_too_long');
                  });
                  return;
                }
                Navigator.of(context).pop(
                  TeacherProgressDraft(
                    scores: Map<String, num>.from(_scores),
                    note: _note.text.trim(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CriterionStepper extends StatelessWidget {
  final String label;
  final num? value;
  final ValueChanged<num> onChanged;

  const _CriterionStepper({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final current = value ?? 0;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.inkOf(context),
            ),
          ),
        ),
        IconButton(
          onPressed: value == null
              ? null
              : () => onChanged(current <= 0 ? -1 : current - 1),
          icon: const Icon(Icons.remove_circle_outline),
        ),
        SizedBox(
          width: 36.w,
          child: Text(
            value == null ? '--' : current.round().toString(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.inkOf(context),
            ),
          ),
        ),
        IconButton(
          onPressed: () => onChanged(value == null ? 0 : current + 1),
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}
