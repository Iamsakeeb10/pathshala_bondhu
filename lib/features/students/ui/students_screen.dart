import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/providers/auth_provider.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../auth/data/models/parent_models.dart';
import '../../auth/data/services/plan_feature_service.dart';
import '../provider/student_provider.dart';

/// Parent children tab: list, select, and open records.
class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  bool _waitingForInitialLoad = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<StudentProvider>();
      try {
        if (provider.students.isEmpty) {
          await provider.fetchStudents();
        }
      } finally {
        if (mounted) setState(() => _waitingForInitialLoad = false);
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
            subtitle: l10n.translate('children_tab_subtitle'),
            showBackButton: false,
          ),
          Expanded(
            child: Consumer<StudentProvider>(
              builder: (context, provider, child) {
                if ((_waitingForInitialLoad && provider.students.isEmpty) ||
                    (provider.isLoading && provider.students.isEmpty)) {
                  return LoadingShimmer.alignedList(
                    itemCount: 3,
                    itemHeight: 88,
                  );
                }
                if (provider.errorMessage != null &&
                    provider.students.isEmpty) {
                  return AppRefreshable(
                    onRefresh: provider.fetchStudents,
                    child: ErrorState(
                      message: provider.errorMessage!,
                      onRetry: provider.fetchStudents,
                    ),
                  );
                }
                if (provider.hasNoStudents) {
                  return AppRefreshable(
                    onRefresh: provider.fetchStudents,
                    child: EmptyState(
                      icon: Icons.child_care_outlined,
                      message: l10n.translate('no_students_found'),
                    ),
                  );
                }
                return Column(
                  children: [
                    if (provider.isLoading)
                      LinearProgressIndicator(
                        minHeight: 2.h,
                        color: AppColors.primary,
                        backgroundColor: AppColors.borderOf(context),
                      ),
                    Expanded(
                      child: AppRefreshable(
                        onRefresh: provider.fetchStudents,
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                          itemCount: provider.students.length,
                          separatorBuilder: (_, __) => SizedBox(height: 12.h),
                          itemBuilder: (context, index) {
                            return _childCard(
                              provider.students[index],
                              provider,
                              l10n,
                            );
                          },
                        ),
                      ),
                    ),
                  ],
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
    final showProgress = context.watch<AuthProvider>().isPlanFeatureAvailable(
      PlanFeature.studentProgress,
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedFill = isDark ? AppColors.borderDark : AppColors.lightSage;
    final name = student.user?.name.trim();
    final displayName = (name != null && name.isNotEmpty)
        ? name
        : student.studentId;
    final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';

    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: dashboardCardDecoration(context).copyWith(
          color: selected ? selectedFill : AppColors.surfaceOf(context),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.borderOf(context),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () => provider.selectStudent(student),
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
                    if (selected)
                      Icon(
                        Icons.check_circle,
                        color: AppColors.primary,
                        size: 22.sp,
                      ),
                  ],
                ),
              ),
              if (selected) ...[
                SizedBox(height: 14.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: [
                    _recordAction(
                      icon: Icons.event_available_outlined,
                      label: l10n.translate('attendance'),
                      onTap: () => context.push('/attendance'),
                    ),
                    _recordAction(
                      icon: Icons.payments_outlined,
                      label: l10n.translate('fees'),
                      onTap: () => context.push('/fees'),
                    ),
                    _recordAction(
                      icon: Icons.workspace_premium_outlined,
                      label: l10n.translate('result'),
                      onTap: () => context.push('/results'),
                    ),
                    _recordAction(
                      icon: Icons.menu_book_outlined,
                      label: l10n.translate('diary'),
                      onTap: () => context.push(
                        Uri(
                          path: '/parent/diaries',
                          queryParameters: {'studentId': student.studentId},
                        ).toString(),
                      ),
                    ),
                    if (showProgress)
                      _recordAction(
                        icon: Icons.insights_outlined,
                        label: l10n.translate('student_progress'),
                        onTap: () => context.push('/parent/progress'),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _recordAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.surfaceOf(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        side: BorderSide(color: AppColors.borderOf(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16.sp, color: AppColors.primary),
              SizedBox(width: 6.w),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkOf(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
