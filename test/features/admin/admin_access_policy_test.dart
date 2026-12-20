import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_session.dart';
import 'package:pathshala_bondhu/features/admin/utils/admin_access_policy.dart';

import 'package:pathshala_bondhu/features/admin/utils/admin_module_access.dart';

AdminSession _session({
  Set<String> features = const {'fees', 'students', 'Parent management'},
  AdminAccess? access,
  List<AdminMenuItem> menu = const [],
}) {
  return AdminSession(
    user: const AdminUser(id: '1', name: 'User'),
    school: const AdminSchool(id: '1', name: 'School', isActive: true),
    features: features,
    access: access,
    menu: menu,
  );
}

void main() {
  group('AdminPermissions', () {
    test('allows admin and accountant all actions when access is null', () {
      final policy = AdminAccessPolicy(_session());

      expect(policy.can('fees', AdminAction.view), isTrue);
      expect(policy.can('fees', AdminAction.delete), isTrue);
      expect(policy.canSeeFinance, isTrue);
    });

    test('enforces staff permissions and implied view', () {
      final session = _session(
        access: const AdminAccess(
          role: 'Office assistant',
          permissions: {
            'students': {'view', 'create'},
            'notices': {'create'},
          },
          seeFinance: false,
        ),
      );
      final policy = AdminAccessPolicy(session);

      expect(policy.can('students', AdminAction.view), isTrue);
      expect(policy.can('students', AdminAction.create), isTrue);
      expect(policy.can('students', AdminAction.edit), isFalse);
      expect(policy.can('students', AdminAction.delete), isFalse);
      expect(policy.can('notices', AdminAction.view), isTrue);
      expect(policy.can('fees', AdminAction.view), isFalse);
      expect(policy.canSeeFinance, isFalse);
    });
  });

  test('checks plan features and denied routes', () {
    final policy = AdminAccessPolicy(
      _session(
        access: const AdminAccess(
          permissions: {
            'students': {'view'},
          },
          deniedRoutes: ['/api/v1/admin/students/*'],
        ),
      ),
    );

    expect(policy.hasFeature('fees'), isTrue);
    expect(policy.hasFeature('smart_attendance'), isFalse);
    expect(policy.canOpenModule('students', feature: 'students'), isTrue);
    expect(
      policy.canOpenModule(
        'students',
        route: 'https://pathshalabondhu.top/api/v1/admin/students/12?tab=fees',
      ),
      isFalse,
    );
    expect(policy.canOpenModule('fees', feature: 'smart_attendance'), isFalse);
  });

  test(
    'filters home visibility by permissions, features, finance, and menu',
    () {
      final session = _session(
        features: const {'fee_collection', 'leave_management'},
        access: const AdminAccess(
          permissions: {
            'students': {'view'},
            'fee_collection': {'view'},
            'leave_management': {'view'},
          },
          seeFinance: false,
          deniedRoutes: ['/api/v1/admin/leaves'],
        ),
        menu: [
          AdminMenuItem.fromJson({
            'type': 'link',
            'label': 'Students',
            'api_path': '/api/v1/admin/students',
          }),
          AdminMenuItem.fromJson({
            'type': 'link',
            'label': 'Teachers',
            'api_path': '/api/v1/admin/teachers',
          }),
          AdminMenuItem.fromJson({
            'type': 'link',
            'label': 'Student attendance',
            'api_path': '/api/v1/admin/student-attendance',
          }),
          AdminMenuItem.fromJson({
            'type': 'link',
            'label': 'Fees',
            'api_path': '/api/v1/admin/monthly-fees',
          }),
          AdminMenuItem.fromJson({
            'type': 'link',
            'label': 'Leaves',
            'api_path': '/api/v1/admin/leaves',
          }),
        ],
      );
      final policy = AdminAccessPolicy(session);

      expect(policy.canViewStudents, isTrue);
      expect(policy.canViewTeachers, isFalse);
      expect(policy.canViewStudentAttendance, isFalse);
      expect(policy.canViewFees, isFalse);
      expect(policy.canViewIncomeExpense, isFalse);
      expect(policy.canViewLeaves, isFalse);

      final moduleLabels = policy
          .visibleMenuLinks()
          .map((item) => item.label)
          .toList();
      expect(moduleLabels, contains('Students'));
      expect(moduleLabels, isNot(contains('Teachers')));
      expect(moduleLabels, isNot(contains('Student attendance')));
      expect(moduleLabels, isNot(contains('Fees')));
      expect(moduleLabels, isNot(contains('Leaves')));
    },
  );

  test(
    'shows finance only when see_finance and finance access are present',
    () {
      final allowed = AdminAccessPolicy(
        _session(
          features: const {'fee_collection', 'expenses_finance'},
          access: const AdminAccess(
            permissions: {
              'fee_collection': {'view'},
              'expenses_finance': {'view'},
            },
            seeFinance: true,
          ),
          menu: [
            AdminMenuItem.fromJson({
              'type': 'link',
              'label': 'Fees',
              'api_path': '/api/v1/admin/monthly-fees',
            }),
            AdminMenuItem.fromJson({
              'type': 'link',
              'label': 'Expenses',
              'api_path': '/api/v1/admin/expenses',
            }),
          ],
        ),
      );

      expect(allowed.canViewFees, isTrue);
      expect(allowed.canViewIncomeExpense, isTrue);
    },
  );

  test('resolves student and parent access from aliases and menus', () {
    final session = _session(
      features: const {'parent_management'},
      access: const AdminAccess(
        permissions: {
          'students_admissions': {'view', 'create'},
          'parents': {'view', 'edit'},
        },
      ),
      menu: [
        AdminMenuItem.fromJson({
          'type': 'link',
          'label': 'Students',
          'api_path': '/api/v1/admin/students',
        }),
        AdminMenuItem.fromJson({
          'type': 'link',
          'label': 'Parents',
          'api_path': '/api/v1/admin/parents',
        }),
      ],
    );
    final policy = AdminAccessPolicy(session);

    expect(policy.canViewStudents, isTrue);
    expect(policy.canViewParents, isTrue);
    expect(canManageStudents(policy, AdminAction.view), isTrue);
    expect(canManageStudents(policy, AdminAction.create), isTrue);
    expect(canManageStudents(policy, AdminAction.edit), isFalse);
    expect(canManageParents(policy, AdminAction.view), isTrue);
    expect(canManageParents(policy, AdminAction.edit), isTrue);
    expect(canManageParents(policy, AdminAction.create), isFalse);
  });

  test('hides parent area when menu is missing or route is denied', () {
    final parentMenu = AdminMenuItem.fromJson({
      'type': 'link',
      'label': 'Parents',
      'api_path': '/api/v1/admin/parents',
    });
    final withoutParentMenu = AdminAccessPolicy(
      _session(
        access: const AdminAccess(
          permissions: {
            'students': {'view'},
            'parents': {'view'},
          },
        ),
        menu: [
          AdminMenuItem.fromJson({
            'type': 'link',
            'label': 'Students',
            'api_path': '/api/v1/admin/students',
          }),
        ],
      ),
    );
    final deniedParentRoute = AdminAccessPolicy(
      _session(
        access: const AdminAccess(
          permissions: {
            'parents': {'view'},
          },
          deniedRoutes: ['/api/v1/admin/parents/*'],
        ),
        menu: [parentMenu],
      ),
    );
    final allowedParentOnly = AdminAccessPolicy(
      _session(
        access: const AdminAccess(
          permissions: {
            'parent_management': {'view'},
          },
        ),
        menu: [parentMenu],
      ),
    );

    expect(withoutParentMenu.canViewStudents, isTrue);
    expect(withoutParentMenu.canViewParents, isFalse);
    expect(deniedParentRoute.canViewParents, isFalse);
    expect(allowedParentOnly.canViewStudents, isFalse);
    expect(allowedParentOnly.canViewParents, isTrue);
  });

  test('module action helpers allow admins and deny unrelated staff', () {
    final adminPolicy = AdminAccessPolicy(
      _session(
        menu: [
          AdminMenuItem.fromJson({
            'type': 'link',
            'label': 'Parents',
            'api_path': '/api/v1/admin/parents',
          }),
        ],
      ),
    );
    final unrelated = AdminAccessPolicy(
      _session(
        access: const AdminAccess(
          permissions: {
            'notices': {'view'},
          },
        ),
      ),
    );

    expect(adminPolicy.canViewParents, isTrue);
    expect(canManageStudents(adminPolicy, AdminAction.delete), isTrue);
    expect(canManageParents(adminPolicy, AdminAction.create), isTrue);
    expect(canManageStudents(unrelated, AdminAction.view), isFalse);
    expect(canManageParents(unrelated, AdminAction.edit), isFalse);
  });

  test('normalizes admin paths', () {
    expect(
      normalizeAdminPath(
        'https://pathshalabondhu.top/api/v1/admin/dashboard/?x=1',
      ),
      '/admin/dashboard',
    );
    expect(normalizeAdminPath('/api/v1/admin/students/'), '/admin/students');
    expect(normalizeAdminPath('admin/students'), '/admin/students');
    expect(normalizeAdminPath('/api/v1'), '/');
    expect(normalizeAdminPath('/api/v1/admin/students/*'), '/admin/students');
    expect(normalizeAdminPath('  '), '');
  });

  test('filters denied links and empty groups from menu', () {
    final policy = AdminAccessPolicy(
      _session(
        access: const AdminAccess(deniedRoutes: ['/api/v1/admin/students']),
      ),
    );
    final items = [
      AdminMenuItem.fromJson({
        'type': 'link',
        'label': 'Dashboard',
        'api_path': '/api/v1/admin/dashboard',
      }),
      AdminMenuItem.fromJson({'type': 'divider'}),
      AdminMenuItem.fromJson({
        'type': 'group',
        'label': 'People',
        'children': [
          {
            'type': 'link',
            'label': 'Students',
            'api_path': '/api/v1/admin/students',
          },
        ],
      }),
    ];

    final filtered = policy.filterMenu(items);

    expect(filtered, hasLength(2));
    expect(filtered[0].label, 'Dashboard');
    expect(filtered[1].isDivider, isTrue);
  });
}
