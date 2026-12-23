import '../constants/user_role.dart';

class RouteGuard {
  RouteGuard._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String admin = '/admin';

  static String homeForRole(UserRole? role) {
    return role == UserRole.admin ? admin : dashboard;
  }

  static String? redirect({
    required bool hasToken,
    required UserRole? role,
    required String location,
  }) {
    if (location == splash || location == onboarding) return null;

    final isLogin = location == login;
    if (!hasToken) return isLogin ? null : login;
    if (isLogin) return homeForRole(role);

    final isAdmin = role == UserRole.admin;
    final isAdminLocation = location == admin || location.startsWith('$admin/');

    final isSharedSettings =
        location == '/settings' ||
        location.startsWith('/settings/') ||
        location == '/notification-settings';
    if (isAdmin && !isAdminLocation && !isSharedSettings) return admin;
    if (!isAdmin && isAdminLocation) return dashboard;

    final isTeacherLocation =
        location == '/teacher' ||
        location.startsWith('/teacher/') ||
        location == '/teacher-attendance' ||
        location.startsWith('/teacher-attendance/') ||
        location == '/teacher-attendance-management' ||
        location == '/question-bank' ||
        location.startsWith('/question-bank/');

    final isParentLocation =
        location == '/parent' ||
        location.startsWith('/parent/') ||
        location == '/books' ||
        location == '/routines' ||
        location == '/exam-routines' ||
        location == '/attendance' ||
        location == '/fees' ||
        location == '/results';

    if (role == UserRole.parent && isTeacherLocation) return dashboard;
    if (role == UserRole.teacher && isParentLocation) return dashboard;
    return null;
  }
}
