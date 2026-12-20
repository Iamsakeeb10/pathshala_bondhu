import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_session.dart';

Map<String, dynamic> _sampleAdminData() {
  return {
    'user': {
      'id': 1,
      'name': 'School Manager',
      'email': 'school.manager@example.com',
      'avatar_url': null,
      'roles': ['school-admin'],
    },
    'school': {
      'id': 1,
      'name': 'Pathshala Demo School',
      'email': null,
      'phone': '01700000000',
      'address': 'Mirpur, Dhaka',
      'logo_url': null,
      'is_active': true,
    },
    'features': ['student_attendance', 'smart_attendance'],
    'access': null,
    'menu': [
      {
        'type': 'link',
        'label': 'Dashboard',
        'icon': 'bi-speedometer2',
        'children': [],
        'api_path': '/api/v1/admin/dashboard',
      },
      {'type': 'divider', 'label': null},
    ],
  };
}

void main() {
  test('parses documented admin /me envelope', () {
    final session = AdminSession.tryParse({
      'success': true,
      'data': _sampleAdminData(),
    });

    expect(session, isNotNull);
    expect(session!.user.id, '1');
    expect(session.user.name, 'School Manager');
    expect(session.user.roles, ['school-admin']);
    expect(session.school.name, 'Pathshala Demo School');
    expect(session.school.isActive, isTrue);
    expect(session.features, {'student_attendance', 'smart_attendance'});
    expect(session.access, isNull);
    expect(session.canSeeFinance, isTrue);
    expect(session.menu, hasLength(2));
    expect(session.menu.first.isLink, isTrue);
    expect(session.menu.first.apiPath, '/api/v1/admin/dashboard');
    expect(session.menu.last.isDivider, isTrue);
  });

  test('parses staff access and permissions', () {
    final data = _sampleAdminData();
    data['access'] = {
      'role': {'name': 'Principal'},
      'permissions': {
        'students': ['view', 'create', 'edit'],
        'fees': {'view': true, 'delete': false},
        'notices': 'view, create',
      },
      'see_finance': false,
      'denied_routes': ['/api/v1/admin/settings'],
    };

    final session = AdminSession.fromJson(data);
    final access = session.access!;

    expect(access.role, 'Principal');
    expect(access.permissions['students'], {'view', 'create', 'edit'});
    expect(access.permissions['fees'], {'view'});
    expect(access.permissions['notices'], {'view', 'create'});
    expect(access.seeFinance, isFalse);
    expect(access.deniedRoutes, ['/api/v1/admin/settings']);
    expect(session.canSeeFinance, isFalse);
  });

  test('round-trips cached session without a token', () {
    final session = AdminSession.fromJson(_sampleAdminData());
    final encoded = jsonEncode(session.toJson());

    expect(encoded.contains('token'), isFalse);
    final restored = AdminSession.tryParse(encoded);

    expect(restored, isNotNull);
    expect(restored!.user.name, session.user.name);
    expect(restored.school.name, session.school.name);
    expect(restored.features, session.features);
    expect(restored.menu.first.label, 'Dashboard');
  });

  test('tolerates missing and malformed values', () {
    final session = AdminSession.tryParse({'success': true});
    final partial = AdminSession.fromJson({
      'user': {'id': 0, 'name': null, 'roles': null},
      'features': 'student_attendance',
      'access': <String, dynamic>{},
      'menu': [
        {'label': 'No type but link', 'api_path': '/api/v1/admin/fees'},
        'invalid item',
      ],
    });

    expect(session, isNull);
    expect(partial.user.id, '0');
    expect(partial.user.name, '');
    expect(partial.features, {'student_attendance'});
    expect(partial.access, isNull);
    expect(partial.menu, hasLength(1));
    expect(partial.menu.first.type, 'link');

    expect(AdminSession.tryParse('not-json'), isNull);
    expect(AdminSession.tryParse({'success': false}), isNull);
    expect(AdminSession.tryParse(123), isNull);
  });
}
