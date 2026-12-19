import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../shared/localization/app_localizations.dart';
import '../../../shared/utils/app_colors.dart';
import '../../../shared/widgets/app_list_row.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../provider/teacher_attendance_provider.dart';
import 'widgets/class_selection_bottom_sheet.dart';

/// Teacher class tab: mark attendance and open today's routine.
class TeacherClassTab extends StatefulWidget {
  const TeacherClassTab({super.key});

  @override
  State<TeacherClassTab> createState() => _TeacherClassTabState();
}

class _TeacherClassTabState extends State<TeacherClassTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TeacherAttendanceProvider>().fetchInitialData();
    });
  }

  Future<void> _openAttendance() async {
    final provider = context.read<TeacherAttendanceProvider>();
    if (provider.classes.isEmpty) {
      await provider.fetchInitialData();
    }
    if (!mounted) return;

    if (provider.classes.length == 1 && provider.selectedSession != null) {
      provider.selectClass(provider.classes.first);
      _pushAttendance(
        provider.classes.first.id,
        provider.selectedSession!.id,
        provider.classes.first.name,
        provider.selectedSession!.title,
      );
      return;
    }

    ClassSelectionBottomSheet.show(
      context,
      onConfirmed: (selectedClass, selectedSession) {
        _pushAttendance(
          selectedClass.id,
          selectedSession.id,
          selectedClass.name,
          selectedSession.title,
        );
      },
    );
  }

  void _pushAttendance(
    int classId,
    int sessionId,
    String className,
    String sessionName,
  ) {
    final uri = Uri(
      path: '/teacher-attendance',
      queryParameters: {
        'classId': classId.toString(),
        'sessionId': sessionId.toString(),
        'className': className,
        'sessionName': sessionName,
      },
    );
    context.push(uri.toString());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          CustomAppBar(
            title: l10n.translate('class_tab'),
            showBackButton: false,
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                Text(
                  l10n.translate('class_attendance'),
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: AppColors.mutedOf(context),
                  ),
                ),
                SizedBox(height: 12.h),
                GradientButton(
                  text: l10n.translate('mark_class_attendance'),
                  icon: Icons.fact_check_outlined,
                  onPressed: _openAttendance,
                ),
                SizedBox(height: 20.h),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.borderDark
                          : AppColors.border,
                    ),
                  ),
                  child: Column(
                    children: [
                      AppListRow(
                        icon: Icons.schedule_outlined,
                        title: l10n.translate('today_routine'),
                        onTap: () => context.push('/teacher/routines'),
                      ),
                      Divider(height: 1, color: AppColors.border),
                      AppListRow(
                        icon: Icons.badge_outlined,
                        title: l10n.translate('my_attendance'),
                        onTap: () =>
                            context.push('/teacher-attendance-management'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
