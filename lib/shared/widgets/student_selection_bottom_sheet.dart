import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../features/auth/data/models/parent_models.dart';
import '../../../features/students/provider/student_provider.dart';
import '../../app/theme/app_radius.dart';
import '../localization/app_localizations.dart';
import '../utils/app_colors.dart';
import 'dashboard_widgets.dart';
import '../../features/admin/presentation/widgets/admin_list_ui.dart';

/// Modal sheet for choosing which child a parent is viewing.
class StudentSelectionBottomSheet extends StatelessWidget {
  final List<StudentInfo> students;
  final Function(StudentInfo) onStudentSelected;

  const StudentSelectionBottomSheet({
    super.key,
    required this.students,
    required this.onStudentSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedId = context
        .watch<StudentProvider>()
        .selectedStudent
        ?.studentId;
    final maxHeight = MediaQuery.of(context).size.height * 0.7;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: EdgeInsets.only(top: 12.h),
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: AppColors.borderOf(context),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
            child: Column(
              children: [
                Text(
                  l10n.translate('select_student'),
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkOf(context),
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  l10n.translate('choose_child_data'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.mutedOf(context),
                  ),
                ),
              ],
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
              itemCount: students.length,
              separatorBuilder: (_, __) => SizedBox(height: 8.h),
              itemBuilder: (context, index) {
                final student = students[index];
                final selected = student.studentId == selectedId;
                final name = student.user?.name.trim();
                final displayName = (name != null && name.isNotEmpty)
                    ? name
                    : student.studentId;
                final initial = displayName.isNotEmpty
                    ? displayName[0].toUpperCase()
                    : '?';

                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      onStudentSelected(student);
                      Navigator.of(context).pop();
                    },
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    child: Ink(
                      decoration: dashboardCardDecoration(context).copyWith(
                        color: selected
                            ? (isDark
                                  ? AppColors.borderDark
                                  : AppColors.lightSage)
                            : AppColors.surfaceOf(context),
                        border: Border.all(
                          color: selected
                              ? AppColors.primary
                              : AppColors.borderOf(context),
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(14.w),
                        child: Row(
                          children: [
                            Container(
                              width: 44.w,
                              height: 44.w,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.borderDark
                                    : AppColors.secondaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                initial,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? AppColors.warmWhite
                                      : AppColors.onSecondaryContainer,
                                ),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.inkOf(context),
                                    ),
                                  ),
                                  Text(
                                    '${student.classInfo.name} · ${l10n.translate('roll')} ${student.rollNo}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: AppColors.mutedOf(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              selected
                                  ? Icons.check_circle
                                  : Icons.chevron_right_rounded,
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.mutedOf(context),
                              size: 22.sp,
                            ),
                          ],
                        ),
                      ),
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

  static Future<void> show(
    BuildContext context, {
    required List<StudentInfo> students,
    required Function(StudentInfo) onStudentSelected,
  }) {
    return guardAdminBottomSheet(
      () => showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (context) => StudentSelectionBottomSheet(
          students: students,
          onStudentSelected: onStudentSelected,
        ),
      ),
    );
  }
}
