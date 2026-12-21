import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/utils/image_url_helper.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../data/models/teacher_attendance_models.dart';
import '../../provider/teacher_attendance_provider.dart';

/// Mark class attendance with large Present/Absent actions.
class MarkAttendanceTab extends StatelessWidget {
  final VoidCallback? onSubmitted;

  const MarkAttendanceTab({super.key, this.onSubmitted});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Consumer<TeacherAttendanceProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return Padding(
            padding: EdgeInsets.all(16.w),
            child: LoadingShimmer.list(itemCount: 6),
          );
        }

        if (provider.errorMessage != null && provider.students.isEmpty) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.6,
              child: ErrorState(
                message: provider.errorMessage!,
                onRetry: () => provider.initializeAttendanceScreen(
                  provider.selectedClass?.id ?? 0,
                  provider.selectedSession?.id ?? 0,
                ),
              ),
            ),
          );
        }

        if (provider.isAlreadySubmitted) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.6,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(32.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        size: 56.sp,
                        color: AppColors.success,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        l10n.translate('attendance_already_submitted'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.inkOf(context),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        l10n.translate('attendance_already_submitted_body'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.mutedOf(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        if (provider.students.isEmpty) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.6,
              child: EmptyState(
                icon: Icons.groups_outlined,
                message: l10n.translate('no_students_for_class'),
              ),
            ),
          );
        }

        return Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: AppColors.surfaceOf(context),
                border: Border(
                  bottom: BorderSide(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.borderDark
                        : AppColors.border,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48.h,
                      child: OutlinedButton(
                        onPressed: () => provider.markAll('present'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                        ),
                        child: Text(
                          l10n.translate('all_present'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 14.sp),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: SizedBox(
                      height: 48.h,
                      child: OutlinedButton(
                        onPressed: () => provider.markAll('absent'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: AppColors.error),
                        ),
                        child: Text(
                          l10n.translate('all_absent'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 14.sp),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(16.w),
                itemCount: provider.students.length,
                separatorBuilder: (c, i) => SizedBox(height: 8.h),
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
                                onTap: () =>
                                    provider.markStudent(student.id, 'present'),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: _StatusButton(
                                label: l10n.translate('absent'),
                                selected: status == 'absent',
                                color: AppColors.error,
                                onTap: () =>
                                    provider.markStudent(student.id, 'absent'),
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
                                color: AppColors.mutedOf(context),
                                onTap: () =>
                                    provider.markStudent(student.id, 'late'),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: _StatusButton(
                                label: l10n.translate('leave'),
                                selected: status == 'leave',
                                color: AppColors.mutedOf(context),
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
                                onTap: () =>
                                    provider.markStudent(student.id, 'excused'),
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
                  top: BorderSide(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.borderDark
                        : AppColors.border,
                  ),
                ),
              ),
              child: GradientButton(
                text: l10n.translate('submit_attendance'),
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
                  } else if (context.mounted && provider.errorMessage != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(provider.errorMessage!),
                        backgroundColor: AppColors.error,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
                isLoading: provider.isSubmitting,
              ),
            ),
          ],
        );
      },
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
          foregroundColor: selected ? Colors.white : color,
          side: BorderSide(color: color),
        ),
        child: Text(label, style: TextStyle(fontSize: 15.sp)),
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
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.translate('add_remarks'),
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.inkOf(context),
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              widget.student.user.name,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.mutedOf(context),
              ),
            ),
            SizedBox(height: 16.h),
            CustomTextField(
              label: l10n.translate('absence_reason'),
              hint: l10n.translate('absence_reason_hint'),
              controller: _remarksController,
              maxLines: 4,
            ),
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _handleClear,
                  child: Text(l10n.translate('clear')),
                ),
                SizedBox(width: 8.w),
                GradientButton(
                  text: l10n.translate('save'),
                  onPressed: _handleSave,
                  width: 100.w,
                  height: 48.h,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
