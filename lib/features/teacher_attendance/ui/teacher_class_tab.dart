import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../shared/localization/app_localizations.dart';
import '../../../shared/utils/app_colors.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../../shared/widgets/dashboard_widgets.dart';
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
                AppPrimaryActionCard(
                  icon: Icons.fact_check_outlined,
                  title: l10n.translate('class_attendance'),
                  subtitle: l10n.translate('class_attendance_hint'),
                  actionLabel: l10n.translate('mark_class_attendance'),
                  onPressed: _openAttendance,
                ),
                SizedBox(height: 20.h),
                Text(
                  l10n.translate('quick_actions'),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.mutedOf(context),
                  ),
                ),
                SizedBox(height: 8.h),
                AppActionGrid(
                  tiles: [
                    AppActionTile(
                      icon: Icons.schedule_outlined,
                      label: l10n.translate('today_routine'),
                      subtitle: l10n.translate('routine_week_hint'),
                      onTap: () => context.push('/teacher/routines'),
                    ),
                    AppActionTile(
                      icon: Icons.badge_outlined,
                      label: l10n.translate('my_attendance'),
                      subtitle: l10n.translate('view_records'),
                      onTap: () =>
                          context.push('/teacher-attendance-management'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
