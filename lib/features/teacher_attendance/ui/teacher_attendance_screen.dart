import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../provider/teacher_attendance_provider.dart';
import 'widgets/attendance_history_tab.dart';
import 'widgets/mark_attendance_tab.dart';

class TeacherAttendanceScreen extends StatefulWidget {
  final int classId;
  final int sessionId;
  final String className;
  final String sessionName;

  const TeacherAttendanceScreen({
    super.key,
    required this.classId,
    required this.sessionId,
    required this.className,
    required this.sessionName,
  });

  @override
  State<TeacherAttendanceScreen> createState() =>
      _TeacherAttendanceScreenState();
}

class _TeacherAttendanceScreenState extends State<TeacherAttendanceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TeacherAttendanceProvider>().initializeAttendanceScreen(
        widget.classId,
        widget.sessionId,
      );
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      body: Column(
        children: [
          CustomAppBarWithTabs(
            title: localizations.translate('class_attendance'),
            subtitle: '${widget.className} • ${widget.sessionName}',
            tabController: _tabController,
            tabs: [
              Tab(
                height: 44.h,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.edit_note_rounded, size: 20.sp),
                    SizedBox(width: 6.w),
                    Flexible(
                      child: Text(
                        localizations.translate('mark'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Tab(
                height: 44.h,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.history_rounded, size: 20.sp),
                    SizedBox(width: 6.w),
                    Flexible(
                      child: Text(
                        localizations.translate('history'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                RefreshIndicator(
                  onRefresh: () async {
                    await context
                        .read<TeacherAttendanceProvider>()
                        .initializeAttendanceScreen(
                          widget.classId,
                          widget.sessionId,
                        );
                  },
                  color: AppColors.primary,
                  child: MarkAttendanceTab(
                    onSubmitted: () {
                      // Switch to history tab after successful submission
                      _tabController.animateTo(1);
                    },
                  ),
                ),
                RefreshIndicator(
                  onRefresh: () async {
                    final provider = context.read<TeacherAttendanceProvider>();
                    await provider.initializeAttendanceScreen(
                      widget.classId,
                      widget.sessionId,
                    );
                    await provider.fetchHistory(provider.selectedHistoryDate);
                  },
                  color: AppColors.primary,
                  child: const AttendanceHistoryTab(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Extension to CustomAppBar that supports TabBar
class CustomAppBarWithTabs extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final Widget? leading;
  final List<Widget>? actions;
  final List<Color>? gradientColors;
  final double? height;

  /// TabBar configuration
  final TabController tabController;
  final List<Tab> tabs;
  final Color? tabBackgroundColor;
  final Color? tabIndicatorColor;
  final Color? selectedTabColor;
  final Color? unselectedTabColor;

  const CustomAppBarWithTabs({
    Key? key,
    required this.title,
    this.subtitle,
    this.showBackButton = true,
    this.onBackPressed,
    this.leading,
    this.actions,
    this.gradientColors,
    this.height,
    required this.tabController,
    required this.tabs,
    this.tabBackgroundColor,
    this.tabIndicatorColor,
    this.selectedTabColor,
    this.unselectedTabColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final statusBarHeight = MediaQuery.of(context).padding.top;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final border = isDark ? AppColors.borderDark : AppColors.border;
    final ink = AppColors.inkOf(context);

    return Container(
      padding: EdgeInsets.only(top: statusBarHeight),
      decoration: BoxDecoration(
        color: surface,
        border: Border(bottom: BorderSide(color: border)),
      ),
      child: Column(
        children: [
          Container(
            constraints: BoxConstraints(minHeight: height ?? 56.h),
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            child: Row(
              children: [
                if (leading != null)
                  leading!
                else if (showBackButton)
                  _buildBackButton(context),
                if (leading != null || showBackButton) SizedBox(width: 4.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: ink,
                        ),
                      ),
                      if (subtitle != null) ...[
                        SizedBox(height: 2.h),
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: AppColors.mutedOf(context),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (actions != null) ...actions!,
              ],
            ),
          ),
          Container(
            margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: isDark ? AppColors.borderDark : AppColors.lightSage,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: TabBar(
              controller: tabController,
              indicator: BoxDecoration(
                color: AppColors.surfaceOf(context),
                borderRadius: BorderRadius.circular(8.r),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: selectedTabColor ?? AppColors.primary,
              unselectedLabelColor:
                  unselectedTabColor ?? AppColors.mutedOf(context),
              labelStyle: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
              tabs: tabs,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return IconButton(
      onPressed: onBackPressed ?? () => _handleBackPress(context),
      icon: Icon(
        Icons.arrow_back_rounded,
        color: AppColors.inkOf(context),
        size: 24.sp,
      ),
      constraints: BoxConstraints.tightFor(width: 48.w, height: 48.w),
    );
  }

  void _handleBackPress(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/dashboard');
    }
  }
}
