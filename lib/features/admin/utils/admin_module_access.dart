import 'admin_access_policy.dart';

const List<String> adminStudentsModules = [
  'students',
  'students_admissions',
  'students & admissions',
  'studentsadmissions',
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

bool _matchesFeature(AdminAccessPolicy policy, List<String> names) {
  return policy.features.matchesAny(names);
}

bool canManageStudents(AdminAccessPolicy policy, AdminAction action) =>
    canAdminAction(policy, adminStudentsModules, action);

bool canManageParents(AdminAccessPolicy policy, AdminAction action) =>
    _matchesFeature(policy, const [
      'parents',
      'parent',
      'parent_management',
      'Parent management',
    ]) &&
    canAdminAction(policy, adminParentsModules, action);

const List<String> adminFeesModules = [
  'fee_collection',
  'feecollection',
  'fee collection',
  'fees',
  'fee',
  'monthly_fees',
  'monthlyfees',
];

const List<String> adminFinanceModules = [
  'expenses_finance',
  'expensesfinance',
  'expenses & finance',
  'expenses',
  'expense',
  'finances',
  'finance',
  'income_expense',
  'accounting',
];

const List<String> adminNotificationsModules = [
  'sms_notifications',
  'smsnotifications',
  'sms & notifications',
  'notifications',
  'notification',
  'sms',
  'notices',
];

bool canManageFees(AdminAccessPolicy policy, AdminAction action) {
  if (action != AdminAction.view && !policy.canSeeFinance) return false;
  return _matchesFeature(policy, const [
        'fee_collection',
        'Fee collection',
        'fees',
      ]) &&
      canAdminAction(policy, adminFeesModules, action);
}

bool canManageFinances(AdminAccessPolicy policy, AdminAction action) {
  if (action != AdminAction.view && !policy.canSeeFinance) return false;
  return _matchesFeature(policy, const [
        'expenses_finance',
        'Expenses & finance',
        'expenses',
        'finance',
      ]) &&
      canAdminAction(policy, adminFinanceModules, action);
}

bool canSendNotifications(AdminAccessPolicy policy, AdminAction action) {
  if (!_matchesFeature(policy, const [
    'sms_notifications',
    'SMS & notifications',
    'notifications',
    'sms',
  ])) {
    return false;
  }
  return canAdminAction(policy, adminNotificationsModules, action);
}

const List<String> adminStudentAttendanceModules = [
  'student_attendance',
  'studentattendance',
  'student attendance',
  'attendance',
];

const List<String> adminTeacherAttendanceModules = [
  'teacher_attendance',
  'teacherattendance',
  'teacher attendance',
  'attendance',
];

const List<String> adminLeaveModules = [
  'leave_management',
  'leavemanagement',
  'leave management',
  'leaves',
  'leave',
];

bool canManageStudentAttendance(AdminAccessPolicy policy, AdminAction action) =>
    _matchesFeature(policy, const [
      'student_attendance',
      'Student attendance',
    ]) &&
    canAdminAction(policy, adminStudentAttendanceModules, action);

bool canManageTeacherAttendance(AdminAccessPolicy policy, AdminAction action) =>
    _matchesFeature(policy, const [
      'teacher_attendance',
      'Teacher attendance',
    ]) &&
    canAdminAction(policy, adminTeacherAttendanceModules, action);

bool canManageLeaves(AdminAccessPolicy policy, AdminAction action) =>
    _matchesFeature(policy, const ['leave_management', 'Leave management']) &&
    canAdminAction(policy, adminLeaveModules, action);

const List<String> adminStudentProgressModules = [
  'student_progress',
  'studentprogress',
  'student progress',
  'progress',
];

bool canViewStudentProgress(AdminAccessPolicy policy) =>
    _matchesFeature(policy, const ['student_progress', 'Student progress']) &&
    canAdminAction(policy, adminStudentProgressModules, AdminAction.view);

bool canViewNotifications(AdminAccessPolicy policy) {
  if (!canSendNotifications(policy, AdminAction.view)) return false;
  if (policy.isRouteDenied('/admin/notifications') &&
      policy.isRouteDenied('/admin/notifications/history') &&
      policy.isRouteDenied('/admin/notifications/send')) {
    return false;
  }
  return true;
}

bool canOpenAdminInbox(AdminAccessPolicy policy) {
  if (policy.isRouteDenied('/admin/notifications')) return false;
  if (policy.session.access == null) return true;
  return canViewNotifications(policy) || canViewNotificationHistory(policy);
}

bool canViewNotificationHistory(AdminAccessPolicy policy) {
  if (policy.isRouteDenied('/admin/notifications/history')) return false;
  if (!_matchesFeature(policy, const [
    'sms_notifications',
    'SMS & notifications',
    'notifications',
    'sms',
  ])) {
    return false;
  }
  return canAdminAction(policy, adminNotificationsModules, AdminAction.view);
}
