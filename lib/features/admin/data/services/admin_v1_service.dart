import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/network/api_exception.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../models/admin_daily_work.dart';
import '../../models/admin_fees.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_json.dart';
import '../../models/admin_result_overview_models.dart';
import '../../models/admin_v1_models.dart';
import 'admin_api_helper.dart';

/// Calls for the remaining v1 admin features: classes, exams, results,
/// routines, diaries, questions, QR cards, teachers, employees and expenses.
class AdminV1Service {
  final AdminApiHelper _api;

  AdminV1Service({
    Dio? dio,
    List<Duration> retryDelays = const [
      Duration(milliseconds: 400),
      Duration(milliseconds: 900),
    ],
    AdminApiSleep? sleep,
  }) : _api = AdminApiHelper(dio: dio, retryDelays: retryDelays, sleep: sleep);

  // ---------------------------------------------------------------- Student left

  Future<Map<String, dynamic>> getTransferCertificateOptions(
    String studentId,
  ) async {
    final payload = await _api.get(
      ApiEndpoints.adminTransferCertificateCreateOptions,
      queryParameters: {'student_id': studentId},
    );
    final root = adminPayloadMap(payload);
    final merged = <String, dynamic>{...root};
    for (final key in const [
      'draft',
      'defaults',
      'prefill',
      'prefilled',
      'form',
      'current',
      'certificate',
    ]) {
      final nested = root[key];
      if (nested is! Map) continue;
      AdminJson.map(nested).forEach((field, value) {
        if (value == null) return;
        if (value is String && value.trim().isEmpty) return;
        merged[field] = value;
      });
    }
    return merged;
  }

  /// Issues the transfer certificate that marks a student as left.
  ///
  /// The server requires `student_name`, `class_name`, `conduct`, `reason`,
  /// and `issue_date` in addition to `student_id` and `leaving_date`.
  /// Certificate fields are taken from the create-options response and the
  /// student record. Conduct, reason, and issue date use the values from that
  /// response when present, and otherwise use the defaults for this action.
  Future<AdminMutationResult> issueTransferCertificate({
    required String studentId,
    required String leavingDate,
    bool acceptDues = false,
    Map<String, dynamic> prefilled = const {},
    Map<String, dynamic> studentDetails = const {},
  }) async {
    final fields = transferCertificateFields(
      studentId: studentId,
      leavingDate: leavingDate,
      prefilled: prefilled,
      studentDetails: studentDetails,
    );
    final payload = await _api.postJson(
      ApiEndpoints.adminTransferCertificates,
      data: {
        ...fields,
        'student_id': _idValue(studentId),
        'leaving_date': leavingDate,
        'accept_dues': acceptDues,
      },
    );
    return AdminMutationResult.fromJson(payload);
  }

  /// Builds the certificate fields accepted by `POST /transfer-certificates`.
  static Map<String, dynamic> transferCertificateFields({
    required String studentId,
    required String leavingDate,
    Map<String, dynamic> prefilled = const {},
    Map<String, dynamic> studentDetails = const {},
  }) {
    final sources = <Map<String, dynamic>>[];

    void addSource(dynamic value) {
      if (value is! Map) return;
      final map = AdminJson.map(value);
      if (map.isEmpty) return;
      sources.add(map);
    }

    void addNested(Map<String, dynamic> source) {
      for (final key in const [
        'certificate',
        'draft',
        'defaults',
        'prefill',
        'prefilled',
        'form',
        'current',
        'values',
      ]) {
        addSource(source[key]);
      }
    }

    // Certificate values prepared by the server take precedence.
    addNested(prefilled);
    addSource(prefilled);
    addNested(studentDetails);
    addSource(studentDetails);

    for (final source in [prefilled, studentDetails]) {
      addSource(source['student']);
      for (final key in const ['parent', 'guardian']) {
        final parent = source[key];
        if (parent is! Map) continue;
        final parentMap = AdminJson.map(parent);
        addSource({
          for (final field in const [
            'father_name',
            'fatherName',
            'mother_name',
            'motherName',
            'address',
          ])
            if (parentMap[field] != null) field: parentMap[field],
        });
      }
      final idCard = source['idCard'] ?? source['id_card'];
      if (idCard is Map) {
        final card = AdminJson.map(idCard);
        addSource(card['student']);
      }
    }

    for (final source in [prefilled, studentDetails]) {
      final students = source['students'];
      if (students is List) {
        for (final item in students.whereType<Map>()) {
          final student = AdminJson.map(item);
          if (AdminJson.string(student['id']) == studentId.trim()) {
            addSource(student);
            break;
          }
        }
      }
      final classId = AdminJson.string(source['classId'] ?? source['class_id']);
      final classes = source['classes'];
      if (classId != null && classes is List) {
        for (final item in classes.whereType<Map>()) {
          final schoolClass = AdminJson.map(item);
          if (AdminJson.string(schoolClass['id']) == classId) {
            final name = AdminJson.string(schoolClass['name']);
            if (name != null) addSource({'class_name': name});
            break;
          }
        }
      }
    }

    String? pick(List<String> keys) {
      for (final source in sources) {
        final value = AdminJson.firstString(source, keys);
        if (value != null) return value;
      }
      return null;
    }

    String? limited(String? value, int max) {
      if (value == null) return null;
      final text = value.trim();
      if (text.isEmpty) return null;
      return text.length <= max ? text : text.substring(0, max);
    }

    final fields = <String, dynamic>{};

    void put(String key, String? value, int max) {
      final text = limited(value, max);
      if (text != null) fields[key] = text;
    }

    put(
      'student_name',
      pick(const ['student_name', 'studentName', 'name']),
      255,
    );
    put(
      'father_name',
      pick(const ['father_name', 'fatherName', 'parent_name']),
      255,
    );
    put('mother_name', pick(const ['mother_name', 'motherName']), 255);
    put('address', pick(const ['address']), 500);
    put(
      'class_name',
      pick(const ['class_name', 'className', 'class', 'batch_name']),
      255,
    );
    put('roll_no', pick(const ['roll_no', 'rollNo', 'roll']), 255);
    put(
      'session_title',
      pick(const [
        'session_title',
        'session_name',
        'academic_session_name',
        'session',
      ]),
      255,
    );
    put('last_exam', pick(const ['last_exam', 'lastExam']), 255);
    put('remarks', pick(const ['remarks']), 500);

    for (final key in const ['date_of_birth', 'admission_date']) {
      final date = _certificateDate(pick([key]));
      if (date != null) fields[key] = date;
    }

    fields['conduct'] = limited(pick(const ['conduct']), 100) ?? 'Good';
    fields['reason'] =
        limited(pick(const ['reason', 'leaving_reason']), 500) ??
        'Student left';
    fields['issue_date'] =
        _certificateDate(pick(const ['issue_date', 'issueDate'])) ??
        _certificateDate(leavingDate) ??
        leavingDate;

    return fields;
  }

  static String? _certificateDate(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final iso = RegExp(r'^(\d{4}-\d{2}-\d{2})').firstMatch(text);
    if (iso != null && DateTime.tryParse(iso.group(1)!) != null) {
      return iso.group(1);
    }
    final named = RegExp(
      r'^(\d{1,2})\s+([A-Za-z]+)\s+(\d{4})$',
    ).firstMatch(text);
    if (named != null) {
      const months = {
        'jan': 1,
        'feb': 2,
        'mar': 3,
        'apr': 4,
        'may': 5,
        'jun': 6,
        'jul': 7,
        'aug': 8,
        'sep': 9,
        'oct': 10,
        'nov': 11,
        'dec': 12,
      };
      final monthName = named.group(2)!.toLowerCase();
      final month = monthName.length >= 3
          ? months[monthName.substring(0, 3)]
          : null;
      final day = int.tryParse(named.group(1)!);
      final year = int.tryParse(named.group(3)!);
      if (month != null && day != null && year != null) {
        return _validDate(year, month, day);
      }
    }

    final numeric = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$').firstMatch(text);
    if (numeric != null) {
      final day = int.tryParse(numeric.group(1)!);
      final month = int.tryParse(numeric.group(2)!);
      final year = int.tryParse(numeric.group(3)!);
      if (day != null && month != null && year != null) {
        return _validDate(year, month, day);
      }
    }
    return null;
  }

  static String? _validDate(int year, int month, int day) {
    if (month < 1 || month > 12 || day < 1) return null;
    final date = DateTime(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      return null;
    }
    final monthText = month.toString().padLeft(2, '0');
    final dayText = day.toString().padLeft(2, '0');
    return '$year-$monthText-$dayText';
  }

  // --------------------------------------------------------------------- QR cards

  Future<AdminScanResult> scan(String qr) async {
    try {
      final payload = await _api.postJson(
        ApiEndpoints.adminSmartAttendanceScan,
        data: {'qr': qr.trim()},
      );
      return AdminScanResult.fromJson(AdminJson.map(payload));
    } on ApiException catch (error) {
      if (error.kind == ApiErrorKind.notFound) {
        return AdminScanResult(
          result: 'invalid',
          message: error.message.trim().isEmpty
              ? 'Invalid QR card.'
              : error.message,
        );
      }
      rethrow;
    }
  }

  Future<List<AdminQrCard>> getQrCards({String? classId}) async {
    final payload = await _api.get(
      ApiEndpoints.adminSmartAttendanceCards,
      queryParameters: {
        if ((classId ?? '').trim().isNotEmpty) 'class_id': classId,
      },
    );
    return adminFindCollection(payload, const [
          'cards',
          'students',
          'items',
          'records',
          'data',
        ])
        .map(AdminQrCard.fromJson)
        .where((card) => card.studentId.isNotEmpty || card.name.isNotEmpty)
        .toList(growable: false);
  }

  Future<AdminMutationResult> resetQr(String id) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminSmartAttendanceResetQr(id),
    );
    return AdminMutationResult.fromJson(payload);
  }

  // ------------------------------------------------------------- Teachers/employees

  Future<AdminPage<AdminPerson>> getTeachers({
    String? search,
    int page = 1,
  }) async {
    final payload = await _api.get(
      ApiEndpoints.adminTeachers,
      queryParameters: {
        'page': page,
        if ((search ?? '').trim().isNotEmpty) 'search': search!.trim(),
      },
    );
    return AdminPage.parse<AdminPerson>(
      payload,
      (json) => AdminPerson.fromJson(json),
      page: page,
      listKeys: const ['teachers', 'items', 'records', 'data'],
    );
  }

  Future<AdminPerson> getTeacher(String id) async {
    final payload = await _api.get(ApiEndpoints.adminTeacher(id));
    final root = adminPayloadMap(payload);
    final nested = AdminJson.firstMap(root, const ['teacher']);
    return AdminPerson.fromJson(nested.isEmpty ? root : nested);
  }

  Future<void> getTeacherCreateOptions() async {
    await _api.get(ApiEndpoints.adminTeacherCreateOptions);
  }

  Future<AdminPerson> getTeacherEditOptions(String id) async {
    final payload = await _api.get(ApiEndpoints.adminTeacherEditOptions(id));
    final root = adminPayloadMap(payload);
    final nested = AdminJson.firstMap(root, const [
      'teacher',
      'current',
      'record',
    ]);
    return AdminPerson.fromJson(nested.isEmpty ? root : nested);
  }

  Future<AdminMutationResult> createTeacher({
    required String name,
    required String email,
    required String password,
    String? department,
    String? specialization,
    String? hireDate,
    String? bio,
    MultipartFile? avatar,
  }) async {
    final fields = <String, dynamic>{
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
      if ((department ?? '').trim().isNotEmpty)
        'department': department!.trim(),
      if ((specialization ?? '').trim().isNotEmpty)
        'specialization': specialization!.trim(),
      if ((hireDate ?? '').trim().isNotEmpty) 'hire_date': hireDate!.trim(),
      if ((bio ?? '').trim().isNotEmpty) 'bio': bio!.trim(),
    };
    final payload = await _api.postForm(
      ApiEndpoints.adminTeachers,
      fields: fields,
      files: {if (avatar != null) 'avatar': avatar},
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminMutationResult> updateTeacher({
    required String id,
    required String name,
    required String email,
    String? password,
    String? department,
    String? specialization,
    String? hireDate,
    String? bio,
    MultipartFile? avatar,
  }) async {
    final fields = <String, dynamic>{
      'name': name.trim(),
      'email': email.trim(),
      if ((password ?? '').isNotEmpty) 'password': password,
      if ((department ?? '').trim().isNotEmpty)
        'department': department!.trim(),
      if ((specialization ?? '').trim().isNotEmpty)
        'specialization': specialization!.trim(),
      if ((hireDate ?? '').trim().isNotEmpty) 'hire_date': hireDate!.trim(),
      if ((bio ?? '').trim().isNotEmpty) 'bio': bio!.trim(),
    };
    final payload = await _api.postForm(
      ApiEndpoints.adminTeacher(id),
      fields: fields,
      files: {if (avatar != null) 'avatar': avatar},
      methodOverride: 'PUT',
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminPage<AdminPerson>> getEmployees({
    String? search,
    int page = 1,
  }) async {
    final payload = await _api.get(
      ApiEndpoints.adminEmployees,
      queryParameters: {
        'page': page,
        if ((search ?? '').trim().isNotEmpty) 'search': search!.trim(),
      },
    );
    return AdminPage.parse<AdminPerson>(
      payload,
      (json) => AdminPerson.fromJson(json, employee: true),
      page: page,
      listKeys: const ['employees', 'items', 'records', 'data'],
    );
  }

  Future<AdminPerson> getEmployee(String id) async {
    final payload = await _api.get(ApiEndpoints.adminEmployee(id));
    final root = adminPayloadMap(payload);
    final nested = AdminJson.firstMap(root, const ['employee']);
    return AdminPerson.fromJson(nested.isEmpty ? root : nested, employee: true);
  }

  // ------------------------------------------------------------------- Expenses

  Future<AdminPage<AdminExpense>> getExpenses({
    int? month,
    int? year,
    String? type,
    String? search,
    int page = 1,
  }) async {
    final payload = await _api.get(
      ApiEndpoints.adminExpenses,
      queryParameters: {
        'page': page,
        if (month != null) 'month': month,
        if (year != null) 'year': year,
        if ((type ?? '').trim().isNotEmpty) 'expense_type': type!.trim(),
        if ((search ?? '').trim().isNotEmpty) 'search': search!.trim(),
      },
    );
    final result = AdminPage.parse<AdminExpense>(
      payload,
      AdminExpense.fromJson,
      page: page,
      listKeys: const ['expenses', 'items', 'records', 'data'],
    );
    if (kDebugMode && page == 1) {
      final root = payload is Map ? AdminJson.map(payload) : const {};
      final nested = root['data'] is Map ? AdminJson.map(root['data']) : root;
      debugPrint(
        '[AdminMoney] expenses month=$month year=$year '
        'shape=${payload.runtimeType} keys=${nested.keys.join(',')} '
        'totalAmount=${result.amountTotal} rows=${result.items.length}',
      );
    }
    return result;
  }

  Future<AdminExpense> getExpense(String id) async {
    final payload = await _api.get(ApiEndpoints.adminExpense(id));
    return AdminExpense.fromJson(adminPayloadMap(payload));
  }

  Future<AdminExpenseOptions> getExpenseCreateOptions() async {
    final payload = await _api.get(ApiEndpoints.adminExpenseCreateOptions);
    return AdminExpenseOptions.fromJson(payload);
  }

  Future<AdminExpenseOptions> getExpenseEditOptions(String id) async {
    final payload = await _api.get(ApiEndpoints.adminExpenseEditOptions(id));
    return AdminExpenseOptions.fromJson(payload);
  }

  Future<AdminMutationResult> createExpense(Map<String, dynamic> fields) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminExpenses,
      data: fields,
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminMutationResult> updateExpense(
    String id,
    Map<String, dynamic> fields,
  ) async {
    final payload = await _api.putJson(
      ApiEndpoints.adminExpense(id),
      data: fields,
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<List<AdminOption>> getExpenseTypes() async {
    final payload = await _api.get(ApiEndpoints.adminExpenseTypes);
    return adminOptionsFrom(payload, const [
      'expense_types',
      'types',
      'items',
      'data',
    ]);
  }

  // --------------------------------------------------------------- Classes/batches

  Future<List<AdminClassBatch>> getClassBatches() async {
    final items = <AdminClassBatch>[];
    final ids = <String>{};
    var page = 1;
    var hasMore = true;
    while (hasMore && page <= 50) {
      final payload = await _api.get(
        ApiEndpoints.adminClasses,
        queryParameters: {'page': page},
      );
      final current =
          adminFindCollection(payload, const [
                'classes',
                'items',
                'records',
                'data',
              ])
              .map(AdminClassBatch.fromJson)
              .where((item) => item.id.isNotEmpty)
              .toList(growable: false);
      var added = false;
      for (final item in current) {
        if (ids.add(item.id)) {
          items.add(item);
          added = true;
        }
      }
      // Stop when the server ignores the page and repeats the same rows.
      hasMore =
          AdminJson.hasNextPage(payload, requestedPage: page) &&
          current.isNotEmpty &&
          added;
      page++;
    }
    return items;
  }

  /// Loads one class with the subjects assigned to that batch.
  Future<AdminClassBatch?> getClassRecord(String classId) async {
    AdminClassBatch? parsed;
    try {
      final payload = await _api.get(ApiEndpoints.adminClass(classId));
      parsed = _classBatchFromPayload(payload, classId);
    } catch (_) {}
    if (parsed != null && _hasNamedSubjects(parsed.subjects)) {
      return parsed;
    }
    final details = await getClassDetails(classId);
    if (details != null && _hasNamedSubjects(details.subjects)) {
      return details;
    }
    return details ?? parsed;
  }

  bool _hasNamedSubjects(List<AdminOption> subjects) {
    return subjects.any(
      (item) => item.label.trim().isNotEmpty && item.label.trim() != item.id,
    );
  }

  List<AdminOption> _namedSubjects(
    List<dynamic> candidates, {
    Map<String, AdminOption> names = const {},
  }) {
    var idsOnly = const <AdminOption>[];
    for (final candidate in candidates) {
      final parsed = AdminOption.listFrom(candidate);
      if (parsed.isEmpty) continue;
      if (_hasNamedSubjects(parsed)) return parsed;
      idsOnly = parsed;
    }
    if (idsOnly.isEmpty) return const [];
    return [for (final item in idsOnly) names[item.id] ?? item];
  }

  Future<AdminClassBatch?> getClassDetails(String classId) async {
    try {
      final payload = await _api.get(
        ApiEndpoints.adminClassEditOptions(classId),
      );
      final root = adminPayloadMap(payload);
      Map<String, dynamic>? classMap;
      for (final key in const [
        'class',
        'schoolClass',
        'school_class',
        'record',
      ]) {
        final value = root[key];
        if (value is Map) {
          classMap = AdminJson.map(value);
          break;
        }
      }
      final currentMap = root['current'] is Map
          ? AdminJson.map(root['current'])
          : null;
      final raw = classMap ?? currentMap ?? root;
      final candidates = <dynamic>[
        if (classMap != null) ...[
          classMap['subjects'],
          classMap['subject_ids'],
          classMap['subject_list'],
        ],
        root['selected_subjects'],
        root['selectedSubjects'],
        root['selected_subject_ids'],
        root['current_subjects'],
        root['class_subjects'],
        root['assigned_subjects'],
        if (currentMap != null) ...[
          currentMap['subjects'],
          currentMap['subject_ids'],
          currentMap['subject_list'],
        ],
        root['subjects'],
        root['subject_ids'],
      ];
      final names = <String, AdminOption>{
        for (final option in AdminOption.listFrom(root['subjects']))
          if (option.id.isNotEmpty) option.id: option,
      };
      final subjects = _namedSubjects(candidates, names: names);
      final id = AdminJson.idOf(raw);
      if (id.isEmpty) return null;
      return AdminClassBatch(
        id: id,
        name: AdminJson.firstString(raw, const ['name', 'title']) ?? '',
        numericValue: AdminJson.integer(raw['numeric_value']),
        studentsCount: AdminJson.integer(
          raw['students_count'] ??
              raw['studentsCount'] ??
              raw['total_students'],
        ),
        subjects: subjects,
        raw: raw,
      );
    } catch (_) {
      return null;
    }
  }

  Future<AdminFormOptions> getClassCreateOptions() async {
    final payload = await _api.get(ApiEndpoints.adminClassCreateOptions);
    return AdminFormOptions.fromJson(payload);
  }

  Future<List<AdminOption>> getSubjects() async {
    final payload = await _api.get(ApiEndpoints.adminSubjects);
    return adminOptionsFrom(payload, const [
      'subjects',
      'items',
      'records',
      'data',
    ]);
  }

  Future<List<AdminOption>> getAcademicSessions() async {
    final payload = await _api.get(ApiEndpoints.adminAcademicSessions);
    return adminOptionsFrom(payload, const [
      'academic_sessions',
      'academicSessions',
      'sessions',
      'items',
      'data',
    ]);
  }

  Future<List<AdminAcademicSession>> getAcademicSessionRecords() async {
    return _pagedRecords(
      ApiEndpoints.adminAcademicSessions,
      const [
        'academic_sessions',
        'academicSessions',
        'sessions',
        'items',
        'records',
        'data',
      ],
      AdminAcademicSession.fromJson,
      (item) => item.id.isNotEmpty || item.title.isNotEmpty,
      (item) => item.id.isNotEmpty ? item.id : item.title,
    );
  }

  Future<void> getAcademicSessionCreateOptions() async {
    await _api.get(ApiEndpoints.adminAcademicSessionCreateOptions);
  }

  Future<AdminMutationResult> createAcademicSession({
    required String title,
    bool isCurrent = false,
  }) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminAcademicSessions,
      data: {'title': title.trim(), 'is_current': isCurrent},
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<List<AdminSubjectRecord>> getSubjectRecords() async {
    return _pagedRecords(
      ApiEndpoints.adminSubjects,
      const ['subjects', 'items', 'records', 'data'],
      AdminSubjectRecord.fromJson,
      (item) => item.id.isNotEmpty || item.name.isNotEmpty,
      (item) => item.id.isNotEmpty ? item.id : item.name,
    );
  }

  Future<AdminFormOptions> getSubjectCreateOptions() async {
    final payload = await _api.get(ApiEndpoints.adminSubjectCreateOptions);
    return AdminFormOptions.fromJson(payload);
  }

  Future<AdminMutationResult> createSubject({
    required String name,
    required String gradeSystemId,
    String? code,
    int? maxMarks,
    List<String> classIds = const [],
  }) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminSubjects,
      data: {
        'name': name.trim(),
        'grade_system_id': _idValue(gradeSystemId),
        if ((code ?? '').trim().isNotEmpty) 'code': code!.trim(),
        if (maxMarks != null) 'max_marks': maxMarks,
        if (classIds.isNotEmpty)
          'classes': classIds.map<Object>(_idValue).toList(),
      },
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<List<AdminGradeSystem>> getGradeSystems() async {
    return _pagedRecords(
      ApiEndpoints.adminGradeSystems,
      const ['grade_systems', 'gradeSystems', 'items', 'records', 'data'],
      AdminGradeSystem.fromJson,
      (item) => item.id.isNotEmpty || item.name.isNotEmpty,
      (item) => item.id.isNotEmpty ? item.id : item.name,
    );
  }

  Future<void> getGradeSystemCreateOptions() async {
    await _api.get(ApiEndpoints.adminGradeSystemCreateOptions);
  }

  Future<AdminMutationResult> createGradeSystem({
    required String name,
    required int maxMarks,
    required int passMarks,
  }) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminGradeSystems,
      data: {
        'name': name.trim(),
        'max_marks': maxMarks,
        'min_passing_marks': passMarks,
      },
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminMonthlyFeeAmount?> findMonthlyFeeAmountForClass(
    String classId,
  ) async {
    try {
      final payload = await _api.get(
        ApiEndpoints.adminMonthlyFeeAmountLookup,
        queryParameters: {'class_id': classId.trim()},
      );
      final lookup = _monthlyFeeFromLookup(payload, classId);
      if (lookup != null && lookup.id.isNotEmpty) return lookup;
    } on ApiException catch (error) {
      if (error.kind != ApiErrorKind.notFound && !error.isForbidden) {
        // Fall through to the class fee list when lookup is unavailable.
      } else if (error.isForbidden) {
        rethrow;
      }
    }

    AdminMonthlyFeeAmount? inactiveMatch;
    var page = 1;
    var hasMore = true;
    while (hasMore && page <= 50) {
      final payload = await _api.get(
        ApiEndpoints.adminMonthlyFeeAmounts,
        queryParameters: {'page': page, 'class_id': classId.trim()},
      );
      final current = AdminMonthlyFeeAmount.listFromPayload(payload);
      for (final item in current) {
        if ((item.classId ?? '').trim() != classId.trim() || item.id.isEmpty) {
          continue;
        }
        if (item.isActive) return item;
        inactiveMatch ??= item;
      }
      hasMore =
          AdminJson.hasNextPage(payload, requestedPage: page) &&
          current.isNotEmpty;
      page++;
    }
    return inactiveMatch;
  }

  AdminMonthlyFeeAmount? _monthlyFeeFromLookup(
    dynamic payload,
    String classId,
  ) {
    final root = adminPayloadMap(payload);
    final nestedMap = AdminJson.firstMap(root, const [
      'monthly_fee_amount',
      'monthlyFeeAmount',
      'feeAmount',
      'fee_amount',
    ]);
    final nested = nestedMap.isNotEmpty
        ? nestedMap
        : root['amount'] is Map
        ? AdminJson.map(root['amount'])
        : root;
    final parsed = AdminMonthlyFeeAmount.fromJson({
      ...nested,
      if (nested['class_id'] == null) 'class_id': classId,
    });
    if (parsed.id.isEmpty && parsed.amount == 0 && nested['amount'] == null) {
      return null;
    }
    return parsed;
  }

  Future<AdminMutationResult> createClass({
    required String name,
    int? numericValue,
  }) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminClasses,
      data: {
        'name': name.trim(),
        if (numericValue != null) 'numeric_value': numericValue,
      },
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminMutationResult> assignClassSubjects(
    String classId, {
    required String name,
    int? numericValue,
    required List<String> subjectIds,
  }) async {
    final payload = await _api.putJson(
      ApiEndpoints.adminClass(classId),
      data: {
        'name': name,
        if (numericValue != null) 'numeric_value': numericValue,
        'subjects': subjectIds.map<Object>(_idValue).toList(),
      },
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminMutationResult> setClassMonthlyFee({
    required String classId,
    required num amount,
  }) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminMonthlyFeeAmounts,
      data: {
        'class_id': _idValue(classId),
        'amount': amount,
        'status': 'active',
      },
    );
    return AdminMutationResult.fromJson(payload);
  }

  // ------------------------------------------------------------------ Exams

  Future<List<AdminExam>> getExams() async {
    final items = <AdminExam>[];
    final ids = <String>{};
    var page = 1;
    var hasMore = true;
    while (hasMore && page <= 50) {
      final payload = await _api.get(
        ApiEndpoints.adminExams,
        queryParameters: {'page': page},
      );
      final current =
          adminFindCollection(payload, const [
                'exams',
                'items',
                'records',
                'data',
              ])
              .map(AdminExam.fromJson)
              .where((exam) => exam.id.isNotEmpty)
              .toList(growable: false);
      var added = false;
      for (final exam in current) {
        if (ids.add(exam.id)) {
          items.add(exam);
          added = true;
        }
      }
      hasMore =
          AdminJson.hasNextPage(payload, requestedPage: page) &&
          current.isNotEmpty &&
          added;
      page++;
    }
    return items;
  }

  Future<List<AdminOption>> getSemesters() async {
    try {
      final payload = await _api.get(ApiEndpoints.adminAcademicSemesters);
      return adminOptionsFrom(payload, const [
        'semesters',
        'items',
        'records',
        'data',
      ]);
    } catch (_) {
      return const [];
    }
  }

  Future<AdminExamOptions> getExamFormOptions(String? examId) async {
    dynamic payload;
    try {
      payload = await _api.get(
        examId == null
            ? ApiEndpoints.adminAcademicExamsCreateOptions
            : ApiEndpoints.adminAcademicExamEditOptions(examId),
      );
    } on ApiException catch (error) {
      if (!_shouldUseLegacyExamEndpoint(error)) rethrow;
      payload = await _api.get(
        examId == null
            ? ApiEndpoints.adminExamsCreateOptions
            : ApiEndpoints.adminExamEditOptions(examId),
      );
    }
    var options = AdminExamOptions.fromPayload(payload);
    if (options.semesters.isEmpty) {
      final semesters = await getSemesters();
      if (semesters.isNotEmpty) {
        options = AdminExamOptions(
          semesters: semesters,
          semesterId: options.semesterId,
          isActive: options.isActive,
          raw: options.raw,
        );
      }
    }
    return options;
  }

  Future<AdminMutationResult> createExam(
    String name, {
    String? semesterId,
  }) async {
    final hasSemester = (semesterId ?? '').trim().isNotEmpty;
    if (!hasSemester) {
      final payload = await _api.postJson(
        ApiEndpoints.adminExams,
        data: {'name': name.trim()},
      );
      return AdminMutationResult.fromJson(payload);
    }
    final data = <String, dynamic>{
      'name': name.trim(),
      'semester_id': _idValue(semesterId!.trim()),
    };
    try {
      final payload = await _api.postJson(
        ApiEndpoints.adminAcademicExams,
        data: data,
      );
      return AdminMutationResult.fromJson(payload);
    } on ApiException catch (error) {
      if (!_shouldUseLegacyExamEndpoint(error)) rethrow;
      final payload = await _api.postJson(
        ApiEndpoints.adminExams,
        data: {'name': name.trim()},
      );
      return AdminMutationResult.fromJson(payload);
    }
  }

  Future<AdminMutationResult> updateExam(
    String id, {
    required String name,
    bool? isActive,
    String? semesterId,
  }) async {
    final data = <String, dynamic>{
      'name': name.trim(),
      if (isActive != null) 'is_active': isActive,
      if ((semesterId ?? '').isNotEmpty)
        'semester_id': _idValue(semesterId!.trim()),
    };
    try {
      final payload = await _api.putJson(
        ApiEndpoints.adminAcademicExam(id),
        data: data,
      );
      return AdminMutationResult.fromJson(payload);
    } on ApiException catch (error) {
      if (!_shouldUseLegacyExamEndpoint(error)) rethrow;
      final payload = await _api.putJson(
        ApiEndpoints.adminExam(id),
        data: {
          'name': name.trim(),
          if (isActive != null) 'is_active': isActive,
        },
      );
      return AdminMutationResult.fromJson(payload);
    }
  }

  static bool _shouldUseLegacyExamEndpoint(ApiException error) {
    return error.kind == ApiErrorKind.notFound || error.statusCode == 405;
  }

  // ------------------------------------------------------------------ Results

  Future<AdminResultSheet> getResultSheet({
    required String classId,
    required String examId,
  }) async {
    final payload = await _api.get(
      ApiEndpoints.adminResultCreateOptions,
      queryParameters: {'class_id': classId, 'exam_id': examId},
    );
    return AdminResultSheet.fromPayload(payload);
  }

  Future<AdminMutationResult> saveSubjectMarks({
    required String classId,
    required String subjectId,
    required String examId,
    required Map<String, num?> marks,
  }) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminResults,
      data: {
        'class_id': _idValue(classId),
        'subject_id': _idValue(subjectId),
        'exam_id': _idValue(examId),
        'marks': {for (final entry in marks.entries) entry.key: entry.value},
      },
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminMutationResult> saveStudentMarks({
    required String studentId,
    required String classId,
    required String examId,
    required Map<String, num?> marks,
  }) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminResultStoreStudent,
      data: {
        'student_id': _idValue(studentId),
        'class_id': _idValue(classId),
        'exam_id': _idValue(examId),
        'marks': {for (final entry in marks.entries) entry.key: entry.value},
      },
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminResultRow> getResultEditOptions(String id) async {
    final payload = await _api.get(ApiEndpoints.adminResultEditOptions(id));
    return AdminResultRow.fromJson(adminPayloadMap(payload));
  }

  Future<AdminMutationResult> updateResult(
    String id, {
    required num marks,
  }) async {
    final payload = await _api.putJson(
      ApiEndpoints.adminResult(id),
      data: {'marks': marks},
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<List<AdminResultRow>> getResults({
    String? classId,
    String? examId,
    int? year,
  }) async {
    final items = <AdminResultRow>[];
    final seen = <String>{};
    var page = 1;
    var hasMore = true;
    while (hasMore && page <= 50) {
      final payload = await _api.get(
        ApiEndpoints.adminResults,
        queryParameters: {
          'page': page,
          if ((classId ?? '').isNotEmpty) 'class_id': classId,
          if ((examId ?? '').isNotEmpty) 'exam_id': examId,
          if (year != null) 'year': year,
        },
      );
      final current =
          adminFindCollection(payload, const [
                'results',
                'students',
                'items',
                'records',
                'data',
              ])
              .map(AdminResultRow.fromJson)
              .where(
                (row) => row.studentName.isNotEmpty || row.studentId.isNotEmpty,
              )
              .toList(growable: false);
      var added = false;
      for (var i = 0; i < current.length; i++) {
        final row = current[i];
        final key = _resultRowKey(row, i);
        if (seen.add(key)) {
          items.add(row);
          added = true;
        }
      }
      hasMore =
          AdminJson.hasNextPage(payload, requestedPage: page) &&
          current.isNotEmpty &&
          added;
      page++;
    }
    return items;
  }

  /// Identifies a result row by student and exam, so one student can appear
  /// once for each exam when every class and exam is listed together.
  static String _resultRowKey(AdminResultRow row, int index) {
    final responseKey = AdminJson.string(row.raw['key']);
    if (responseKey != null) return responseKey;
    final examId =
        row.examId ?? AdminJson.firstString(row.raw, const ['exam_id']) ?? '';
    if (row.studentId.isNotEmpty) return '${row.studentId}|$examId';
    return '${row.studentName}|${row.rollNo ?? ''}|${row.total ?? ''}|$examId|$index';
  }

  /// Loads ranked results for every class and exam unless filters narrow them.
  Future<AdminResultList> getResultList({
    String? classId,
    String? examId,
    int? year,
    String? search,
  }) async {
    final items = <AdminResultRow>[];
    final seen = <String>{};
    AdminResultFilters filters = const AdminResultFilters();
    var page = 1;
    var hasMore = true;
    while (hasMore && page <= 50) {
      final payload = await _api.get(
        ApiEndpoints.adminResults,
        queryParameters: {
          'page': page,
          if ((classId ?? '').isNotEmpty) 'class_id': classId,
          if ((examId ?? '').isNotEmpty) 'exam_id': examId,
          if (year != null) 'year': year,
          if ((search ?? '').trim().isNotEmpty) 'search': search!.trim(),
        },
      );
      if (page == 1) filters = AdminResultFilters.fromPayload(payload);
      final current =
          adminFindCollection(payload, const [
                'results',
                'students',
                'items',
                'records',
                'data',
              ])
              .map(AdminResultRow.fromJson)
              .where(
                (row) => row.studentName.isNotEmpty || row.studentId.isNotEmpty,
              )
              .toList(growable: false);
      var added = false;
      for (var i = 0; i < current.length; i++) {
        if (seen.add(_resultRowKey(current[i], i))) {
          items.add(current[i]);
          added = true;
        }
      }
      hasMore =
          AdminJson.hasNextPage(payload, requestedPage: page) &&
          current.isNotEmpty &&
          added;
      page++;
    }
    return AdminResultList(rows: items, filters: filters);
  }

  Future<AdminStudentResult> getStudentResult({
    required String studentId,
    required String examId,
  }) async {
    final payload = await _api.get(
      ApiEndpoints.adminResultDetails(studentId, examId),
    );
    return AdminStudentResult.fromPayload(payload);
  }

  Future<List<AdminResultRow>> getPublishDetails({
    required String classId,
    required String examId,
  }) async {
    final items = <AdminResultRow>[];
    final seen = <String>{};
    var page = 1;
    var hasMore = true;
    while (hasMore && page <= 50) {
      final payload = await _api.get(
        ApiEndpoints.adminResultsPublishDetails(classId, examId),
        queryParameters: {'page': page},
      );
      final current = adminFindCollection(payload, const [
        'students',
        'results',
        'items',
        'records',
        'data',
      ]).map(AdminResultRow.fromJson).toList(growable: false);
      var added = false;
      for (var i = 0; i < current.length; i++) {
        final row = current[i];
        final key = row.studentId.isNotEmpty
            ? row.studentId
            : '${row.studentName}|${row.rollNo ?? ''}|$i';
        if (seen.add(key)) {
          items.add(row);
          added = true;
        }
      }
      hasMore =
          AdminJson.hasNextPage(payload, requestedPage: page) &&
          current.isNotEmpty &&
          added;
      page++;
    }
    return items;
  }

  Future<AdminMutationResult> publish({
    required String classId,
    required String examId,
    required String action,
    String scope = 'class',
    List<String> studentIds = const [],
  }) async {
    final items = scope == 'student'
        ? studentIds.map((id) => '$id|$examId').toList(growable: false)
        : <String>['$classId|$examId'];
    return publishItems(items: items, action: action, scope: scope);
  }

  /// Publishes or unpublishes the given class or student items.
  ///
  /// Class items use `"<class_id>|<exam_id>"`; student items use
  /// `"<student_id>|<exam_id>"`.
  Future<AdminMutationResult> publishItems({
    required List<String> items,
    required String action,
    required String scope,
  }) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminResultsPublish,
      data: {'items': items, 'action': action, 'scope': scope},
    );
    return AdminMutationResult.fromJson(payload);
  }

  /// Loads the classes and exams that have results, with publication status.
  Future<AdminPublishList> getPublishList({
    String? classId,
    String? examId,
    int? year,
    String? status,
  }) async {
    final groups = <AdminPublishGroup>[];
    final seen = <String>{};
    AdminResultFilters filters = const AdminResultFilters();
    var page = 1;
    var hasMore = true;
    while (hasMore && page <= 50) {
      final payload = await _api.get(
        ApiEndpoints.adminResultsPublishList,
        queryParameters: {
          'page': page,
          if ((classId ?? '').isNotEmpty) 'class_id': classId,
          if ((examId ?? '').isNotEmpty) 'exam_id': examId,
          if (year != null) 'year': year,
          if ((status ?? '').isNotEmpty) 'status': status,
        },
      );
      if (page == 1) filters = AdminResultFilters.fromPayload(payload);
      final current = AdminPublishGroup.listFromPayload(payload);
      var added = false;
      for (final group in current) {
        if (seen.add(group.selectionKey)) {
          groups.add(group);
          added = true;
        }
      }
      hasMore =
          AdminJson.hasNextPage(payload, requestedPage: page) &&
          current.isNotEmpty &&
          added;
      page++;
    }
    return AdminPublishList(groups: groups, filters: filters);
  }

  /// Loads semester and annual results of one class.
  Future<AdminSemesterResults> getSemesterResults({
    required String classId,
    int? year,
  }) async {
    final payload = await _api.get(
      ApiEndpoints.adminResultsSemesters,
      queryParameters: {'class_id': classId, if (year != null) 'year': year},
    );
    final results = AdminSemesterResults.fromPayload(payload);
    if (results.semesters.any((semester) => semester.weight != null) ||
        results.semesters.isEmpty) {
      return results;
    }
    final weights = await getSemesterWeights();
    if (weights.isEmpty) return results;
    return AdminSemesterResults(
      semesters: [
        for (final semester in results.semesters)
          AdminSemesterWeight(
            id: semester.id,
            name: semester.name.isNotEmpty
                ? semester.name
                : _semesterName(weights, semester.id),
            weight:
                semester.weight ??
                weights
                    .where(
                      (item) =>
                          item.id == semester.id ||
                          item.name.toLowerCase() ==
                              semester.name.toLowerCase(),
                    )
                    .map((item) => item.weight)
                    .firstOrNull,
          ),
      ],
      students: results.students,
      filters: results.filters,
    );
  }

  static String _semesterName(List<AdminSemesterWeight> weights, String id) {
    for (final item in weights) {
      if (item.id == id) return item.name;
    }
    return '';
  }

  /// Lists semesters with the weights used by the annual result.
  Future<List<AdminSemesterWeight>> getSemesterWeights() async {
    try {
      final payload = await _api.get(ApiEndpoints.adminAcademicSemesters);
      return adminFindCollection(payload, const [
            'semesters',
            'items',
            'records',
            'data',
          ])
          .map(AdminSemesterWeight.fromJson)
          .where((item) => item.id.isNotEmpty || item.name.isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  // --------------------------------------------------------------- Routines

  Future<List<AdminRoutinePeriod>> getExamRoutines({
    String? classId,
    String? academicSessionId,
    String? examId,
  }) async {
    final index = await getExamRoutineIndex(
      classId: classId,
      academicSessionId: academicSessionId,
      examId: examId,
    );
    return index.periods;
  }

  Future<AdminExamRoutineIndex> getExamRoutineIndex({
    String? classId,
    String? academicSessionId,
    String? examId,
  }) async {
    final payload = await _api.get(
      ApiEndpoints.adminExamRoutines,
      queryParameters: {
        if ((classId ?? '').isNotEmpty) 'class_id': classId,
        if ((academicSessionId ?? '').isNotEmpty)
          'academic_session_id': academicSessionId,
        if ((examId ?? '').isNotEmpty) 'exam_id': examId,
      },
    );
    final root = adminPayloadMap(payload);
    final filters = root['filters'] is Map
        ? AdminJson.map(root['filters'])
        : const <String, dynamic>{};
    final groups = adminFindCollection(payload, const ['groups']);
    final periods = <AdminRoutinePeriod>[];
    if (groups.isNotEmpty) {
      for (final group in groups) {
        final groupClass = group['class'];
        final groupClassId = AdminJson.firstString(group, const ['class_id']);
        final groupClassName = groupClass is Map
            ? AdminJson.firstString(AdminJson.map(groupClass), const [
                'name',
                'title',
              ])
            : AdminJson.firstString(group, const [
                'class_name',
                'class',
                'class_title',
              ]);
        final entries = adminFindCollection(group, const [
          'entries',
          'routines',
          'items',
          'records',
          'data',
        ]);
        for (final entry in entries) {
          final period = AdminRoutinePeriod.fromJson({
            ...entry,
            if (groupClassId != null) 'class_id': groupClassId,
            if (groupClassName != null) 'class_name': groupClassName,
          });
          if (period.id.isNotEmpty) periods.add(period);
        }
      }
    } else {
      periods.addAll(
        adminFindCollection(payload, const [
          'routines',
          'items',
          'records',
          'data',
        ]).map(AdminRoutinePeriod.fromJson).where((item) => item.id.isNotEmpty),
      );
    }
    return AdminExamRoutineIndex(
      periods: periods,
      sessions: adminOptionsFrom(root, const [
        'sessions',
        'academic_sessions',
        'academicSessions',
      ]),
      exams: adminOptionsFrom(root, const ['exams', 'exam_list']),
      academicSessionId: AdminJson.firstString(filters, const [
        'academic_session_id',
        'academicSessionId',
      ]),
      examId: AdminJson.firstString(filters, const ['exam_id', 'examId']),
    );
  }

  Future<List<AdminRoutinePeriod>> getClassRoutines({String? classId}) async {
    final payload = await _api.get(
      ApiEndpoints.adminClassRoutines,
      queryParameters: {if ((classId ?? '').isNotEmpty) 'class_id': classId},
    );
    return adminFindCollection(payload, const [
          'routines',
          'items',
          'records',
          'data',
        ])
        .map(AdminRoutinePeriod.fromJson)
        .where((item) => item.id.isNotEmpty)
        .toList(growable: false);
  }

  Future<AdminRoutineOptions> getExamRoutineCreateOptions() async {
    final payload = await _api.get(ApiEndpoints.adminExamRoutineCreateOptions);
    return _withExamFallback(AdminRoutineOptions.fromPayload(payload));
  }

  Future<AdminRoutineOptions> getExamRoutineEditOptions(String id) async {
    final payload = await _api.get(
      ApiEndpoints.adminExamRoutineEditOptions(id),
    );
    return _withExamFallback(AdminRoutineOptions.fromPayload(payload));
  }

  Future<AdminRoutineOptions> _withExamFallback(
    AdminRoutineOptions options,
  ) async {
    var next = options;
    if (next.exams.isEmpty) {
      try {
        final exams = await getExams();
        if (exams.isNotEmpty) {
          next = next.copyWith(
            exams: [
              for (final exam in exams)
                if (exam.id.isNotEmpty)
                  AdminOption(
                    id: exam.id,
                    label: exam.name.isEmpty ? exam.id : exam.name,
                  ),
            ],
          );
        }
      } catch (_) {}
    }
    if (next.subjects.isEmpty) {
      try {
        final subjects = await getSubjectRecords();
        if (subjects.isNotEmpty) {
          next = next.copyWith(
            subjects: [
              for (final subject in subjects)
                if (subject.id.isNotEmpty)
                  AdminOption(
                    id: subject.id,
                    label: subject.name.isEmpty ? subject.id : subject.name,
                  ),
            ],
          );
        }
      } catch (_) {}
    }
    return next;
  }

  Future<AdminMutationResult> createExamRoutine(
    Map<String, dynamic> fields,
  ) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminExamRoutines,
      data: fields,
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminMutationResult> updateExamRoutine(
    String id,
    Map<String, dynamic> fields,
  ) async {
    final payload = await _api.putJson(
      ApiEndpoints.adminExamRoutine(id),
      data: fields,
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminRoutineOptions> getClassRoutineCreateOptions() async {
    final payload = await _api.get(ApiEndpoints.adminClassRoutineCreateOptions);
    return AdminRoutineOptions.fromPayload(payload);
  }

  Future<AdminRoutineOptions> getClassRoutineEditOptions(String id) async {
    final payload = await _api.get(
      ApiEndpoints.adminClassRoutineEditOptions(id),
    );
    return AdminRoutineOptions.fromPayload(payload);
  }

  Future<AdminMutationResult> createClassRoutine(
    Map<String, dynamic> fields,
  ) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminClassRoutines,
      data: fields,
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminMutationResult> updateClassRoutine(
    String id,
    Map<String, dynamic> fields,
  ) async {
    final payload = await _api.putJson(
      ApiEndpoints.adminClassRoutine(id),
      data: fields,
    );
    return AdminMutationResult.fromJson(payload);
  }

  // ------------------------------------------------------------------ Diaries

  Future<AdminPage<AdminDiaryEntry>> getDiaries({
    String? classId,
    int page = 1,
  }) async {
    final payload = await _api.get(
      ApiEndpoints.adminDiaries,
      queryParameters: {
        'page': page,
        if ((classId ?? '').isNotEmpty) 'class_id': classId,
      },
    );
    return AdminPage.parse<AdminDiaryEntry>(
      payload,
      AdminDiaryEntry.fromJson,
      page: page,
      listKeys: const ['diaries', 'items', 'records', 'data'],
    );
  }

  Future<AdminDiaryEntry> getDiary(String id) async {
    final payload = await _api.get(ApiEndpoints.adminDiary(id));
    final data = adminPayloadMap(payload);
    final diary = data['diary'];
    return AdminDiaryEntry.fromJson(diary is Map ? AdminJson.map(diary) : data);
  }

  // -------------------------------------------------------------- Notifications

  Future<AdminPage<AdminReceivedNotification>> getReceivedNotifications({
    int page = 1,
  }) async {
    final payload = await _api.get(
      ApiEndpoints.notifications,
      queryParameters: {'page': page, 'per_page': 20},
    );
    return AdminPage.parse<AdminReceivedNotification>(
      payload,
      AdminReceivedNotification.fromJson,
      page: page,
      listKeys: const ['notifications', 'items', 'records', 'data'],
    );
  }

  Future<int> getUnreadNotificationCount() async {
    final payload = await _api.get(ApiEndpoints.notificationsUnreadCount);
    final root = adminPayloadMap(payload);
    final raw =
        root['unread_count'] ??
        root['unread'] ??
        root['count'] ??
        root['total'];
    return AdminJson.integer(raw) ?? 0;
  }

  Future<void> markNotificationRead(String id) async {
    final path = ApiEndpoints.markNotificationRead.replaceFirst('{id}', id);
    await _api.postJson(path);
  }

  Future<void> deleteNotification(String id) async {
    final path = ApiEndpoints.deleteNotification.replaceFirst('{id}', id);
    await _api.delete(path);
  }

  // ---------------------------------------------------------------- Questions

  Future<AdminPage<AdminQuestionSummary>> getQuestions({
    String? search,
    String? classId,
    String? subjectId,
    String? examId,
    String? questionType,
    String? difficulty,
    int? academicYear,
    int page = 1,
  }) async {
    final payload = await _api.get(
      ApiEndpoints.adminQuestions,
      queryParameters: {
        'page': page,
        if ((search ?? '').trim().isNotEmpty) 'search': search!.trim(),
        if ((classId ?? '').trim().isNotEmpty) 'class_id': classId!.trim(),
        if ((subjectId ?? '').trim().isNotEmpty)
          'subject_id': subjectId!.trim(),
        if ((examId ?? '').trim().isNotEmpty) 'exam_id': examId!.trim(),
        if ((questionType ?? '').trim().isNotEmpty)
          'question_type': questionType!.trim(),
        if ((difficulty ?? '').trim().isNotEmpty)
          'difficulty_level': difficulty!.trim(),
        if (academicYear != null) 'academic_year': academicYear,
      },
    );
    return AdminPage.parse<AdminQuestionSummary>(
      payload,
      AdminQuestionSummary.fromJson,
      page: page,
      listKeys: const ['questions', 'items', 'records', 'data'],
    );
  }

  Future<List<AdminQuestionSummary>> getExamQuestionDetails(
    String examId,
  ) async {
    final payload = await _api.get(
      ApiEndpoints.adminQuestionsExamDetails,
      queryParameters: {'exam_id': examId},
    );
    return adminFindCollection(payload, const [
          'questions',
          'items',
          'records',
          'data',
        ])
        .map(AdminQuestionSummary.fromJson)
        .where((item) => item.id.isNotEmpty || item.text.isNotEmpty)
        .toList(growable: false);
  }

  static Object _idValue(String id) => int.tryParse(id) ?? id;

  Future<List<T>> _pagedRecords<T>(
    String path,
    List<String> keys,
    T Function(Map<String, dynamic>) parse,
    bool Function(T item) keep,
    String Function(T item) keyOf,
  ) async {
    final items = <T>[];
    final ids = <String>{};
    var page = 1;
    var hasMore = true;
    while (hasMore && page <= 50) {
      final payload = await _api.get(path, queryParameters: {'page': page});
      final current = adminFindCollection(
        payload,
        keys,
      ).map(parse).where(keep).toList(growable: false);
      var added = false;
      for (final item in current) {
        if (ids.add(keyOf(item))) {
          items.add(item);
          added = true;
        }
      }
      hasMore =
          AdminJson.hasNextPage(payload, requestedPage: page) &&
          current.isNotEmpty &&
          added;
      page++;
    }
    return items;
  }

  AdminClassBatch? _classBatchFromPayload(dynamic payload, String classId) {
    final root = adminPayloadMap(payload);
    Map<String, dynamic>? classMap;
    for (final key in const [
      'class',
      'schoolClass',
      'school_class',
      'record',
    ]) {
      final value = root[key];
      if (value is Map) {
        classMap = AdminJson.map(value);
        break;
      }
    }
    final raw = classMap ?? root;
    final names = <String, AdminOption>{
      for (final option in AdminOption.listFrom(
        raw['subjects'] ?? root['subjects'],
      ))
        if (option.id.isNotEmpty && option.label != option.id)
          option.id: option,
    };
    final subjects = _namedSubjects([
      raw['subjects'],
      raw['subject_list'],
      root['subjects'],
      root['class_subjects'],
      raw['subject_ids'],
      root['subject_ids'],
    ], names: names);
    final id = AdminJson.idOf(raw).isNotEmpty
        ? AdminJson.idOf(raw)
        : classId.trim();
    if (id.isEmpty) return null;
    return AdminClassBatch(
      id: id,
      name: AdminJson.firstString(raw, const ['name', 'title']) ?? '',
      numericValue: AdminJson.integer(raw['numeric_value']),
      studentsCount: AdminJson.integer(
        raw['students_count'] ?? raw['studentsCount'] ?? raw['total_students'],
      ),
      subjects: subjects,
      raw: raw,
    );
  }
}

class AdminResultSheet {
  final List<AdminOption> students;
  final List<AdminOption> subjects;
  final List<AdminResultRow> existing;
  final List<AdminOption> years;

  const AdminResultSheet({
    this.students = const [],
    this.subjects = const [],
    this.existing = const [],
    this.years = const [],
  });

  factory AdminResultSheet.fromPayload(dynamic payload) {
    final root = adminPayloadMap(payload);
    return AdminResultSheet(
      students: adminOptionsFrom(root, const [
        'students',
        'student_list',
        'class_students',
      ]),
      subjects: adminOptionsFrom(root, const [
        'subjects',
        'subject_list',
        'class_subjects',
      ]),
      existing: adminFindCollection(root, const [
        'results',
        'marks',
        'existing',
        'items',
      ]).map(AdminResultRow.fromJson).toList(growable: false),
      years: AdminOption.listFrom(
        root['years'],
      ).where((item) => item.id.isNotEmpty).toList(growable: false),
    );
  }
}

class AdminRoutineOptions {
  final List<AdminOption> classes;
  final List<AdminOption> subjects;
  final List<AdminOption> teachers;
  final List<AdminOption> exams;
  final Map<String, dynamic> current;

  const AdminRoutineOptions({
    this.classes = const [],
    this.subjects = const [],
    this.teachers = const [],
    this.exams = const [],
    this.current = const {},
  });

  factory AdminRoutineOptions.fromPayload(dynamic payload) {
    final root = adminPayloadMap(payload);
    final current = root['routine'] is Map
        ? AdminJson.map(root['routine'])
        : root['current'] is Map
        ? AdminJson.map(root['current'])
        : root;
    return AdminRoutineOptions(
      classes: adminOptionsFrom(root, const ['classes', 'class_list']),
      subjects: adminOptionsFrom(root, const ['subjects', 'subject_list']),
      teachers: adminOptionsFrom(root, const ['teachers', 'teacher_list']),
      exams: adminOptionsFrom(root, const ['exams', 'exam_list', 'exam']),
      current: current,
    );
  }

  AdminRoutineOptions copyWith({
    List<AdminOption>? classes,
    List<AdminOption>? subjects,
    List<AdminOption>? teachers,
    List<AdminOption>? exams,
    Map<String, dynamic>? current,
  }) {
    return AdminRoutineOptions(
      classes: classes ?? this.classes,
      subjects: subjects ?? this.subjects,
      teachers: teachers ?? this.teachers,
      exams: exams ?? this.exams,
      current: current ?? this.current,
    );
  }
}
