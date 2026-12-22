import 'admin_json.dart';

class AdminStudent {
  final String id;
  final String? publicId;
  final String name;
  final String? avatarUrl;
  final String? className;
  final String? classId;
  final String? rollNo;
  final String? sessionName;
  final String? academicSessionId;
  final String? gender;
  final String? dateOfBirth;
  final String? status;
  final String? leftOn;
  final String? admissionDate;

  /// The date monthly fees start: the earliest admission, or the day the
  /// student was added when there is no admission record.
  final String? joinedOn;
  final String? parentId;
  final String? parentName;
  final String? parentPhone;
  final String? parentEmail;
  final String? address;
  final String? email;
  final Map<String, dynamic> raw;

  const AdminStudent({
    required this.id,
    this.publicId,
    required this.name,
    this.avatarUrl,
    this.className,
    this.classId,
    this.rollNo,
    this.sessionName,
    this.academicSessionId,
    this.gender,
    this.dateOfBirth,
    this.status,
    this.leftOn,
    this.admissionDate,
    this.joinedOn,
    this.parentId,
    this.parentName,
    this.parentPhone,
    this.parentEmail,
    this.address,
    this.email,
    this.raw = const {},
  });

  String get displayId {
    final public = publicId?.trim() ?? '';
    return public.isNotEmpty ? public : id;
  }

  bool get isLeft {
    final normalized = (status ?? '').trim().toLowerCase();
    if (normalized == 'left' ||
        normalized == 'inactive' ||
        normalized == 'transferred') {
      return true;
    }
    final leavingDate = leftOn?.trim() ?? '';
    return leavingDate.isNotEmpty && leavingDate.toLowerCase() != 'null';
  }

  String? get contactPhone => parentPhone;

  factory AdminStudent.fromJson(dynamic value) {
    final root = AdminJson.map(value);
    final rawStudent = root['student'] is Map
        ? AdminJson.map(root['student'])
        : root;
    final userRaw = AdminJson.firstMap(rawStudent, const ['user', 'account']);
    final parentRaw = _firstNonEmptyMap(
      [rawStudent, root],
      const ['parent', 'guardian', 'father', 'mother'],
    );
    final classRaw = _firstNonEmptyMap(
      [rawStudent, root],
      const ['class', 'school_class', 'batch', 'class_batch'],
    );
    final sessionRaw = _firstNonEmptyMap(
      [rawStudent, root],
      const ['academic_session', 'session'],
    );

    final id =
        AdminJson.firstString(rawStudent, const ['id', 'student_id']) ??
        AdminJson.firstString(root, const ['id', 'student_id']) ??
        AdminJson.idOf(rawStudent['student']);
    final name =
        AdminJson.firstString(rawStudent, const [
          'name',
          'student_name',
          'full_name',
        ]) ??
        AdminJson.firstString(userRaw, const ['name']) ??
        AdminJson.firstString(root, const ['name', 'student_name']) ??
        '';

    String? classLabel(dynamic value) {
      if (value is Map) {
        return AdminJson.firstString(AdminJson.map(value), const [
          'name',
          'title',
          'label',
        ]);
      }
      return AdminJson.string(value);
    }

    final publicId =
        AdminJson.firstString(rawStudent, const ['student_id']) ??
        (rawStudent['student'] is Map
            ? null
            : AdminJson.firstString(root, const ['student_id']));

    return AdminStudent(
      id: id,
      publicId: publicId,
      name: name,
      avatarUrl:
          AdminJson.firstString(rawStudent, const [
            'avatar_url',
            'avatarUrl',
            'avatar',
            'photo',
            'photo_url',
            'image',
          ]) ??
          AdminJson.firstString(userRaw, const [
            'avatar_url',
            'avatarUrl',
            'avatar',
          ]),
      className:
          AdminJson.firstString(rawStudent, const [
            'class_name',
            'className',
            'batch_name',
          ]) ??
          AdminJson.firstString(classRaw, const ['name', 'title', 'label']) ??
          classLabel(rawStudent['class']) ??
          classLabel(root['class']),
      classId:
          AdminJson.firstString(rawStudent, const [
            'class_id',
            'classId',
            'batch_id',
          ]) ??
          AdminJson.firstString(classRaw, const ['id']) ??
          (rawStudent['class'] is Map
              ? AdminJson.idOf(rawStudent['class'])
              : null),
      rollNo:
          AdminJson.firstString(rawStudent, const [
            'roll_no',
            'rollNo',
            'roll',
          ]) ??
          AdminJson.firstString(root, const ['roll_no', 'rollNo']),
      sessionName:
          AdminJson.firstString(rawStudent, const [
            'session_name',
            'session_title',
            'academic_session_name',
            'session',
          ]) ??
          AdminJson.firstString(sessionRaw, const ['name', 'title', 'label']),
      academicSessionId:
          AdminJson.firstString(rawStudent, const [
            'academic_session_id',
            'session_id',
          ]) ??
          AdminJson.firstString(sessionRaw, const ['id']) ??
          AdminJson.idOf(rawStudent['academic_session']),
      gender: AdminJson.firstString(rawStudent, const ['gender', 'sex']),
      dateOfBirth: AdminJson.firstString(rawStudent, const [
        'date_of_birth',
        'dob',
        'birth_date',
      ]),
      status: AdminJson.firstString(rawStudent, const [
        'status',
        'student_status',
      ]),
      leftOn:
          AdminJson.firstString(rawStudent, const [
            'left_on',
            'leftOn',
            'leaving_date',
          ]) ??
          AdminJson.firstString(root, const [
            'left_on',
            'leftOn',
            'leaving_date',
          ]),
      admissionDate: AdminJson.firstString(rawStudent, const [
        'admission_date',
        'admitted_at',
        'joined_at',
      ]),
      joinedOn:
          AdminJson.firstString(rawStudent, const ['joined_on', 'joinedOn']) ??
          AdminJson.firstString(root, const ['joined_on', 'joinedOn']),
      parentId:
          AdminJson.firstString(rawStudent, const [
            'parent_id',
            'guardian_id',
          ]) ??
          AdminJson.firstString(parentRaw, const ['id']),
      parentName:
          AdminJson.firstString(parentRaw, const [
            'father_name',
            'name',
            'guardian_name',
            'mother_name',
          ]) ??
          AdminJson.firstString(rawStudent, const [
            'father_name',
            'guardian_name',
            'parent_name',
          ]),
      parentPhone:
          AdminJson.firstString(parentRaw, const [
            'phone',
            'parent_phone',
            'phone_number',
            'mobile',
          ]) ??
          AdminJson.firstString(rawStudent, const [
            'parent_phone',
            'guardian_phone',
            'father_phone',
          ]),
      parentEmail:
          AdminJson.firstString(parentRaw, const ['email']) ??
          AdminJson.firstString(rawStudent, const ['parent_email']),
      address:
          AdminJson.firstString(rawStudent, const ['address']) ??
          AdminJson.firstString(parentRaw, const ['address']),
      email:
          AdminJson.firstString(rawStudent, const ['email']) ??
          AdminJson.firstString(userRaw, const ['email']),
      raw: root.isEmpty ? rawStudent : root,
    );
  }

  static Map<String, dynamic> _firstNonEmptyMap(
    List<Map<String, dynamic>> sources,
    List<String> keys,
  ) {
    for (final source in sources) {
      final map = AdminJson.firstMap(source, keys);
      if (map.isNotEmpty) return map;
    }
    return const {};
  }
}

class AdminStudentPage {
  final List<AdminStudent> items;
  final int page;
  final int? total;
  final int? lastPage;
  final bool hasMore;

  const AdminStudentPage({
    this.items = const [],
    this.page = 1,
    this.total,
    this.lastPage,
    this.hasMore = false,
  });

  factory AdminStudentPage.fromPayload(dynamic payload, {int page = 1}) {
    final root = payload is Map ? AdminJson.map(payload) : <String, dynamic>{};
    final collection = _findCollection(payload, const [
      'students',
      'items',
      'records',
      'results',
      'data',
    ]);
    final meta = _findMeta(root);
    final currentPage =
        AdminJson.integer(
          AdminJson.firstValue(meta, const ['current_page', 'page']),
        ) ??
        AdminJson.integer(
          AdminJson.firstValue(root, const ['current_page', 'page']),
        ) ??
        page;
    final lastPage =
        AdminJson.integer(
          AdminJson.firstValue(meta, const [
            'last_page',
            'lastPage',
            'total_pages',
          ]),
        ) ??
        AdminJson.integer(
          AdminJson.firstValue(root, const ['last_page', 'total_pages']),
        );
    final total =
        AdminJson.integer(
          AdminJson.firstValue(meta, const ['total', 'count']),
        ) ??
        AdminJson.integer(
          AdminJson.firstValue(root, const ['total', 'total_count', 'count']),
        );
    final nextPageUrl = AdminJson.firstString(meta, const [
      'next_page_url',
      'nextPageUrl',
    ]);
    final explicitHasMore = AdminJson.firstValue(meta, const ['has_more']);
    var hasMore = false;
    if (explicitHasMore != null) {
      hasMore = AdminJson.boolean(explicitHasMore);
    } else if (lastPage != null) {
      hasMore = currentPage < lastPage;
    } else if (nextPageUrl != null) {
      hasMore = true;
    }

    return AdminStudentPage(
      items: collection.map(AdminStudent.fromJson).toList(growable: false),
      page: currentPage,
      total: total,
      lastPage: lastPage,
      hasMore: hasMore,
    );
  }

  static List<Map<String, dynamic>> _findCollection(
    dynamic payload,
    List<String> keys,
  ) {
    if (payload is List) return AdminJson.mapList(payload);
    if (payload is! Map) return const [];
    final root = AdminJson.map(payload);
    for (final key in keys) {
      final value = root[key];
      if (value is List) {
        final direct = value.whereType<Map>().map(AdminJson.map).toList();
        if (direct.isNotEmpty || value.isEmpty) return direct;
      }
      if (value is Map) {
        final nested = AdminJson.map(value);
        for (final nestedKey in const [
          'data',
          'items',
          'students',
          'records',
          'results',
        ]) {
          final list = nested[nestedKey];
          if (list is List) {
            return list.whereType<Map>().map(AdminJson.map).toList();
          }
        }
      }
    }
    return const [];
  }

  static Map<String, dynamic> _findMeta(Map<String, dynamic> root) {
    for (final key in const ['meta', 'pagination', 'page_info']) {
      final value = root[key];
      if (value is Map) return AdminJson.map(value);
    }
    final data = root['data'];
    if (data is Map) {
      final map = AdminJson.map(data);
      for (final key in const ['meta', 'pagination']) {
        final value = map[key];
        if (value is Map) return AdminJson.map(value);
      }
      final nested = AdminJson.nestedPagination(map);
      if (nested != null) return nested;
      return map;
    }
    return AdminJson.nestedPagination(root) ?? const {};
  }
}
