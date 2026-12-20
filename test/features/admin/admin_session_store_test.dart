import 'package:flutter_test/flutter_test.dart';
import 'package:pathshala_bondhu/features/admin/data/admin_session_store.dart';
import 'package:pathshala_bondhu/features/admin/models/admin_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('saves, reads, and clears the cached admin session', () async {
    const session = AdminSession(
      user: AdminUser(
        id: '1',
        name: 'School Manager',
        email: 'manager@example.com',
        roles: ['school-admin'],
      ),
      school: AdminSchool(id: '1', name: 'Demo School', isActive: true),
      features: {'student_attendance'},
      menu: [
        AdminMenuItem(
          type: 'link',
          label: 'Dashboard',
          apiPath: '/api/v1/admin/dashboard',
        ),
      ],
    );

    expect(await AdminSessionStore.save(session), isTrue);

    final restored = await AdminSessionStore.read();
    expect(restored, isNotNull);
    expect(restored!.user.name, 'School Manager');
    expect(restored.school.name, 'Demo School');
    expect(restored.features, {'student_attendance'});
    expect(restored.menu.single.label, 'Dashboard');

    await AdminSessionStore.clear();
    expect(await AdminSessionStore.read(), isNull);
  });

  test('returns null and removes corrupted cache', () async {
    SharedPreferences.setMockInitialValues({
      AdminSessionStore.cacheKey: '{not valid json',
    });

    expect(await AdminSessionStore.read(), isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey(AdminSessionStore.cacheKey), isFalse);
  });
}
