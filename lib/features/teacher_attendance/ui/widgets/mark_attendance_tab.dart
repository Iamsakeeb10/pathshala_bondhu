import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/localization/ui_message_localizer.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/utils/image_url_helper.dart';
import '../../../../shared/widgets/app_dialog_shell.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../data/models/teacher_attendance_models.dart';
import '../../provider/teacher_attendance_provider.dart';

/// Mark class attendance with large Present/Absent actions.
class MarkAttendanceTab extends StatelessWidget {
  final VoidCallback? onSubmitted;
  final int classId;
  final int sessionId;

  const MarkAttendanceTab({
    super.key,
    this.onSubmitted,
    required this.classId,
    required this.sessionId,
  });

  Future<void> _reload(TeacherAttendanceProvider provider) {
    return provider.initializeAttendanceScreen(classId, sessionId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Consumer<TeacherAttendanceProvider>(
      builder: (context, provider, child) {
        final loading = provider.isLoadingSheet || !provider.isSheetInitialized;
        final hasStudents = provider.students.isNotEmpty;

        if (loading && !hasStudents) {
          return LoadingShimmer.alignedList(itemCount: 5, itemHeight: 148);
        }

        if (provider.sheetErrorMessage != null && !hasStudents) {
          return AppRefreshable(
            onRefresh: () => _reload(provider),
            child: ErrorState(
              message: provider.sheetErrorMessage!,
              onRetry: () => _reload(provider),
              icon: Icons.wifi_off_rounded,
            ),
          );
        }

        if (provider.isAlreadySubmitted) {
          return AppRefreshable(
            onRefresh: () => _reload(provider),
            child: EmptyState(
              icon: Icons.check_circle_outline_rounded,
              message: l10n.translate('attendance_already_submitted'),
              subMessage: l10n.translate('attendance_already_submitted_body'),
            ),
          );
        }

        if (!hasStudents) {
          return AppRefreshable(
            onRefresh: () => _reload(provider),
            child: EmptyState(
              icon: Icons.groups_outlined,
              message: l10n.translate('no_students_for_class'),
            ),
          );
        }

        return Column(
          children: [
            if (loading)
              LinearProgressIndicator(
                minHeight: 2.h,
                color: AppColors.primary,
                backgroundColor: AppColors.borderOf(context),
              ),
            if (provider.sheetErrorMessage != null)
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                child: Text(
                  localizeUiMessage(context, provider.sheetErrorMessage),
                  style: TextStyle(fontSize: 13.sp, color: AppColors.error),
                ),
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 4.h),
              child: _summary(context, l10n, provider),
            ),
            Expanded(
              child: AppRefreshable(
                onRefresh: () => _reload(provider),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
                  itemCount: provider.students.length,
                  separatorBuilder: (c, i) => SizedBox(height: 10.h),
                  itemBuilder: (context, index) {
                    final student = provider.students[index];
                    final status =
                        (provider.attendanceMap[student.id] ?? 'present')
                            .toLowerCase();
                    final isPresent = status == 'present';
                    final initial = student.user.name.isNotEmpty
                        ? student.user.name.substring(0, 1).toUpperCase()
                        : '?';

                    return Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: dashboardCardDecoration(context),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 20.r,
                                backgroundColor:
                                    Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? AppColors.borderDark
                                    : AppColors.secondaryContainer,
                                child:
                                    ImageUrlHelper.resolveAvatarUrl(
                                      student.user.avatar,
                                    ).isNotEmpty
                                    ? ClipOval(
                                        child: CachedNetworkImage(
                                          imageUrl:
                                              ImageUrlHelper.resolveAvatarUrl(
                                                student.user.avatar,
                                              ),
                                          width: 40.w,
                                          height: 40.w,
                                          fit: BoxFit.cover,
                                          errorWidget: (context, url, error) =>
                                              Text(
                                                initial,
                                                style: TextStyle(
                                                  color: AppColors.primary,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16.sp,
                                                ),
                                              ),
                                        ),
                                      )
                                    : Text(
                                        initial,
                                        style: TextStyle(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16.sp,
                                        ),
                                      ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      student.user.name,
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.inkOf(context),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      '${l10n.translate('roll')}: ${student.rollNo}',
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        color: AppColors.mutedOf(context),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Flexible(
                                child: AppStatusChip(
                                  label: _attendanceStatusLabel(l10n, status),
                                  positive: isPresent,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          Row(
                            children: [
                              Expanded(
                                child: _StatusButton(
                                  label: l10n.translate('present'),
                                  selected: status == 'present',
                                  color: AppColors.primary,
                                  onTap: () => provider.markStudent(
                                    student.id,
                                    'present',
                                  ),
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: _StatusButton(
                                  label: l10n.translate('absent'),
                                  selected: status == 'absent',
                                  color: AppColors.error,
                                  onTap: () => provider.markStudent(
                                    student.id,
                                    'absent',
                                  ),
                                ),
                              ),
                              if (!isPresent) ...[
                                SizedBox(width: 4.w),
                                IconButton(
                                  onPressed: () => _showRemarksDialog(
                                    context,
                                    provider,
                                    student,
                                  ),
                                  tooltip: l10n.translate('remarks'),
                                  icon: Icon(
                                    provider.getRemarks(student.id) != null
                                        ? Icons.note_rounded
                                        : Icons.note_outlined,
                                    color: AppColors.mutedOf(context),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          SizedBox(height: 8.h),
                          Row(
                            children: [
                              Expanded(
                                child: _StatusButton(
                                  label: l10n.translate('late'),
                                  selected: status == 'late',
                                  color: AppColors.warning,
                                  onTap: () =>
                                      provider.markStudent(student.id, 'late'),
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: _StatusButton(
                                  label: l10n.translate('leave'),
                                  selected: status == 'leave',
                                  color: AppColors.primary,
                                  onTap: () =>
                                      provider.markStudent(student.id, 'leave'),
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: _StatusButton(
                                  label: l10n.translate('excused'),
                                  selected: status == 'excused',
                                  color: AppColors.mutedOf(context),
                                  onTap: () => provider.markStudent(
                                    student.id,
                                    'excused',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(
                16.w,
                12.h,
                16.w,
                MediaQuery.of(context).padding.bottom + 16.h,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceOf(context),
                border: Border(
                  top: BorderSide(color: AppColors.borderOf(context)),
                ),
              ),
              child: CustomButton(
                text: l10n.translate('submit_attendance'),
                isLoading: provider.isSubmitting,
                onPressed: () async {
                  final date = DateFormat('yyyy-MM-dd').format(DateTime.now());
                  final success = await provider.submitAttendance(date);
                  if (success && context.mounted) {
                    await provider.fetchHistory(DateTime.now());
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.translate('attendance_submitted')),
                        backgroundColor: AppColors.success,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    onSubmitted?.call();
                  } else if (context.mounted &&
                      provider.sheetErrorMessage != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          localizeUiMessage(
                            context,
                            provider.sheetErrorMessage,
                          ),
                        ),
                        backgroundColor: AppColors.error,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _summary(
    BuildContext context,
    AppLocalizations l10n,
    TeacherAttendanceProvider provider,
  ) {
    int count(String status) => provider.students
        .where(
          (student) =>
              (provider.attendanceMap[student.id] ?? 'present').toLowerCase() ==
              status,
        )
        .length;
    final parts = [
      '${l10n.translate('present')}: ${count('present')}',
      '${l10n.translate('absent')}: ${count('absent')}',
      '${l10n.translate('late')}: ${count('late')}',
      '${l10n.translate('leave')}: ${count('leave')}',
    ];
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: dashboardCardDecoration(context),
      child: Row(
        children: [
          Expanded(
            child: Text(
              parts.join('  ·  '),
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.mutedOf(context),
              ),
            ),
          ),
          TextButton(
            onPressed: () => provider.markAll('present'),
            child: Text(l10n.translate('all_present')),
          ),
        ],
      ),
    );
  }
}

String _attendanceStatusLabel(AppLocalizations l10n, String status) {
  switch (status.toLowerCase()) {
    case 'present':
      return l10n.translate('present');
    case 'absent':
      return l10n.translate('absent');
    case 'late':
      return l10n.translate('late');
    case 'leave':
      return l10n.translate('leave');
    case 'excused':
      return l10n.translate('excused');
    default:
      return status;
  }
}

class _StatusButton extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _StatusButton({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48.h,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: selected ? color : Colors.transparent,
          foregroundColor: selected ? AppColors.onPrimary : color,
          side: BorderSide(color: color),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 13.sp),
        ),
      ),
    );
  }
}

void _showRemarksDialog(
  BuildContext context,
  TeacherAttendanceProvider provider,
  TeacherStudent student,
) {
  showDialog(
    context: context,
    builder: (context) => _RemarksDialog(provider: provider, student: student),
  );
}

class _RemarksDialog extends StatefulWidget {
  final TeacherAttendanceProvider provider;
  final TeacherStudent student;

  const _RemarksDialog({required this.provider, required this.student});

  @override
  State<_RemarksDialog> createState() => _RemarksDialogState();
}

class _RemarksDialogState extends State<_RemarksDialog> {
  late TextEditingController _remarksController;

  @override
  void initState() {
    super.initState();
    _remarksController = TextEditingController(
      text: widget.provider.getRemarks(widget.student.id) ?? '',
    );
  }

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
  }

  void _handleClear() {
    FocusScope.of(context).unfocus();
    widget.provider.setRemarks(widget.student.id, null);
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        Navigator.pop(context);
      }
    });
  }

  void _handleSave() {
    FocusScope.of(context).unfocus();
    widget.provider.setRemarks(widget.student.id, _remarksController.text);
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        Navigator.pop(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppDialogShell(
      padding: EdgeInsets.all(20.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialogTitle(
            l10n.translate('add_remarks'),
            textAlign: TextAlign.start,
          ),
          SizedBox(height: 4.h),
          AppDialogMessage(
            widget.student.user.name,
            textAlign: TextAlign.start,
          ),
          SizedBox(height: 16.h),
          Flexible(
            child: SingleChildScrollView(
              child: CustomTextField(
                label: l10n.translate('absence_reason'),
                hint: l10n.translate('absence_reason_hint'),
                controller: _remarksController,
                maxLines: 4,
              ),
            ),
          ),
          SizedBox(height: 20.h),
          AppDialogActions(
            confirmText: l10n.translate('save'),
            onConfirm: _handleSave,
            cancelText: l10n.translate('clear'),
            onCancel: _handleClear,
          ),
        ],
      ),
    );
  }
}
