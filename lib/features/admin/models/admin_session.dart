import 'dart:convert';

class AdminUser {
  final String id;
  final String name;
  final String? email;
  final String? avatarUrl;
  final List<String> roles;

  const AdminUser({
    required this.id,
    required this.name,
    this.email,
    this.avatarUrl,
    this.roles = const [],
  });

  String get primaryRole => roles.isEmpty ? '' : roles.first;

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    final rawRoles = json['roles'];
    final roles = rawRoles is Iterable
        ? rawRoles
              .where((item) => item != null)
              .map((item) => item.toString().trim())
              .where((item) => item.isNotEmpty)
              .toList(growable: false)
        : rawRoles is String && rawRoles.trim().isNotEmpty
        ? [rawRoles.trim()]
        : const <String>[];

    return AdminUser(
      id: _stringValue(json['id']),
      name: _stringValue(json['name']),
      email: _nullableString(json['email']),
      avatarUrl: _nullableString(
        json['avatar_url'] ?? json['avatarUrl'] ?? json['avatar'],
      ),
      roles: roles,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'avatar_url': avatarUrl,
      'roles': roles,
    };
  }
}

class AdminSchool {
  final String id;
  final String name;
  final String? email;
  final String? phone;
  final String? address;
  final String? logoUrl;
  final bool isActive;

  const AdminSchool({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.address,
    this.logoUrl,
    this.isActive = false,
  });

  factory AdminSchool.fromJson(Map<String, dynamic> json) {
    return AdminSchool(
      id: _stringValue(json['id']),
      name: _stringValue(json['name']),
      email: _nullableString(json['email']),
      phone: _nullableString(json['phone']),
      address: _nullableString(json['address']),
      logoUrl: _nullableString(json['logo_url'] ?? json['logoUrl']),
      isActive: _boolValue(json['is_active'] ?? json['isActive']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'logo_url': logoUrl,
      'is_active': isActive,
    };
  }
}

class AdminAccess {
  final String? role;
  final Map<String, Set<String>> permissions;
  final bool seeFinance;
  final List<String> deniedRoutes;

  const AdminAccess({
    this.role,
    this.permissions = const {},
    this.seeFinance = false,
    this.deniedRoutes = const [],
  });

  factory AdminAccess.fromJson(Map<String, dynamic> json) {
    return AdminAccess(
      role: _roleName(json['role']),
      permissions: _parsePermissions(json['permissions']),
      seeFinance: _boolValue(json['see_finance'] ?? json['seeFinance']),
      deniedRoutes: _stringList(json['denied_routes'] ?? json['deniedRoutes']),
    );
  }

  Map<String, dynamic> toJson() {
    final encodedPermissions = <String, List<String>>{};
    permissions.forEach((module, actions) {
      final sorted = actions.toList()..sort();
      encodedPermissions[module] = sorted;
    });

    return {
      'role': role,
      'permissions': encodedPermissions,
      'see_finance': seeFinance,
      'denied_routes': deniedRoutes,
    };
  }
}

class AdminMenuItem {
  final String type;
  final String? label;
  final String? icon;
  final List<AdminMenuItem> children;
  final String? apiPath;

  const AdminMenuItem({
    required this.type,
    this.label,
    this.icon,
    this.children = const [],
    this.apiPath,
  });

  bool get isDivider => type == 'divider';
  bool get isLink => apiPath != null && apiPath!.isNotEmpty;

  AdminMenuItem copyWith({
    String? type,
    String? label,
    String? icon,
    List<AdminMenuItem>? children,
    String? apiPath,
  }) {
    return AdminMenuItem(
      type: type ?? this.type,
      label: label ?? this.label,
      icon: icon ?? this.icon,
      children: children ?? this.children,
      apiPath: apiPath ?? this.apiPath,
    );
  }

  factory AdminMenuItem.fromJson(Map<String, dynamic> json) {
    final rawType = _stringValue(json['type']).toLowerCase();
    final label = _nullableString(json['label']);
    final rawChildren = json['children'];
    final children = rawChildren is Iterable
        ? rawChildren
              .whereType<Map>()
              .map((item) => AdminMenuItem.fromJson(_mapValue(item)))
              .toList(growable: false)
        : const <AdminMenuItem>[];
    final apiPath = _nullableString(
      json['api_path'] ?? json['apiPath'] ?? json['path'] ?? json['url'],
    );

    final type = rawType.isNotEmpty
        ? rawType
        : label == null && apiPath == null && children.isEmpty
        ? 'divider'
        : 'link';

    return AdminMenuItem(
      type: type,
      label: label,
      icon: _nullableString(json['icon']),
      children: children,
      apiPath: apiPath,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'label': label,
      'icon': icon,
      'children': children.map((item) => item.toJson()).toList(),
      'api_path': apiPath,
    };
  }
}

class AdminSession {
  final AdminUser user;
  final AdminSchool school;
  final Set<String> features;
  final AdminAccess? access;
  final List<AdminMenuItem> menu;

  const AdminSession({
    required this.user,
    required this.school,
    this.features = const {},
    this.access,
    this.menu = const [],
  });

  bool hasFeature(String feature) => features.contains(feature);

  bool get canSeeFinance => access == null || access!.seeFinance;

  factory AdminSession.fromJson(Map<String, dynamic> json) {
    final rawAccess = json['access'];
    return AdminSession(
      user: AdminUser.fromJson(_mapValue(json['user'])),
      school: AdminSchool.fromJson(_mapValue(json['school'])),
      features: _stringSet(json['features']),
      access: rawAccess is Map && rawAccess.isNotEmpty
          ? AdminAccess.fromJson(_mapValue(rawAccess))
          : null,
      menu: _parseMenu(json['menu']),
    );
  }

  Map<String, dynamic> toJson() {
    final sortedFeatures = features.toList()..sort();
    return {
      'user': user.toJson(),
      'school': school.toJson(),
      'features': sortedFeatures,
      'access': access?.toJson(),
      'menu': menu.map((item) => item.toJson()).toList(),
    };
  }

  static AdminSession? tryParse(dynamic raw) {
    dynamic decoded = raw;
    if (decoded is String) {
      try {
        decoded = jsonDecode(decoded);
      } catch (_) {
        return null;
      }
    }
    if (decoded is! Map) return null;

    var map = _mapValue(decoded);
    final nested = map['data'];
    if (nested is Map) {
      map = _mapValue(nested);
    } else if (map['success'] == false && !map.containsKey('user')) {
      return null;
    }

    final hasSessionFields =
        map.containsKey('user') ||
        map.containsKey('school') ||
        map.containsKey('features') ||
        map.containsKey('menu');
    if (!hasSessionFields) return null;

    return AdminSession.fromJson(map);
  }

  static List<AdminMenuItem> _parseMenu(dynamic value) {
    if (value is! Iterable) return const [];
    return value
        .whereType<Map>()
        .map((item) => AdminMenuItem.fromJson(_mapValue(item)))
        .toList(growable: false);
  }
}

Map<String, dynamic> _mapValue(dynamic value) {
  if (value is! Map) return <String, dynamic>{};
  return value.map((key, item) => MapEntry(key.toString(), item));
}

String _stringValue(dynamic value) {
  if (value == null) return '';
  return value.toString().trim();
}

String? _nullableString(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

bool _boolValue(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final normalized = value.trim().toLowerCase();
    if (normalized == 'true' || normalized == '1' || normalized == 'yes') {
      return true;
    }
  }
  return false;
}

Set<String> _stringSet(dynamic value) {
  if (value is Iterable) {
    return value
        .where((item) => item != null)
        .map((item) => item.toString().trim())
        .where((item) => item.isNotEmpty)
        .toSet();
  }
  if (value is String && value.trim().isNotEmpty) {
    return {value.trim()};
  }
  return {};
}

List<String> _stringList(dynamic value) {
  if (value is Iterable) {
    return value
        .where((item) => item != null)
        .map((item) => item.toString().trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }
  if (value is String && value.trim().isNotEmpty) {
    return [value.trim()];
  }
  return const [];
}

Map<String, Set<String>> _parsePermissions(dynamic value) {
  if (value is! Map) return const {};
  final result = <String, Set<String>>{};

  value.forEach((key, rawActions) {
    final module = key.toString().trim();
    if (module.isEmpty) return;

    final actions = <String>{};
    if (rawActions is Iterable) {
      for (final action in rawActions) {
        final normalized = action.toString().trim().toLowerCase();
        if (normalized.isNotEmpty) actions.add(normalized);
      }
    } else if (rawActions is Map) {
      rawActions.forEach((action, allowed) {
        if (_boolValue(allowed)) {
          final normalized = action.toString().trim().toLowerCase();
          if (normalized.isNotEmpty) actions.add(normalized);
        }
      });
    } else if (rawActions is String) {
      for (final action in rawActions.split(',')) {
        final normalized = action.trim().toLowerCase();
        if (normalized.isNotEmpty) actions.add(normalized);
      }
    }

    if (actions.isNotEmpty) result[module] = actions;
  });

  return result;
}

String? _roleName(dynamic value) {
  if (value is String) return _nullableString(value);
  if (value is Map) {
    return _nullableString(
      value['name'] ?? value['label'] ?? value['slug'] ?? value['key'],
    );
  }
  return null;
}
