import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../models/admin_daily_work.dart';
import '../../models/admin_form_models.dart';
import 'admin_api_helper.dart';

/// Student and teacher attendance calls for the admin app.
class AdminAttendanceService {
  final AdminApiHelper _api;

  AdminAttendanceService({
    Dio? dio,
    List<Duration> retryDelays = const [
      Duration(milliseconds: 400),
      Duration(milliseconds: 900),
    ],
    AdminApiSleep? sleep,
  }) : _api = AdminApiHelper(dio: dio, retryDelays: retryDelays, sleep: sleep);

  /// Lists class/batch choices for attendance.
  ///
  /// `GET /admin/classes` needs the Classes & subjects permission. Staff who
  /// can mark attendance may not have it, so the attendance endpoints supply
  /// the classes when that list is unavailable.
  Future<List<AdminOption>> getClasses() async {
    Object? failure;
    try {
      final payload = await _api.get(ApiEndpoints.adminClasses);
      final options = adminOptionsFrom(payload, const [
        'classes',
        'class_list',
        'class_batches',
        'batches',
        'items',
        'data',
      ]);
      if (options.isNotEmpty) return options;
      if (payload is List) return AdminOption.listFrom(payload);
    } catch (error) {
      failure = error;
    }

    try {
      final payload = await _api.get(ApiEndpoints.adminStudentAttendanceCreate);
      final options = AdminAttendanceSheet.fromPayload(
        payload,
        teacher: false,
      ).classes;
      if (options.isNotEmpty) return options;
    } catch (_) {
      // The attendance list below can still provide class names.
    }

    try {
      final records = await getStudentRecords();
      final found = <String, AdminOption>{};
      for (final item in records.items) {
        final id = item.classId ?? '';
        if (id.isEmpty || found.containsKey(id)) continue;
        found[id] = AdminOption(
          id: id,
          label: (item.className ?? '').isEmpty ? id : item.className!,
        );
      }
      if (found.isNotEmpty) return found.values.toList(growable: false);
    } catch (_) {
      // Report the original class-list failure below.
    }

    if (failure != null) throw failure;
    return const [];
  }

  Future<AdminAttendanceSheet> getStudentSheet({
    required String classId,
    required String date,
    String? sectionId,
  }) async {
    final query = <String, dynamic>{'class_id': classId, 'date': date};
    if (sectionId != null && sectionId.isNotEmpty) {
      query['section_id'] = sectionId;
    }
    final payload = await _api.get(
      ApiEndpoints.adminStudentAttendanceCreate,
      queryParameters: query,
    );
    _ensureReadable(payload);
    return AdminAttendanceSheet.fromPayload(payload, teacher: false);
  }

  Future<AdminMutationResult> saveStudentSheet({
    required String classId,
    required String date,
    String? sectionId,
    required List<AdminAttendanceEntry> entries,
  }) async {
    final body = <String, dynamic>{
      'class_id': _idValue(classId),
      'date': date,
      'attendances': [
        for (final entry in entries)
          {
            'student_id': _idValue(entry.personId),
            'status': entry.status.trim().isEmpty ? 'none' : entry.status,
            if ((entry.remarks ?? '').trim().isNotEmpty)
              'remarks': entry.remarks!.trim(),
          },
      ],
    };
    if (sectionId != null && sectionId.isNotEmpty) {
      body['section_id'] = _idValue(sectionId);
    }
    final payload = await _api.postJson(
      ApiEndpoints.adminStudentAttendance,
      data: body,
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminAttendanceRecordPage> getStudentRecords({
    String? classId,
    String? date,
    String? studentId,
    int page = 1,
  }) async {
    final query = <String, dynamic>{'page': page};
    if ((classId ?? '').isNotEmpty) query['class_id'] = classId;
    if ((date ?? '').isNotEmpty) query['date'] = date;
    if ((studentId ?? '').isNotEmpty) query['student_id'] = studentId;
    final payload = await _api.get(
      ApiEndpoints.adminStudentAttendance,
      queryParameters: query,
    );
    _ensureReadable(payload);
    return AdminAttendanceRecordPage.fromPayload(
      payload,
      teacher: false,
      page: page,
    );
  }

  Future<AdminAttendanceEntry> getStudentEdit(String id) async {
    final payload = await _api.get(
      ApiEndpoints.adminStudentAttendanceEditOptions(id),
    );
    _ensureReadable(payload);
    return _editEntry(payload, teacher: false, id: id);
  }

  Future<AdminMutationResult> updateStudentRecord(
    String id, {
    required String status,
    String? remarks,
  }) async {
    final payload = await _api.putJson(
      ApiEndpoints.adminStudentAttendanceRecord(id),
      data: {'status': status, if (remarks != null) 'remarks': remarks.trim()},
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<List<AdminReportRow>> getStudentMonthlyReport({
    required String classId,
    required int month,
    required int year,
  }) async {
    final payload = await _api.get(
      ApiEndpoints.adminStudentAttendanceMonthlyReport,
      queryParameters: {'class_id': classId, 'month': month, 'year': year},
    );
    _ensureReadable(payload);
    return _reportRows(payload, teacher: false);
  }

  Future<AdminAttendanceSheet> getTeacherSheet({required String date}) async {
    final payload = await _api.get(
      ApiEndpoints.adminTeacherAttendanceCreate,
      queryParameters: {'date': date},
    );
    _ensureReadable(payload);
    var sheet = AdminAttendanceSheet.fromPayload(payload, teacher: true);
    if (sheet.entries.isEmpty) {
      // Some responses list teachers only on the day's attendance list.
      try {
        final records = await getTeacherRecords(date: date);
        final dayRecords = records.items
            .where(
              (item) =>
                  (item.date ?? '').isEmpty || item.date!.startsWith(date),
            )
            .toList();
        if (dayRecords.isNotEmpty) {
          sheet = AdminAttendanceSheet(
            entries: [
              for (final item in dayRecords)
                AdminAttendanceEntry(
                  id: item.personId.isEmpty ? item.id : item.personId,
                  personId: item.personId,
                  name: item.name,
                  date: item.date,
                  status: item.status,
                  remarks: item.remarks,
                  checkIn: item.checkIn,
                  checkOut: item.checkOut,
                  attendanceId: item.attendanceId,
                  raw: item.raw,
                ),
            ].where((entry) => entry.personId.isNotEmpty).toList(),
          );
        }
      } catch (_) {
        // Keep the empty sheet so the screen can show its empty state.
      }
    }
    return sheet;
  }

  Future<AdminMutationResult> saveTeacherSheet({
    required String date,
    required List<AdminAttendanceEntry> entries,
  }) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminTeacherAttendance,
      data: {
        'date': date,
        'attendances': [
          for (final entry in entries)
            {
              'teacher_id': _idValue(entry.personId),
              if (entry.status.trim().isNotEmpty) 'status': entry.status,
              if ((entry.checkIn ?? '').isNotEmpty)
                'check_in_time':
                    adminTimeTo24Hour(entry.checkIn) ?? entry.checkIn,
              if ((entry.checkOut ?? '').isNotEmpty)
                'check_out_time':
                    adminTimeTo24Hour(entry.checkOut) ?? entry.checkOut,
              if ((entry.remarks ?? '').trim().isNotEmpty)
                'remarks': entry.remarks!.trim(),
            },
        ],
      },
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminAttendanceRecordPage> getTeacherRecords({
    String? date,
    int page = 1,
  }) async {
    final query = <String, dynamic>{'page': page};
    if ((date ?? '').isNotEmpty) query['date'] = date;
    final payload = await _api.get(
      ApiEndpoints.adminTeacherAttendance,
      queryParameters: query,
    );
    _ensureReadable(payload);
    return AdminAttendanceRecordPage.fromPayload(
      payload,
      teacher: true,
      page: page,
    );
  }

  Future<AdminAttendanceEntry> getTeacherEdit(String id) async {
    final payload = await _api.get(
      ApiEndpoints.adminTeacherAttendanceEditOptions(id),
    );
    _ensureReadable(payload);
    return _editEntry(payload, teacher: true, id: id);
  }

  Future<AdminMutationResult> updateTeacherRecord(
    String id, {
    required String status,
    String? checkIn,
    String? checkOut,
    String? remarks,
  }) async {
    final payload = await _api.putJson(
      ApiEndpoints.adminTeacherAttendanceRecord(id),
      data: {
        'status': status,
        if ((checkIn ?? '').isNotEmpty)
          'check_in_time': adminTimeTo24Hour(checkIn) ?? checkIn,
        if ((checkOut ?? '').isNotEmpty)
          'check_out_time': adminTimeTo24Hour(checkOut) ?? checkOut,
        if (remarks != null) 'remarks': remarks.trim(),
      },
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<List<AdminReportRow>> getTeacherMonthlyReport({
    required int month,
    required int year,
  }) async {
    final payload = await _api.get(
      ApiEndpoints.adminTeacherAttendanceMonthlyReport,
      queryParameters: {'month': month, 'year': year},
    );
    _ensureReadable(payload);
    return _reportRows(payload, teacher: true);
  }

  static AdminAttendanceEntry _editEntry(
    dynamic payload, {
    required bool teacher,
    required String id,
  }) {
    final root = adminPayloadMap(payload);
    final candidates = <dynamic>[
      root['attendance'],
      root['record'],
      root['student_attendance'],
      root['teacher_attendance'],
      root['current'],
      root['values'],
      root,
    ];
    for (final candidate in candidates) {
      if (candidate is! Map) continue;
      final entry = AdminAttendanceEntry.fromJson(
        candidate,
        teacher: teacher,
        record: true,
      );
      if (entry.name.isNotEmpty ||
          entry.status.isNotEmpty ||
          entry.personId.isNotEmpty) {
        return AdminAttendanceEntry(
          id: entry.id.isEmpty ? id : entry.id,
          personId: entry.personId,
          name: entry.name,
          rollNo: entry.rollNo,
          classId: entry.classId,
          className: entry.className,
          date: entry.date,
          status: entry.status,
          remarks: entry.remarks,
          checkIn: entry.checkIn,
          checkOut: entry.checkOut,
          notificationUserId: entry.notificationUserId,
          attendanceId: id,
          raw: entry.raw,
        );
      }
    }
    throw AdminApiHelper.invalidResponse();
  }

  static List<AdminReportRow> _reportRows(
    dynamic payload, {
    required bool teacher,
  }) {
    final rows = adminFindCollection(payload, [
      teacher ? 'teachers' : 'students',
      'report',
      'rows',
      'records',
      'items',
      'attendance',
      'attendances',
      'data',
    ]);
    return rows
        .map((row) => AdminReportRow.fromJson(row, teacher: teacher))
        .where((row) => row.name.isNotEmpty || row.values.isNotEmpty)
        .toList(growable: false);
  }

  static void _ensureReadable(dynamic payload) {
    if (!adminPayloadIsReadable(payload)) {
      throw AdminApiHelper.invalidResponse();
    }
  }

  static Object _idValue(String id) => int.tryParse(id) ?? id;
}
