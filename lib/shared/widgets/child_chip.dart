import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../app/theme/app_radius.dart';
import '../../features/students/provider/student_provider.dart';
import '../localization/app_localizations.dart';
import '../utils/app_colors.dart';
import 'dashboard_widgets.dart';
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
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final initial = (student?.user?.name.isNotEmpty ?? false)
            ? student!.user!.name[0].toUpperCase()
            : '?';

        return Material(
          color: Colors.transparent,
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
            borderRadius: BorderRadius.circular(AppRadius.xl),
            child: Ink(
              decoration: dashboardCardDecoration(context),
              child: Padding(
                padding: EdgeInsets.all(16.w),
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
                          color: isDark
                              ? AppColors.warmWhite
                              : AppColors.onSecondaryContainer,
                          fontWeight: FontWeight.w700,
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
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.inkOf(context),
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            meta,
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
                    if (provider.hasMultipleStudents) ...[
                      SizedBox(width: 8.w),
                      Container(
                        width: 32.w,
                        height: 32.w,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.borderDark
                              : AppColors.lightSage,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.unfold_more_rounded,
                          size: 18.sp,
                          color: AppColors.mutedOf(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
