import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../shared/localization/app_localizations.dart';
import '../../../shared/utils/app_colors.dart';
import '../../../shared/widgets/app_refreshable.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../../shared/widgets/dashboard_widgets.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../provider/teacher_attendance_provider.dart';
import 'widgets/class_selection_bottom_sheet.dart';

/// Teacher class tab: mark attendance and open today's routine.
class TeacherClassTab extends StatefulWidget {
  const TeacherClassTab({super.key});

  @override
  State<TeacherClassTab> createState() => _TeacherClassTabState();
}

class _TeacherClassTabState extends State<TeacherClassTab> {
  bool _waitingForInitialLoad = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await context.read<TeacherAttendanceProvider>().fetchInitialData();
      } finally {
        if (mounted) setState(() => _waitingForInitialLoad = false);
      }
    });
  }

  Future<void> _openAttendance() async {
    final provider = context.read<TeacherAttendanceProvider>();
    if (provider.classes.isEmpty) {
      await provider.fetchInitialData();
    }
    if (!mounted) return;
    if (provider.errorMessage != null && provider.classes.isEmpty) {
      return;
    }
    if (provider.classes.isEmpty) {
      return;
    }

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
            subtitle: l10n.translate('class_tab_subtitle'),
            showBackButton: false,
          ),
          Expanded(
            child: Consumer<TeacherAttendanceProvider>(
              builder: (context, provider, _) {
                Future<void> refresh() =>
                    provider.fetchInitialData(force: true);
                if (provider.classes.isEmpty &&
                    (_waitingForInitialLoad || provider.isLoadingClasses) &&
                    provider.errorMessage == null) {
                  return LoadingShimmer.alignedList(
                    itemCount: 3,
                    itemHeight: 96,
                  );
                }
                if (provider.errorMessage != null && provider.classes.isEmpty) {
                  return AppRefreshable(
                    onRefresh: refresh,
                    child: ErrorState(
                      message: provider.errorMessage!,
                      onRetry: refresh,
                      icon: Icons.wifi_off_rounded,
                    ),
                  );
                }
                if (provider.classes.isEmpty) {
                  return AppRefreshable(
                    onRefresh: refresh,
                    child: EmptyState(
                      icon: Icons.class_outlined,
                      message: l10n.translate('no_classes_scheduled'),
                    ),
                  );
                }
                return AppRefreshable(
                  onRefresh: refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
                    children: [
                      if (provider.isLoadingClasses)
                        Padding(
                          padding: EdgeInsets.only(bottom: 8.h),
                          child: LinearProgressIndicator(
                            minHeight: 2.h,
                            color: AppColors.primary,
                            backgroundColor: AppColors.borderOf(context),
                          ),
                        ),
                      AppPrimaryActionCard(
                        icon: Icons.fact_check_outlined,
                        title: l10n.translate('class_attendance'),
                        subtitle: l10n.translate('class_attendance_hint'),
                        actionLabel: l10n.translate('mark_class_attendance'),
                        onPressed: _openAttendance,
                      ),
                      SizedBox(height: 24.h),
                      AppSectionHeader(title: l10n.translate('quick_actions')),
                      SizedBox(height: 12.h),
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
