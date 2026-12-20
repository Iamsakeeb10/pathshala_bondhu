class AdminAttendanceSummary {
  final int? present;
  final int? total;
  final num? percentage;
  final int? count;

  const AdminAttendanceSummary({
    this.present,
    this.total,
    this.percentage,
    this.count,
  });

  bool get hasValue =>
      present != null || total != null || percentage != null || count != null;

  factory AdminAttendanceSummary.fromJson(dynamic raw) {
    if (raw is Map) {
      final map = _mapValue(raw);
      return AdminAttendanceSummary(
        present: _asInt(
          _pickValue(
            [map],
            const [
              'present',
              'present_count',
              'attended',
              'attended_count',
              'marked',
              'marked_count',
            ],
          ),
        ),
        total: _asInt(
          _pickValue(
            [map],
            const [
              'total',
              'total_count',
              'total_students',
              'total_teachers',
              'expected',
              'student_count',
              'teacher_count',
            ],
          ),
        ),
        percentage: _asNum(
          _pickValue(
            [map],
            const ['percentage', 'percent', 'rate', 'attendance_percentage'],
          ),
        ),
        count: _asInt(
          _pickValue([map], const ['count', 'today_count', 'attendance_count']),
        ),
      );
    }
    if (raw is String && _asNum(raw) == null) {
      return const AdminAttendanceSummary();
    }
    final count = _asInt(raw);
    if (count == null) return const AdminAttendanceSummary();
    return AdminAttendanceSummary(count: count);
  }

  factory AdminAttendanceSummary.fromCount(int count) {
    return AdminAttendanceSummary(count: count);
  }
}

class AdminRecentAdmission {
  final String name;
  final String? className;
  final String? date;
  final String? id;
  final String? studentId;

  const AdminRecentAdmission({
    required this.name,
    this.className,
    this.date,
    this.id,
    this.studentId,
  });

  factory AdminRecentAdmission.fromJson(Map<String, dynamic> json) {
    final name = _stringValue(
      json['name'] ??
          json['student_name'] ??
          json['full_name'] ??
          json['title'] ??
          json['student'],
    );
    return AdminRecentAdmission(
      id: _nullableString(json['admission_id'] ?? json['id']),
      studentId: _nullableString(json['student_id']),
      name: name,
      className: _nullableString(
        json['class_name'] ??
            json['class'] ??
            json['batch'] ??
            json['class_batch'] ??
            json['section_name'],
      ),
      date: _nullableString(
        json['date'] ??
            json['admission_date'] ??
            json['created_at'] ??
            json['joined_at'],
      ),
    );
  }
}

class AdminDuesSummary {
  final int? count;
  final num? amount;

  const AdminDuesSummary({this.count, this.amount});

  bool get hasValue => count != null || amount != null;
}

class AdminDashboard {
  final int? activeStudents;
  final int? activeTeachers;
  final AdminAttendanceSummary? todayStudentAttendance;
  final AdminAttendanceSummary? todayTeacherAttendance;
  final num? todayFeesCollected;
  final num? monthFeesCollected;
  final int? unpaidFeesCount;
  final num? unpaidFeesAmount;
  final num? monthIncome;
  final num? monthExpense;
  final int? pendingLeaves;
  final List<AdminRecentAdmission> recentAdmissions;

  const AdminDashboard({
    this.activeStudents,
    this.activeTeachers,
    this.todayStudentAttendance,
    this.todayTeacherAttendance,
    this.todayFeesCollected,
    this.monthFeesCollected,
    this.unpaidFeesCount,
    this.unpaidFeesAmount,
    this.monthIncome,
    this.monthExpense,
    this.pendingLeaves,
    this.recentAdmissions = const [],
  });

  bool get hasSummaryData =>
      activeStudents != null ||
      activeTeachers != null ||
      todayStudentAttendance != null ||
      todayTeacherAttendance != null ||
      todayFeesCollected != null ||
      monthFeesCollected != null ||
      unpaidFeesCount != null ||
      unpaidFeesAmount != null ||
      monthIncome != null ||
      monthExpense != null ||
      pendingLeaves != null ||
      recentAdmissions.isNotEmpty;

  factory AdminDashboard.fromJson(Map<String, dynamic> json) {
    final maps = _collectCandidateMaps(json);
    final feeMaps = _collectContainerMaps(json, const [
      'fee_collection',
      'feeCollection',
      'fees',
      'collection',
    ]);
    final financeMaps = _collectContainerMaps(json, const [
      'income_expense',
      'incomeExpense',
      'finance',
      'finances',
      'expenses',
    ]);

    final todayFees =
        _pickNum(maps, const [
          'today_fees_collected',
          'today_fee_collection',
          'today_collection',
          'fees_collected_today',
          'fee_collection_today',
          'collection_today',
          'today_income',
        ]) ??
        _pickNum(feeMaps, const [
          'today',
          'today_collected',
          'today_amount',
          'collected_today',
        ]);

    final monthFees =
        _pickNum(maps, const [
          'month_fees_collected',
          'monthly_fee_collection',
          'monthly_fees_collected',
          'fees_collected_this_month',
          'fees_collected_month',
          'month_collection',
        ]) ??
        _pickNum(feeMaps, const [
          'month',
          'month_collected',
          'month_amount',
          'collected_month',
          'this_month',
          'total_collected',
        ]);

    final monthIncome =
        _pickNum(maps, const [
          'month_income',
          'monthly_income',
          'income_this_month',
          'income_month',
          'total_income',
          'income',
        ]) ??
        _pickNum(financeMaps, const [
          'income',
          'month_income',
          'monthly_income',
          'total_income',
        ]);

    final monthExpense =
        _pickNum(maps, const [
          'month_expense',
          'monthly_expense',
          'expense_this_month',
          'expense_month',
          'total_expense',
          'expense',
        ]) ??
        _pickNum(financeMaps, const [
          'expense',
          'month_expense',
          'monthly_expense',
          'total_expense',
        ]);

    final recentRaw = _pickValue(maps, const [
      'recent_admissions',
      'recent_admission',
      'recent_admissions_list',
      'recent_students',
      'new_admissions',
      'latest_admissions',
      'recent_signups',
    ]);
    final recentList = _asList(recentRaw);
    final recentAdmissions = recentList
        .whereType<Map>()
        .map((item) => AdminRecentAdmission.fromJson(_mapValue(item)))
        .where((item) => item.name.isNotEmpty)
        .toList(growable: false);

    final studentAttendanceRaw =
        _pickValue(maps, const [
          'today_student_attendance',
          'student_attendance_today',
          'students_attendance_today',
          'student_attendance',
          'students_present_today',
        ]) ??
        _attendanceFromContainer(maps, const ['student', 'students']);
    final teacherAttendanceRaw =
        _pickValue(maps, const [
          'today_teacher_attendance',
          'teacher_attendance_today',
          'teachers_attendance_today',
          'teacher_attendance',
          'teachers_present_today',
        ]) ??
        _attendanceFromContainer(maps, const ['teacher', 'teachers']);

    final pendingLeaves =
        _pickCount(maps, const [
          'pending_leaves',
          'pending_leave_requests',
          'pending_leave_count',
          'leaves_pending',
          'leave_requests_pending',
        ]) ??
        _countFromContainers(maps, const ['leaves', 'leave_requests', 'leave']);

    final unpaidFeesCount = _pickCount(maps, const [
      'unpaid_fees_count',
      'unpaid_monthly_fees_count',
      'unpaid_count',
      'dues_count',
      'pending_dues_count',
      'unpaid_fee_count',
    ]);
    final unpaidFeesAmount = _pickAmount(maps, const [
      'unpaid_fees_amount',
      'unpaid_monthly_fees_amount',
      'unpaid_amount',
      'dues_amount',
      'due_amount',
      'total_due',
      'total_dues',
      'outstanding_amount',
    ]);

    final fromContainers = _duesFromContainers(maps);

    return AdminDashboard(
      activeStudents:
          _pickInt(maps, const [
            'active_students',
            'active_student_count',
            'students_count',
            'total_active_students',
            'students_active',
          ]) ??
          _pickNestedCount(maps, const ['students', 'student_stats']),
      activeTeachers:
          _pickInt(maps, const [
            'active_teachers',
            'active_teacher_count',
            'teachers_count',
            'total_active_teachers',
            'teachers_active',
          ]) ??
          _pickNestedCount(maps, const ['teachers', 'teacher_stats']),
      todayStudentAttendance: studentAttendanceRaw == null
          ? null
          : AdminAttendanceSummary.fromJson(studentAttendanceRaw),
      todayTeacherAttendance: teacherAttendanceRaw == null
          ? null
          : AdminAttendanceSummary.fromJson(teacherAttendanceRaw),
      todayFeesCollected: todayFees,
      monthFeesCollected: monthFees,
      unpaidFeesCount: unpaidFeesCount ?? fromContainers.count,
      unpaidFeesAmount: unpaidFeesAmount ?? fromContainers.amount,
      monthIncome: monthIncome,
      monthExpense: monthExpense,
      pendingLeaves: pendingLeaves,
      recentAdmissions: recentAdmissions,
    );
  }
}

dynamic _attendanceFromContainer(
  List<Map<String, dynamic>> maps,
  List<String> typeKeys,
) {
  for (final map in maps) {
    for (final containerKey in const ['attendance', 'today_attendance']) {
      final container = map[containerKey];
      if (container is! Map) continue;
      final nested = _mapValue(container);
      for (final typeKey in typeKeys) {
        final value = nested[typeKey];
        if (value != null) return value;
      }
    }
  }
  return null;
}

int? _countFromContainers(
  List<Map<String, dynamic>> maps,
  List<String> containerKeys,
) {
  for (final map in maps) {
    for (final key in containerKeys) {
      final value = map[key];
      if (value == null) continue;
      final count = _asCount(value);
      if (count != null) return count;
    }
  }
  return null;
}

List<Map<String, dynamic>> _collectCandidateMaps(Map<String, dynamic> root) {
  final maps = <Map<String, dynamic>>[];
  void add(dynamic value, int depth) {
    if (value is! Map || depth > 3) return;
    final map = _mapValue(value);
    maps.add(map);
    for (final key in const [
      'stats',
      'statistics',
      'summary',
      'counts',
      'overview',
      'finance',
      'finances',
      'income_expense',
      'incomeExpense',
      'fee_collection',
      'feeCollection',
      'fees',
      'attendance',
      'leaves',
      'dues',
      'monthly_fees',
      'data',
    ]) {
      final child = map[key];
      if (child is Map) add(child, depth + 1);
    }
  }

  add(root, 0);
  return maps;
}

List<Map<String, dynamic>> _collectContainerMaps(
  Map<String, dynamic> root,
  List<String> containerKeys,
) {
  final maps = <Map<String, dynamic>>[];
  void scan(dynamic value, int depth) {
    if (value is! Map || depth > 3) return;
    final map = _mapValue(value);
    for (final key in containerKeys) {
      final child = map[key];
      if (child is Map) {
        maps.add(_mapValue(child));
        scan(child, depth + 1);
      }
    }
    for (final child in map.values) {
      if (child is Map) scan(child, depth + 1);
    }
  }

  scan(root, 0);
  return maps;
}

AdminDuesSummary _duesFromContainers(List<Map<String, dynamic>> maps) {
  int? count;
  num? amount;
  for (final map in maps) {
    final values = <dynamic>[];
    map.forEach((key, value) {
      final normalized = key.toLowerCase().replaceAll('-', '_');
      if (normalized.contains('unpaid') ||
          normalized == 'dues' ||
          normalized.contains('due')) {
        values.add(value);
      }
    });
    for (final value in values) {
      if (value is Map) {
        final nested = _mapValue(value);
        count ??= _asCount(nested);
        amount ??= _asAmount(nested);
      } else if (value is List) {
        count ??= value.length;
      }
    }
  }
  return AdminDuesSummary(count: count, amount: amount);
}

dynamic _pickValue(List<Map<String, dynamic>> maps, List<String> keys) {
  for (final map in maps) {
    for (final key in keys) {
      final value = map[key];
      if (value != null) return value;
    }
  }
  return null;
}

num? _pickNum(List<Map<String, dynamic>> maps, List<String> keys) {
  return _asNum(_pickValue(maps, keys));
}

int? _pickInt(List<Map<String, dynamic>> maps, List<String> keys) {
  return _asCount(_pickValue(maps, keys));
}

int? _pickNestedCount(
  List<Map<String, dynamic>> maps,
  List<String> containerKeys,
) {
  for (final map in maps) {
    for (final key in containerKeys) {
      final value = map[key];
      if (value is Map) {
        final count = _asCount(value);
        if (count != null) return count;
      }
    }
  }
  return null;
}

int? _pickCount(List<Map<String, dynamic>> maps, List<String> keys) {
  return _asCount(_pickValue(maps, keys));
}

num? _pickAmount(List<Map<String, dynamic>> maps, List<String> keys) {
  return _asAmount(_pickValue(maps, keys));
}

int? _asCount(dynamic value) {
  if (value is List) return value.length;
  if (value is Map) {
    final map = _mapValue(value);
    for (final key in const [
      'count',
      'total_count',
      'total',
      'pending',
      'pending_count',
      'value',
    ]) {
      final count = _asInt(map[key]);
      if (count != null) return count;
    }
    for (final key in const ['data', 'items', 'records', 'results']) {
      final list = map[key];
      if (list is List) return list.length;
    }
    return null;
  }
  return _asInt(value);
}

num? _asAmount(dynamic value) {
  if (value is Map) {
    final map = _mapValue(value);
    for (final key in const [
      'amount',
      'total_amount',
      'total',
      'due_amount',
      'unpaid_amount',
      'value',
    ]) {
      final amount = _asNum(map[key]);
      if (amount != null) return amount;
    }
    return null;
  }
  return _asNum(value);
}

num? _asNum(dynamic value) {
  if (value is num) return value;
  if (value is String) {
    final cleaned = value.replaceAll(RegExp(r'[^0-9.\-]'), '');
    if (cleaned.isEmpty || cleaned == '-' || cleaned == '.') return null;
    return num.tryParse(cleaned);
  }
  if (value is Map) {
    final map = _mapValue(value);
    for (final key in const ['value', 'amount', 'total', 'count']) {
      final number = _asNum(map[key]);
      if (number != null) return number;
    }
  }
  return null;
}

int? _asInt(dynamic value) {
  final number = _asNum(value);
  if (number == null) return null;
  return number.toInt();
}

List<dynamic> _asList(dynamic value) {
  if (value is List) return value;
  if (value is Map) {
    final map = _mapValue(value);
    for (final key in const [
      'data',
      'items',
      'records',
      'results',
      'admissions',
      'students',
    ]) {
      final list = map[key];
      if (list is List) return list;
    }
  }
  return const [];
}

Map<String, dynamic> _mapValue(dynamic value) {
  if (value is! Map) return <String, dynamic>{};
  return value.map((key, item) => MapEntry(key.toString(), item));
}

String _stringValue(dynamic value) {
  if (value == null) return '';
  if (value is Map) {
    final map = _mapValue(value);
    return _stringValue(
      map['name'] ?? map['father_name'] ?? map['full_name'] ?? map['id'],
    );
  }
  return value.toString().trim();
}

String? _nullableString(dynamic value) {
  if (value == null) return null;
  final text = _stringValue(value);
  return text.isEmpty ? null : text;
}
