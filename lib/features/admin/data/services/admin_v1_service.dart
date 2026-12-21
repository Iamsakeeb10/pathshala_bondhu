import 'package:dio/dio.dart';

import '../../../../core/network/api_exception.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../models/admin_daily_work.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_json.dart';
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
    final nested = root['certificate'] is Map
        ? AdminJson.map(root['certificate'])
        : root['current'] is Map
        ? AdminJson.map(root['current'])
        : const <String, dynamic>{};
    return {...root, ...nested};
  }

  Future<AdminMutationResult> issueTransferCertificate({
    required String studentId,
    required String leavingDate,
    bool acceptDues = false,
    Map<String, dynamic> prefilled = const {},
  }) async {
    const allowed = {
      'student_name',
      'father_name',
      'mother_name',
      'address',
      'date_of_birth',
      'admission_date',
      'class_name',
      'roll_no',
      'session_title',
      'last_exam',
      'conduct',
      'reason',
      'remarks',
      'issue_date',
    };
    final payload = await _api.postJson(
      ApiEndpoints.adminTransferCertificates,
      data: {
        for (final entry in prefilled.entries)
          if (allowed.contains(entry.key) && entry.value != null)
            entry.key: entry.value,
        'student_id': _idValue(studentId),
        'leaving_date': leavingDate,
        'accept_dues': acceptDues,
      },
    );
    return AdminMutationResult.fromJson(payload);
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

  Future<AdminMutationResult> resetQr(String studentId) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminSmartAttendanceResetQr(studentId),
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
    return AdminPerson.fromJson(adminPayloadMap(payload));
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
    return AdminPerson.fromJson(adminPayloadMap(payload), employee: true);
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
    return AdminPage.parse<AdminExpense>(
      payload,
      AdminExpense.fromJson,
      page: page,
      listKeys: const ['expenses', 'items', 'records', 'data'],
    );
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
    final payload = await _api.get(ApiEndpoints.adminClasses);
    return adminFindCollection(payload, const [
          'classes',
          'items',
          'records',
          'data',
        ])
        .map(AdminClassBatch.fromJson)
        .where((item) => item.id.isNotEmpty)
        .toList(growable: false);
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
      'sessions',
      'items',
      'data',
    ]);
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
    final payload = await _api.get(ApiEndpoints.adminExams);
    return adminFindCollection(payload, const [
          'exams',
          'items',
          'records',
          'data',
        ])
        .map(AdminExam.fromJson)
        .where((exam) => exam.id.isNotEmpty)
        .toList(growable: false);
  }

  Future<AdminMutationResult> createExam(String name) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminExams,
      data: {'name': name.trim()},
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminMutationResult> updateExam(
    String id, {
    required String name,
    bool? isActive,
  }) async {
    final payload = await _api.putJson(
      ApiEndpoints.adminExam(id),
      data: {'name': name.trim(), if (isActive != null) 'is_active': isActive},
    );
    return AdminMutationResult.fromJson(payload);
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
    final payload = await _api.get(
      ApiEndpoints.adminResults,
      queryParameters: {
        if ((classId ?? '').isNotEmpty) 'class_id': classId,
        if ((examId ?? '').isNotEmpty) 'exam_id': examId,
        if (year != null) 'year': year,
      },
    );
    return adminFindCollection(payload, const [
          'results',
          'students',
          'items',
          'records',
          'data',
        ])
        .map(AdminResultRow.fromJson)
        .where((row) => row.studentName.isNotEmpty || row.studentId.isNotEmpty)
        .toList(growable: false);
  }

  Future<List<AdminSubjectMark>> getStudentResult({
    required String studentId,
    required String examId,
  }) async {
    final payload = await _api.get(
      ApiEndpoints.adminResultDetails(studentId, examId),
    );
    final root = adminPayloadMap(payload);
    final subjects = adminFindCollection(root, const [
      'subjects',
      'marks',
      'results',
      'items',
      'data',
    ]);
    return subjects
        .map(AdminSubjectMark.fromJson)
        .where((mark) => mark.subjectName.isNotEmpty || mark.marks != null)
        .toList(growable: false);
  }

  Future<List<AdminResultRow>> getPublishDetails({
    required String classId,
    required String examId,
  }) async {
    final payload = await _api.get(
      ApiEndpoints.adminResultsPublishDetails(classId, examId),
    );
    return adminFindCollection(payload, const [
      'students',
      'results',
      'items',
      'records',
      'data',
    ]).map(AdminResultRow.fromJson).toList(growable: false);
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
    final payload = await _api.postJson(
      ApiEndpoints.adminResultsPublish,
      data: {'items': items, 'action': action, 'scope': scope},
    );
    return AdminMutationResult.fromJson(payload);
  }

  // --------------------------------------------------------------- Routines

  Future<List<AdminRoutinePeriod>> getExamRoutines({String? classId}) async {
    final payload = await _api.get(
      ApiEndpoints.adminExamRoutines,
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
    return AdminDiaryEntry.fromJson(adminPayloadMap(payload));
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
}

class AdminResultSheet {
  final List<AdminOption> students;
  final List<AdminOption> subjects;
  final List<AdminResultRow> existing;

  const AdminResultSheet({
    this.students = const [],
    this.subjects = const [],
    this.existing = const [],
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
    );
  }
}

class AdminRoutineOptions {
  final List<AdminOption> classes;
  final List<AdminOption> subjects;
  final List<AdminOption> teachers;
  final Map<String, dynamic> current;

  const AdminRoutineOptions({
    this.classes = const [],
    this.subjects = const [],
    this.teachers = const [],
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
      current: current,
    );
  }
}
