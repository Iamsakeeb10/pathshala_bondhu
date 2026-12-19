import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../auth/data/models/parent_models.dart';
import '../provider/student_provider.dart';

/// Parent children tab: list, select, and open records.
class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<StudentProvider>();
      if (provider.students.isEmpty) {
        provider.fetchStudents();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('my_children'),
            showBackButton: false,
          ),
          Expanded(
            child: Consumer<StudentProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return Padding(
                    padding: EdgeInsets.all(16.w),
                    child: LoadingShimmer.list(itemCount: 3, itemHeight: 88),
                  );
                }
                if (provider.errorMessage != null) {
                  return ErrorState(
                    message: provider.errorMessage!,
                    onRetry: provider.fetchStudents,
                  );
                }
                if (provider.hasNoStudents) {
                  return EmptyState(
                    icon: Icons.child_care_outlined,
                    message: l10n.translate('no_students_found'),
                  );
                }
                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: provider.fetchStudents,
                  child: ListView.separated(
                    padding: EdgeInsets.all(16.w),
                    itemCount: provider.students.length,
                    separatorBuilder: (_, __) => SizedBox(height: 8.h),
                    itemBuilder: (context, index) {
                      return _childCard(provider.students[index], provider, l10n);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _childCard(
    StudentInfo student,
    StudentProvider provider,
    AppLocalizations l10n,
  ) {
    final selected = provider.selectedStudent?.studentId == student.studentId;
    return Material(
      color: selected ? AppColors.lightSage : AppColors.surfaceOf(context),
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: () => provider.selectStudent(student),
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.lightSage,
                    child: Text(
                      (student.user?.name.isNotEmpty ?? false)
                          ? student.user!.name[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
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
                  if (selected)
                    Icon(Icons.check_circle, color: AppColors.primary, size: 22.sp),
                ],
              ),
              if (selected) ...[
                SizedBox(height: 8.h),
                AppListRow(
                  icon: Icons.event_available_outlined,
                  title: l10n.translate('attendance'),
                  onTap: () => context.push('/attendance'),
                ),
                AppListRow(
                  icon: Icons.payments_outlined,
                  title: l10n.translate('fees'),
                  onTap: () => context.push('/fees'),
                ),
                AppListRow(
                  icon: Icons.workspace_premium_outlined,
                  title: l10n.translate('result'),
                  onTap: () => context.push('/results'),
                ),
                AppListRow(
                  icon: Icons.menu_book_outlined,
                  title: l10n.translate('diary'),
                  onTap: () => context.push(
                    Uri(
                      path: '/parent/diaries',
                      queryParameters: {'studentId': student.studentId},
                    ).toString(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
