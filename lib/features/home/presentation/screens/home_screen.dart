import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/providers/auth_provider.dart';
import '../../../../core/constants/app_features.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/localization/ui_message_localizer.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/utils/selected_child.dart';
import '../../../../shared/widgets/app_refreshable.dart';
import '../../../../shared/widgets/child_chip.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../../shared/widgets/notification_permission_banner.dart';
import '../../../profile/providers/profile_provider.dart';
import '../../../attendance/provider/attendance_provider.dart';
import '../../../auth/data/services/plan_feature_service.dart';
import '../../../diary/provider/parent_diary_provider.dart';
import '../../../diary/provider/teacher_diary_provider.dart';
import '../../../fees/provider/fees_provider.dart';
import '../../../notifications/providers/notification_provider.dart';
import '../../../results/provider/result_provider.dart';
import '../../../routines/data/models/teacher_routine_model.dart';
import '../../../routines/provider/teacher_routine_provider.dart';
import '../../../auth/data/models/parent_models.dart';
import '../../../student_progress/provider/parent_progress_provider.dart';
import '../../../student_progress/ui/widgets/progress_widgets.dart';
import '../../../students/provider/student_provider.dart';
import '../../../teacher_attendance/data/models/teacher_attendance_models.dart';
import '../../../teacher_attendance/provider/teacher_attendance_provider.dart';
import '../../../teacher_attendance/ui/widgets/class_selection_bottom_sheet.dart';
import '../../../teachers/provider/teachers_provider.dart';

/// Role-based home: a daily dashboard for parents and teachers.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _waitingForParentLoad = true;
  bool _waitingForTeacherLoad = true;
  String? _diaryStudentId;
  String? _progressStudentId;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('en');
    initializeDateFormatting('bn');
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final auth = context.read<AuthProvider>();
      if (auth.isParent) {
        try {
          await context.read<StudentProvider>().fetchStudents();
          auth.fetchExtendedProfile();
          await auth.refreshPlanFeatures();
          if (!mounted) return;
          final profile = context.read<ProfileProvider>();
          if (profile.parentProfile == null && !profile.isLoading) {
            profile.fetchProfile(ProfileType.parent);
          }
          context.read<TeachersProvider>().fetchTeachers(refresh: true);
          context.read<AttendanceProvider>().fetchAttendance();
          context.read<FeesProvider>().fetchFees();
          context.read<ResultProvider>().fetchResults();
          final student = context.read<StudentProvider>().selectedStudent;
          if (student != null) {
            _syncParentDiary(student, fetch: true);
            _syncParentProgress(student, fetch: true);
          }
        } finally {
          if (mounted) setState(() => _waitingForParentLoad = false);
        }
      } else if (auth.isTeacher) {
        try {
          await Future.wait([
            context.read<TeacherAttendanceProvider>().fetchInitialData(),
            context.read<TeacherRoutineProvider>().fetchRoutines(),
            context.read<TeacherDiaryProvider>().fetchDiaries(refresh: true),
          ]);
          if (!mounted) return;
          await auth.refreshPlanFeatures();
          final profile = context.read<ProfileProvider>();
          if (profile.teacherProfile == null && !profile.isLoading) {
            profile.fetchProfile(ProfileType.teacher);
          }
        } finally {
          if (mounted) setState(() => _waitingForTeacherLoad = false);
        }
      }
      if (!mounted) return;
      context.read<NotificationProvider>().fetchUnreadCount();
    });
  }

  String _greeting(AppLocalizations l10n) {
    final now = DateTime.now();
    if (now.weekday == DateTime.friday || now.weekday == DateTime.saturday) {
      return l10n.translate('greeting_weekend');
    }
    final hour = now.hour;
    if (hour < 12) return l10n.translate('greeting_morning');
    if (hour < 17) return l10n.translate('greeting_afternoon');
    return l10n.translate('greeting_evening');
  }

  String _shortDate(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    try {
      return DateFormat.MMMEd(locale).format(DateTime.now());
    } catch (_) {
      return DateFormat.MMMEd().format(DateTime.now());
    }
  }

  void _openParentRoute(String route) {
    final students = context.read<StudentProvider>();
    final l10n = AppLocalizations.of(context)!;
    if (students.students.isEmpty && !students.isLoading) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.translate('no_students_found'))),
      );
      return;
    }
    if (route == '/parent/diaries') {
      final id = students.selectedStudent?.studentId;
      if (id == null) return;
      context.push(
        Uri(
          path: '/parent/diaries',
          queryParameters: {'studentId': id},
        ).toString(),
      );
      return;
    }
    context.push(route);
  }

  Future<void> _openTeacherAttendance({int? preferredClassId}) async {
    final provider = context.read<TeacherAttendanceProvider>();
    if (provider.classes.isEmpty || provider.sessions.isEmpty) {
      await provider.fetchInitialData();
    }
    if (!mounted) return;

    TeacherClass? preferredClass;
    if (preferredClassId != null) {
      for (final cls in provider.classes) {
        if (cls.id == preferredClassId) {
          preferredClass = cls;
          break;
        }
      }
      if (preferredClass != null) provider.selectClass(preferredClass);
    }

    final targetClass =
        preferredClass ??
        (provider.classes.length == 1 ? provider.classes.first : null);
    final session = provider.selectedSession;
    if (targetClass != null && session != null) {
      _openTeacherAttendanceFor(targetClass, session);
      return;
    }

    ClassSelectionBottomSheet.show(
      context,
      onConfirmed: _openTeacherAttendanceFor,
    );
  }

  void _openTeacherAttendanceFor(
    TeacherClass selectedClass,
    TeacherAcademicSession selectedSession,
  ) {
    context.push(
      Uri(
        path: '/teacher-attendance',
        queryParameters: {
          'classId': selectedClass.id.toString(),
          'sessionId': selectedSession.id.toString(),
          'className': selectedClass.name,
          'sessionName': selectedSession.title,
        },
      ).toString(),
    );
  }

  void _syncParentDiary(StudentInfo student, {bool fetch = false}) {
    final diary = context.read<ParentDiaryProvider>();
    final alreadySelected = _diaryStudentId == student.studentId;
    _diaryStudentId = student.studentId;
    diary.setSelectedChild(student);
    if (fetch || (!alreadySelected && diary.diaryResponse == null)) {
      diary.fetchDiaries();
    }
  }

  void _syncParentProgress(StudentInfo student, {bool fetch = false}) {
    final auth = context.read<AuthProvider>();
    if (!auth.isPlanFeatureAvailable(PlanFeature.studentProgress)) return;
    final alreadySelected = _progressStudentId == student.studentId;
    _progressStudentId = student.studentId;
    if (fetch || !alreadySelected) {
      context.read<ParentProgressProvider>().fetchHome(student: student);
    }
  }

  DateTime? _parseRoutineTime(String time) {
    final now = DateTime.now();
    for (final pattern in ['HH:mm:ss', 'HH:mm']) {
      try {
        final parsed = DateFormat(pattern).parse(time);
        return DateTime(
          now.year,
          now.month,
          now.day,
          parsed.hour,
          parsed.minute,
        );
      } catch (_) {}
    }
    return null;
  }

  String _formatRoutineTime(String time) {
    final parsed = _parseRoutineTime(time);
    if (parsed == null) return time;
    return DateFormat('hh:mm a').format(parsed);
  }

  TeacherRoutine? _nextClass(List<TeacherRoutine> today) {
    if (today.isEmpty) return null;
    final now = DateTime.now();
    TeacherRoutine? upcoming;
    for (final routine in today) {
      final end = _parseRoutineTime(routine.endTime);
      if (end != null && end.isAfter(now)) {
        upcoming = routine;
        break;
      }
    }
    return upcoming ?? today.last;
  }

  Future<void> _refreshHome(AuthProvider auth, bool isParent) async {
    if (isParent) {
      await context.read<StudentProvider>().fetchStudents();
      if (!mounted) return;
      context.read<AttendanceProvider>().fetchAttendance();
      context.read<FeesProvider>().fetchFees();
      context.read<ResultProvider>().fetchResults();
      final student = context.read<StudentProvider>().selectedStudent;
      if (student != null) {
        _syncParentDiary(student, fetch: true);
        _syncParentProgress(student, fetch: true);
      }
      auth.refreshPlanFeatures();
      context.read<TeachersProvider>().fetchTeachers(refresh: true);
      context.read<ProfileProvider>().fetchProfile(ProfileType.parent);
    } else if (auth.isTeacher) {
      await Future.wait([
        context.read<TeacherAttendanceProvider>().fetchInitialData(force: true),
        context.read<TeacherRoutineProvider>().fetchRoutines(),
        context.read<TeacherDiaryProvider>().fetchDiaries(refresh: true),
      ]);
      if (!mounted) return;
      auth.refreshPlanFeatures();
      context.read<ProfileProvider>().fetchProfile(ProfileType.teacher);
    }
    if (!mounted) return;
    context.read<NotificationProvider>().fetchUnreadCount();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = context.watch<AuthProvider>();
    final isParent = auth.isParent;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          _header(l10n, auth, isParent),
          Expanded(
            child: isParent
                ? _parentHomeBody(l10n, auth)
                : _teacherHomeBody(l10n, auth),
          ),
        ],
      ),
    );
  }

  Widget _header(AppLocalizations l10n, AuthProvider auth, bool isParent) {
    final statusBarHeight = MediaQuery.of(context).padding.top;
    final name = auth.currentUser?.name.trim() ?? '';
    final greeting = _greeting(l10n);
    final profile = context.watch<ProfileProvider>();
    final schoolName = localizeFallbackName(
      context,
      isParent
          ? (profile.parentProfile?.school?.name.trim() ?? '')
          : (profile.teacherProfile?.school?.name.trim() ?? ''),
    );
    final subtitle = schoolName.isNotEmpty
        ? schoolName
        : l10n.translate(isParent ? 'parent_portal' : 'teacher_portal');

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.w, statusBarHeight + 14.h, 16.w, 10.h),
      color: AppColors.pageOf(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (name.isNotEmpty) ...[
                  Row(
                    children: [
                      Text(
                        greeting,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.mutedOf(context),
                          height: 1.2,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        '·',
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.mutedOf(context),
                          height: 1.2,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          _shortDate(context),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.mutedOf(context),
                            height: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 1.h),
                ],
                Text(
                  name.isEmpty ? greeting : name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                    letterSpacing: -0.3,
                    color: AppColors.inkOf(context),
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    color: AppColors.mutedOf(context),
                  ),
                ),
              ],
            ),
          ),
          if (AppFeatures.chatEnabled) ...[
            SizedBox(width: 8.w),
            IconAction(
              icon: Icons.chat_bubble_outline,
              onTap: () => context.push('/conversations'),
            ),
          ],
          SizedBox(width: 8.w),
          Consumer<NotificationProvider>(
            builder: (context, provider, _) {
              return BadgeAction(
                icon: Icons.notifications_outlined,
                count: provider.unreadCount,
                tooltip: l10n.translate('notices'),
                onTap: () => context.push('/notifications'),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _parentHomeBody(AppLocalizations l10n, AuthProvider auth) {
    final students = context.watch<StudentProvider>();
    final attendance = context.watch<AttendanceProvider>();
    final fees = context.watch<FeesProvider>();
    final results = context.watch<ResultProvider>();
    final diaries = context.watch<ParentDiaryProvider>();
    final progress = context.watch<ParentProgressProvider>();
    final selectedStudent = students.selectedStudent;
    if (selectedStudent != null &&
        selectedStudent.studentId != _diaryStudentId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final current = context.read<StudentProvider>().selectedStudent;
        if (current == null) return;
        _syncParentDiary(current);
      });
    }
    if (selectedStudent != null &&
        selectedStudent.studentId != _progressStudentId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final current = context.read<StudentProvider>().selectedStudent;
        if (current == null) return;
        _syncParentProgress(current);
      });
    }
    final noData =
        students.students.isEmpty &&
        !attendance.hasData &&
        !fees.hasData &&
        results.resultResponse == null &&
        diaries.diaryResponse == null;
    final loading =
        _waitingForParentLoad ||
        students.isLoading ||
        attendance.isLoading ||
        fees.isLoading ||
        results.isLoading ||
        diaries.isLoading ||
        progress.homeLoading;
    final error =
        students.errorMessage ??
        attendance.errorMessage ??
        fees.errorMessage ??
        results.error ??
        diaries.errorMessage ??
        progress.homeError;

    if (noData && loading) {
      return AppRefreshable(
        onRefresh: () => _refreshHome(auth, true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
          children: [
            const NotificationPermissionBanner(),
            _parentHomeShimmer(),
          ],
        ),
      );
    }

    if (noData && !loading && error != null) {
      return AppRefreshable(
        onRefresh: () => _refreshHome(auth, true),
        child: ErrorState(
          message: error,
          onRetry: () => _refreshHome(auth, true),
          icon: Icons.wifi_off_rounded,
        ),
      );
    }

    return AppRefreshable(
      onRefresh: () => _refreshHome(auth, true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
        children: [
          const NotificationPermissionBanner(),
          ..._parentBody(l10n, auth),
        ],
      ),
    );
  }

  List<Widget> _parentBody(AppLocalizations l10n, AuthProvider auth) {
    final students = context.watch<StudentProvider>();
    final attendance = context.watch<AttendanceProvider>();
    final fees = context.watch<FeesProvider>();
    final results = context.watch<ResultProvider>();
    final diaries = context.watch<ParentDiaryProvider>();
    final progress = context.watch<ParentProgressProvider>();
    final loading =
        students.isLoading ||
        attendance.isLoading ||
        fees.isLoading ||
        results.isLoading ||
        diaries.isLoading ||
        progress.homeLoading;
    final error =
        students.errorMessage ??
        attendance.errorMessage ??
        fees.errorMessage ??
        results.error ??
        diaries.errorMessage ??
        progress.homeError;
    final hasContent =
        students.students.isNotEmpty ||
        attendance.hasData ||
        fees.hasData ||
        results.resultResponse != null ||
        diaries.diaryResponse != null ||
        progress.hasHomeData;

    return [
      if (hasContent && loading)
        Padding(
          padding: EdgeInsets.only(bottom: 8.h),
          child: LinearProgressIndicator(
            minHeight: 2.h,
            color: AppColors.primary,
            backgroundColor: AppColors.borderOf(context),
          ),
        ),
      if (hasContent && error != null) ...[
        _homeErrorBanner(l10n, auth, error, isParent: true),
        SizedBox(height: 12.h),
      ],
      const ChildChip(),
      if (auth.isPlanFeatureAvailable(PlanFeature.studentProgress)) ...[
        SizedBox(height: 16.h),
        _parentProgressCard(l10n, progress, students.selectedStudent),
      ],
      SizedBox(height: 24.h),
      AppSectionHeader(title: l10n.translate('admin_today_overview')),
      SizedBox(height: 12.h),
      _parentMetrics(l10n),
      SizedBox(height: 16.h),
      AppSectionHeader(title: l10n.translate('all_features')),
      SizedBox(height: 12.h),
      _parentRecords(l10n, auth),
    ];
  }

  Widget _parentProgressCard(
    AppLocalizations l10n,
    ParentProgressProvider progress,
    StudentInfo? selected,
  ) {
    final child = progress.homeChildFor(selected);
    final note = child?.notes.isNotEmpty == true
        ? child!.notes.last.note
        : null;
    return InkWell(
      key: const ValueKey('parent_home_progress_card'),
      onTap: () => _openParentRoute('/parent/progress'),
      borderRadius: BorderRadius.circular(16.r),
      child: ProgressScoreCard(
        score: child?.score,
        rank: child?.classRank,
        daysRated: child?.daysRated ?? 0,
        caption: note,
      ),
    );
  }

  Widget _parentMetrics(AppLocalizations l10n) {
    return Consumer4<
      StudentProvider,
      AttendanceProvider,
      FeesProvider,
      ResultProvider
    >(
      builder: (context, students, attendance, fees, results, _) {
        final selected = students.selectedStudent;
        String attendanceValue = '--';
        String feesValue = '--';
        String resultValue = '--';
        String? resultCaption;
        var unpaid = 0;

        if (selected != null && attendance.data != null) {
          final matches = recordsForSelectedChild(
            records: attendance.data!.childrenAttendance,
            selected: selected,
            studentIdOf: (child) => child.studentId,
          );
          if (matches.isNotEmpty) {
            attendanceValue = matches.first.summary.attendanceRate;
          }
        }
        if (selected != null && fees.data != null) {
          final matches = recordsForSelectedChild(
            records: fees.data!.childrenFees,
            selected: selected,
            studentIdOf: (child) => child.studentId,
          );
          if (matches.isNotEmpty) {
            unpaid = matches.first.monthlyBreakdown
                .where((m) => !m.isPaid)
                .length;
            feesValue = unpaid.toString();
          }
        }
        if (selected != null && results.resultResponse != null) {
          final matches = recordsForSelectedChild(
            records: results.resultResponse!.childrenResults,
            selected: selected,
            studentIdOf: (child) => child.studentId,
          );
          for (final child in matches) {
            if (child.exams.isNotEmpty) {
              final latest = child.exams.last;
              resultValue = latest.averageGpa.toStringAsFixed(2);
              resultCaption = latest.examName;
              break;
            }
          }
        }

        final diaries = context.watch<ParentDiaryProvider>();
        final diaryCount = diaries.currentStudentDiaries.length;

        return AppHomeMetricGrid(
          cards: [
            AppHomeMetricCard(
              icon: Icons.event_available_outlined,
              label: l10n.translate('attendance_metric'),
              value: attendanceValue,
              onTap: () => _openParentRoute('/attendance'),
            ),
            AppHomeMetricCard(
              icon: Icons.payments_outlined,
              label: l10n.translate('fees_due'),
              value: feesValue,
              warning: unpaid > 0,
              badge: unpaid > 0 ? l10n.translate('due_badge') : null,
              onTap: () => _openParentRoute('/fees'),
            ),
            AppHomeMetricCard(
              icon: Icons.workspace_premium_outlined,
              label: l10n.translate('latest_result'),
              value: resultValue,
              caption: resultCaption,
              onTap: () => _openParentRoute('/results'),
            ),
            AppHomeMetricCard(
              icon: Icons.menu_book_outlined,
              label: l10n.translate('diaries_metric'),
              value: diaries.isLoading && diaries.diaryResponse == null
                  ? '--'
                  : diaryCount.toString(),
              onTap: () => _openParentRoute('/parent/diaries'),
            ),
          ],
        );
      },
    );
  }

  Widget _parentRecords(AppLocalizations l10n, AuthProvider auth) {
    return Consumer<TeachersProvider>(
      builder: (context, teachers, _) {
        return AppShortcutGrid(
          tiles: [
            AppShortcutTile(
              icon: Icons.menu_book_outlined,
              label: l10n.translate('diary'),
              onTap: () => _openParentRoute('/parent/diaries'),
            ),
            AppShortcutTile(
              icon: Icons.event_available_outlined,
              label: l10n.translate('attendance'),
              onTap: () => _openParentRoute('/attendance'),
            ),
            AppShortcutTile(
              icon: Icons.receipt_long_outlined,
              label: l10n.translate('fees'),
              onTap: () => _openParentRoute('/fees'),
            ),
            AppShortcutTile(
              icon: Icons.workspace_premium_outlined,
              label: l10n.translate('result'),
              onTap: () => _openParentRoute('/results'),
            ),
            AppShortcutTile(
              icon: Icons.calendar_view_week_outlined,
              label: l10n.translate('class_routine'),
              onTap: () => _openParentRoute('/routines'),
            ),
            AppShortcutTile(
              icon: Icons.assignment_outlined,
              label: l10n.translate('exam_routine'),
              onTap: () => _openParentRoute('/exam-routines'),
            ),
            AppShortcutTile(
              icon: Icons.library_books_outlined,
              label: l10n.translate('books'),
              onTap: () => _openParentRoute('/books'),
            ),
            if (auth.isPlanFeatureAvailable(PlanFeature.studentProgress))
              AppShortcutTile(
                icon: Icons.insights_outlined,
                label: l10n.translate('student_progress'),
                onTap: () => _openParentRoute('/parent/progress'),
              ),
            if (auth.isPlanFeatureAvailable(PlanFeature.leaveManagement))
              AppShortcutTile(
                icon: Icons.event_busy_outlined,
                label: l10n.translate('child_leave'),
                onTap: () => _openParentRoute('/parent/leaves'),
              ),
            if (teachers.canShowParentDirectory)
              AppShortcutTile(
                icon: Icons.school_outlined,
                label: l10n.translate('teachers_directory'),
                onTap: () => context.push('/teachers'),
              ),
          ],
        );
      },
    );
  }

  Widget _teacherHomeBody(AppLocalizations l10n, AuthProvider auth) {
    final routines = context.watch<TeacherRoutineProvider>();
    final attendance = context.watch<TeacherAttendanceProvider>();
    final diaries = context.watch<TeacherDiaryProvider>();
    final noData =
        routines.routines.isEmpty &&
        attendance.classes.isEmpty &&
        diaries.diaries.isEmpty;
    final loading =
        _waitingForTeacherLoad ||
        routines.isLoading ||
        attendance.isLoadingClasses ||
        diaries.isLoading;
    final error =
        routines.errorMessage ??
        attendance.errorMessage ??
        diaries.errorMessage;

    if (noData && loading) {
      return AppRefreshable(
        onRefresh: () => _refreshHome(auth, false),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
          children: [
            const NotificationPermissionBanner(),
            _teacherHomeShimmer(),
          ],
        ),
      );
    }

    if (noData && !loading && error != null) {
      return AppRefreshable(
        onRefresh: () => _refreshHome(auth, false),
        child: ErrorState(
          message: error,
          onRetry: () => _refreshHome(auth, false),
          icon: Icons.wifi_off_rounded,
        ),
      );
    }

    return AppRefreshable(
      onRefresh: () => _refreshHome(auth, false),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
        children: [
          const NotificationPermissionBanner(),
          ..._teacherBody(l10n, auth),
        ],
      ),
    );
  }

  List<Widget> _teacherBody(AppLocalizations l10n, AuthProvider auth) {
    final routines = context.watch<TeacherRoutineProvider>();
    final attendance = context.watch<TeacherAttendanceProvider>();
    final diaries = context.watch<TeacherDiaryProvider>();
    final noData =
        routines.routines.isEmpty &&
        attendance.classes.isEmpty &&
        diaries.diaries.isEmpty;
    final loading =
        _waitingForTeacherLoad ||
        routines.isLoading ||
        attendance.isLoadingClasses ||
        diaries.isLoading;
    final error =
        routines.errorMessage ??
        attendance.errorMessage ??
        diaries.errorMessage;
    final hasContent = !noData;

    return [
      if (hasContent && loading)
        Padding(
          padding: EdgeInsets.only(bottom: 8.h),
          child: LinearProgressIndicator(
            minHeight: 2.h,
            color: AppColors.primary,
            backgroundColor: AppColors.borderOf(context),
          ),
        ),
      if (hasContent && error != null) ...[
        _homeErrorBanner(l10n, auth, error, isParent: false),
        SizedBox(height: 12.h),
      ],
      Consumer<TeacherRoutineProvider>(
        builder: (context, routines, _) {
          final todayName = DateFormat('EEEE', 'en').format(DateTime.now());
          final today = routines.getRoutinesForDay(todayName);
          final next = _nextClass(today);
          if (next == null) {
            return AppNextClassCard(
              avatarLabel: '--',
              title: l10n.translate('no_class_today'),
              subtitle: l10n.translate('class_attendance_hint'),
              actionLabel: l10n.translate('take_class_attendance'),
              onPressed: () => _openTeacherAttendance(),
            );
          }
          final className = next.routineClass?.name ?? '';
          final classId =
              next.routineClass?.id ?? int.tryParse(next.classId ?? '');
          final subject = next.subject?.name ?? l10n.translate('class_tab');
          final room = next.roomNumber;
          final time =
              '${_formatRoutineTime(next.startTime)} – ${_formatRoutineTime(next.endTime)}';
          final subtitle = [
            time,
            if (room != null && room.isNotEmpty) room,
          ].join(' · ');
          final avatar = className.isEmpty
              ? '?'
              : (className.length <= 3
                    ? className
                    : className.substring(0, 2).toUpperCase());
          return AppNextClassCard(
            avatarLabel: avatar,
            title: className.isEmpty ? subject : '$subject · $className',
            subtitle: subtitle,
            badge: l10n.translate('next_label'),
            actionLabel: l10n.translate('take_class_attendance'),
            onPressed: () => _openTeacherAttendance(preferredClassId: classId),
          );
        },
      ),
      SizedBox(height: 24.h),
      AppSectionHeader(title: l10n.translate('admin_today_overview')),
      SizedBox(height: 12.h),
      _teacherMetrics(l10n),
      SizedBox(height: 16.h),
      AppSectionHeader(title: l10n.translate('teaching_tools')),
      SizedBox(height: 12.h),
      _teacherTools(l10n, auth),
    ];
  }

  Widget _teacherMetrics(AppLocalizations l10n) {
    return Consumer3<
      TeacherRoutineProvider,
      TeacherAttendanceProvider,
      TeacherDiaryProvider
    >(
      builder: (context, routines, attendance, diaries, _) {
        final todayName = DateFormat('EEEE', 'en').format(DateTime.now());
        final todayCount = routines.getRoutinesForDay(todayName).length;
        final classCount = attendance.classes.length;
        final diaryCount = diaries.diaries.length;
        final drafts = diaries.diaries
            .where((d) => d.status.toLowerCase() == 'draft')
            .length;

        return AppHomeMetricGrid(
          cards: [
            AppHomeMetricCard(
              icon: Icons.schedule_outlined,
              label: l10n.translate('classes_today_label'),
              value: routines.isLoading && routines.routines.isEmpty
                  ? '--'
                  : todayCount.toString(),
              onTap: () => context.push('/teacher/routines'),
            ),
            AppHomeMetricCard(
              icon: Icons.how_to_reg_outlined,
              label: l10n.translate('assigned_classes'),
              value: attendance.isLoadingClasses && classCount == 0
                  ? '--'
                  : classCount.toString(),
              onTap: () => _openTeacherAttendance(),
            ),
            AppHomeMetricCard(
              icon: Icons.menu_book_outlined,
              label: l10n.translate('diaries_metric'),
              value: diaries.isLoading && diaryCount == 0
                  ? '--'
                  : diaryCount.toString(),
              onTap: () => context.push('/teacher/diaries'),
            ),
            AppHomeMetricCard(
              icon: Icons.edit_note_outlined,
              label: l10n.translate('drafts_metric'),
              value: diaries.isLoading && diaryCount == 0
                  ? '--'
                  : drafts.toString(),
              warning: drafts > 0,
              onTap: () => context.push('/teacher/diaries'),
            ),
          ],
        );
      },
    );
  }

  Widget _teacherTools(AppLocalizations l10n, AuthProvider auth) {
    return AppShortcutGrid(
      tiles: [
        AppShortcutTile(
          icon: Icons.event_available_outlined,
          label: l10n.translate('attendance'),
          onTap: () => _openTeacherAttendance(),
        ),
        AppShortcutTile(
          icon: Icons.menu_book_outlined,
          label: l10n.translate('class_diary'),
          onTap: () => context.push('/teacher/diaries'),
        ),
        AppShortcutTile(
          icon: Icons.quiz_outlined,
          label: l10n.translate('question_bank'),
          onTap: () => context.push('/question-bank'),
        ),
        AppShortcutTile(
          icon: Icons.calendar_view_week_outlined,
          label: l10n.translate('my_routine'),
          onTap: () => context.push('/teacher/routines'),
        ),
        AppShortcutTile(
          icon: Icons.badge_outlined,
          label: l10n.translate('my_attendance'),
          onTap: () => context.push('/teacher-attendance-management'),
        ),
        if (auth.isPlanFeatureAvailable(PlanFeature.smartAttendance))
          AppShortcutTile(
            icon: Icons.qr_code_scanner_rounded,
            label: l10n.translate('qr_attendance'),
            onTap: () => context.push('/teacher/smart-attendance'),
          ),
        if (auth.isPlanFeatureAvailable(PlanFeature.studentProgress))
          AppShortcutTile(
            icon: Icons.insights_outlined,
            label: l10n.translate('student_progress'),
            onTap: () => context.push('/teacher/progress'),
          ),
        if (auth.isPlanFeatureAvailable(PlanFeature.leaveManagement))
          AppShortcutTile(
            icon: Icons.event_busy_outlined,
            label: l10n.translate('my_leave'),
            onTap: () => context.push('/teacher/leaves'),
          ),
        AppShortcutTile(
          icon: Icons.family_restroom_outlined,
          label: l10n.translate('parents_directory'),
          onTap: () => context.push('/parents'),
        ),
      ],
    );
  }

  Widget _teacherHomeShimmer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LoadingShimmer(
          height: 132.h,
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        SizedBox(height: 24.h),
        Align(
          alignment: Alignment.centerLeft,
          child: LoadingShimmer(
            width: 96.w,
            height: 16.h,
            borderRadius: BorderRadius.circular(6.r),
          ),
        ),
        SizedBox(height: 12.h),
        AppHomeMetricGrid(
          cards: [
            for (var i = 0; i < 4; i++)
              LoadingShimmer(
                height: 112.h,
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
          ],
        ),
        SizedBox(height: 16.h),
        Align(
          alignment: Alignment.centerLeft,
          child: LoadingShimmer(
            width: 120.w,
            height: 16.h,
            borderRadius: BorderRadius.circular(6.r),
          ),
        ),
        SizedBox(height: 12.h),
        AppHomeMetricGrid(
          cards: [
            for (var i = 0; i < 4; i++)
              LoadingShimmer(
                height: 84.h,
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
          ],
        ),
      ],
    );
  }

  Widget _parentHomeShimmer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LoadingShimmer(
          height: 76.h,
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        SizedBox(height: 24.h),
        Align(
          alignment: Alignment.centerLeft,
          child: LoadingShimmer(
            width: 96.w,
            height: 16.h,
            borderRadius: BorderRadius.circular(6.r),
          ),
        ),
        SizedBox(height: 12.h),
        AppHomeMetricGrid(
          cards: [
            for (var i = 0; i < 4; i++)
              LoadingShimmer(
                height: 112.h,
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
          ],
        ),
        SizedBox(height: 16.h),
        Align(
          alignment: Alignment.centerLeft,
          child: LoadingShimmer(
            width: 120.w,
            height: 16.h,
            borderRadius: BorderRadius.circular(6.r),
          ),
        ),
        SizedBox(height: 12.h),
        AppHomeMetricGrid(
          cards: [
            for (var i = 0; i < 4; i++)
              LoadingShimmer(
                height: 84.h,
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
          ],
        ),
      ],
    );
  }

  Widget _homeErrorBanner(
    AppLocalizations l10n,
    AuthProvider auth,
    String message, {
    required bool isParent,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.warningContainerOf(context),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 8.w, 8.h),
      child: Row(
        children: [
          Icon(
            Icons.cloud_off_outlined,
            size: 18.sp,
            color: AppColors.onWarningContainerOf(context),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              localizeUiMessage(context, message),
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.onWarningContainerOf(context),
              ),
            ),
          ),
          TextButton(
            onPressed: () => _refreshHome(auth, isParent),
            child: Text(
              l10n.translate('retry'),
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.onWarningContainerOf(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
