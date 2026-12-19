import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../features/students/provider/student_provider.dart';
import '../localization/app_localizations.dart';
import '../utils/app_colors.dart';
import 'student_selection_bottom_sheet.dart';

/// Persistent selected-child control for parent screens.
class ChildChip extends StatelessWidget {
  const ChildChip({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Consumer<StudentProvider>(
      builder: (context, provider, _) {
        final student = provider.selectedStudent;
        final name = student?.user?.name ?? l10n.translate('select_student');
        final meta = student == null
            ? l10n.translate('choose_child_data')
            : '${student.classInfo.name} · ${l10n.translate('roll')} ${student.rollNo}';

        return Material(
          color: AppColors.surfaceOf(context),
          borderRadius: BorderRadius.circular(12.r),
          child: InkWell(
            onTap: provider.hasMultipleStudents
                ? () {
                    StudentSelectionBottomSheet.show(
                      context,
                      students: provider.students,
                      onStudentSelected: provider.selectStudent,
                    );
                  }
                : null,
            borderRadius: BorderRadius.circular(12.r),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.borderDark
                      : AppColors.border,
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18.r,
                    backgroundColor: AppColors.lightSage,
                    child: Icon(
                      Icons.person_outline,
                      color: AppColors.primary,
                      size: 20.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.inkOf(context),
                          ),
                        ),
                        Text(
                          meta,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: AppColors.mutedOf(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (provider.hasMultipleStudents)
                    Text(
                      l10n.translate('switch_child'),
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
