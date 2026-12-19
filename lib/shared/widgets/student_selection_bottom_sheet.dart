import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../features/auth/data/models/parent_models.dart';
import '../localization/app_localizations.dart';
import '../utils/app_colors.dart';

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
              color: AppColors.grey300,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 8.h),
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
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.mutedOf(context),
                  ),
                ),
              ],
            ),
          ),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
            itemCount: students.length,
            separatorBuilder: (_, __) => SizedBox(height: 8.h),
            itemBuilder: (context, index) {
              final student = students[index];
              return Material(
                color: isDark ? AppColors.backgroundDark : AppColors.softGreenBg,
                borderRadius: BorderRadius.circular(12.r),
                child: InkWell(
                  onTap: () {
                    onStudentSelected(student);
                    Navigator.of(context).pop();
                  },
                  borderRadius: BorderRadius.circular(12.r),
                  child: Padding(
                    padding: EdgeInsets.all(14.w),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppColors.lightSage,
                          child: Icon(
                            Icons.person_outline,
                            color: AppColors.primary,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                student.user?.name ?? student.studentId,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.inkOf(context),
                                ),
                              ),
                              Text(
                                '${student.classInfo.name} · ${l10n.translate('roll')} ${student.rollNo}',
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: AppColors.mutedOf(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.mutedOf(context),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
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
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => StudentSelectionBottomSheet(
        students: students,
        onStudentSelected: onStudentSelected,
      ),
    );
  }
}
