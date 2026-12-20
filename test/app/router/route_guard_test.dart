import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/app/constants/user_role.dart';
import 'package:pathshala_bondhu/app/router/route_guard.dart';

void main() {
  group('RouteGuard.redirect', () {
    test('allows splash, onboarding, and login without a token', () {
      expect(
        RouteGuard.redirect(
          hasToken: false,
          role: null,
          location: RouteGuard.splash,
        ),
        isNull,
      );
      expect(
        RouteGuard.redirect(
          hasToken: false,
          role: null,
          location: RouteGuard.onboarding,
        ),
        isNull,
      );
      expect(
        RouteGuard.redirect(
          hasToken: false,
          role: null,
          location: RouteGuard.login,
        ),
        isNull,
      );
    });

    test('sends guests from protected routes to login', () {
      expect(
        RouteGuard.redirect(
          hasToken: false,
          role: null,
          location: RouteGuard.dashboard,
        ),
        RouteGuard.login,
      );
      expect(
        RouteGuard.redirect(
          hasToken: false,
          role: null,
          location: RouteGuard.admin,
        ),
        RouteGuard.login,
      );
    });

    test('sends signed-in users from login to their role home', () {
      expect(
        RouteGuard.redirect(
          hasToken: true,
          role: UserRole.admin,
          location: RouteGuard.login,
        ),
        RouteGuard.admin,
      );
      expect(
        RouteGuard.redirect(
          hasToken: true,
          role: UserRole.teacher,
          location: RouteGuard.login,
        ),
        RouteGuard.dashboard,
      );
      expect(
        RouteGuard.redirect(
          hasToken: true,
          role: UserRole.parent,
          location: RouteGuard.login,
        ),
        RouteGuard.dashboard,
      );
    });

    test('keeps admins inside admin routes', () {
      expect(
        RouteGuard.redirect(
          hasToken: true,
          role: UserRole.admin,
          location: RouteGuard.admin,
        ),
        isNull,
      );
      expect(
        RouteGuard.redirect(
          hasToken: true,
          role: UserRole.admin,
          location: '/admin/students',
        ),
        isNull,
      );
      expect(
        RouteGuard.redirect(
          hasToken: true,
          role: UserRole.admin,
          location: RouteGuard.dashboard,
        ),
        RouteGuard.admin,
      );
      expect(
        RouteGuard.redirect(
          hasToken: true,
          role: UserRole.admin,
          location: '/settings',
        ),
        isNull,
      );
    });

    test('keeps non-admin users out of admin routes', () {
      for (final role in [UserRole.parent, UserRole.teacher, null]) {
        expect(
          RouteGuard.redirect(
            hasToken: true,
            role: role,
            location: RouteGuard.admin,
          ),
          RouteGuard.dashboard,
        );
        expect(
          RouteGuard.redirect(
            hasToken: true,
            role: role,
            location: '/admin/students',
          ),
          RouteGuard.dashboard,
        );
      }
    });

    test('keeps non-admin users on ordinary app routes', () {
      expect(
        RouteGuard.redirect(
          hasToken: true,
          role: UserRole.teacher,
          location: RouteGuard.dashboard,
        ),
        isNull,
      );
      expect(
        RouteGuard.redirect(
          hasToken: true,
          role: UserRole.parent,
          location: '/fees',
        ),
        isNull,
      );
    });
  });

  test('homeForRole selects admin or dashboard', () {
    expect(RouteGuard.homeForRole(UserRole.admin), RouteGuard.admin);
    expect(RouteGuard.homeForRole(UserRole.teacher), RouteGuard.dashboard);
    expect(RouteGuard.homeForRole(UserRole.parent), RouteGuard.dashboard);
    expect(RouteGuard.homeForRole(null), RouteGuard.dashboard);
  });
}
