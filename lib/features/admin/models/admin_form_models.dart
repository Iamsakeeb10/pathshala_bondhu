import 'admin_json.dart';

class AdminOption {
  final String id;
  final String label;
  final String? subtitle;
  final Map<String, dynamic> raw;

  const AdminOption({
    required this.id,
    required this.label,
    this.subtitle,
    this.raw = const {},
  });

  factory AdminOption.fromJson(dynamic value) {
    if (value is Map) {
      final json = AdminJson.map(value);
      final id = AdminJson.idOf(json);
      final label =
          AdminJson.firstString(json, const [
            'name',
            'title',
            'label',
            'class_name',
            'session_name',
            'fee_type_name',
            'subject_name',
          ]) ??
          id;
      final subtitle = AdminJson.firstString(json, const [
        'phone',
        'parent_phone',
        'phone_number',
        'code',
        'session_name',
      ]);
      return AdminOption(id: id, label: label, subtitle: subtitle, raw: json);
    }
    final text = AdminJson.stringOrEmpty(value);
    return AdminOption(id: text, label: text);
  }

  static List<AdminOption> listFrom(dynamic value) {
    if (value is List) {
      return value
          .map(AdminOption.fromJson)
          .where((option) => option.id.isNotEmpty || option.label.isNotEmpty)
          .toList(growable: false);
    }
    if (value is Map) {
      final map = AdminJson.map(value);
      final data = map['data'];
      if (data is List) return listFrom(data);
      final entries = <AdminOption>[];
      map.forEach((key, item) {
        if (item is Map) {
          final json = AdminJson.map(item);
          final id = json['id']?.toString() ?? key.toString();
          final label =
              AdminJson.firstString(json, const ['name', 'title', 'label']) ??
              id;
          entries.add(AdminOption(id: id, label: label, raw: json));
        } else if (item != null && item is! List) {
          entries.add(AdminOption(id: key.toString(), label: item.toString()));
        }
      });
      return entries;
    }
    return const [];
  }
}

class AdminFormOptions {
  final List<AdminOption> classes;
  final List<AdminOption> sessions;
  final List<AdminOption> feeTypes;
  final List<AdminOption> parents;
  final List<AdminOption> students;
  final Map<String, dynamic> currentValues;
  final Map<String, dynamic> raw;

  const AdminFormOptions({
    this.classes = const [],
    this.sessions = const [],
    this.feeTypes = const [],
    this.parents = const [],
    this.students = const [],
    this.currentValues = const {},
    this.raw = const {},
  });

  AdminFormOptions merge(AdminFormOptions other) {
    List<AdminOption> combine(
      List<AdminOption> first,
      List<AdminOption> second,
    ) {
      final result = <String, AdminOption>{};
      for (final option in [...first, ...second]) {
        if (option.id.isEmpty && option.label.isEmpty) continue;
        result.putIfAbsent(
          option.id.isNotEmpty ? option.id : option.label,
          () => option,
        );
      }
      return result.values.toList(growable: false);
    }

    return AdminFormOptions(
      classes: combine(classes, other.classes),
      sessions: combine(sessions, other.sessions),
      feeTypes: combine(feeTypes, other.feeTypes),
      parents: combine(parents, other.parents),
      students: combine(students, other.students),
      currentValues: {...other.currentValues, ...currentValues},
      raw: {...other.raw, ...raw},
    );
  }

  factory AdminFormOptions.fromJson(dynamic value) {
    final root = AdminJson.map(value);
    final data = root['data'] is Map ? AdminJson.map(root['data']) : root;
    final merged = <String, dynamic>{...data, ...root};

    List<AdminOption> optionsFor(List<String> keys) {
      for (final key in keys) {
        if (!merged.containsKey(key)) continue;
        final options = AdminOption.listFrom(merged[key]);
        if (options.isNotEmpty) return options;
      }
      return const [];
    }

    final current = <String, dynamic>{};
    final currentRaw = merged['current'] ?? merged['values'];
    if (currentRaw is Map) {
      current.addAll(AdminJson.map(currentRaw));
    }
    for (final key in const [
      'name',
      'father_name',
      'mother_name',
      'father_job',
      'mother_job',
      'parent_phone',
      'email',
      'address',
      'class_id',
      'roll_no',
      'academic_session_id',
      'current_session_id',
      'currentSessionId',
      'gender',
      'date_of_birth',
      'fee_items',
      'admission_date',
      'notes',
      'student_id',
      'parent_id',
      'parent_mode',
      'student_mode',
    ]) {
      if (merged.containsKey(key) && merged[key] != null) {
        current[key] = merged[key];
      }
    }
    final nestedCurrent =
        merged['record'] ?? merged['student'] ?? merged['admission'];
    if (nestedCurrent is Map) {
      final nested = AdminJson.map(nestedCurrent);
      for (final entry in nested.entries) {
        current.putIfAbsent(entry.key, () => entry.value);
      }
    }

    return AdminFormOptions(
      classes: optionsFor(const [
        'classes',
        'class_list',
        'classList',
        'class_batches',
        'batches',
      ]),
      sessions: optionsFor(const [
        'academic_sessions',
        'academicSessions',
        'sessions',
        'session_list',
        'sessionList',
      ]),
      feeTypes: optionsFor(const [
        'fee_types',
        'feeTypes',
        'feetypes',
        'admission_fees',
        'fees',
      ]),
      parents: optionsFor(const ['parents', 'parent_list']),
      students: optionsFor(const [
        'students',
        'student_list',
        'existing_students',
      ]),
      currentValues: current,
      raw: merged,
    );
  }
}

class AdminCredential {
  final String title;
  final Map<String, String> fields;

  const AdminCredential({required this.title, required this.fields});

  bool get isEmpty => fields.isEmpty;

  String toShareText() {
    final lines = <String>[];
    if (title.trim().isNotEmpty) lines.add(title.trim());
    for (final entry in fields.entries) {
      lines.add('${AdminJson.humanizeKey(entry.key)}: ${entry.value}');
    }
    return lines.join('\n');
  }
}

class AdminMutationResult {
  final String? message;
  final String? id;
  final List<AdminCredential> credentials;
  final Map<String, dynamic> payload;

  const AdminMutationResult({
    this.message,
    this.id,
    this.credentials = const [],
    this.payload = const {},
  });

  bool get hasCredentials => credentials.any((item) => !item.isEmpty);

  String credentialsShareText() => credentials
      .where((item) => !item.isEmpty)
      .map((item) => item.toShareText())
      .join('\n\n');

  factory AdminMutationResult.fromJson(dynamic value) {
    final root = AdminJson.map(value);
    final data = root['data'] is Map ? AdminJson.map(root['data']) : root;
    final merged = <String, dynamic>{...root, ...data};
    final rawCredentials =
        data['credentials'] ??
        root['credentials'] ??
        data['login'] ??
        root['login'] ??
        data['login_details'] ??
        root['login_details'];
    final ids = [
      AdminJson.firstString(data, const ['id']),
      AdminJson.idOf(data['student']),
      AdminJson.idOf(data['admission']),
      AdminJson.idOf(data['parent']),
      AdminJson.idOf(data['class']),
      AdminJson.idOf(data['school_class']),
      AdminJson.idOf(data['schoolClass']),
      AdminJson.firstString(root, const ['id']),
    ];
    return AdminMutationResult(
      message: AdminJson.firstString(merged, const ['message', 'detail']),
      id: ids.firstWhere(
        (value) => value != null && value.isNotEmpty,
        orElse: () => null,
      ),
      credentials: _parseCredentials(rawCredentials),
      payload: merged,
    );
  }

  static List<AdminCredential> _parseCredentials(dynamic raw) {
    if (raw == null) return const [];
    if (raw is List) {
      final results = <AdminCredential>[];
      for (final item in raw) {
        results.addAll(_parseCredentials(item));
      }
      return results;
    }
    if (raw is! Map) return const [];

    final map = AdminJson.map(raw);
    if (map.isEmpty) return const [];

    final itemFields = _credentialItemFields(map['items']);
    if (itemFields.isNotEmpty) {
      final title =
          AdminJson.firstString(map, const [
            'title',
            'role',
            'type',
            'account',
          ]) ??
          '';
      return [AdminCredential(title: title, fields: itemFields)];
    }

    final directFields = _scalarFields(map);
    if (directFields.isNotEmpty) {
      final title =
          AdminJson.firstString(map, const [
            'title',
            'role',
            'type',
            'account',
            'label',
          ]) ??
          '';
      return [AdminCredential(title: title, fields: directFields)];
    }

    final results = <AdminCredential>[];
    map.forEach((key, item) {
      if (item is Map) {
        final nested = AdminJson.map(item);
        final fields = _scalarFields(nested);
        if (fields.isEmpty) return;
        final title =
            AdminJson.firstString(nested, const [
              'title',
              'role',
              'type',
              'account',
              'label',
            ]) ??
            AdminJson.humanizeKey(key);
        results.add(AdminCredential(title: title, fields: fields));
      } else if (item is List) {
        for (final entry in item) {
          if (entry is Map) {
            final fields = _scalarFields(AdminJson.map(entry));
            if (fields.isEmpty) continue;
            results.add(
              AdminCredential(
                title: AdminJson.humanizeKey(key),
                fields: fields,
              ),
            );
          }
        }
      }
    });
    return results;
  }

  /// Live teacher create answers send `{title, items: [{label, value}]}`.
  static Map<String, String> _credentialItemFields(dynamic items) {
    if (items is! List) return const {};
    final fields = <String, String>{};
    for (final item in items) {
      if (item is! Map) continue;
      final row = AdminJson.map(item);
      final label = AdminJson.firstString(row, const ['label', 'name', 'key']);
      final value = AdminJson.firstString(row, const ['value', 'text']);
      if (label == null || value == null) continue;
      fields[label] = value;
    }
    return fields;
  }

  static Map<String, String> _scalarFields(Map<String, dynamic> map) {
    final fields = <String, String>{};
    map.forEach((key, value) {
      if (key == 'title' ||
          key == 'role' ||
          key == 'type' ||
          key == 'account' ||
          key == 'label') {
        return;
      }
      if (value == null || value is Map || value is List) return;
      final text = value.toString().trim();
      if (text.isEmpty) return;
      fields[key] = text;
    });
    return fields;
  }
}
