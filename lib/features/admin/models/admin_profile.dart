import 'admin_json.dart';

/// Account details returned by `GET /v1/admin/profile`.
class AdminProfile {
  final String id;
  final String name;
  final String? email;
  final String? avatarUrl;
  final List<String> roles;

  const AdminProfile({
    this.id = '',
    this.name = '',
    this.email,
    this.avatarUrl,
    this.roles = const [],
  });

  factory AdminProfile.fromJson(
    dynamic value, {
    String? fallbackName,
    String? fallbackEmail,
  }) {
    final root = AdminJson.map(value);
    final source = AdminJson.firstMap(root, const [
      'user',
      'profile',
      'account',
    ]);
    final user = source.isEmpty ? root : source;

    final rawRoles = user['roles'] ?? root['roles'];
    final roles = <String>[];
    if (rawRoles is Iterable) {
      for (final item in rawRoles) {
        if (item is Map) {
          final name = AdminJson.firstString(AdminJson.map(item), const [
            'name',
            'role',
          ]);
          if (name != null) roles.add(name);
        } else if (item != null && item.toString().trim().isNotEmpty) {
          roles.add(item.toString().trim());
        }
      }
    } else if (rawRoles is String && rawRoles.trim().isNotEmpty) {
      roles.add(rawRoles.trim());
    }

    final role = AdminJson.firstString(user, const ['role']);
    if (role != null && !roles.contains(role)) roles.add(role);

    return AdminProfile(
      id: AdminJson.firstString(user, const ['id']) ?? '',
      name:
          AdminJson.firstString(user, const ['name', 'full_name']) ??
          fallbackName?.trim() ??
          '',
      email:
          AdminJson.firstString(user, const ['email']) ??
          (fallbackEmail?.trim().isNotEmpty == true
              ? fallbackEmail!.trim()
              : null),
      avatarUrl: AdminJson.firstString(user, const [
        'avatar_url',
        'avatarUrl',
        'avatar',
      ]),
      roles: roles,
    );
  }
}
