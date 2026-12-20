import 'admin_access_policy.dart';

const List<String> adminStudentsModules = [
  'students',
  'students_admissions',
  'students & admissions',
  'admissions',
];

const List<String> adminParentsModules = [
  'parents',
  'parent',
  'parent_management',
  'parentmanagement',
  'parent management',
];

bool canAdminAction(
  AdminAccessPolicy policy,
  List<String> modules,
  AdminAction action,
) {
  final access = policy.session.access;
  if (access == null) return true;
  final permissions = AdminPermissions(access.permissions);
  if (permissions.modules.isEmpty) return false;
  return permissions.matchesModule(modules, action);
}

bool canManageStudents(AdminAccessPolicy policy, AdminAction action) =>
    canAdminAction(policy, adminStudentsModules, action);

bool canManageParents(AdminAccessPolicy policy, AdminAction action) =>
    canAdminAction(policy, adminParentsModules, action);

const List<String> adminFeesModules = [
  'fee_collection',
  'feecollection',
  'fees',
  'fee',
  'monthly_fees',
  'monthlyfees',
  'fee collection',
];

const List<String> adminFinanceModules = [
  'expenses_finance',
  'expensesfinance',
  'expenses',
  'finances',
  'finance',
  'income_expense',
  'accounting',
  'expenses & finance',
];

const List<String> adminNotificationsModules = [
  'sms_notifications',
  'smsnotifications',
  'notifications',
  'notification',
  'sms',
  'sms & notifications',
];

bool canManageFees(AdminAccessPolicy policy, AdminAction action) =>
    canAdminAction(policy, adminFeesModules, action);

bool canManageFinances(AdminAccessPolicy policy, AdminAction action) =>
    canAdminAction(policy, adminFinanceModules, action);

bool canSendNotifications(AdminAccessPolicy policy, AdminAction action) =>
    canAdminAction(policy, adminNotificationsModules, action);

const List<String> adminStudentAttendanceModules = [
  'student_attendance',
  'studentattendance',
  'attendance',
  'student attendance',
];

const List<String> adminTeacherAttendanceModules = [
  'teacher_attendance',
  'teacherattendance',
  'attendance',
  'teacher attendance',
];

const List<String> adminLeaveModules = [
  'leave_management',
  'leavemanagement',
  'leaves',
  'leave',
  'leave management',
];

bool canManageStudentAttendance(AdminAccessPolicy policy, AdminAction action) =>
    canAdminAction(policy, adminStudentAttendanceModules, action);

bool canManageTeacherAttendance(AdminAccessPolicy policy, AdminAction action) =>
    canAdminAction(policy, adminTeacherAttendanceModules, action);

bool canManageLeaves(AdminAccessPolicy policy, AdminAction action) =>
    canAdminAction(policy, adminLeaveModules, action);

bool canViewNotifications(AdminAccessPolicy policy) {
  if (!canSendNotifications(policy, AdminAction.view)) return false;
  if (policy.isRouteDenied('/admin/notifications') &&
      policy.isRouteDenied('/admin/notifications/history') &&
      policy.isRouteDenied('/admin/notifications/send')) {
    return false;
  }
  if (!policy.features.matchesAny(const [
    'sms_notifications',
    'SMS & notifications',
    'notifications',
  ])) {
    return false;
  }
  return true;
}
