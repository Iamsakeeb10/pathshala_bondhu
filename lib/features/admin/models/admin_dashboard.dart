class AdminAttendanceSummary {
  final int? present;
  final int? late;
  final int? absent;
  final int? leave;
  final int? total;
  final int? enrolled;
  final num? percentage;
  final int? count;

  const AdminAttendanceSummary({
    this.present,
    this.late,
    this.absent,
    this.leave,
    this.total,
    this.enrolled,
    this.percentage,
    this.count,
  });

  bool get hasValue =>
      present != null ||
      late != null ||
      total != null ||
      enrolled != null ||
      percentage != null ||
      count != null;

  /// Present plus late, matching the previous dashboard fallback counts.
  int? get attended {
    if (present == null && late == null) return count;
    return (present ?? 0) + (late ?? 0);
  }

  /// Roster size for the attendance ratio. Prefer [enrolled] when today's
  /// [total] is only the marked count and can be 0 before attendance is taken.
  int? get expectedTotal {
    if (enrolled != null && enrolled! > 0) return enrolled;
    if (total != null && total! > 0) return total;
    return enrolled ?? total;
  }

  /// True when the dashboard reports today's attendance with no marked rows.
  bool get isNotTaken {
    if (count != null && present == null && late == null) return false;
    final marked = (present ?? 0) + (late ?? 0) + (absent ?? 0) + (leave ?? 0);
    if (marked > 0) return false;
    if (present == null &&
        late == null &&
        absent == null &&
        leave == null &&
        total == null) {
      return false;
    }
    return total == null || total == 0;
  }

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
        late: _asInt(_pickValue([map], const ['late', 'late_count'])),
        absent: _asInt(_pickValue([map], const ['absent', 'absent_count'])),
        leave: _asInt(
          _pickValue([map], const ['leave', 'leave_count', 'on_leave']),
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
        enrolled: _asInt(
          _pickValue(
            [map],
            const ['enrolled', 'enrolled_count', 'roster', 'roster_count'],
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

class AdminFinancialTrendPoint {
  final String month;
  final num income;
  final num expense;

  const AdminFinancialTrendPoint({
    required this.month,
    this.income = 0,
    this.expense = 0,
  });

  factory AdminFinancialTrendPoint.fromJson(Map<String, dynamic> json) {
    return AdminFinancialTrendPoint(
      month: _stringValue(json['month'] ?? json['label']),
      income: _asNum(json['income'] ?? json['total_income']) ?? 0,
      expense: _asNum(json['expense'] ?? json['total_expense']) ?? 0,
    );
  }
}

class AdminAdmissionsTrendPoint {
  final String month;
  final int count;

  const AdminAdmissionsTrendPoint({required this.month, this.count = 0});

  factory AdminAdmissionsTrendPoint.fromJson(Map<String, dynamic> json) {
    return AdminAdmissionsTrendPoint(
      month: _stringValue(json['month'] ?? json['label']),
      count:
          _asCount(json['count'] ?? json['total'] ?? json['admissions']) ?? 0,
    );
  }
}

class AdminRecentUser {
  final String id;
  final String name;
  final String? role;
  final String? joined;

  const AdminRecentUser({
    this.id = '',
    required this.name,
    this.role,
    this.joined,
  });

  factory AdminRecentUser.fromJson(Map<String, dynamic> json) {
    return AdminRecentUser(
      id: _stringValue(json['id']),
      name: _stringValue(
        json['name'] ?? json['full_name'] ?? json['student_name'],
      ),
      role: _nullableString(
        json['role'] ?? json['role_label'] ?? json['role_name'],
      ),
      joined: _nullableString(
        json['joined'] ??
            json['joined_at'] ??
            json['created_at'] ??
            json['created_human'] ??
            json['date'],
      ),
    );
  }
}

class AdminClassSummary {
  final String id;
  final String name;
  final int? numericValue;
  final int studentsCount;

  const AdminClassSummary({
    this.id = '',
    required this.name,
    this.numericValue,
    this.studentsCount = 0,
  });

  factory AdminClassSummary.fromJson(Map<String, dynamic> json) {
    return AdminClassSummary(
      id: _stringValue(json['id']),
      name: _stringValue(json['name'] ?? json['title'] ?? json['label']),
      numericValue: _asInt(json['numeric_value'] ?? json['numericValue']),
      studentsCount:
          _asCount(
            json['students_count'] ??
                json['student_count'] ??
                json['students'] ??
                json['total_students'],
          ) ??
          0,
    );
  }
}

class AdminDashboard {
  final int? activeStudents;
  final int? activeTeachers;
  final int? totalClasses;
  final int? totalSubjects;
  final int? newAdmissions;
  final int? upcomingExams;
  final AdminAttendanceSummary? todayStudentAttendance;
  final AdminAttendanceSummary? todayTeacherAttendance;
  final num? studentAttendanceRate;
  final num? teacherAttendanceRate;
  final num? todayFeesCollected;
  final num? monthFeesCollected;
  final num? monthFeesDue;
  final num? totalCollected;
  final num? tuitionCollected;
  final num? admissionCollected;
  final num? otherCollected;
  final int? unpaidFeesCount;
  final num? unpaidFeesAmount;
  final num? totalDue;
  final num? monthIncome;
  final num? monthExpense;
  final int? pendingLeaves;
  final bool? showFinance;
  final String? todayLabel;
  final String? month;
  final String? monthLabel;
  final bool isGlobal;
  final List<AdminFinancialTrendPoint> financialTrend;
  final List<AdminAdmissionsTrendPoint> admissionsTrend;
  final List<AdminRecentUser> recentUsers;
  final List<AdminRecentAdmission> recentAdmissions;

  /// Class roster rows from the dashboard payload. Null when the API omitted them.
  final List<AdminClassSummary>? classSummaries;

  const AdminDashboard({
    this.activeStudents,
    this.activeTeachers,
    this.totalClasses,
    this.totalSubjects,
    this.newAdmissions,
    this.upcomingExams,
    this.todayStudentAttendance,
    this.todayTeacherAttendance,
    this.studentAttendanceRate,
    this.teacherAttendanceRate,
    this.todayFeesCollected,
    this.monthFeesCollected,
    this.monthFeesDue,
    this.totalCollected,
    this.tuitionCollected,
    this.admissionCollected,
    this.otherCollected,
    this.unpaidFeesCount,
    this.unpaidFeesAmount,
    this.totalDue,
    this.monthIncome,
    this.monthExpense,
    this.pendingLeaves,
    this.showFinance,
    this.todayLabel,
    this.month,
    this.monthLabel,
    this.isGlobal = false,
    this.financialTrend = const [],
    this.admissionsTrend = const [],
    this.recentUsers = const [],
    this.recentAdmissions = const [],
    this.classSummaries,
  });

  bool get hasSummaryData =>
      activeStudents != null ||
      activeTeachers != null ||
      totalClasses != null ||
      totalSubjects != null ||
      newAdmissions != null ||
      upcomingExams != null ||
      todayStudentAttendance != null ||
      todayTeacherAttendance != null ||
      studentAttendanceRate != null ||
      teacherAttendanceRate != null ||
      todayFeesCollected != null ||
      monthFeesCollected != null ||
      monthFeesDue != null ||
      totalCollected != null ||
      tuitionCollected != null ||
      admissionCollected != null ||
      otherCollected != null ||
      unpaidFeesCount != null ||
      unpaidFeesAmount != null ||
      totalDue != null ||
      monthIncome != null ||
      monthExpense != null ||
      pendingLeaves != null ||
      financialTrend.isNotEmpty ||
      admissionsTrend.isNotEmpty ||
      recentUsers.isNotEmpty ||
      recentAdmissions.isNotEmpty ||
      (classSummaries != null && classSummaries!.isNotEmpty);

  num? get netBalance {
    if (monthIncome == null || monthExpense == null) return null;
    return monthIncome! - monthExpense!;
  }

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
    final feeSummaryMaps = _collectContainerMaps(json, const [
      'feeSummary',
      'fee_summary',
    ]);
    final totalCollected =
        _pickNum(feeSummaryMaps, const ['total_collected']) ??
        _pickNum(maps, const ['total_collected', 'total_fees_collected']);
    final tuitionCollected =
        _pickNum(feeSummaryMaps, const [
          'tuition_collected',
          'monthly_fees_collected',
          'monthly_fee_collected',
        ]) ??
        _pickNum(maps, const [
          'tuition_collected',
          'monthly_fees_collected',
          'monthly_fee_collected',
        ]);
    final admissionCollected =
        _pickNum(feeSummaryMaps, const [
          'admission_collected',
          'admission_fees',
        ]) ??
        _pickNum(maps, const ['admission_collected', 'admission_fees']);
    final otherCollected =
        _pickNum(feeSummaryMaps, const ['other_collected', 'other_fees']) ??
        _pickNum(maps, const ['other_collected', 'other_fees']);
    final feeSummaryMonth = _feeSummaryMonthTotals(feeSummaryMaps);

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
          'total_expenses',
          'expense',
        ]) ??
        _pickNum(financeMaps, const [
          'expense',
          'month_expense',
          'monthly_expense',
          'total_expense',
          'total_expenses',
        ]);

    final financialTrendRaw = _pickValue(maps, const [
      'financial_trend',
      'financialTrend',
    ]);
    final financialTrend = _asList(financialTrendRaw)
        .whereType<Map>()
        .map((item) => AdminFinancialTrendPoint.fromJson(_mapValue(item)))
        .where((item) => item.month.isNotEmpty)
        .toList(growable: false);

    final admissionsTrendRaw = _pickValue(maps, const [
      'admissions_trend',
      'admissionsTrend',
    ]);
    final admissionsTrend = _asList(admissionsTrendRaw)
        .whereType<Map>()
        .map((item) => AdminAdmissionsTrendPoint.fromJson(_mapValue(item)))
        .where((item) => item.month.isNotEmpty)
        .toList(growable: false);

    final recentUsersRaw = _pickValue(maps, const [
      'recentUsers',
      'recent_users',
      'recently_joined',
      'recentJoined',
    ]);
    final recentUsers = _asList(recentUsersRaw)
        .whereType<Map>()
        .map((item) => AdminRecentUser.fromJson(_mapValue(item)))
        .where((item) => item.name.isNotEmpty)
        .toList(growable: false);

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

    final classesRaw = _pickValue(maps, const [
      'classes',
      'class_summaries',
      'classSummaries',
    ]);
    final classSummaries = classesRaw == null
        ? null
        : _asList(classesRaw)
              .whereType<Map>()
              .map((item) => AdminClassSummary.fromJson(_mapValue(item)))
              .where((item) => item.id.isNotEmpty || item.name.isNotEmpty)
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
    final totalDue =
        _pickNum(feeSummaryMaps, const ['total_due', 'total_dues']) ??
        _pickNum(maps, const ['total_due', 'total_dues']);
    final unpaidFeesAmount = _pickAmount(maps, const [
      'unpaid_fees_amount',
      'unpaid_monthly_fees_amount',
      'unpaid_amount',
      'dues_amount',
      'due_amount',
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
            'total_students',
          ]) ??
          _pickNestedCount(maps, const ['students', 'student_stats']),
      activeTeachers:
          _pickInt(maps, const [
            'active_teachers',
            'active_teacher_count',
            'teachers_count',
            'total_active_teachers',
            'teachers_active',
            'total_teachers',
          ]) ??
          _pickNestedCount(maps, const ['teachers', 'teacher_stats']),
      totalClasses: _pickInt(maps, const ['total_classes', 'classes_count']),
      totalSubjects: _pickInt(maps, const ['total_subjects', 'subjects_count']),
      newAdmissions: _pickInt(maps, const ['new_admissions']),
      upcomingExams: _pickInt(maps, const ['upcoming_exams']),
      todayStudentAttendance: studentAttendanceRaw == null
          ? null
          : AdminAttendanceSummary.fromJson(studentAttendanceRaw),
      todayTeacherAttendance: teacherAttendanceRaw == null
          ? null
          : AdminAttendanceSummary.fromJson(teacherAttendanceRaw),
      studentAttendanceRate: _pickNum(maps, const ['student_attendance_rate']),
      teacherAttendanceRate: _pickNum(maps, const ['teacher_attendance_rate']),
      todayFeesCollected: todayFees,
      monthFeesCollected: feeSummaryMonth?.collected ?? monthFees,
      monthFeesDue: feeSummaryMonth?.due,
      totalCollected: totalCollected,
      tuitionCollected: tuitionCollected,
      admissionCollected: admissionCollected,
      otherCollected: otherCollected,
      unpaidFeesCount: unpaidFeesCount ?? fromContainers.count,
      unpaidFeesAmount: unpaidFeesAmount ?? fromContainers.amount,
      totalDue: totalDue,
      monthIncome: monthIncome,
      monthExpense: monthExpense,
      pendingLeaves: pendingLeaves,
      showFinance: _pickBool(maps, const ['show_finance', 'showFinance']),
      todayLabel: _pickString(maps, const ['today', 'today_label']),
      month: _pickString(maps, const ['month']),
      monthLabel: _pickString(maps, const ['monthLabel', 'month_label']),
      isGlobal: _pickBool(maps, const ['is_global', 'isGlobal']) ?? false,
      financialTrend: financialTrend,
      admissionsTrend: admissionsTrend,
      recentUsers: recentUsers,
      recentAdmissions: recentAdmissions,
      classSummaries: classSummaries,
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

({num? collected, num? due})? _feeSummaryMonthTotals(
  List<Map<String, dynamic>> feeSummaryMaps,
) {
  for (final map in feeSummaryMaps) {
    final months = _asList(
      map['months'],
    ).whereType<Map>().map((item) => _mapValue(item)).toList(growable: false);
    if (months.isEmpty) continue;
    Map<String, dynamic>? selected;
    for (final month in months) {
      if (_pickBool([month], const ['is_current']) ?? false) {
        selected = month;
        break;
      }
    }
    if (selected == null) {
      for (final month in months.reversed) {
        if (!(_pickBool([month], const ['is_future']) ?? false)) {
          selected = month;
          break;
        }
      }
    }
    selected ??= months.first;
    return (
      collected: _asNum(
        selected['total_collected'] ??
            selected['collected'] ??
            selected['tuition_collected'] ??
            selected['monthly_fee_collected'],
      ),
      due: _asNum(selected['due'] ?? selected['due_amount']),
    );
  }
  return null;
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

String? _pickString(List<Map<String, dynamic>> maps, List<String> keys) {
  final value = _pickValue(maps, keys);
  if (value == null || value is Map || value is List) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

bool? _pickBool(List<Map<String, dynamic>> maps, List<String> keys) {
  final value = _pickValue(maps, keys);
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final normalized = value.trim().toLowerCase();
    if (normalized == 'true' || normalized == '1' || normalized == 'yes') {
      return true;
    }
    if (normalized == 'false' || normalized == '0' || normalized == 'no') {
      return false;
    }
  }
  return null;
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
      'classes',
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
