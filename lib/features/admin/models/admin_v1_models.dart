import 'admin_daily_work.dart';
import 'admin_form_models.dart';
import 'admin_json.dart';

/// Generic paginated list parsed from an admin endpoint.
class AdminPage<T> {
  final List<T> items;
  final int page;
  final int lastPage;
  final int total;
  final bool hasMore;

  /// Money total for the current filter, covering every page.
  final num? amountTotal;

  const AdminPage({
    required this.items,
    this.page = 1,
    this.lastPage = 1,
    this.total = 0,
    this.hasMore = false,
    this.amountTotal,
  });

  static AdminPage<T> parse<T>(
    dynamic payload,
    T Function(Map<String, dynamic>) parse, {
    int page = 1,
    List<String> listKeys = const [
      'items',
      'records',
      'data',
      'results',
      'list',
    ],
  }) {
    final root = AdminJson.map(payload);
    final collection = payload is List
        ? AdminJson.mapList(payload)
        : _collection(root, listKeys);
    final merged = <String, dynamic>{...root};
    for (final key in listKeys) {
      if (root[key] is Map) merged.addAll(AdminJson.map(root[key]));
    }
    final meta = AdminJson.firstMap(merged, const ['meta', 'pagination']);
    final lastPage =
        AdminJson.integer(
          meta['last_page'] ??
              merged['last_page'] ??
              merged['total_pages'] ??
              merged['pages'],
        ) ??
        page;
    final total =
        AdminJson.integer(meta['total'] ?? merged['total']) ??
        (collection.isNotEmpty ? collection.length : 0);
    final current =
        AdminJson.integer(meta['current_page'] ?? merged['current_page']) ??
        page;
    return AdminPage<T>(
      items: collection.map(parse).toList(growable: false),
      page: current,
      lastPage: lastPage,
      total: total,
      hasMore: current < lastPage,
      amountTotal: AdminJson.number(
        AdminJson.firstValue(merged, const [
              'totalAmount',
              'total_amount',
              'amount_total',
            ]) ??
            AdminJson.firstValue(root, const [
              'totalAmount',
              'total_amount',
              'amount_total',
            ]),
      ),
    );
  }

  static List<Map<String, dynamic>> _collection(
    Map<String, dynamic> root,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = root[key];
      if (value is List) return AdminJson.mapList(value);
      if (value is Map) {
        final nested = AdminJson.map(value);
        for (final nestedKey in keys) {
          final nestedValue = nested[nestedKey];
          if (nestedValue is List) return AdminJson.mapList(nestedValue);
        }
      }
    }
    if (root.isNotEmpty && !root.containsKey('meta')) {
      return [root];
    }
    return const [];
  }
}

class AdminPerson {
  final String id;
  final String name;
  final String? email;
  final String? phone;
  final String? designation;
  final String? avatarUrl;
  final String? department;
  final String? joiningDate;
  final num? salary;
  final Map<String, dynamic> raw;

  const AdminPerson({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.designation,
    this.avatarUrl,
    this.department,
    this.joiningDate,
    this.salary,
    this.raw = const {},
  });

  factory AdminPerson.fromJson(
    Map<String, dynamic> json, {
    bool employee = false,
  }) {
    final nested = AdminJson.firstMap(
      json,
      employee ? const ['employee'] : const ['teacher', 'employee'],
    );
    final source = nested.isEmpty ? json : {...json, ...nested};
    final user = source['user'] is Map
        ? AdminJson.map(source['user'])
        : const <String, dynamic>{};
    final merged = {...user, ...source};
    return AdminPerson(
      id: AdminJson.firstString(merged, const ['id', 'user_id']) ?? '',
      name: AdminJson.firstString(merged, const ['name']) ?? '',
      email: AdminJson.firstString(merged, const ['email']),
      phone: AdminJson.firstString(merged, const ['phone', 'phone_number']),
      designation: AdminJson.firstString(merged, const ['designation']),
      avatarUrl: AdminJson.firstString(merged, const [
        'avatar_url',
        'avatarUrl',
        'photo_url',
        'photo',
      ]),
      department: AdminJson.firstString(merged, const ['department']),
      joiningDate: AdminJson.firstString(merged, const [
        'joining_date',
        'hire_date',
      ]),
      salary: AdminJson.number(merged['salary']),
      raw: merged,
    );
  }

  String get contactPhone => phone?.trim() ?? '';
}

class AdminClassBatch {
  final String id;
  final String name;
  final int? numericValue;
  final int? studentsCount;
  final List<AdminOption> subjects;
  final Map<String, dynamic> raw;

  const AdminClassBatch({
    required this.id,
    required this.name,
    this.numericValue,
    this.studentsCount,
    this.subjects = const [],
    this.raw = const {},
  });

  factory AdminClassBatch.fromJson(Map<String, dynamic> json) {
    final subjectsRaw =
        json['subjects'] ?? json['subject_ids'] ?? json['subject_list'];
    return AdminClassBatch(
      id: AdminJson.idOf(json),
      name: AdminJson.firstString(json, const ['name', 'title']) ?? '',
      numericValue: AdminJson.integer(json['numeric_value']),
      studentsCount: AdminJson.integer(
        json['students_count'] ??
            json['studentsCount'] ??
            json['total_students'],
      ),
      subjects: AdminOption.listFrom(subjectsRaw),
      raw: json,
    );
  }
}

class AdminExam {
  final String id;
  final String name;
  final bool isActive;
  final String? semesterId;
  final String? semesterName;
  final Map<String, dynamic> raw;

  const AdminExam({
    required this.id,
    required this.name,
    this.isActive = true,
    this.semesterId,
    this.semesterName,
    this.raw = const {},
  });

  factory AdminExam.fromJson(Map<String, dynamic> json) {
    final semester = json['semester'] is Map
        ? AdminJson.map(json['semester'])
        : const <String, dynamic>{};
    return AdminExam(
      id: AdminJson.idOf(json),
      name: AdminJson.firstString(json, const ['name', 'title']) ?? '',
      isActive: json.containsKey('is_active')
          ? AdminJson.boolean(json['is_active'])
          : true,
      semesterId:
          AdminJson.firstString(json, const ['semester_id']) ??
          AdminJson.idOf(semester),
      semesterName:
          AdminJson.firstString(json, const ['semester_name']) ??
          AdminJson.firstString(semester, const ['name', 'title']),
      raw: json,
    );
  }
}

class AdminExamOptions {
  final List<AdminOption> semesters;
  final String? semesterId;
  final bool isActive;
  final Map<String, dynamic> raw;

  const AdminExamOptions({
    this.semesters = const [],
    this.semesterId,
    this.isActive = true,
    this.raw = const {},
  });

  factory AdminExamOptions.fromPayload(dynamic payload) {
    final root = adminPayloadMap(payload);
    Map<String, dynamic>? candidate;
    for (final key in const [
      'exam',
      'academicExam',
      'academic_exam',
      'current',
      'prefill',
      'record',
    ]) {
      final value = root[key];
      if (value is Map) {
        candidate = AdminJson.map(value);
        break;
      }
    }
    final current = candidate ?? root;
    List<AdminOption> semesters = const [];
    final optionsMap = root['options'] is Map
        ? AdminJson.map(root['options'])
        : const <String, dynamic>{};
    final candidates = <dynamic>[
      root['semesters'],
      root['semester_list'],
      root['academic_semesters'],
      optionsMap['semesters'],
      optionsMap['semester_list'],
    ];
    for (final value in candidates) {
      if (value == null) continue;
      final parsed = AdminOption.listFrom(
        value,
      ).where((item) => item.id.isNotEmpty).toList(growable: false);
      if (parsed.isNotEmpty) {
        semesters = parsed;
        break;
      }
    }
    return AdminExamOptions(
      semesters: semesters,
      semesterId:
          AdminJson.firstString(current, const ['semester_id']) ??
          AdminJson.idOf(current['semester']),
      isActive: current.containsKey('is_active')
          ? AdminJson.boolean(current['is_active'])
          : true,
      raw: root,
    );
  }
}

class AdminResultRow {
  final String id;
  final String studentId;
  final String studentName;
  final String? rollNo;
  final num? marks;
  final String? grade;
  final num? gpa;
  final num? total;
  final int? position;
  final String? status;
  final bool? isPublic;
  final String? examId;
  final String? classId;
  final String? className;
  final String? examName;
  final Map<String, dynamic> raw;

  const AdminResultRow({
    required this.id,
    required this.studentId,
    required this.studentName,
    this.rollNo,
    this.marks,
    this.grade,
    this.gpa,
    this.total,
    this.position,
    this.status,
    this.isPublic,
    this.examId,
    this.classId,
    this.className,
    this.examName,
    this.raw = const {},
  });

  factory AdminResultRow.fromJson(Map<String, dynamic> json) {
    final student = json['student'] is Map
        ? AdminJson.map(json['student'])
        : const <String, dynamic>{};
    final merged = {...student, ...json};
    final key = AdminJson.string(json['key']) ?? '';
    final keyStudentId = key.contains('|')
        ? key.split('|').first.trim()
        : (key.contains('-') ? key.split('-').first.trim() : '');
    final keyExamId = key.contains('|')
        ? key.split('|').last.trim()
        : (key.contains('-') ? key.split('-').last.trim() : '');
    final rawPublic = merged['is_public'] ?? merged['published'];
    final exam = json['exam'] is Map
        ? AdminJson.map(json['exam'])
        : const <String, dynamic>{};
    final schoolClass = json['class'] is Map
        ? AdminJson.map(json['class'])
        : (json['school_class'] is Map
              ? AdminJson.map(json['school_class'])
              : const <String, dynamic>{});
    return AdminResultRow(
      examId:
          AdminJson.firstString(json, const ['exam_id']) ??
          AdminJson.firstString(exam, const ['id']) ??
          (keyExamId.isNotEmpty ? keyExamId : null),
      classId:
          AdminJson.firstString(json, const ['class_id']) ??
          AdminJson.firstString(schoolClass, const ['id']),
      className:
          AdminJson.firstString(merged, const ['class_name']) ??
          AdminJson.firstString(schoolClass, const ['name']) ??
          (json['class'] is String ? AdminJson.string(json['class']) : null),
      examName:
          AdminJson.firstString(merged, const ['exam_name']) ??
          AdminJson.firstString(exam, const ['name']) ??
          (json['exam'] is String ? AdminJson.string(json['exam']) : null),
      id: AdminJson.idOf(json),
      studentId:
          AdminJson.firstString(json, const ['student_id']) ??
          AdminJson.firstString(student, const ['id', 'student_id']) ??
          (keyStudentId.isNotEmpty ? keyStudentId : null) ??
          AdminJson.firstString(json, const ['id']) ??
          '',
      studentName:
          AdminJson.firstString(merged, const [
            'student_name',
            'name',
            'student',
          ]) ??
          '',
      rollNo: AdminJson.firstString(merged, const ['roll_no', 'roll']),
      marks: AdminJson.number(
        merged['marks'] ?? merged['mark'] ?? merged['obtained_marks'],
      ),
      grade: AdminJson.firstString(merged, const ['grade']),
      gpa: AdminJson.number(
        merged['gpa'] ?? merged['average_gpa'] ?? merged['avg_gpa'],
      ),
      total: AdminJson.number(
        merged['total'] ?? merged['total_marks'] ?? merged['total_obtained'],
      ),
      position: AdminJson.integer(
        merged['position'] ?? merged['rank'] ?? merged['merit_position'],
      ),
      status: AdminJson.firstString(merged, const ['status', 'result_status']),
      isPublic: rawPublic == null ? null : AdminJson.boolean(rawPublic),
      raw: merged,
    );
  }
}

class AdminSubjectMark {
  final String? resultId;
  final String subjectId;
  final String subjectName;
  final num? marks;
  final String? grade;
  final num? gpa;
  final Map<String, dynamic> raw;

  const AdminSubjectMark({
    this.resultId,
    required this.subjectId,
    required this.subjectName,
    this.marks,
    this.grade,
    this.gpa,
    this.raw = const {},
  });

  factory AdminSubjectMark.fromJson(Map<String, dynamic> json) {
    final subject = json['subject'] is Map
        ? AdminJson.map(json['subject'])
        : const <String, dynamic>{};
    final merged = {...subject, ...json};
    return AdminSubjectMark(
      resultId: AdminJson.firstString(json, const [
        'result_id',
        'student_result_id',
      ]),
      subjectId:
          AdminJson.firstString(merged, const ['subject_id', 'id']) ?? '',
      subjectName:
          AdminJson.firstString(merged, const [
            'subject_name',
            'name',
            'subject',
          ]) ??
          '',
      marks: AdminJson.number(
        merged['marks'] ?? merged['mark'] ?? merged['obtained_marks'],
      ),
      grade: AdminJson.firstString(merged, const ['grade']),
      gpa: AdminJson.number(merged['gpa']),
      raw: merged,
    );
  }
}

class AdminStudentResult {
  final String studentName;
  final String? rollNo;
  final String? className;
  final String? examName;
  final num? total;
  final num? gpa;
  final String? grade;
  final String? status;
  final List<AdminSubjectMark> subjects;
  final Map<String, dynamic> raw;

  const AdminStudentResult({
    this.studentName = '',
    this.rollNo,
    this.className,
    this.examName,
    this.total,
    this.gpa,
    this.grade,
    this.status,
    this.subjects = const [],
    this.raw = const {},
  });

  factory AdminStudentResult.fromPayload(dynamic payload) {
    final root = adminPayloadMap(payload);
    final student = root['student'] is Map
        ? AdminJson.map(root['student'])
        : const <String, dynamic>{};
    final exam = root['exam'] is Map
        ? AdminJson.map(root['exam'])
        : const <String, dynamic>{};
    final collection = adminFindCollection(root, const [
      'subjects',
      'marks',
      'results',
      'items',
      'data',
    ]);
    return AdminStudentResult(
      studentName:
          AdminJson.firstString(student, const ['name', 'student_name']) ??
          AdminJson.firstString(root, const ['student_name']) ??
          '',
      rollNo:
          AdminJson.firstString(student, const ['roll_no', 'roll']) ??
          AdminJson.firstString(root, const ['roll_no', 'roll']),
      className:
          AdminJson.firstString(student, const ['class', 'class_name']) ??
          AdminJson.firstString(root, const ['class_name']),
      examName:
          AdminJson.firstString(exam, const ['name']) ??
          (root['exam'] is String ? AdminJson.string(root['exam']) : null) ??
          AdminJson.firstString(root, const ['exam_name']),
      total: AdminJson.number(
        root['total_marks'] ?? root['total'] ?? root['total_obtained'],
      ),
      gpa: AdminJson.number(root['gpa'] ?? root['average_gpa']),
      grade: AdminJson.firstString(root, const ['total_grade', 'grade']),
      status: AdminJson.firstString(root, const ['status', 'result_status']),
      subjects: collection
          .map(AdminSubjectMark.fromJson)
          .where((mark) => mark.subjectName.isNotEmpty || mark.marks != null)
          .toList(growable: false),
      raw: root,
    );
  }
}

class AdminAcademicSession {
  final String id;
  final String title;
  final bool isCurrent;
  final Map<String, dynamic> raw;

  const AdminAcademicSession({
    required this.id,
    required this.title,
    this.isCurrent = false,
    this.raw = const {},
  });

  factory AdminAcademicSession.fromJson(Map<String, dynamic> json) {
    return AdminAcademicSession(
      id: AdminJson.idOf(json),
      title:
          AdminJson.firstString(json, const [
            'title',
            'name',
            'session_name',
          ]) ??
          '',
      isCurrent: AdminJson.boolean(
        json['is_current'] ?? json['current'] ?? json['isCurrent'],
      ),
      raw: json,
    );
  }
}

class AdminGradeSystem {
  final String id;
  final String name;
  final int? maxMarks;
  final int? passMarks;
  final Map<String, dynamic> raw;

  const AdminGradeSystem({
    required this.id,
    required this.name,
    this.maxMarks,
    this.passMarks,
    this.raw = const {},
  });

  factory AdminGradeSystem.fromJson(Map<String, dynamic> json) {
    return AdminGradeSystem(
      id: AdminJson.idOf(json),
      name: AdminJson.firstString(json, const ['name', 'title']) ?? '',
      maxMarks: AdminJson.integer(json['max_marks'] ?? json['maxMarks']),
      passMarks: AdminJson.integer(
        json['min_passing_marks'] ?? json['pass_marks'] ?? json['passMarks'],
      ),
      raw: json,
    );
  }
}

class AdminSubjectRecord {
  final String id;
  final String name;
  final String? code;
  final String? gradeSystemId;
  final String? gradeSystemName;
  final int? maxMarks;
  final Map<String, dynamic> raw;

  const AdminSubjectRecord({
    required this.id,
    required this.name,
    this.code,
    this.gradeSystemId,
    this.gradeSystemName,
    this.maxMarks,
    this.raw = const {},
  });

  factory AdminSubjectRecord.fromJson(Map<String, dynamic> json) {
    final grade = AdminJson.firstMap(json, const [
      'grade_system',
      'gradeSystem',
    ]);
    return AdminSubjectRecord(
      id: AdminJson.idOf(json),
      name: AdminJson.firstString(json, const ['name', 'title']) ?? '',
      code: AdminJson.firstString(json, const ['code']),
      gradeSystemId:
          AdminJson.firstString(json, const ['grade_system_id']) ??
          AdminJson.firstString(grade, const ['id']),
      gradeSystemName:
          AdminJson.firstString(json, const ['grade_system_name']) ??
          AdminJson.firstString(grade, const ['name', 'title']),
      maxMarks: AdminJson.integer(json['max_marks'] ?? json['maxMarks']),
      raw: json,
    );
  }
}

class AdminRoutinePeriod {
  final String id;
  final String? classId;
  final String? className;
  final String? subjectId;
  final String? subjectName;
  final String? teacherId;
  final String? teacherName;
  final String? examId;
  final String? examName;
  final String? day;
  final String? startTime;
  final String? endTime;
  final String? roomNumber;
  final Map<String, dynamic> raw;

  const AdminRoutinePeriod({
    required this.id,
    this.classId,
    this.className,
    this.subjectId,
    this.subjectName,
    this.teacherId,
    this.teacherName,
    this.examId,
    this.examName,
    this.day,
    this.startTime,
    this.endTime,
    this.roomNumber,
    this.raw = const {},
  });

  factory AdminRoutinePeriod.fromJson(Map<String, dynamic> json) {
    final subject = json['subject'] is Map
        ? AdminJson.map(json['subject'])
        : const <String, dynamic>{};
    final teacher = json['teacher'] is Map
        ? AdminJson.map(json['teacher'])
        : const <String, dynamic>{};
    final klass = json['class'] is Map
        ? AdminJson.map(json['class'])
        : const <String, dynamic>{};
    final merged = {...klass, ...teacher, ...subject, ...json};
    return AdminRoutinePeriod(
      id: AdminJson.idOf(json),
      classId:
          AdminJson.firstString(json, const ['class_id']) ??
          AdminJson.firstString(klass, const ['id']),
      className:
          AdminJson.firstString(json, const ['class_name', 'class_title']) ??
          AdminJson.firstString(klass, const ['name', 'title']) ??
          (json['class'] is String ? AdminJson.string(json['class']) : null),
      subjectId:
          AdminJson.firstString(json, const ['subject_id']) ??
          AdminJson.firstString(subject, const ['id']),
      subjectName:
          AdminJson.firstString(json, const [
            'subject_name',
            'subject_title',
          ]) ??
          AdminJson.firstString(subject, const ['name', 'title']) ??
          (json['subject'] is String
              ? AdminJson.string(json['subject'])
              : null),
      teacherId:
          AdminJson.firstString(json, const ['teacher_id']) ??
          AdminJson.firstString(teacher, const ['user_id', 'id']),
      teacherName:
          AdminJson.firstString(json, const [
            'teacher_name',
            'teacher_title',
          ]) ??
          AdminJson.firstString(teacher, const ['name', 'title']) ??
          (json['teacher'] is String
              ? AdminJson.string(json['teacher'])
              : null) ??
          AdminJson.firstString(AdminJson.map(teacher['user']), const ['name']),
      examId:
          AdminJson.firstString(json, const ['exam_id']) ??
          AdminJson.idOf(json['exam']),
      examName:
          AdminJson.firstString(json, const ['exam_name', 'exam_title']) ??
          (json['exam'] is Map
              ? AdminJson.firstString(AdminJson.map(json['exam']), const [
                  'name',
                  'title',
                ])
              : json['exam'] is String
              ? AdminJson.string(json['exam'])
              : null),
      day: AdminJson.firstString(merged, const ['day', 'day_name', 'date']),
      startTime: AdminJson.firstString(merged, const ['start_time', 'start']),
      endTime: AdminJson.firstString(merged, const ['end_time', 'end']),
      roomNumber: AdminJson.firstString(merged, const ['room_number', 'room']),
      raw: merged,
    );
  }
}

class AdminDiaryEntry {
  final String id;
  final String? classId;
  final String? className;
  final String? subjectName;
  final String title;
  final String? description;
  final String? diaryDate;
  final String? attachmentUrl;
  final Map<String, dynamic> raw;

  const AdminDiaryEntry({
    required this.id,
    this.classId,
    this.className,
    this.subjectName,
    required this.title,
    this.description,
    this.diaryDate,
    this.attachmentUrl,
    this.raw = const {},
  });

  factory AdminDiaryEntry.fromJson(Map<String, dynamic> json) {
    final klass = json['class'] is Map
        ? AdminJson.map(json['class'])
        : const <String, dynamic>{};
    final subject = json['subject'] is Map
        ? AdminJson.map(json['subject'])
        : const <String, dynamic>{};
    final merged = {...klass, ...subject, ...json};
    return AdminDiaryEntry(
      id: AdminJson.idOf(json),
      classId:
          AdminJson.firstString(json, const ['class_id']) ??
          AdminJson.firstString(klass, const ['id']),
      className:
          AdminJson.firstString(json, const ['class_name']) ??
          AdminJson.firstString(klass, const ['name', 'title']) ??
          (json['class'] is String ? AdminJson.string(json['class']) : null),
      subjectName:
          AdminJson.firstString(json, const ['subject_name']) ??
          AdminJson.firstString(subject, const ['name', 'title']) ??
          (json['subject'] is String
              ? AdminJson.string(json['subject'])
              : null),
      title: AdminJson.firstString(merged, const ['title']) ?? '',
      description: AdminJson.firstString(merged, const ['description']),
      diaryDate: AdminJson.firstString(merged, const ['diary_date', 'date']),
      attachmentUrl: AdminJson.firstString(merged, const [
        'attachment_url',
        'attachment',
      ]),
      raw: merged,
    );
  }
}

class AdminQrCard {
  final String id;
  final String studentId;
  final String name;
  final String? className;
  final String? rollNo;
  final String? token;
  final String? qrUrl;
  final Map<String, dynamic> raw;

  const AdminQrCard({
    required this.id,
    required this.studentId,
    required this.name,
    this.className,
    this.rollNo,
    this.token,
    this.qrUrl,
    this.raw = const {},
  });

  factory AdminQrCard.fromJson(Map<String, dynamic> json) {
    final student = json['student'] is Map
        ? AdminJson.map(json['student'])
        : const <String, dynamic>{};
    final merged = {...student, ...json};
    return AdminQrCard(
      id:
          AdminJson.firstString(student, const ['id']) ??
          AdminJson.firstString(json, const ['id']) ??
          '',
      studentId:
          AdminJson.firstString(merged, const ['student_id', 'id']) ?? '',
      name: AdminJson.firstString(merged, const ['name', 'student_name']) ?? '',
      className: AdminJson.firstString(merged, const ['class_name']),
      rollNo: AdminJson.firstString(merged, const ['roll_no', 'roll']),
      token: AdminJson.firstString(merged, const ['token', 'qr_token', 'code']),
      qrUrl: AdminJson.firstString(merged, const ['qr_url', 'url']),
      raw: merged,
    );
  }
}

class AdminScanResult {
  final String result;
  final String message;
  final String? studentName;
  final String? className;
  final String? rollNo;
  final Map<String, dynamic> raw;

  const AdminScanResult({
    required this.result,
    required this.message,
    this.studentName,
    this.className,
    this.rollNo,
    this.raw = const {},
  });

  factory AdminScanResult.fromJson(Map<String, dynamic> json) {
    final student = json['student'] is Map
        ? AdminJson.map(json['student'])
        : const <String, dynamic>{};
    return AdminScanResult(
      result: AdminJson.firstString(json, const ['result']) ?? '',
      message: AdminJson.firstString(json, const ['message']) ?? '',
      studentName: AdminJson.firstString(student, const ['name']),
      className: AdminJson.firstString(student, const ['class']),
      rollNo: AdminJson.firstString(student, const ['roll_no']),
      raw: json,
    );
  }
}

class AdminExpense {
  final String id;
  final num amount;
  final String? date;
  final String? description;
  final String? expenseType;
  final String? teacherId;
  final String? employeeId;
  final Map<String, dynamic> raw;

  const AdminExpense({
    required this.id,
    required this.amount,
    this.date,
    this.description,
    this.expenseType,
    this.teacherId,
    this.employeeId,
    this.raw = const {},
  });

  factory AdminExpense.fromJson(Map<String, dynamic> json) {
    final typeRaw = json['expense_type'] ?? json['type'];
    final typeMap = typeRaw is Map
        ? AdminJson.map(typeRaw)
        : const <String, dynamic>{};
    return AdminExpense(
      id: AdminJson.idOf(json),
      amount: AdminJson.number(json['amount']) ?? 0,
      date: AdminJson.firstString(json, const ['date', 'expense_date']),
      description: AdminJson.firstString(json, const ['description', 'note']),
      expenseType:
          AdminJson.firstString(typeMap, const ['name', 'title', 'label']) ??
          AdminJson.firstString(typeMap, const ['id', 'value']) ??
          AdminJson.firstString(json, const [
            'expense_type',
            'expense_type_name',
            'type',
          ]),
      teacherId: AdminJson.firstString(json, const ['teacher_id']),
      employeeId: AdminJson.firstString(json, const ['employee_id']),
      raw: json,
    );
  }
}

class AdminExpenseOptions {
  final List<AdminOption> types;
  final List<AdminOption> teachers;
  final List<AdminOption> employees;
  final Map<String, dynamic> currentValues;

  const AdminExpenseOptions({
    this.types = const [],
    this.teachers = const [],
    this.employees = const [],
    this.currentValues = const {},
  });

  factory AdminExpenseOptions.fromJson(dynamic payload) {
    final root = AdminJson.map(payload);
    final data = root['data'] is Map ? AdminJson.map(root['data']) : root;
    final merged = {...root, ...data};
    final current = merged['expense'] is Map
        ? AdminJson.map(merged['expense'])
        : merged['current'] is Map
        ? AdminJson.map(merged['current'])
        : merged;
    return AdminExpenseOptions(
      types: AdminOption.listFrom(merged['expense_types'] ?? merged['types']),
      teachers: AdminOption.listFrom(merged['teachers']),
      employees: AdminOption.listFrom(merged['employees']),
      currentValues: current,
    );
  }
}

class AdminQuestionOption {
  final String text;
  final bool isCorrect;

  const AdminQuestionOption({required this.text, this.isCorrect = false});

  factory AdminQuestionOption.fromJson(dynamic value) {
    if (value is Map) {
      final json = AdminJson.map(value);
      return AdminQuestionOption(
        text:
            AdminJson.firstString(json, const [
              'text',
              'option',
              'value',
              'label',
            ]) ??
            '',
        isCorrect: AdminJson.boolean(json['is_correct'] ?? json['correct']),
      );
    }
    return AdminQuestionOption(text: AdminJson.stringOrEmpty(value));
  }
}

class AdminQuestionSummary {
  final String id;
  final String text;
  final String? type;
  final num? marks;
  final String? className;
  final String? subjectName;
  final String? classId;
  final String? subjectId;
  final String? examId;
  final String? examName;
  final String? difficulty;
  final String? academicYear;
  final String? explanation;
  final String? correctAnswer;
  final List<AdminQuestionOption> options;
  final Map<String, dynamic> raw;

  const AdminQuestionSummary({
    required this.id,
    required this.text,
    this.type,
    this.marks,
    this.className,
    this.subjectName,
    this.classId,
    this.subjectId,
    this.examId,
    this.examName,
    this.difficulty,
    this.academicYear,
    this.explanation,
    this.correctAnswer,
    this.options = const [],
    this.raw = const {},
  });

  factory AdminQuestionSummary.fromJson(Map<String, dynamic> json) {
    final klass = json['class'] is Map
        ? AdminJson.map(json['class'])
        : const <String, dynamic>{};
    final subject = json['subject'] is Map
        ? AdminJson.map(json['subject'])
        : const <String, dynamic>{};
    final exam = json['exam'] is Map
        ? AdminJson.map(json['exam'])
        : const <String, dynamic>{};
    final merged = {...klass, ...subject, ...exam, ...json};
    final optionsRaw = json['options'] ?? json['choices'];
    final options = optionsRaw is List
        ? optionsRaw
              .map(AdminQuestionOption.fromJson)
              .where((option) => option.text.isNotEmpty)
              .toList(growable: false)
        : const <AdminQuestionOption>[];
    String? relatedName(dynamic value) {
      if (value is Map) {
        return AdminJson.firstString(AdminJson.map(value), const [
          'name',
          'title',
        ]);
      }
      return AdminJson.string(value);
    }

    return AdminQuestionSummary(
      id: AdminJson.idOf(json),
      text:
          AdminJson.firstString(merged, const [
            'question_text',
            'text',
            'question',
            'preview',
          ]) ??
          '',
      type: AdminJson.firstString(merged, const ['question_type', 'type']),
      marks: AdminJson.number(merged['marks']),
      className:
          AdminJson.firstString(json, const ['class_name']) ??
          relatedName(json['class']) ??
          AdminJson.firstString(klass, const ['name']),
      subjectName:
          AdminJson.firstString(json, const ['subject_name']) ??
          relatedName(json['subject']) ??
          AdminJson.firstString(subject, const ['name']),
      classId:
          AdminJson.firstString(json, const ['class_id']) ??
          AdminJson.firstString(klass, const ['id']),
      subjectId:
          AdminJson.firstString(json, const ['subject_id']) ??
          AdminJson.firstString(subject, const ['id']),
      examId:
          AdminJson.firstString(json, const ['exam_id']) ??
          AdminJson.firstString(exam, const ['id']),
      examName:
          AdminJson.firstString(json, const ['exam_name']) ??
          relatedName(json['exam']) ??
          AdminJson.firstString(exam, const ['name']),
      difficulty: AdminJson.firstString(merged, const [
        'difficulty_level',
        'difficulty',
      ]),
      academicYear: AdminJson.firstString(merged, const ['academic_year']),
      explanation: AdminJson.firstString(merged, const ['explanation']),
      correctAnswer: AdminJson.firstString(merged, const [
        'correct_answer',
        'answer',
      ]),
      options: options,
      raw: merged,
    );
  }
}

class AdminReceivedNotification {
  final String id;
  final String title;
  final String message;
  final String? type;
  final String? date;
  final bool isRead;
  final Map<String, dynamic> raw;

  const AdminReceivedNotification({
    required this.id,
    required this.title,
    required this.message,
    this.type,
    this.date,
    this.isRead = false,
    this.raw = const {},
  });

  factory AdminReceivedNotification.fromJson(Map<String, dynamic> json) {
    return AdminReceivedNotification(
      id: AdminJson.idOf(json),
      title: AdminJson.firstString(json, const ['title', 'subject']) ?? '',
      message: AdminJson.firstString(json, const ['message', 'body']) ?? '',
      type: AdminJson.firstString(json, const ['type', 'category']),
      date: AdminJson.firstString(json, const [
        'created_at',
        'sent_at',
        'date',
      ]),
      isRead: AdminJson.boolean(json['is_read'] ?? json['read']),
      raw: json,
    );
  }

  AdminReceivedNotification copyWith({bool? isRead}) {
    return AdminReceivedNotification(
      id: id,
      title: title,
      message: message,
      type: type,
      date: date,
      isRead: isRead ?? this.isRead,
      raw: raw,
    );
  }
}

/// Exam-routine list plus the session and exam filters returned with it.
class AdminExamRoutineIndex {
  final List<AdminRoutinePeriod> periods;
  final List<AdminOption> sessions;
  final List<AdminOption> exams;
  final String? academicSessionId;
  final String? examId;

  const AdminExamRoutineIndex({
    this.periods = const [],
    this.sessions = const [],
    this.exams = const [],
    this.academicSessionId,
    this.examId,
  });
}
