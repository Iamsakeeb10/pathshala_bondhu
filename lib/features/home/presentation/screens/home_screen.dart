import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../app/theme/providers/auth_provider.dart';
import '../../../../core/constants/app_features.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/child_chip.dart';
import '../../../../shared/widgets/custom_appbar.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../../../shared/widgets/notification_permission_banner.dart';
import '../../../attendance/provider/attendance_provider.dart';
import '../../../auth/data/services/plan_feature_service.dart';
import '../../../chat/providers/conversations_provider.dart';
import '../../../diary/provider/parent_diary_provider.dart';
import '../../../diary/provider/teacher_diary_provider.dart';
import '../../../fees/provider/fees_provider.dart';
import '../../../notifications/providers/notification_provider.dart';
import '../../../results/provider/result_provider.dart';
import '../../../routines/data/models/teacher_routine_model.dart';
import '../../../routines/provider/teacher_routine_provider.dart';
import '../../../students/provider/student_provider.dart';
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
  @override
  void initState() {
    super.initState();
    initializeDateFormatting('en');
    initializeDateFormatting('bn');
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final auth = context.read<AuthProvider>();
      if (auth.isParent) {
        await context.read<StudentProvider>().fetchStudents();
        auth.fetchExtendedProfile();
        auth.refreshPlanFeatures();
        if (!mounted) return;
        context.read<TeachersProvider>().fetchTeachers(refresh: true);
        context.read<AttendanceProvider>().fetchAttendance();
        context.read<FeesProvider>().fetchFees();
        context.read<ResultProvider>().fetchResults();
        final student = context.read<StudentProvider>().selectedStudent;
        if (student != null) {
          final diary = context.read<ParentDiaryProvider>();
          diary.setSelectedStudent(student.studentId);
          diary.fetchDiaries();
        }
      } else if (auth.isTeacher) {
        context.read<TeacherAttendanceProvider>().fetchInitialData();
        context.read<TeacherRoutineProvider>().fetchRoutines();
        context.read<TeacherDiaryProvider>().fetchDiaries(refresh: true);
        auth.refreshPlanFeatures();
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

  String _monthName(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    try {
      return DateFormat.MMMM(locale).format(DateTime.now());
    } catch (_) {
      return DateFormat.MMMM().format(DateTime.now());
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

  Future<void> _openTeacherAttendance() async {
    final provider = context.read<TeacherAttendanceProvider>();
    if (provider.classes.isEmpty) {
      await provider.fetchInitialData();
    }
    if (!mounted) return;
    if (provider.classes.length == 1 && provider.selectedSession != null) {
      final cls = provider.classes.first;
      final session = provider.selectedSession!;
      context.push(
        Uri(
          path: '/teacher-attendance',
          queryParameters: {
            'classId': cls.id.toString(),
            'sessionId': session.id.toString(),
            'className': cls.name,
            'sessionName': session.title,
          },
        ).toString(),
      );
      return;
    }
    ClassSelectionBottomSheet.show(
      context,
      onConfirmed: (selectedClass, selectedSession) {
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
      },
    );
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
          const NotificationPermissionBanner(),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async {
                if (isParent) {
                  await context.read<StudentProvider>().fetchStudents();
                  if (!context.mounted) return;
                  context.read<AttendanceProvider>().fetchAttendance();
                  context.read<FeesProvider>().fetchFees();
                  context.read<ResultProvider>().fetchResults();
                  final student = context
                      .read<StudentProvider>()
                      .selectedStudent;
                  if (student != null) {
                    final diary = context.read<ParentDiaryProvider>();
                    diary.setSelectedStudent(student.studentId);
                    diary.fetchDiaries();
                  }
                  auth.refreshPlanFeatures();
                  context.read<TeachersProvider>().fetchTeachers(refresh: true);
                } else if (auth.isTeacher) {
                  context.read<TeacherAttendanceProvider>().fetchInitialData();
                  context.read<TeacherRoutineProvider>().fetchRoutines();
                  context.read<TeacherDiaryProvider>().fetchDiaries(
                    refresh: true,
                  );
                  auth.refreshPlanFeatures();
                }
                if (!context.mounted) return;
                context.read<NotificationProvider>().fetchUnreadCount();
              },
              child: ListView(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                children: [
                  if (isParent)
                    ..._parentBody(l10n, auth)
                  else
                    ..._teacherBody(l10n, auth),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(AppLocalizations l10n, AuthProvider auth, bool isParent) {
    final statusBarHeight = MediaQuery.of(context).padding.top;
    final name = auth.currentUser?.name ?? '';
    final greeting = _greeting(l10n);
    final title = isParent || name.isEmpty ? greeting : '$greeting, $name';
    final portal = isParent
        ? l10n.translate('parent_portal')
        : l10n.translate('teacher_portal');

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.w, statusBarHeight + 16.h, 16.w, 12.h),
      color: AppColors.pageOf(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                          letterSpacing: -0.4,
                          color: AppColors.inkOf(context),
                        ),
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      '·',
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.mutedOf(context),
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      _shortDate(context),
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.mutedOf(context),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  portal,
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
          SizedBox(width: 12.w),
          if (AppFeatures.chatEnabled)
            Consumer<ConversationsProvider>(
              builder: (context, conversations, _) {
                return IconAction(
                  icon: Icons.chat_bubble_outline,
                  onTap: () => context.push('/conversations'),
                );
              },
            ),
          Consumer<NotificationProvider>(
            builder: (context, provider, _) {
              return _NoticeButton(
                count: provider.unreadCount,
                onTap: () => context.push('/notifications'),
              );
            },
          ),
        ],
      ),
    );
  }

  List<Widget> _parentBody(AppLocalizations l10n, AuthProvider auth) {
    return [
      const ChildChip(),
      SizedBox(height: 24.h),
      AppSectionHeader(
        title: l10n.translate('today_overview'),
        trailing: '${_monthName(context)} ${l10n.translate('month_summary')}',
      ),
      SizedBox(height: 12.h),
      _parentMetrics(l10n),
      SizedBox(height: 24.h),
      AppSectionHeader(
        title: l10n.translate('all_features'),
        trailing: l10n.translate('quick_access'),
      ),
      SizedBox(height: 12.h),
      _parentRecords(l10n, auth),
    ];
  }

  Widget _parentMetrics(AppLocalizations l10n) {
    return Consumer4<
      StudentProvider,
      AttendanceProvider,
      FeesProvider,
      ResultProvider
    >(
      builder: (context, students, attendance, fees, results, _) {
        final studentId = students.selectedStudent?.studentId;
        String attendanceValue = '--';
        String feesValue = '--';
        String resultValue = '--';
        String? resultCaption;
        var unpaid = 0;

        if (studentId != null && attendance.data != null) {
          for (final child in attendance.data!.childrenAttendance) {
            if (child.studentId == studentId) {
              attendanceValue = child.summary.attendanceRate;
              break;
            }
          }
        }
        if (studentId != null && fees.data != null) {
          for (final child in fees.data!.childrenFees) {
            if (child.studentId == studentId) {
              unpaid = child.monthlyBreakdown.where((m) => !m.isPaid).length;
              feesValue = unpaid.toString();
              break;
            }
          }
        }
        if (studentId != null && results.resultResponse != null) {
          for (final child in results.resultResponse!.childrenResults) {
            if (child.studentId == studentId && child.exams.isNotEmpty) {
              final latest = child.exams.last;
              resultValue = latest.averageGpa.toStringAsFixed(2);
              resultCaption = latest.examName;
              break;
            }
          }
        }

        return SizedBox(
          height: 132.h,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: AppMetricCard(
                  icon: Icons.event_available_outlined,
                  label: l10n.translate('attendance_metric'),
                  value: attendanceValue,
                  onTap: () => _openParentRoute('/attendance'),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: AppMetricCard(
                  icon: Icons.payments_outlined,
                  label: l10n.translate('fees_due'),
                  value: feesValue,
                  warning: unpaid > 0,
                  badge: unpaid > 0 ? l10n.translate('due_badge') : null,
                  onTap: () => _openParentRoute('/fees'),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: AppMetricCard(
                  icon: Icons.workspace_premium_outlined,
                  label: l10n.translate('latest_result'),
                  value: resultValue,
                  caption: resultCaption,
                  onTap: () => _openParentRoute('/results'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _parentRecords(AppLocalizations l10n, AuthProvider auth) {
    return Consumer5<
      StudentProvider,
      AttendanceProvider,
      FeesProvider,
      ParentDiaryProvider,
      TeachersProvider
    >(
      builder: (context, students, attendance, fees, diaries, teachers, _) {
        final studentId = students.selectedStudent?.studentId;
        var diarySubtitle = l10n.translate('diary_notes_hint');
        var attendanceSubtitle = l10n.translate('attendance_record_hint');
        var feesSubtitle = l10n.translate('fees_status_hint');

        if (diaries.currentStudentDiaries.isNotEmpty) {
          diarySubtitle =
              '${diaries.currentStudentDiaries.length} ${l10n.translate('diary')}';
        }
        if (studentId != null && attendance.data != null) {
          for (final child in attendance.data!.childrenAttendance) {
            if (child.studentId == studentId) {
              attendanceSubtitle =
                  '${child.summary.present} / ${child.summary.totalRecords}';
              break;
            }
          }
        }
        if (studentId != null && fees.data != null) {
          for (final child in fees.data!.childrenFees) {
            if (child.studentId == studentId) {
              final unpaid = child.monthlyBreakdown
                  .where((m) => !m.isPaid)
                  .length;
              feesSubtitle = unpaid == 0
                  ? l10n.translate('no_unpaid_fees')
                  : '$unpaid ${l10n.translate('unpaid_months')}';
              break;
            }
          }
        }

        return AppActionGrid(
          tiles: [
            AppActionTile(
              icon: Icons.menu_book_outlined,
              label: l10n.translate('diary'),
              subtitle: diarySubtitle,
              onTap: () => _openParentRoute('/parent/diaries'),
            ),
            AppActionTile(
              icon: Icons.event_available_outlined,
              label: l10n.translate('attendance'),
              subtitle: attendanceSubtitle,
              onTap: () => _openParentRoute('/attendance'),
            ),
            AppActionTile(
              icon: Icons.receipt_long_outlined,
              label: l10n.translate('fees'),
              subtitle: feesSubtitle,
              onTap: () => _openParentRoute('/fees'),
            ),
            AppActionTile(
              icon: Icons.workspace_premium_outlined,
              label: l10n.translate('result'),
              subtitle: l10n.translate('result_latest_hint'),
              onTap: () => _openParentRoute('/results'),
            ),
            AppActionTile(
              icon: Icons.calendar_view_week_outlined,
              label: l10n.translate('class_routine'),
              subtitle: l10n.translate('routine_week_hint'),
              onTap: () => _openParentRoute('/routines'),
            ),
            AppActionTile(
              icon: Icons.assignment_outlined,
              label: l10n.translate('exam_routine'),
              subtitle: l10n.translate('exam_dates_hint'),
              onTap: () => _openParentRoute('/exam-routines'),
            ),
            AppActionTile(
              icon: Icons.library_books_outlined,
              label: l10n.translate('books'),
              subtitle: l10n.translate('books_hint'),
              onTap: () => _openParentRoute('/books'),
            ),
            if (auth.isPlanFeatureAvailable(PlanFeature.leaveManagement))
              AppActionTile(
                icon: Icons.event_busy_outlined,
                label: l10n.translate('child_leave'),
                subtitle: l10n.translate('leave_apply_hint'),
                onTap: () => _openParentRoute('/parent/leaves'),
              ),
            if (teachers.canShowParentDirectory)
              AppActionTile(
                icon: Icons.school_outlined,
                label: l10n.translate('teachers_directory'),
                subtitle: l10n.translate('teachers_hint'),
                onTap: () => context.push('/teachers'),
              ),
          ],
        );
      },
    );
  }

  List<Widget> _teacherBody(AppLocalizations l10n, AuthProvider auth) {
    return [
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
              onPressed: _openTeacherAttendance,
            );
          }
          final className = next.routineClass?.name ?? '';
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
            onPressed: _openTeacherAttendance,
          );
        },
      ),
      SizedBox(height: 24.h),
      AppSectionHeader(
        title: l10n.translate('today_overview'),
        trailing: l10n.translate('daily_overview'),
      ),
      SizedBox(height: 12.h),
      _teacherMetrics(l10n),
      SizedBox(height: 24.h),
      AppSectionHeader(
        title: l10n.translate('teaching_tools'),
        trailing: l10n.translate('quick_access'),
      ),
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

        return SizedBox(
          height: 132.h,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: AppMetricCard(
                  icon: Icons.schedule_outlined,
                  label: l10n.translate('classes_today_label'),
                  value: routines.isLoading && routines.routines.isEmpty
                      ? '--'
                      : todayCount.toString(),
                  onTap: () => context.push('/teacher/routines'),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: AppMetricCard(
                  icon: Icons.how_to_reg_outlined,
                  label: l10n.translate('assigned_classes'),
                  value: attendance.isLoading && classCount == 0
                      ? '--'
                      : classCount.toString(),
                  onTap: _openTeacherAttendance,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: AppMetricCard(
                  icon: Icons.menu_book_outlined,
                  label: l10n.translate('diaries_metric'),
                  value: diaries.isLoading && diaryCount == 0
                      ? '--'
                      : diaryCount.toString(),
                  warning: drafts > 0,
                  badge: drafts > 0 ? l10n.translate('open_badge') : null,
                  onTap: () => context.push('/teacher/diaries'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _teacherTools(AppLocalizations l10n, AuthProvider auth) {
    return Consumer<TeacherRoutineProvider>(
      builder: (context, routines, _) {
        final todayName = DateFormat('EEEE', 'en').format(DateTime.now());
        final todayCount = routines.getRoutinesForDay(todayName).length;
        final routineSubtitle = todayCount == 0
            ? l10n.translate('no_periods_today')
            : '$todayCount ${l10n.translate('periods_today_suffix')}';

        return AppActionGrid(
          tiles: [
            AppActionTile(
              icon: Icons.event_available_outlined,
              label: l10n.translate('attendance'),
              subtitle: l10n.translate('mark_daily'),
              onTap: _openTeacherAttendance,
            ),
            AppActionTile(
              icon: Icons.menu_book_outlined,
              label: l10n.translate('class_diary'),
              subtitle: l10n.translate('post_homework'),
              onTap: () => context.push('/teacher/diaries'),
            ),
            AppActionTile(
              icon: Icons.quiz_outlined,
              label: l10n.translate('question_bank'),
              subtitle: l10n.translate('browse_questions'),
              onTap: () => context.push('/question-bank'),
            ),
            AppActionTile(
              icon: Icons.calendar_view_week_outlined,
              label: l10n.translate('my_routine'),
              subtitle: routineSubtitle,
              onTap: () => context.push('/teacher/routines'),
            ),
            AppActionTile(
              icon: Icons.badge_outlined,
              label: l10n.translate('my_attendance'),
              subtitle: l10n.translate('view_records'),
              onTap: () => context.push('/teacher-attendance-management'),
            ),
            if (auth.isPlanFeatureAvailable(PlanFeature.smartAttendance))
              AppActionTile(
                icon: Icons.qr_code_scanner,
                label: l10n.translate('qr_attendance'),
                subtitle: l10n.translate('qr_attendance_hint'),
                onTap: () => context.push('/teacher/smart-attendance'),
              ),
            if (auth.isPlanFeatureAvailable(PlanFeature.leaveManagement))
              AppActionTile(
                icon: Icons.event_busy_outlined,
                label: l10n.translate('my_leave'),
                subtitle: l10n.translate('leave_apply_hint'),
                onTap: () => context.push('/teacher/leaves'),
              ),
            AppActionTile(
              icon: Icons.family_restroom_outlined,
              label: l10n.translate('parents_directory'),
              subtitle: l10n.translate('parents_hint'),
              onTap: () => context.push('/parents'),
            ),
          ],
        );
      },
    );
  }
}

/// Circular notice button used on the home header.
class _NoticeButton extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _NoticeButton({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: AppColors.surfaceOf(context),
      shape: CircleBorder(side: BorderSide(color: AppColors.borderOf(context))),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40.w,
          height: 40.w,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.notifications_outlined,
                size: 20.sp,
                color: AppColors.inkOf(context),
              ),
              if (count > 0)
                Positioned(
                  top: 8.h,
                  right: 9.w,
                  child: Container(
                    width: 8.w,
                    height: 8.w,
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? AppColors.surfaceDark : AppColors.white,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
