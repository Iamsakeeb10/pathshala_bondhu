import 'admin_form_models.dart';
import 'admin_json.dart';

/// Finds a list of records inside list, wrapped, and paginated responses.
List<Map<String, dynamic>> adminFindCollection(
  dynamic payload,
  List<String> keys,
) {
  if (payload is List) {
    return payload.whereType<Map>().map(AdminJson.map).toList(growable: false);
  }
  if (payload is! Map) return const [];
  final root = AdminJson.map(payload);

  List<Map<String, dynamic>>? fromValue(dynamic value) {
    if (value is List) {
      return value.whereType<Map>().map(AdminJson.map).toList(growable: false);
    }
    if (value is Map) {
      final nested = AdminJson.map(value);
      if (nested['data'] is List) {
        return (nested['data'] as List)
            .whereType<Map>()
            .map(AdminJson.map)
            .toList(growable: false);
      }
      for (final key in keys) {
        if (nested[key] is List) {
          return (nested[key] as List)
              .whereType<Map>()
              .map(AdminJson.map)
              .toList(growable: false);
        }
      }
    }
    return null;
  }

  for (final key in keys) {
    if (!root.containsKey(key)) continue;
    final found = fromValue(root[key]);
    if (found != null && (found.isNotEmpty || root[key] is List)) {
      return found;
    }
  }
  if (root['data'] != null) {
    final found = fromValue(root['data']);
    if (found != null) return found;
  }
  return const [];
}

bool adminPayloadIsReadable(dynamic payload) =>
    payload is List || payload is Map;

Map<String, dynamic> adminPayloadMap(dynamic payload) {
  if (payload is Map) {
    final root = AdminJson.map(payload);
    if (root['data'] is Map) {
      return {...root, ...AdminJson.map(root['data'])};
    }
    return root;
  }
  return const {};
}

List<AdminOption> adminOptionsFrom(dynamic payload, List<String> keys) {
  final root = adminPayloadMap(payload);
  if (payload is List) {
    return AdminOption.listFrom(
      payload,
    ).where((option) => option.id.isNotEmpty).toList(growable: false);
  }
  for (final key in keys) {
    if (!root.containsKey(key)) continue;
    final value = root[key];
    if (value is List || value is Map) {
      final options = AdminOption.listFrom(
        value,
      ).where((option) => option.id.isNotEmpty).toList(growable: false);
      if (options.isNotEmpty) return options;
    }
  }
  return const [];
}

class AdminPageInfo {
  final int page;
  final int? total;
  final bool hasMore;

  const AdminPageInfo({this.page = 1, this.total, this.hasMore = false});

  factory AdminPageInfo.fromPayload(dynamic payload, {int requestedPage = 1}) {
    if (payload is! Map) return AdminPageInfo(page: requestedPage);
    final root = AdminJson.map(payload);
    final metaSources = <Map<String, dynamic>>[root];
    for (final key in const ['meta', 'pagination', 'links']) {
      if (root[key] is Map) metaSources.add(AdminJson.map(root[key]));
    }
    if (root['data'] is Map) {
      final nested = AdminJson.map(root['data']);
      metaSources.add(nested);
      if (nested['meta'] is Map) metaSources.add(AdminJson.map(nested['meta']));
      final nestedPage = AdminJson.nestedPagination(nested);
      if (nestedPage != null) metaSources.add(nestedPage);
    }
    // Attendance, leave, and notice lists keep pagination under a named key.
    final namedPage = AdminJson.nestedPagination(root);
    if (namedPage != null) metaSources.add(namedPage);

    int? readInt(List<String> keys) {
      for (final source in metaSources) {
        final value = AdminJson.integer(AdminJson.firstValue(source, keys));
        if (value != null) return value;
      }
      return null;
    }

    String? readString(List<String> keys) {
      for (final source in metaSources) {
        final value = AdminJson.firstString(source, keys);
        if (value != null) return value;
      }
      return null;
    }

    dynamic readValue(List<String> keys) {
      for (final source in metaSources) {
        final value = AdminJson.firstValue(source, keys);
        if (value != null) return value;
      }
      return null;
    }

    final current = readInt(const ['current_page', 'page']) ?? requestedPage;
    final last = readInt(const ['last_page', 'lastPage', 'total_pages']);
    final total = readInt(const ['total', 'total_count']);
    final next = readString(const ['next_page_url', 'nextPageUrl']);
    final explicit = readValue(const ['has_more', 'hasMore']);

    var hasMore = false;
    if (explicit != null) {
      hasMore = AdminJson.boolean(explicit);
    } else if (last != null) {
      hasMore = current < last;
    } else if (next != null) {
      hasMore = true;
    }
    return AdminPageInfo(page: current, total: total, hasMore: hasMore);
  }
}

String? adminNestedName(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is Map) {
      final name = AdminJson.firstString(AdminJson.map(value), const [
        'name',
        'full_name',
        'title',
        'label',
      ]);
      if (name != null) return name;
      final user = AdminJson.firstMap(AdminJson.map(value), const ['user']);
      final userName = AdminJson.firstString(user, const ['name', 'full_name']);
      if (userName != null) return userName;
    } else {
      final text = AdminJson.string(value);
      if (text != null && int.tryParse(text) == null) return text;
    }
  }
  return null;
}

String? adminNestedId(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is Map) {
      final id = AdminJson.idOf(value);
      if (id.isNotEmpty) return id;
    } else {
      final id = AdminJson.string(value);
      if (id != null) return id;
    }
  }
  return null;
}

String adminNormalizeStatus(String? value) =>
    (value ?? '').trim().toLowerCase().replaceAll(' ', '_');

/// One student or teacher row on an attendance sheet or in saved records.
class AdminAttendanceEntry {
  final String id;
  final String personId;
  final String name;
  final String? rollNo;
  final String? classId;
  final String? className;
  final String? date;
  final String status;
  final String? remarks;
  final String? checkIn;
  final String? checkOut;
  final String? notificationUserId;
  final String? attendanceId;
  final Map<String, dynamic> raw;

  const AdminAttendanceEntry({
    required this.id,
    required this.personId,
    required this.name,
    this.rollNo,
    this.classId,
    this.className,
    this.date,
    this.status = '',
    this.remarks,
    this.checkIn,
    this.checkOut,
    this.notificationUserId,
    this.attendanceId,
    this.raw = const {},
  });

  AdminAttendanceEntry copyWith({
    String? status,
    String? remarks,
    String? checkIn,
    String? checkOut,
    bool clearCheckIn = false,
    bool clearCheckOut = false,
  }) {
    return AdminAttendanceEntry(
      id: id,
      personId: personId,
      name: name,
      rollNo: rollNo,
      classId: classId,
      className: className,
      date: date,
      status: status ?? this.status,
      remarks: remarks ?? this.remarks,
      checkIn: clearCheckIn ? null : checkIn ?? this.checkIn,
      checkOut: clearCheckOut ? null : checkOut ?? this.checkOut,
      notificationUserId: notificationUserId,
      attendanceId: attendanceId,
      raw: raw,
    );
  }

  factory AdminAttendanceEntry.fromJson(
    dynamic value, {
    required bool teacher,
    bool record = false,
  }) {
    final root = AdminJson.map(value);
    final personKey = teacher ? 'teacher' : 'student';
    final person = root[personKey] is Map
        ? AdminJson.map(root[personKey])
        : const <String, dynamic>{};
    final attendance = root['attendance'] is Map
        ? AdminJson.map(root['attendance'])
        : const <String, dynamic>{};
    final user = AdminJson.firstMap(person.isEmpty ? root : person, const [
      'user',
      'account',
    ]);
    final classMap = AdminJson.firstMap(
      {...root, ...person},
      const ['class', 'school_class', 'batch'],
    );

    String? pick(List<String> keys) {
      return AdminJson.firstString(attendance, keys) ??
          AdminJson.firstString(root, keys) ??
          AdminJson.firstString(person, keys);
    }

    final personId = teacher
        ? (AdminJson.firstString(root, const ['teacher_id']) ??
              AdminJson.firstString(person, const ['id', 'teacher_id']) ??
              (record ? null : AdminJson.firstString(root, const ['id'])) ??
              '')
        : (AdminJson.firstString(root, const ['student_id']) ??
              AdminJson.firstString(person, const ['id']) ??
              (record ? null : AdminJson.firstString(root, const ['id'])) ??
              '');

    final recordId = record
        ? (AdminJson.firstString(root, const ['id', 'attendance_id']) ?? '')
        : (AdminJson.firstString(attendance, const ['id', 'attendance_id']) ??
              AdminJson.firstString(root, const ['attendance_id']) ??
              '');

    final name =
        AdminJson.firstString(person, const [
          'name',
          'full_name',
          'student_name',
          'teacher_name',
        ]) ??
        AdminJson.firstString(user, const ['name', 'full_name']) ??
        AdminJson.firstString(root, const [
          'name',
          'full_name',
          'student_name',
          'teacher_name',
        ]) ??
        adminNestedName(root, [personKey, 'user']) ??
        '';

    final parent = AdminJson.firstMap(
      person.isEmpty ? root : {...person, ...root},
      const ['parent', 'guardian'],
    );
    final parentUser = AdminJson.firstMap(parent, const ['user']);
    final notificationUserId = teacher
        ? null
        : AdminJson.firstString(parent, const ['user_id']) ??
              AdminJson.firstString(parentUser, const ['id']) ??
              AdminJson.firstString(person, const ['parent_user_id']) ??
              AdminJson.firstString(root, const ['parent_user_id']) ??
              AdminJson.firstString(root, const ['guardian_user_id']) ??
              AdminJson.firstString(person, const ['guardian_user_id']);

    final status = adminNormalizeStatus(
      AdminJson.firstString(attendance, const ['status']) ??
          AdminJson.firstString(root, const ['status', 'attendance_status']),
    );

    return AdminAttendanceEntry(
      id: record ? recordId : (personId.isNotEmpty ? personId : recordId),
      personId: personId,
      name: name,
      rollNo: pick(const ['roll_no', 'rollNo', 'roll']),
      classId:
          AdminJson.firstString(root, const ['class_id']) ??
          AdminJson.firstString(person, const ['class_id']) ??
          AdminJson.firstString(classMap, const ['id']),
      className:
          AdminJson.firstString(root, const [
            'class_name',
            'batch_name',
            'department',
          ]) ??
          AdminJson.firstString(person, const ['class_name', 'department']) ??
          AdminJson.firstString(classMap, const ['name', 'title']) ??
          adminNestedName(root, const ['class', 'school_class', 'batch']),
      date: pick(const ['date', 'attendance_date']),
      status: status == 'none' ? '' : status,
      remarks: pick(const ['remarks', 'remark', 'note']),
      checkIn: _time(pick(const ['check_in_time', 'check_in', 'in_time'])),
      checkOut: _time(pick(const ['check_out_time', 'check_out', 'out_time'])),
      notificationUserId: notificationUserId,
      attendanceId: recordId.isEmpty ? null : recordId,
      raw: root,
    );
  }

  static String? _time(String? value) {
    if (value == null) return null;
    return adminTimeTo24Hour(value) ?? value;
  }
}

/// Normalizes a clock time to `HH:mm` in 24-hour form.
///
/// Accepts `HH:mm`, `HH:mm:ss`, dotted separators, and a trailing AM/PM.
/// A 12-hour value such as `08:00 PM` becomes `20:00`.
String? adminTimeTo24Hour(String? value) {
  if (value == null) return null;
  final text = value.trim();
  if (text.isEmpty) return text;
  final match = RegExp(
    r'(\d{1,2})[:.](\d{2})(?:[:.]\d{2})?(?:\s*([ap])\.?\s*m\.?)?',
    caseSensitive: false,
  ).firstMatch(text);
  if (match == null) return null;
  var hour = int.parse(match.group(1)!);
  final minute = int.parse(match.group(2)!);
  final period = match.group(3)?.toLowerCase();
  if (minute > 59) return null;
  if (period == 'p' && hour < 12) hour += 12;
  if (period == 'a' && hour == 12) hour = 0;
  if (hour > 23) return null;
  return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}

/// Formats a stored attendance time as a 12-hour clock time with one AM/PM.
///
/// `20:00` and `08:00 PM` both display as `8:00 PM`.
String adminTimeDisplay(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return '';
  final normalized = adminTimeTo24Hour(text);
  if (normalized == null) return text;
  final parts = normalized.split(':');
  final hour = int.parse(parts[0]);
  final displayHour = hour % 12 == 0 ? 12 : hour % 12;
  final period = hour >= 12 ? 'PM' : 'AM';
  return '$displayHour:${parts[1]} $period';
}

class AdminAttendanceSheet {
  final List<AdminAttendanceEntry> entries;
  final List<AdminOption> classes;
  final List<AdminOption> sections;
  final String? sectionId;

  const AdminAttendanceSheet({
    this.entries = const [],
    this.classes = const [],
    this.sections = const [],
    this.sectionId,
  });

  factory AdminAttendanceSheet.fromPayload(
    dynamic payload, {
    required bool teacher,
  }) {
    final root = adminPayloadMap(payload);
    final keys = teacher
        ? const [
            'teachers',
            'teacher_list',
            'attendances',
            'attendance',
            'records',
            'items',
            'rows',
          ]
        : const [
            'students',
            'student_list',
            'attendances',
            'attendance',
            'records',
            'items',
            'rows',
          ];
    final collection = adminFindCollection(payload, keys);
    final sections = adminOptionsFrom(root, const ['sections', 'section_list']);
    return AdminAttendanceSheet(
      entries: collection
          .map((item) => AdminAttendanceEntry.fromJson(item, teacher: teacher))
          .where((entry) => entry.personId.isNotEmpty)
          .toList(growable: false),
      classes: adminOptionsFrom(root, const [
        'classes',
        'class_list',
        'class_batches',
        'batches',
      ]),
      sections: sections,
      sectionId:
          AdminJson.firstString(root, const ['section_id']) ??
          (sections.length == 1 ? sections.first.id : null),
    );
  }
}

class AdminAttendanceRecordPage {
  final List<AdminAttendanceEntry> items;
  final AdminPageInfo info;

  const AdminAttendanceRecordPage({
    this.items = const [],
    this.info = const AdminPageInfo(),
  });

  factory AdminAttendanceRecordPage.fromPayload(
    dynamic payload, {
    required bool teacher,
    int page = 1,
  }) {
    final collection = adminFindCollection(payload, const [
      'attendances',
      'attendance',
      'records',
      'items',
      'results',
      'rows',
      'student_attendances',
      'teacher_attendances',
      'data',
    ]);
    return AdminAttendanceRecordPage(
      items: collection
          .map(
            (item) => AdminAttendanceEntry.fromJson(
              item,
              teacher: teacher,
              record: true,
            ),
          )
          .toList(growable: false),
      info: AdminPageInfo.fromPayload(payload, requestedPage: page),
    );
  }
}

/// A row of a monthly attendance report, kept flexible because the report
/// shape is not documented in detail.
class AdminReportRow {
  final String name;
  final String? subtitle;
  final Map<String, String> values;

  const AdminReportRow({
    required this.name,
    this.subtitle,
    this.values = const {},
  });

  factory AdminReportRow.fromJson(
    Map<String, dynamic> json, {
    bool teacher = false,
  }) {
    final person = AdminJson.firstMap(
      json,
      teacher ? const ['teacher', 'user'] : const ['student', 'user'],
    );
    final name =
        adminNestedName(
          json,
          teacher ? const ['teacher', 'user'] : const ['student', 'user'],
        ) ??
        AdminJson.firstString(json, const [
          'name',
          'student_name',
          'teacher_name',
          'full_name',
        ]) ??
        AdminJson.firstString(person, const ['name']) ??
        '';
    final roll =
        AdminJson.firstString(json, const ['roll_no', 'roll']) ??
        AdminJson.firstString(person, const ['roll_no', 'roll']);

    const summaryKeys = [
      'present',
      'present_days',
      'total_present',
      'absent',
      'absent_days',
      'total_absent',
      'late',
      'late_days',
      'total_late',
      'leave',
      'leave_days',
      'total_leave',
      'excused',
      'total_days',
      'working_days',
      'percentage',
      'attendance_percentage',
    ];
    final values = <String, String>{};
    for (final key in summaryKeys) {
      final value = json[key];
      if (value == null || value is Map || value is List) continue;
      final text = value.toString().trim();
      if (text.isNotEmpty) values[key] = text;
    }

    final days = json['days'] ?? json['attendance'] ?? json['attendances'];
    if (values.isEmpty && days is Map) {
      final counts = <String, int>{};
      days.forEach((_, value) {
        final status = value is Map
            ? adminNormalizeStatus(
                AdminJson.firstString(AdminJson.map(value), const ['status']),
              )
            : adminNormalizeStatus(AdminJson.string(value));
        if (status.isEmpty) return;
        counts[status] = (counts[status] ?? 0) + 1;
      });
      counts.forEach((key, count) => values[key] = '$count');
    } else if (values.isEmpty && days is List) {
      final counts = <String, int>{};
      for (final item in days) {
        final status = item is Map
            ? adminNormalizeStatus(
                AdminJson.firstString(AdminJson.map(item), const ['status']),
              )
            : adminNormalizeStatus(AdminJson.string(item));
        if (status.isEmpty) continue;
        counts[status] = (counts[status] ?? 0) + 1;
      }
      counts.forEach((key, count) => values[key] = '$count');
    }

    if (values.isEmpty) {
      json.forEach((key, value) {
        if (const {
          'id',
          'student_id',
          'teacher_id',
          'user_id',
          'class_id',
          'name',
          'student_name',
          'teacher_name',
          'roll_no',
        }.contains(key)) {
          return;
        }
        if (value == null || value is Map || value is List) return;
        final text = value.toString().trim();
        if (text.isNotEmpty && values.length < 6) values[key] = text;
      });
    }

    return AdminReportRow(name: name, subtitle: roll, values: values);
  }
}

class AdminLeave {
  final String id;
  final String personName;
  final String? who;
  final String? personId;
  final String? typeName;
  final String? startDate;
  final String? endDate;
  final String? reason;
  final String status;
  final String? note;
  final String? className;
  final Map<String, dynamic> raw;

  const AdminLeave({
    required this.id,
    required this.personName,
    this.who,
    this.personId,
    this.typeName,
    this.startDate,
    this.endDate,
    this.reason,
    this.status = '',
    this.note,
    this.className,
    this.raw = const {},
  });

  bool get isPending => status == 'pending' || status.isEmpty;
  bool get isApproved => status == 'approved';

  factory AdminLeave.fromJson(dynamic value) {
    final root = AdminJson.map(value);
    final leave = root['leave'] is Map ? AdminJson.map(root['leave']) : root;
    final student = AdminJson.firstMap(leave, const ['student']);
    final teacher = AdminJson.firstMap(leave, const ['teacher']);
    final user = AdminJson.firstMap(leave, const ['user', 'applicant']);
    final type = AdminJson.firstMap(leave, const [
      'leave_type',
      'type_details',
    ]);

    var who = AdminJson.firstString(leave, const [
      'who',
      'applicant_type',
      'user_type',
      'leave_for',
    ])?.toLowerCase();
    if (who == null || (who != 'student' && who != 'teacher')) {
      if (student.isNotEmpty || leave['student_id'] != null) {
        who = 'student';
      } else if (teacher.isNotEmpty || leave['teacher_id'] != null) {
        who = 'teacher';
      }
    }

    final personName =
        adminNestedName(leave, const [
          'student',
          'teacher',
          'user',
          'applicant',
        ]) ??
        AdminJson.firstString(leave, const [
          'name',
          'student_name',
          'teacher_name',
          'applicant_name',
          'person_name',
        ]) ??
        '';

    final personId = who == 'teacher'
        ? AdminJson.firstString(leave, const ['teacher_id']) ??
              AdminJson.firstString(teacher, const ['id'])
        : AdminJson.firstString(leave, const ['student_id']) ??
              AdminJson.firstString(student, const ['id']);

    final typeValue = leave['leave_type'] ?? leave['type'];
    final typeName = typeValue is Map
        ? AdminJson.firstString(type, const ['name', 'title'])
        : AdminJson.firstString(leave, const [
                'leave_type_name',
                'type_name',
              ]) ??
              (typeValue is String && int.tryParse(typeValue) == null
                  ? typeValue
                  : null);

    return AdminLeave(
      id: AdminJson.firstString(leave, const ['id', 'leave_id']) ?? '',
      personName: personName,
      who: who,
      personId:
          personId ??
          (user.isNotEmpty ? AdminJson.firstString(user, const ['id']) : null),
      typeName: typeName,
      startDate: AdminJson.firstString(leave, const [
        'start_date',
        'from_date',
        'from',
      ]),
      endDate: AdminJson.firstString(leave, const [
        'end_date',
        'to_date',
        'to',
      ]),
      reason: AdminJson.firstString(leave, const ['reason', 'description']),
      status: adminNormalizeStatus(
        AdminJson.firstString(leave, const ['status']),
      ),
      note: AdminJson.firstString(leave, const [
        'note',
        'decision_note',
        'admin_note',
        'remarks',
        'approval_note',
      ]),
      className:
          AdminJson.firstString(leave, const ['class_name']) ??
          adminNestedName(student, const ['class']) ??
          AdminJson.firstString(student, const ['class_name']),
      raw: leave,
    );
  }
}

class AdminLeavePage {
  final List<AdminLeave> items;
  final AdminPageInfo info;

  const AdminLeavePage({
    this.items = const [],
    this.info = const AdminPageInfo(),
  });

  factory AdminLeavePage.fromPayload(dynamic payload, {int page = 1}) {
    final collection = adminFindCollection(payload, const [
      'leaves',
      'leave_requests',
      'applications',
      'requests',
      'records',
      'items',
      'data',
    ]);
    return AdminLeavePage(
      items: collection
          .map(AdminLeave.fromJson)
          .where((leave) => leave.id.isNotEmpty)
          .toList(growable: false),
      info: AdminPageInfo.fromPayload(payload, requestedPage: page),
    );
  }
}

class AdminLeaveBalance {
  final String name;
  final String? who;
  final String? typeName;
  final String? used;
  final String? remaining;
  final String? allowed;

  const AdminLeaveBalance({
    required this.name,
    this.who,
    this.typeName,
    this.used,
    this.remaining,
    this.allowed,
  });
}

List<AdminLeaveBalance> parseAdminLeaveBalances(dynamic payload) {
  final rows = <AdminLeaveBalance>[];

  void addPerson(Map<String, dynamic> person, {String? group}) {
    final name =
        AdminJson.firstString(person, const [
          'name',
          'student_name',
          'teacher_name',
          'full_name',
        ]) ??
        adminNestedName(person, const ['student', 'teacher', 'user']) ??
        '';
    final who = AdminJson.firstString(person, const ['who', 'type']) ?? group;
    final types =
        person['types'] ?? person['balances'] ?? person['leave_types'];
    if (types is List && types.isNotEmpty) {
      for (final item in types.whereType<Map>()) {
        final type = AdminJson.map(item);
        rows.add(
          AdminLeaveBalance(
            name: name,
            who: who,
            typeName: AdminJson.firstString(type, const [
              'name',
              'leave_type',
              'type_name',
              'title',
            ]),
            used: AdminJson.firstString(type, const [
              'used',
              'used_days',
              'taken',
            ]),
            remaining: AdminJson.firstString(type, const [
              'remaining',
              'remaining_days',
              'balance',
            ]),
            allowed: AdminJson.firstString(type, const [
              'days_per_year',
              'allowed',
              'total',
            ]),
          ),
        );
      }
      return;
    }
    rows.add(
      AdminLeaveBalance(
        name: name,
        who: who,
        typeName:
            adminNestedName(person, const ['leave_type']) ??
            AdminJson.firstString(person, const [
              'leave_type_name',
              'type_name',
            ]),
        used: AdminJson.firstString(person, const [
          'used',
          'used_days',
          'taken',
        ]),
        remaining: AdminJson.firstString(person, const [
          'remaining',
          'remaining_days',
          'balance',
        ]),
        allowed: AdminJson.firstString(person, const [
          'days_per_year',
          'allowed',
          'total',
        ]),
      ),
    );
  }

  if (payload is List) {
    for (final item in payload.whereType<Map>()) {
      addPerson(AdminJson.map(item));
    }
    return rows;
  }
  final root = adminPayloadMap(payload);
  var matchedGroup = false;
  for (final group in const ['teachers', 'students', 'employees']) {
    final value = root[group];
    if (value is List) {
      matchedGroup = true;
      for (final item in value.whereType<Map>()) {
        addPerson(
          AdminJson.map(item),
          group: group == 'students' ? 'student' : 'teacher',
        );
      }
    }
  }
  if (matchedGroup) return rows;
  final collection = adminFindCollection(payload, const [
    'balances',
    'leave_balances',
    'records',
    'items',
    'users',
    'data',
  ]);
  for (final item in collection) {
    addPerson(item);
  }
  return rows;
}

class AdminLeaveType {
  final String id;
  final String name;
  final String? appliesTo;
  final bool isActive;

  const AdminLeaveType({
    required this.id,
    required this.name,
    this.appliesTo,
    this.isActive = true,
  });

  bool appliesToWho(String who) {
    final target = appliesTo?.trim().toLowerCase() ?? '';
    if (target.isEmpty || target == 'both' || target == 'all') return true;
    return target == who || target == '${who}s';
  }
}

class AdminLeaveFormOptions {
  final List<AdminOption> students;
  final List<AdminOption> teachers;
  final List<AdminOption> classes;
  final List<AdminLeaveType> types;

  /// Set when the optional leave-type list could not be loaded.
  final String? typesError;

  const AdminLeaveFormOptions({
    this.students = const [],
    this.teachers = const [],
    this.classes = const [],
    this.types = const [],
    this.typesError,
  });
}

List<AdminLeaveType> parseAdminLeaveTypes(dynamic payload) {
  final collection = payload is List
      ? payload.whereType<Map>().map(AdminJson.map).toList()
      : adminFindCollection(payload, const [
          'leave_types',
          'types',
          'items',
          'data',
        ]);
  return collection
      .map((item) {
        final active = item.containsKey('is_active')
            ? AdminJson.boolean(item['is_active'])
            : true;
        return AdminLeaveType(
          id: AdminJson.firstString(item, const ['id', 'leave_type_id']) ?? '',
          name:
              AdminJson.firstString(item, const ['name', 'title', 'label']) ??
              '',
          appliesTo: AdminJson.firstString(item, const ['applies_to']),
          isActive: active,
        );
      })
      .where((type) => type.id.isNotEmpty && type.isActive)
      .toList(growable: false);
}

class AdminNoticeRecipient {
  final String userId;
  final String name;
  final String? subtitle;
  final String kind;

  const AdminNoticeRecipient({
    required this.userId,
    required this.name,
    this.subtitle,
    required this.kind,
  });

  factory AdminNoticeRecipient.fromJson(
    Map<String, dynamic> json, {
    required String kind,
  }) {
    final user = AdminJson.firstMap(json, const ['user', 'account']);
    final parent = AdminJson.firstMap(json, const ['parent', 'guardian']);
    final person = AdminJson.firstMap(
      json,
      kind == 'teacher' ? const ['teacher'] : const ['student'],
    );
    final userId = kind == 'student'
        ? AdminJson.firstString(parent, const ['user_id']) ??
              AdminJson.firstString(json, const ['parent_user_id']) ??
              AdminJson.firstString(json, const ['user_id']) ??
              AdminJson.firstString(user, const ['id']) ??
              AdminJson.firstString(person, const ['user_id']) ??
              ''
        : AdminJson.firstString(json, const ['user_id']) ??
              AdminJson.firstString(user, const ['id']) ??
              AdminJson.firstString(person, const ['user_id']) ??
              AdminJson.firstString(json, const ['id']) ??
              '';
    final name =
        AdminJson.firstString(json, const [
          'name',
          'full_name',
          'student_name',
          'teacher_name',
        ]) ??
        AdminJson.firstString(user, const ['name']) ??
        AdminJson.firstString(person, const ['name']) ??
        userId;
    return AdminNoticeRecipient(
      userId: userId,
      name: name,
      subtitle: AdminJson.firstString(json, const [
        'roll_no',
        'class_name',
        'phone',
        'email',
      ]),
      kind: kind,
    );
  }
}

class AdminSentNotice {
  final String id;
  final String title;
  final String message;
  final String? audience;
  final String? channel;
  final String? sentAt;
  final String? className;
  final String? status;
  final Map<String, dynamic> raw;

  const AdminSentNotice({
    required this.id,
    required this.title,
    required this.message,
    this.audience,
    this.channel,
    this.sentAt,
    this.className,
    this.status,
    this.raw = const {},
  });

  bool get isSentRecord {
    final type = (raw['type'] ?? '').toString().toLowerCase();
    final label = (raw['type_label'] ?? '').toString().toLowerCase();
    return type.contains('notification_sent') ||
        label.contains('notification_sent') ||
        title.trim().toLowerCase().startsWith('sent: ');
  }

  String get historyKey {
    if (isSentRecord && id.trim().isNotEmpty) return 'sent:${id.trim()}';
    final date = (raw['date'] ?? '').toString().trim();
    final time = (raw['time'] ?? '').toString().trim();
    return [
      isSentRecord ? 'sent' : 'group',
      title.trim(),
      message.trim(),
      audience?.trim() ?? '',
      date,
      time,
    ].join('|');
  }

  factory AdminSentNotice.fromJson(dynamic value) {
    final json = AdminJson.map(value);
    final data = json['data'] is Map ? AdminJson.map(json['data']) : json;
    final source = {...json, ...data};
    final rawType = AdminJson.firstString(source, const [
      'type',
      'audience',
      'recipient_type',
      'target',
    ]);
    final message =
        AdminJson.firstString(source, const [
          'message',
          'body',
          'description',
          'content',
        ]) ??
        '';
    final typeLabel = AdminJson.firstString(source, const ['type_label']) ?? '';
    final rawTitle =
        AdminJson.firstString(source, const ['title', 'subject']) ?? '';
    final isSentRecord =
        (rawType ?? '').toLowerCase().contains('notification_sent') ||
        typeLabel.toLowerCase().contains('notification_sent') ||
        rawTitle.trim().toLowerCase().startsWith('sent: ');
    final title = isSentRecord
        ? rawTitle.replaceFirst(RegExp(r'^sent:\s*', caseSensitive: false), '')
        : rawTitle;
    final parsedType = RegExp(
      r'Type:\s*([^\r\n]+)',
    ).firstMatch(message)?.group(1)?.trim();
    final parsedChannel = RegExp(
      r'Channel:\s*([^\r\n]+)',
    ).firstMatch(message)?.group(1)?.trim();
    final type = isSentRecord && (parsedType ?? '').isNotEmpty
        ? parsedType
        : rawType;
    final rawChannel = AdminJson.firstString(source, const [
      'delivery_channel',
      'channel',
    ]);
    final channel =
        rawChannel ?? ((parsedChannel ?? '').isEmpty ? null : parsedChannel);
    return AdminSentNotice(
      id: AdminJson.firstString(source, const ['id', 'notification_id']) ?? '',
      title: title,
      message: message,
      audience: type,
      channel: channel,
      sentAt: AdminJson.firstString(source, const [
        'sent_at',
        'created_at',
        'date',
      ]),
      className:
          AdminJson.firstString(source, const ['class_name']) ??
          adminNestedName(source, const ['class']),
      status: AdminJson.firstString(source, const ['status']),
      raw: source,
    );
  }
}

class AdminSentNoticePage {
  final List<AdminSentNotice> items;
  final AdminPageInfo info;

  const AdminSentNoticePage({
    this.items = const [],
    this.info = const AdminPageInfo(),
  });

  factory AdminSentNoticePage.fromPayload(dynamic payload, {int page = 1}) {
    final collection = adminFindCollection(payload, const [
      'notifications',
      'history',
      'sent',
      'records',
      'items',
      'data',
    ]);
    final parsed = collection
        .map(AdminSentNotice.fromJson)
        .toList(growable: false);
    final sentRecords = parsed
        .where((item) => item.isSentRecord)
        .toList(growable: false);
    final source = sentRecords.isNotEmpty ? sentRecords : parsed;
    final seen = <String>{};
    final items = <AdminSentNotice>[];
    for (final item in source) {
      if (seen.add(item.historyKey)) items.add(item);
    }
    return AdminSentNoticePage(
      items: items,
      info: AdminPageInfo.fromPayload(payload, requestedPage: page),
    );
  }
}

/// Recipients chosen for the absence message after attendance is saved.
class AdminAbsenceNotice {
  final String classId;
  final String? className;
  final String date;
  final List<AdminAttendanceEntry> absentStudents;

  const AdminAbsenceNotice({
    required this.classId,
    this.className,
    required this.date,
    required this.absentStudents,
  });

  bool get canTargetIndividuals =>
      absentStudents.isNotEmpty &&
      absentStudents.every(
        (student) => (student.notificationUserId ?? '').trim().isNotEmpty,
      );

  List<String> get userIds => absentStudents
      .map((student) => student.notificationUserId?.trim() ?? '')
      .where((id) => id.isNotEmpty)
      .toSet()
      .toList(growable: false);

  String get audience => canTargetIndividuals ? 'individual' : 'class';
}
