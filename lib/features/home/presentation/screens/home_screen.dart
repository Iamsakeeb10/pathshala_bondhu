import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../app/theme/providers/auth_provider.dart';
import '../../../../core/constants/app_features.dart';
import '../../../../core/providers/notification_permission_provider.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../shared/localization/app_localizations.dart';
import '../../../../shared/utils/app_colors.dart';
import '../../../../shared/widgets/app_list_row.dart';
import '../../../../shared/widgets/child_chip.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../../attendance/provider/attendance_provider.dart';
import '../../../chat/providers/conversations_provider.dart';
import '../../../diary/provider/parent_diary_provider.dart';
import '../../../fees/provider/fees_provider.dart';
import '../../../notifications/providers/notification_provider.dart';
import '../../../results/provider/result_provider.dart';
import '../../../students/provider/student_provider.dart';
import '../../../teacher_attendance/provider/teacher_attendance_provider.dart';
import '../../../teacher_attendance/ui/widgets/class_selection_bottom_sheet.dart';

/// Role-based home: a daily brief for parents, today's work for teachers.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final auth = context.read<AuthProvider>();
      if (auth.isParent) {
        await context.read<StudentProvider>().fetchStudents();
        auth.fetchExtendedProfile();
        if (!mounted) return;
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
      }
      if (!mounted) return;
      context.read<NotificationProvider>().fetchUnreadCount();
      _checkAndRequestNotificationPermission();
    });
  }

  Future<void> _checkAndRequestNotificationPermission() async {
    if (!Platform.isAndroid) {
      NotificationService.requestPermission();
      return;
    }
    final provider = context.read<NotificationPermissionProvider>();
    if (provider.shouldShowInitialPrompt()) {
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      await provider.requestPermission();
    }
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
        Uri(path: '/parent/diaries', queryParameters: {'studentId': id})
            .toString(),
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = context.watch<AuthProvider>();
    final isParent = auth.isParent;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            if (isParent) {
              await context.read<StudentProvider>().fetchStudents();
              if (!context.mounted) return;
              context.read<AttendanceProvider>().fetchAttendance();
              context.read<FeesProvider>().fetchFees();
              context.read<ResultProvider>().fetchResults();
            }
            if (!context.mounted) return;
            context.read<NotificationProvider>().fetchUnreadCount();
          },
          child: ListView(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            children: [
              _header(l10n, auth),
              SizedBox(height: 16.h),
              if (isParent) ..._parentBody(l10n) else ..._teacherBody(l10n),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(AppLocalizations l10n, AuthProvider auth) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting(l10n),
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.mutedOf(context),
                ),
              ),
              Text(
                auth.currentUser?.name ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkOf(context),
                ),
              ),
            ],
          ),
        ),
        if (AppFeatures.chatEnabled)
          Consumer<ConversationsProvider>(
            builder: (context, conversations, _) {
              return IconButton(
                onPressed: () => context.push('/conversations'),
                icon: Badge(
                  isLabelVisible: conversations.totalUnreadCount > 0,
                  label: Text('${conversations.totalUnreadCount}'),
                  child: const Icon(Icons.chat_bubble_outline),
                ),
              );
            },
          ),
        Consumer<NotificationProvider>(
          builder: (context, provider, _) {
            return IconButton(
              onPressed: () => context.push('/notifications'),
              icon: Badge(
                isLabelVisible: provider.unreadCount > 0,
                backgroundColor: AppColors.error,
                label: Text('${provider.unreadCount}'),
                child: Icon(
                  Icons.notifications_outlined,
                  color: AppColors.inkOf(context),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  List<Widget> _parentBody(AppLocalizations l10n) {
    return [
      const ChildChip(),
      SizedBox(height: 20.h),
      Text(
        l10n.translate('today_overview'),
        style: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.mutedOf(context),
        ),
      ),
      SizedBox(height: 8.h),
      _parentSummary(l10n),
      SizedBox(height: 20.h),
      Text(
        l10n.translate('all_features'),
        style: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.mutedOf(context),
        ),
      ),
      SizedBox(height: 8.h),
      _featureList([
        _Feature(Icons.menu_book_outlined, l10n.translate('diary'), () {
          _openParentRoute('/parent/diaries');
        }),
        _Feature(Icons.event_available_outlined, l10n.translate('attendance'), () {
          _openParentRoute('/attendance');
        }),
        _Feature(Icons.payments_outlined, l10n.translate('fees'), () {
          _openParentRoute('/fees');
        }),
        _Feature(Icons.workspace_premium_outlined, l10n.translate('result'), () {
          _openParentRoute('/results');
        }),
        _Feature(Icons.calendar_view_week_outlined, l10n.translate('class_routine'), () {
          _openParentRoute('/routines');
        }),
        _Feature(Icons.assignment_outlined, l10n.translate('exam_routine'), () {
          _openParentRoute('/exam-routines');
        }),
        _Feature(Icons.library_books_outlined, l10n.translate('books'), () {
          _openParentRoute('/books');
        }),
        _Feature(Icons.school_outlined, l10n.translate('teachers_directory'), () {
          context.push('/teachers');
        }),
      ]),
    ];
  }

  Widget _parentSummary(AppLocalizations l10n) {
    return Consumer4<
      StudentProvider,
      AttendanceProvider,
      FeesProvider,
      ResultProvider
    >(
      builder: (context, students, attendance, fees, results, _) {
        final studentId = students.selectedStudent?.studentId;
        String attendanceValue = '—';
        String feesValue = '—';
        String resultValue = '—';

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
              final unpaid = child.monthlyBreakdown
                  .where((m) => !m.isPaid)
                  .length;
              feesValue = unpaid == 0
                  ? l10n.translate('no_unpaid_fees')
                  : '$unpaid ${l10n.translate('unpaid_months')}';
              break;
            }
          }
        }
        if (studentId != null && results.resultResponse != null) {
          for (final child in results.resultResponse!.childrenResults) {
            if (child.studentId == studentId && child.exams.isNotEmpty) {
              resultValue = child.exams.first.examName;
              break;
            }
          }
        }

        return Container(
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
                icon: Icons.event_available_outlined,
                title: l10n.translate('this_month_attendance'),
                subtitle: attendanceValue,
                onTap: () => _openParentRoute('/attendance'),
              ),
              Divider(height: 1, color: AppColors.border),
              AppListRow(
                icon: Icons.payments_outlined,
                title: l10n.translate('unpaid_fees'),
                subtitle: feesValue,
                onTap: () => _openParentRoute('/fees'),
              ),
              Divider(height: 1, color: AppColors.border),
              AppListRow(
                icon: Icons.workspace_premium_outlined,
                title: l10n.translate('latest_result'),
                subtitle: resultValue,
                onTap: () => _openParentRoute('/results'),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _teacherBody(AppLocalizations l10n) {
    return [
      GradientButton(
        text: l10n.translate('mark_class_attendance'),
        icon: Icons.fact_check_outlined,
        onPressed: _openTeacherAttendance,
      ),
      SizedBox(height: 16.h),
      _featureList([
        _Feature(Icons.edit_note_outlined, l10n.translate('write_diary'), () {
          context.push('/teacher/diaries/create');
        }),
        _Feature(Icons.schedule_outlined, l10n.translate('today_routine'), () {
          context.push('/teacher/routines');
        }),
        _Feature(Icons.badge_outlined, l10n.translate('my_attendance'), () {
          context.push('/teacher-attendance-management');
        }),
        _Feature(Icons.quiz_outlined, l10n.translate('question_bank'), () {
          context.push('/question-bank');
        }),
        _Feature(Icons.groups_outlined, l10n.translate('teachers_directory'), () {
          context.push('/teachers');
        }),
        _Feature(
          Icons.family_restroom_outlined,
          l10n.translate('parents_directory'),
          () => context.push('/parents'),
        ),
      ]),
    ];
  }

  Widget _featureList(List<_Feature> features) {
    return Container(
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
          for (var i = 0; i < features.length; i++) ...[
            AppListRow(
              icon: features[i].icon,
              title: features[i].label,
              onTap: features[i].onTap,
            ),
            if (i != features.length - 1)
              Divider(height: 1, color: AppColors.border),
          ],
        ],
      ),
    );
  }
}

class _Feature {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  _Feature(this.icon, this.label, this.onTap);
}
