import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../models/admin_admission.dart';
import '../../models/admin_fees.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_json.dart';
import '../../models/admin_student.dart';
import 'admin_api_helper.dart';

/// Admission and leaving dates used to decide which months a student owes.
class AdminFeeEnrollmentDates {
  final Map<String, DateTime> admissionByKey;
  final Map<String, DateTime> leftByKey;

  const AdminFeeEnrollmentDates({
    this.admissionByKey = const {},
    this.leftByKey = const {},
  });

  DateTime? admissionFor({String? id, String? code, String? name}) =>
      _lookup(admissionByKey, id: id, code: code, name: name);

  DateTime? leftFor({String? id, String? code, String? name}) =>
      _lookup(leftByKey, id: id, code: code, name: name);

  bool isOutsideMonth({
    String? id,
    String? code,
    String? name,
    required int year,
    required int monthIndex,
  }) {
    final periodStart = DateTime(year, monthIndex + 1, 1);
    final periodEnd = DateTime(year, monthIndex + 2, 0);
    final admission = admissionFor(id: id, code: code, name: name);
    if (admission != null && admission.isAfter(periodEnd)) return true;
    final leftOn = leftFor(id: id, code: code, name: name);
    if (leftOn != null && leftOn.isBefore(periodStart)) return true;
    return false;
  }

  static DateTime? _lookup(
    Map<String, DateTime> source, {
    String? id,
    String? code,
    String? name,
  }) {
    final idKey = (id ?? '').trim();
    if (idKey.isNotEmpty && source.containsKey('id:$idKey')) {
      return source['id:$idKey'];
    }
    final codeKey = (code ?? '').trim();
    if (codeKey.isNotEmpty && source.containsKey('code:$codeKey')) {
      return source['code:$codeKey'];
    }
    final nameKey = adminFeeStudentKey(name);
    if (nameKey.isNotEmpty) return source['name:$nameKey'];
    return null;
  }
}

/// Normalizes a student name and drops the "(Left)" suffix used by fee options.
String adminFeeStudentKey(String? name) => (name ?? '')
    .trim()
    .toLowerCase()
    .replaceAll(RegExp(r'\s*\(left\)\s*$'), '')
    .replaceAll(RegExp(r'\s+'), ' ');

/// Parses API dates such as `2026-12-21` and `21 Dec 2026`.
DateTime? parseAdminFeeDate(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty || text.toLowerCase() == 'null') return null;
  final iso = DateTime.tryParse(text);
  if (iso != null) return DateTime(iso.year, iso.month, iso.day);

  const months = {
    'jan': 1,
    'january': 1,
    'feb': 2,
    'february': 2,
    'mar': 3,
    'march': 3,
    'apr': 4,
    'april': 4,
    'may': 5,
    'jun': 6,
    'june': 6,
    'jul': 7,
    'july': 7,
    'aug': 8,
    'august': 8,
    'sep': 9,
    'sept': 9,
    'september': 9,
    'oct': 10,
    'october': 10,
    'nov': 11,
    'november': 11,
    'dec': 12,
    'december': 12,
  };
  final named = RegExp(
    r'^(\d{1,2})\s+([A-Za-z]+),?\s+(\d{4})',
  ).firstMatch(text);
  if (named != null) {
    final month = months[named.group(2)!.toLowerCase()];
    final day = int.tryParse(named.group(1)!);
    final year = int.tryParse(named.group(3)!);
    if (month != null && day != null && year != null) {
      return DateTime(year, month, day);
    }
  }
  final slash = RegExp(r'^(\d{1,2})[/-](\d{1,2})[/-](\d{4})').firstMatch(text);
  if (slash != null) {
    final day = int.tryParse(slash.group(1)!);
    final month = int.tryParse(slash.group(2)!);
    final year = int.tryParse(slash.group(3)!);
    if (day != null && month != null && year != null && month <= 12) {
      return DateTime(year, month, day);
    }
  }
  return null;
}

class AdminFeesService {
  final AdminApiHelper _api;

  static void _logMoney(String message) {
    if (kDebugMode) debugPrint('[AdminMoney] $message');
  }

  static Map<String, dynamic> _payloadMap(dynamic payload) {
    if (payload is! Map) return const {};
    final root = AdminJson.map(payload);
    return root['data'] is Map ? AdminJson.map(root['data']) : root;
  }

  static String _payloadShape(dynamic payload) {
    if (payload is Map) return 'map:${_keysOf(payload)}';
    if (payload is List) return 'list:${payload.length}';
    return payload.runtimeType.toString();
  }

  static String _keysOf(dynamic value) {
    if (value is Map) return value.keys.map((key) => key.toString()).join(',');
    if (value is List) return 'list:${value.length}';
    return value.runtimeType.toString();
  }

  static String _firstRowKeys(Map<String, dynamic> data) {
    for (final value in data.values) {
      if (value is List && value.isNotEmpty && value.first is Map) {
        return _keysOf(value.first);
      }
      if (value is Map) {
        final nested = AdminJson.map(value);
        final rows = nested['data'];
        if (rows is List && rows.isNotEmpty && rows.first is Map) {
          return _keysOf(rows.first);
        }
      }
    }
    return '';
  }

  AdminFeesService({
    Dio? dio,
    List<Duration> retryDelays = const [
      Duration(milliseconds: 400),
      Duration(milliseconds: 900),
    ],
    AdminApiSleep? sleep,
  }) : _api = AdminApiHelper(dio: dio, retryDelays: retryDelays, sleep: sleep);

  Future<AdminMonthlyFeePage> getMonthlyFees({
    String? classId,
    String? month,
    int? year,
    String? status,
    String? search,
    int page = 1,
  }) async {
    final query = <String, dynamic>{'page': page};
    final trimmedClass = classId?.trim() ?? '';
    if (trimmedClass.isNotEmpty) query['class_id'] = trimmedClass;
    final trimmedMonth = month?.trim() ?? '';
    if (trimmedMonth.isNotEmpty) query['month'] = trimmedMonth;
    if (year != null) query['year'] = year;
    final trimmedStatus = status?.trim() ?? '';
    if (trimmedStatus.isNotEmpty) query['status'] = trimmedStatus;
    final trimmedSearch = search?.trim() ?? '';
    if (trimmedSearch.isNotEmpty) query['search'] = trimmedSearch;

    final payload = await _api.get(
      ApiEndpoints.adminMonthlyFees,
      queryParameters: query,
    );
    final pageResult = AdminMonthlyFeePage.fromPayload(payload, page: page);
    if (page == 1) {
      final data = _payloadMap(payload);
      _logMoney(
        'monthly-fees query=$query shape=${_payloadShape(payload)} '
        'keys=${_keysOf(data)} rowKeys=${_firstRowKeys(data)} '
        'totalPaid=${pageResult.totalPaid} totalAmount=${pageResult.totalAmount} '
        'currentMonth=${pageResult.monthSummary?.currentMonth} '
        'monthPaid=${pageResult.monthSummary?.paidAmount} '
        'monthDue=${pageResult.monthSummary?.stillDue} '
        'rows=${pageResult.items.length}',
      );
    }
    return pageResult;
  }

  Future<AdminMonthlyFee> getMonthlyFee(String id) async {
    final payload = await _api.get(ApiEndpoints.adminMonthlyFee(id));
    return AdminMonthlyFee.fromJson(_expectMap(payload));
  }

  Future<AdminMonthlyFeeOptions> getMonthlyFeeCreateOptions() async {
    final payload = await _api.get(ApiEndpoints.adminMonthlyFeeCreateOptions);
    return AdminMonthlyFeeOptions.fromJson(payload);
  }

  Future<AdminMonthlyFeeOptions> getMonthlyFeeEditOptions(String id) async {
    final payload = await _api.get(ApiEndpoints.adminMonthlyFeeEditOptions(id));
    return AdminMonthlyFeeOptions.fromJson(payload);
  }

  Future<AdminMutationResult> createMonthlyFee({
    required Map<String, dynamic> fields,
  }) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminMonthlyFees,
      data: fields,
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminMutationResult> updateMonthlyFee(
    String id, {
    required Map<String, dynamic> fields,
  }) async {
    final payload = await _api.putJson(
      ApiEndpoints.adminMonthlyFee(id),
      data: fields,
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<num?> getClassMonthlyFeeAmount(String classId) async {
    final payload = await _api.get(
      ApiEndpoints.adminMonthlyFeeAmountLookup,
      queryParameters: {'class_id': classId},
    );
    if (payload is Map) {
      final root = AdminJson.map(payload);
      final nested = AdminJson.firstMap(root, const [
        'amount',
        'monthly_fee_amount',
        'fee_amount',
        'data',
      ]);
      return AdminJson.number(
            AdminJson.firstValue(root, const [
              'amount',
              'monthly_fee_amount',
              'fee_amount',
              'monthly_amount',
            ]),
          ) ??
          AdminJson.number(
            AdminJson.firstValue(nested, const [
              'amount',
              'monthly_fee_amount',
              'fee_amount',
            ]),
          );
    }
    return AdminJson.number(payload);
  }

  Future<List<AdminOption>> getStudentsByClass(String classId) async {
    final payload = await _api.get(
      ApiEndpoints.adminStudentsByClass,
      queryParameters: {'class_id': classId},
    );
    return _extractOptions(payload, const [
      'students',
      'student_list',
      'items',
      'records',
      'results',
      'data',
    ]);
  }

  /// Loads admission dates and leaving dates for dues filtered by month.
  ///
  /// A request that the signed-in user cannot access is skipped, so dues can
  /// still be built from the fee records and the students in the class.
  Future<AdminFeeEnrollmentDates> getFeeEnrollmentDates() async {
    final admissions = <String, DateTime>{};
    final left = <String, DateTime>{};
    final nameCounts = <String, int>{};
    final nameDates = <String, DateTime>{};
    final joinedNameDates = <String, DateTime>{};

    try {
      var page = 1;
      var hasMore = true;
      final seen = <String>{};
      while (hasMore && page <= 50) {
        final payload = await _api.get(
          ApiEndpoints.adminAdmissions,
          queryParameters: {'page': page},
        );
        final result = AdminAdmissionPage.fromPayload(payload, page: page);
        var added = false;
        for (final admission in result.items) {
          final key = admission.id.isNotEmpty
              ? admission.id
              : '${admission.studentName}|${admission.admissionDate}';
          if (!seen.add(key)) continue;
          added = true;
          final date = parseAdminFeeDate(admission.admissionDate);
          if (date == null) continue;
          final raw = admission.raw;
          final code = AdminJson.firstString(raw, const [
            'student_code',
            'studentCode',
          ]);
          final internalId = AdminJson.firstString(raw, const [
            'student_id',
            'studentId',
          ]);
          void keepEarliest(String mapKey) {
            final current = admissions[mapKey];
            if (current == null || date.isBefore(current)) {
              admissions[mapKey] = date;
            }
          }

          if ((code ?? '').trim().isNotEmpty) {
            keepEarliest('code:${code!.trim()}');
          }
          if ((internalId ?? '').trim().isNotEmpty &&
              internalId!.trim() != (code ?? '').trim()) {
            keepEarliest('id:${internalId.trim()}');
          }
          final name = adminFeeStudentKey(admission.studentName);
          if (name.isNotEmpty) {
            final current = nameDates[name];
            if (current == null || date.isBefore(current)) {
              nameDates[name] = date;
            }
          }
        }
        hasMore = result.hasMore && result.items.isNotEmpty && added;
        page++;
      }
    } catch (_) {}

    for (final status in const ['current', 'left']) {
      try {
        var page = 1;
        var hasMore = true;
        final seen = <String>{};
        while (hasMore && page <= 50) {
          final payload = await _api.get(
            ApiEndpoints.adminStudents,
            queryParameters: {'page': page, 'status': status},
          );
          final result = AdminStudentPage.fromPayload(payload, page: page);
          var added = false;
          for (final student in result.items) {
            final key = '$status:${student.id}';
            if (!seen.add(key)) continue;
            added = true;
            final name = adminFeeStudentKey(student.name);
            if (status == 'current' && name.isNotEmpty) {
              nameCounts[name] = (nameCounts[name] ?? 0) + 1;
            }
            // joined_on is the month from which monthly fees are owed. It is
            // set even when the student has no admission record.
            final admission =
                parseAdminFeeDate(student.joinedOn) ??
                parseAdminFeeDate(student.admissionDate);
            if (admission != null) {
              if (student.id.trim().isNotEmpty) {
                admissions['id:${student.id.trim()}'] = admission;
              }
              final code = (student.publicId ?? '').trim();
              if (code.isNotEmpty) admissions['code:$code'] = admission;
              if (name.isNotEmpty) {
                joinedNameDates[name] = admission;
              }
            }
            final leftOn = parseAdminFeeDate(student.leftOn);
            if (leftOn != null) {
              if (student.id.trim().isNotEmpty) {
                left['id:${student.id.trim()}'] = leftOn;
              }
              final code = (student.publicId ?? '').trim();
              if (code.isNotEmpty) left['code:$code'] = leftOn;
              if (name.isNotEmpty) left['name:$name'] = leftOn;
            }
          }
          hasMore = result.hasMore && result.items.isNotEmpty && added;
          page++;
        }
      } catch (_) {}
    }

    for (final entry in nameDates.entries) {
      if ((nameCounts[entry.key] ?? 1) > 1) continue;
      admissions.putIfAbsent('name:${entry.key}', () => entry.value);
    }
    for (final entry in joinedNameDates.entries) {
      if ((nameCounts[entry.key] ?? 1) > 1) continue;
      admissions['name:${entry.key}'] = entry.value;
    }

    return AdminFeeEnrollmentDates(admissionByKey: admissions, leftByKey: left);
  }

  /// Loads the joining and leaving dates for a single student.
  ///
  /// `joined_on` is preferred because it is set even when the student has no
  /// admission record. If the profile cannot be read, the student list is
  /// used for the same student's joining date.
  Future<AdminFeeEnrollmentDates> getStudentEnrollmentDates({
    required String studentId,
    String? code,
    String? name,
  }) async {
    var resolvedCode = (code ?? '').trim();
    var resolvedName = (name ?? '').trim();
    DateTime? admission;
    DateTime? leftOn;
    try {
      final payload = await _api.get(ApiEndpoints.adminStudent(studentId));
      if (payload is Map) {
        final student = AdminStudent.fromJson(payload);
        admission =
            parseAdminFeeDate(student.joinedOn) ??
            parseAdminFeeDate(student.admissionDate);
        leftOn = parseAdminFeeDate(student.leftOn);
        final publicId = (student.publicId ?? '').trim();
        if (publicId.isNotEmpty) resolvedCode = publicId;
        if (student.name.trim().isNotEmpty) {
          resolvedName = student.name.trim();
        }
      }
    } catch (_) {}

    if (admission == null) {
      final enrollment = await getFeeEnrollmentDates();
      admission = enrollment.admissionFor(
        id: studentId,
        code: resolvedCode,
        name: resolvedName,
      );
      leftOn ??= enrollment.leftFor(
        id: studentId,
        code: resolvedCode,
        name: resolvedName,
      );
      if (admission == null) return enrollment;
    }

    final admissions = <String, DateTime>{};
    final left = <String, DateTime>{};
    void put(Map<String, DateTime> map, DateTime date) {
      final idKey = studentId.trim();
      if (idKey.isNotEmpty) map['id:$idKey'] = date;
      if (resolvedCode.isNotEmpty) map['code:$resolvedCode'] = date;
      final nameKey = adminFeeStudentKey(resolvedName);
      if (nameKey.isNotEmpty) map['name:$nameKey'] = date;
    }

    put(admissions, admission);
    if (leftOn != null) put(left, leftOn);
    return AdminFeeEnrollmentDates(admissionByKey: admissions, leftByKey: left);
  }

  bool _outsideEnrollment({
    required DateTime? admission,
    required DateTime? leftOn,
    required int year,
    required int monthIndex,
  }) {
    final periodStart = DateTime(year, monthIndex + 1, 1);
    final periodEnd = DateTime(year, monthIndex + 2, 0);
    if (admission != null && admission.isAfter(periodEnd)) return true;
    if (leftOn != null && leftOn.isBefore(periodStart)) return true;
    return false;
  }

  /// Loads unpaid monthly fees.
  ///
  /// The endpoint accepts `class_id`, `month`, `year`, and `scope`. When
  /// `month` is omitted and `scope` is not `all`, the server uses the current
  /// month. `scope=all` returns every unpaid month in one list.
  Future<AdminMonthlyFeePage> getUnpaidFees({
    String? classId,
    String? month,
    int? year,
    String? studentId,
    String? rollNo,
    String? scope,
    int? page,
  }) async {
    final items = <AdminMonthlyFee>[];
    final ids = <String>{};
    var pageNumber = page ?? 1;
    final singlePage = page != null;
    var hasMore = true;
    AdminMonthlyFeePage? first;
    final filters = <String, dynamic>{
      if ((classId ?? '').trim().isNotEmpty) 'class_id': classId!.trim(),
      if ((month ?? '').trim().isNotEmpty) 'month': month!.trim(),
      if (year != null) 'year': year,
      if ((studentId ?? '').trim().isNotEmpty) 'student_id': studentId!.trim(),
      if ((rollNo ?? '').trim().isNotEmpty) 'roll_no': rollNo!.trim(),
      if ((scope ?? '').trim().isNotEmpty) 'scope': scope!.trim(),
    };
    while (hasMore && pageNumber <= 50) {
      final payload = await _api.get(
        ApiEndpoints.adminUnpaidMonthlyFees,
        queryParameters: {...filters, 'page': pageNumber},
      );
      final result = AdminMonthlyFeePage.fromPayload(payload, page: pageNumber);
      first ??= result;
      if (pageNumber == 1) {
        final data = _payloadMap(payload);
        _logMoney(
          'unpaid query=$filters shape=${_payloadShape(payload)} '
          'keys=${_keysOf(data)} rowKeys=${_firstRowKeys(data)} '
          'totalDue=${result.totalDue} rows=${result.items.length} '
          'filters=${data['filters']}',
        );
      }
      var added = false;
      for (final item in result.items) {
        final monthlyFeeId = '${item.raw['monthly_fee_id'] ?? ''}'.trim();
        final rowMonth = item.month ?? month ?? '';
        final rowYear = '${item.paymentYear ?? year ?? ''}';
        final key = monthlyFeeId.isNotEmpty && monthlyFeeId != 'null'
            ? 'fee:$monthlyFeeId'
            : item.id.isNotEmpty
            ? 'id:${item.id}|$rowMonth|$rowYear'
            : '${item.studentId}|$rowMonth|$rowYear';
        if (ids.add(key)) {
          items.add(item);
          added = true;
        }
      }
      // Stop when the server ignores the page and repeats the same rows.
      hasMore =
          !singlePage &&
          result.hasMore &&
          result.items.isNotEmpty &&
          added &&
          result.page >= pageNumber;
      pageNumber++;
    }
    if (singlePage) {
      return AdminMonthlyFeePage(
        items: items,
        page: first?.page ?? page,
        total: first?.total,
        lastPage: first?.lastPage,
        hasMore: first?.hasMore ?? false,
        totalDue: first?.totalDue,
        totalPaid: first?.totalPaid,
        totalAmount: first?.totalAmount,
      );
    }
    return AdminMonthlyFeePage(
      items: items,
      page: 1,
      total: first?.total ?? items.length,
      lastPage: 1,
      hasMore: false,
      totalDue: first?.totalDue,
      totalPaid: first?.totalPaid,
      totalAmount: first?.totalAmount,
    );
  }

  /// Loads collected monthly, admission, and other fees for the income list.
  Future<AdminCollectedFeePage> getCollectedFees({
    String? classId,
    String? month,
    int? year,
    String? source,
    int page = 1,
  }) async {
    final query = <String, dynamic>{'page': page};
    final trimmedClass = classId?.trim() ?? '';
    if (trimmedClass.isNotEmpty) query['class_id'] = trimmedClass;
    final trimmedMonth = month?.trim() ?? '';
    if (trimmedMonth.isNotEmpty) query['month'] = trimmedMonth;
    if (year != null) query['year'] = year;
    final trimmedSource = source?.trim() ?? '';
    if (trimmedSource.isNotEmpty) query['source'] = trimmedSource;
    final payload = await _api.get(
      ApiEndpoints.adminFeesCollected,
      queryParameters: query,
    );
    final result = AdminCollectedFeePage.fromPayload(payload, page: page);
    if (page == 1) {
      final data = _payloadMap(payload);
      _logMoney(
        'collected query=$query shape=${_payloadShape(payload)} '
        'keys=${_keysOf(data)} rowKeys=${_firstRowKeys(data)} '
        'totalCollected=${result.totalCollected} '
        'monthly=${result.monthlyFeeCollected} admission=${result.admissionFees} '
        'other=${result.otherFees} rows=${result.items.length} '
        'totalCount=${result.totalCount} page=${result.page} '
        'lastPage=${result.lastPage} hasMore=${result.hasMore} '
        'pagination=${data['pagination']}',
      );
    }
    return result;
  }

  Future<AdminFeeReport> getClassFeeReport({
    required String classId,
    int? year,
  }) async {
    final query = <String, dynamic>{'class_id': classId};
    if (year != null) query['year'] = year;
    final payload = await _api.get(
      ApiEndpoints.adminMonthlyFeesClassReport,
      queryParameters: query,
    );
    final report = AdminFeeReport.fromJson(payload);
    final data = _payloadMap(payload);
    _logMoney(
      'class-report query=$query keys=${_keysOf(data)} '
      'total=${report.totalAmount} paid=${report.paidAmount} '
      'due=${report.dueAmount} rows=${report.rows.length} '
      'redirect=${_isRedirectReport(payload, report)}',
    );
    if (!_isRedirectReport(payload, report)) {
      return _excludeMonthsBeforeJoining(
        report,
        year: year ?? report.year ?? DateTime.now().year,
      );
    }
    return _buildClassReport(
      classId: classId,
      year: year ?? DateTime.now().year,
    );
  }

  Future<AdminFeeReport> getStudentFeeReport({
    required String studentId,
    int? year,
  }) async {
    final query = <String, dynamic>{'student_id': studentId};
    if (year != null) query['year'] = year;
    final payload = await _api.get(
      ApiEndpoints.adminMonthlyFeesStudentReport,
      queryParameters: query,
    );
    final report = AdminFeeReport.fromJson(payload);
    final data = _payloadMap(payload);
    _logMoney(
      'student-report query=$query keys=${_keysOf(data)} '
      'total=${report.totalAmount} paid=${report.paidAmount} '
      'due=${report.dueAmount} rows=${report.rows.length} '
      'redirect=${_isRedirectReport(payload, report)}',
    );
    if (!_isRedirectReport(payload, report)) {
      return _excludeMonthsBeforeJoining(
        report,
        year: year ?? report.year ?? DateTime.now().year,
        studentId: studentId,
      );
    }
    return _buildStudentReport(
      studentId: studentId,
      year: year ?? DateTime.now().year,
    );
  }

  /// The live report endpoints can answer with a redirect to the monthly fee
  /// list instead of report data. Those reports are rebuilt from the list.
  bool _isRedirectReport(dynamic payload, AdminFeeReport report) {
    if (report.rows.isNotEmpty) return false;
    if (payload is! Map) return false;
    final root = AdminJson.map(payload);
    final redirect = AdminJson.firstString(root, const ['redirect_to']);
    return redirect != null;
  }

  bool _rowBeforeAdmission(AdminFeeReportRow row) {
    final value = row.raw['before_admission'];
    if (value == true || value == 1) return true;
    final text = value?.toString().trim().toLowerCase() ?? '';
    return text == 'true' || text == '1';
  }

  /// Removes unpaid report months that fall before the student joined.
  ///
  /// Paid months stay visible. Totals are reduced by the due amount of each
  /// removed month.
  Future<AdminFeeReport> _excludeMonthsBeforeJoining(
    AdminFeeReport report, {
    required int year,
    String? studentId,
  }) async {
    final hasMonthRows = report.rows.any(
      (row) =>
          _monthName(row.month ?? row.label) != null &&
          !row.isPaid &&
          row.normalizedStatus != 'completed',
    );
    final hasMarkedRows = report.rows.any(_rowBeforeAdmission);
    if (!hasMonthRows && !hasMarkedRows) return report;

    AdminFeeEnrollmentDates enrollment = const AdminFeeEnrollmentDates();
    if (hasMonthRows) {
      try {
        enrollment = studentId != null
            ? await getStudentEnrollmentDates(studentId: studentId)
            : await getFeeEnrollmentDates();
      } catch (_) {}
    }

    final kept = <AdminFeeReportRow>[];
    num removedDue = 0;
    var removed = false;
    for (final row in report.rows) {
      final paid = row.isPaid || row.normalizedStatus == 'completed';
      if (paid) {
        kept.add(row);
        continue;
      }
      var outside = _rowBeforeAdmission(row);
      final month = _monthName(row.month ?? row.label);
      if (!outside && month != null) {
        final index = _months.indexOf(month);
        final rowStudentId =
            AdminJson.firstString(row.raw, const ['student_id']) ??
            (row.raw['student'] is Map
                ? AdminJson.firstString(
                    AdminJson.map(row.raw['student']),
                    const ['id'],
                  )
                : null) ??
            studentId;
        final rowYear =
            AdminJson.integer(
              AdminJson.firstValue(row.raw, const ['payment_year', 'year']),
            ) ??
            year;
        final rowJoined = parseAdminFeeDate(
          AdminJson.firstString(row.raw, const ['joined_on']),
        );
        if (rowJoined != null && index >= 0) {
          final periodEnd = DateTime(rowYear, index + 2, 0);
          outside = rowJoined.isAfter(periodEnd);
        } else if (index >= 0) {
          outside = enrollment.isOutsideMonth(
            id: rowStudentId,
            name: row.studentName ?? report.studentName,
            year: rowYear,
            monthIndex: index,
          );
        }
      }
      if (outside) {
        removed = true;
        removedDue +=
            row.dueAmount ??
            ((row.normalizedStatus == 'cancelled') ? 0 : (row.amount ?? 0));
        continue;
      }
      kept.add(row);
    }
    if (!removed) return report;

    num? subtract(num? value) {
      if (value == null) return null;
      final next = value - removedDue;
      return next < 0 ? 0 : next;
    }

    return AdminFeeReport(
      className: report.className,
      studentName: report.studentName,
      year: report.year,
      totalAmount: subtract(report.totalAmount),
      paidAmount: report.paidAmount,
      dueAmount: subtract(report.dueAmount),
      rows: kept,
      raw: report.raw,
    );
  }

  Future<List<AdminMonthlyFee>> getAllMonthlyFees({
    String? classId,
    String? month,
    int? year,
  }) async {
    final items = <AdminMonthlyFee>[];
    final ids = <String>{};
    var page = 1;
    var hasMore = true;
    while (hasMore && page <= 50) {
      final result = await getMonthlyFees(
        classId: classId,
        month: month,
        year: year,
        page: page,
      );
      for (final item in result.items) {
        final key = item.id.isNotEmpty
            ? item.id
            : '${item.studentName}|${item.month}|${item.paymentYear}';
        if (ids.add(key)) items.add(item);
      }
      hasMore = result.hasMore && result.items.isNotEmpty;
      page++;
    }
    return items;
  }

  Future<List<AdminMonthlyFee>> _allMonthlyFees({String? classId, int? year}) {
    return getAllMonthlyFees(classId: classId, year: year);
  }

  Future<Map<String, num>> _classFeeAmounts() async {
    try {
      final amounts = await getMonthlyFeeAmounts();
      return {
        for (final item in amounts)
          if ((item.className ?? '').trim().isNotEmpty)
            item.className!.trim().toLowerCase(): item.amount,
        for (final item in amounts)
          if ((item.classId ?? '').trim().isNotEmpty)
            'id:${item.classId!.trim()}': item.amount,
      };
    } catch (_) {
      return const {};
    }
  }

  int _dueMonthCount(int year) {
    final now = DateTime.now();
    if (year < now.year) return 12;
    if (year == now.year) return now.month;
    return 0;
  }

  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  String? _monthName(String? value) {
    final text = (value ?? '').trim().toLowerCase();
    if (text.isEmpty) return null;
    for (final month in _months) {
      if (month.toLowerCase() == text) return month;
    }
    final number = int.tryParse(text);
    if (number != null && number >= 1 && number <= 12) {
      return _months[number - 1];
    }
    return null;
  }

  String _studentKey(String? name) => (name ?? '').trim().toLowerCase();

  num _amountForClass(
    Map<String, num> amounts,
    String? classId,
    String? className,
  ) {
    final byName = amounts[(className ?? '').trim().toLowerCase()];
    if (byName != null) return byName;
    final byId = amounts['id:${(classId ?? '').trim()}'];
    return byId ?? 0;
  }

  Future<AdminFeeReport> _buildClassReport({
    required String classId,
    required int year,
  }) async {
    final fees = await _allMonthlyFees(classId: classId, year: year);
    var students = const <AdminOption>[];
    try {
      students = await getStudentsByClass(classId);
    } catch (_) {}
    final amounts = await _classFeeAmounts();
    String? className;
    for (final fee in fees) {
      if ((fee.className ?? '').trim().isNotEmpty) {
        className = fee.className!.trim();
        break;
      }
    }
    if (className == null) {
      try {
        final options = await getMonthlyFeeCreateOptions();
        for (final option in options.classes) {
          if (option.id == classId) {
            className = option.label;
            break;
          }
        }
      } catch (_) {}
    }

    final names = <String, String>{};
    final classByStudent = <String, String>{};
    final idsByStudent = <String, String>{};
    final codesByStudent = <String, String>{};
    for (final student in students) {
      final key = _studentKey(student.label);
      if (key.isEmpty) continue;
      names.putIfAbsent(key, () => student.label.trim());
      final id = student.id.trim();
      if (id.isNotEmpty) idsByStudent[key] = id;
      final code = AdminJson.firstString(student.raw, const [
        'student_code',
        'studentCode',
        'student_id',
      ]);
      if ((code ?? '').trim().isNotEmpty) codesByStudent[key] = code!.trim();
      final studentClass = AdminJson.firstString(student.raw, const [
        'class_name',
        'class',
      ]);
      if ((studentClass ?? '').trim().isNotEmpty) {
        classByStudent[key] = studentClass!.trim();
      }
    }
    for (final fee in fees) {
      final key = _studentKey(fee.studentName);
      if (key.isEmpty) continue;
      names.putIfAbsent(key, () => fee.studentName!.trim());
      if ((fee.className ?? '').trim().isNotEmpty) {
        classByStudent.putIfAbsent(key, () => fee.className!.trim());
      }
    }

    var enrollment = const AdminFeeEnrollmentDates();
    try {
      enrollment = await getFeeEnrollmentDates();
    } catch (_) {}

    final dueMonths = _dueMonthCount(year);
    final monthlyAmount = _amountForClass(amounts, classId, className);
    final rows = <AdminFeeReportRow>[];
    num totalPaid = 0;
    num totalDue = 0;
    num totalAmount = 0;

    for (final entry in names.entries) {
      final studentFees = fees
          .where((fee) => _studentKey(fee.studentName) == entry.key)
          .toList(growable: false);
      final byMonth = <String, AdminMonthlyFee>{};
      for (final fee in studentFees) {
        final month = _monthName(fee.month);
        if (month != null) byMonth[month] = fee;
      }
      final studentId = idsByStudent[entry.key];
      final studentCode = codesByStudent[entry.key];
      final admission = enrollment.admissionFor(
        id: studentId,
        code: studentCode,
        name: entry.value,
      );
      final leftOn = enrollment.leftFor(
        id: studentId,
        code: studentCode,
        name: entry.value,
      );
      num paid = 0;
      num due = 0;
      num expected = 0;
      var paidCount = 0;
      var dueCount = 0;
      for (var index = 0; index < 12; index++) {
        final month = _months[index];
        final fee = byMonth[month];
        final beforeAdmission = fee?.isBeforeAdmission == true;
        if (fee != null && fee.isPaid) {
          paid += fee.payable;
          expected += fee.payable;
          paidCount++;
          continue;
        }
        if (fee != null && fee.isCancelled) continue;
        if (beforeAdmission) continue;
        if (_outsideEnrollment(
          admission: admission,
          leftOn: leftOn,
          year: year,
          monthIndex: index,
        )) {
          continue;
        }
        if (index < dueMonths || (fee != null && fee.isPending)) {
          final amount = fee != null && fee.amount > 0
              ? fee.payable
              : monthlyAmount;
          due += amount;
          expected += amount;
          dueCount++;
        }
      }
      totalPaid += paid;
      totalDue += due;
      totalAmount += expected;
      rows.add(
        AdminFeeReportRow(
          label: entry.value,
          studentName: entry.value,
          amount: expected,
          paidAmount: paid,
          dueAmount: due,
          status: dueCount == 0 && paidCount > 0
              ? 'paid'
              : dueCount > 0
              ? 'unpaid'
              : 'pending',
          raw: {
            'paid_months': paidCount,
            'due_months': dueCount,
            'class': classByStudent[entry.key] ?? className,
          },
        ),
      );
    }

    return AdminFeeReport(
      className: className,
      year: year,
      totalAmount: totalAmount,
      paidAmount: totalPaid,
      dueAmount: totalDue,
      rows: rows,
    );
  }

  Future<AdminFeeReport> _buildStudentReport({
    required String studentId,
    required int year,
  }) async {
    String? studentName;
    String? studentCode;
    String? classId;
    String? className;
    try {
      final options = await getMonthlyFeeCreateOptions();
      for (final option in options.classes) {
        List<AdminOption> students;
        try {
          students = await getStudentsByClass(option.id);
        } catch (_) {
          continue;
        }
        for (final student in students) {
          if (student.id != studentId) continue;
          studentName = student.label.trim();
          studentCode = AdminJson.firstString(student.raw, const [
            'student_code',
            'studentCode',
            'student_id',
          ]);
          classId = option.id;
          className = option.label.trim();
          break;
        }
        if (studentName != null) break;
      }
    } catch (_) {}

    final fees = await _allMonthlyFees(classId: classId, year: year);
    final matched = fees
        .where((fee) {
          final id = (fee.studentId ?? '').trim();
          if (id.isNotEmpty && id == studentId) return true;
          final name = _studentKey(studentName);
          return name.isNotEmpty && _studentKey(fee.studentName) == name;
        })
        .toList(growable: false);
    studentName ??= matched.isEmpty ? null : matched.first.studentName;
    className ??= matched.isEmpty ? null : matched.first.className;

    var enrollment = const AdminFeeEnrollmentDates();
    try {
      enrollment = await getStudentEnrollmentDates(
        studentId: studentId,
        code: studentCode,
        name: studentName,
      );
    } catch (_) {}
    final admission = enrollment.admissionFor(
      id: studentId,
      code: studentCode,
      name: studentName,
    );
    final leftOn = enrollment.leftFor(
      id: studentId,
      code: studentCode,
      name: studentName,
    );

    final amounts = await _classFeeAmounts();
    final monthlyAmount = _amountForClass(amounts, classId, className);
    final byMonth = <String, AdminMonthlyFee>{};
    for (final fee in matched) {
      final month = _monthName(fee.month);
      if (month != null) byMonth[month] = fee;
    }

    final dueMonths = _dueMonthCount(year);
    final rows = <AdminFeeReportRow>[];
    num totalPaid = 0;
    num totalDue = 0;
    num totalAmount = 0;
    for (var index = 0; index < 12; index++) {
      final month = _months[index];
      final fee = byMonth[month];
      if (fee?.isBeforeAdmission == true && fee?.isPaid != true) {
        continue;
      }
      if (fee?.isPaid != true &&
          _outsideEnrollment(
            admission: admission,
            leftOn: leftOn,
            year: year,
            monthIndex: index,
          )) {
        continue;
      }
      if (fee != null && fee.isCancelled) {
        rows.add(
          AdminFeeReportRow(
            label: month,
            studentName: studentName,
            month: month,
            amount: fee.payable,
            status: 'cancelled',
          ),
        );
        continue;
      }
      if (fee != null && fee.isPaid) {
        totalPaid += fee.payable;
        totalAmount += fee.payable;
        rows.add(
          AdminFeeReportRow(
            label: month,
            studentName: studentName,
            month: month,
            amount: fee.payable,
            paidAmount: fee.payable,
            dueAmount: 0,
            status: 'paid',
          ),
        );
        continue;
      }
      if (index >= dueMonths && fee == null) continue;
      final amount = fee != null && fee.amount > 0
          ? fee.payable
          : monthlyAmount;
      totalDue += amount;
      totalAmount += amount;
      rows.add(
        AdminFeeReportRow(
          label: month,
          studentName: studentName,
          month: month,
          amount: amount,
          paidAmount: 0,
          dueAmount: amount,
          status: fee != null ? 'pending' : 'unpaid',
        ),
      );
    }

    return AdminFeeReport(
      className: className,
      studentName: studentName,
      year: year,
      totalAmount: totalAmount,
      paidAmount: totalPaid,
      dueAmount: totalDue,
      rows: rows,
    );
  }

  Future<AdminFeeCollectionOptions> getFeeCollectionCreateOptions() async {
    final payload = await _api.get(
      ApiEndpoints.adminFeeCollectionCreateOptions,
    );
    return AdminFeeCollectionOptions.fromJson(payload);
  }

  Future<List<AdminOption>> getFeeCollectionStudents(String classId) async {
    final payload = await _api.get(
      ApiEndpoints.adminFeeCollectionStudents,
      queryParameters: {'class_id': classId},
    );
    return _extractOptions(payload, const [
      'students',
      'student_list',
      'items',
      'records',
      'results',
      'data',
    ]);
  }

  Future<AdminMutationResult> createFeeCollection({
    required String classId,
    required String studentId,
    required String date,
    required List<AdminFeeLine> fees,
  }) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminFeeCollections,
      data: {
        'class_id': _idValue(classId),
        'student_id': _idValue(studentId),
        'date': date,
        'fees': fees
            .map(
              (line) => {
                'fee_type_id': _idValue(line.feeTypeId),
                'amount': line.amount,
              },
            )
            .toList(growable: false),
      },
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminFinancePage> getFinances({int page = 1}) async {
    final payload = await _api.get(
      ApiEndpoints.adminFinances,
      queryParameters: {'page': page},
    );
    return AdminFinancePage.fromPayload(payload, page: page);
  }

  Future<AdminOtherFeeReceipt> getFinance(String id) async {
    final payload = await _api.get(ApiEndpoints.adminFinance(id));
    return AdminOtherFeeReceipt.fromJson(_expectMap(payload));
  }

  Future<AdminFeeCollectionOptions> getFinanceEditOptions(String id) async {
    final payload = await _api.get(ApiEndpoints.adminFinanceEditOptions(id));
    return AdminFeeCollectionOptions.fromJson(payload);
  }

  Future<AdminMutationResult> updateFinance(
    String id, {
    required String studentId,
    required String date,
    required List<AdminFeeLine> fees,
  }) async {
    final payload = await _api.putJson(
      ApiEndpoints.adminFinance(id),
      data: {
        'student_id': _idValue(studentId),
        'date': date,
        'fees': fees
            .map(
              (line) => {
                'fee_type_id': _idValue(line.feeTypeId),
                'amount': line.amount,
              },
            )
            .toList(growable: false),
      },
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<List<AdminFeeType>> getFeeTypes() async {
    final items = <AdminFeeType>[];
    final ids = <String>{};
    var page = 1;
    var hasMore = true;
    while (hasMore && page <= 50) {
      final payload = await _api.get(
        ApiEndpoints.adminFeeTypes,
        queryParameters: {'page': page},
      );
      final current = AdminFeeType.listFromPayload(payload);
      var added = false;
      for (final item in current) {
        final key = item.id.isNotEmpty ? item.id : item.name;
        if (ids.add(key)) {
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

  Future<AdminFeeTypeFormOptions> getFeeTypeCreateOptions() async {
    final payload = await _api.get(ApiEndpoints.adminFeeTypeCreateOptions);
    return AdminFeeTypeFormOptions.fromJson(payload);
  }

  Future<AdminFeeTypeFormOptions> getFeeTypeEditOptions(String id) async {
    final payload = await _api.get(ApiEndpoints.adminFeeTypeEditOptions(id));
    return AdminFeeTypeFormOptions.fromJson(payload);
  }

  Future<AdminMutationResult> createFeeType({
    required String name,
    String? description,
    bool isActive = true,
  }) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminFeeTypes,
      data: {
        'name': name,
        if (description != null && description.trim().isNotEmpty)
          'description': description.trim(),
        'is_active': isActive,
      },
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminMutationResult> updateFeeType(
    String id, {
    required String name,
    String? description,
    bool isActive = true,
  }) async {
    final payload = await _api.putJson(
      ApiEndpoints.adminFeeType(id),
      data: {
        'name': name,
        'description': description?.trim() ?? '',
        'is_active': isActive,
      },
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<List<AdminMonthlyFeeAmount>> getMonthlyFeeAmounts() async {
    final items = <AdminMonthlyFeeAmount>[];
    final ids = <String>{};
    var page = 1;
    var hasMore = true;
    while (hasMore && page <= 50) {
      final payload = await _api.get(
        ApiEndpoints.adminMonthlyFeeAmounts,
        queryParameters: {'page': page},
      );
      final current = AdminMonthlyFeeAmount.listFromPayload(payload);
      var added = false;
      for (final item in current) {
        final key = item.id.isNotEmpty
            ? item.id
            : '${item.classId}|${item.className}';
        if (ids.add(key)) {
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

  /// Class options returned beside the class monthly fee list.
  Future<List<AdminOption>> getMonthlyFeeAmountClasses() async {
    final payload = await _api.get(ApiEndpoints.adminMonthlyFeeAmounts);
    if (payload is! Map) return const [];
    final root = AdminJson.map(payload);
    final data = root['data'] is Map ? AdminJson.map(root['data']) : root;
    return AdminOption.listFrom(data['classes'] ?? root['classes']);
  }

  Future<AdminMonthlyFeeAmountOptions>
  getMonthlyFeeAmountCreateOptions() async {
    final payload = await _api.get(
      ApiEndpoints.adminMonthlyFeeAmountCreateOptions,
    );
    return AdminMonthlyFeeAmountOptions.fromJson(payload);
  }

  Future<AdminMonthlyFeeAmountOptions> getMonthlyFeeAmountEditOptions(
    String id,
  ) async {
    final payload = await _api.get(
      ApiEndpoints.adminMonthlyFeeAmountEditOptions(id),
    );
    return AdminMonthlyFeeAmountOptions.fromJson(payload);
  }

  Future<AdminMutationResult> createMonthlyFeeAmount({
    required String classId,
    required num amount,
    String status = 'active',
  }) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminMonthlyFeeAmounts,
      data: {'class_id': classId, 'amount': amount, 'status': status},
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminMutationResult> updateMonthlyFeeAmount(
    String id, {
    required String classId,
    required num amount,
    String status = 'active',
  }) async {
    final payload = await _api.putJson(
      ApiEndpoints.adminMonthlyFeeAmount(id),
      data: {'class_id': classId, 'amount': amount, 'status': status},
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<List<AdminOption>> getNotificationClasses() async {
    final payload = await _api.get(ApiEndpoints.adminNotificationOptions);
    return _extractOptions(payload, const [
      'classes',
      'class_list',
      'class_batches',
      'batches',
      'data',
    ]);
  }

  Future<AdminMutationResult> sendFeeReminder({
    required String title,
    required String message,
    required String audience,
    required String deliveryChannel,
    String? classId,
    List<String>? userIds,
  }) async {
    final data = <String, dynamic>{
      'title': title,
      'message': message,
      'type': audience,
      'delivery_channel': deliveryChannel,
    };
    if (audience == 'class' && classId != null && classId.isNotEmpty) {
      data['class_id'] = _idValue(classId);
    }
    if (audience == 'individual' && userIds != null && userIds.isNotEmpty) {
      data['user_ids'] = userIds.map(_idValue).toList(growable: false);
    }
    final payload = await _api.postJson(
      ApiEndpoints.adminNotificationsSend,
      data: data,
    );
    return AdminMutationResult.fromJson(payload);
  }

  static Map<String, dynamic> _expectMap(dynamic payload) {
    if (payload is Map) return AdminJson.map(payload);
    throw AdminApiHelper.invalidResponse();
  }

  static List<AdminOption> _extractOptions(dynamic payload, List<String> keys) {
    if (payload is List) return AdminOption.listFrom(payload);
    if (payload is Map) {
      final root = AdminJson.map(payload);
      for (final key in keys) {
        final value = root[key];
        if (value is List) return AdminOption.listFrom(value);
        if (value is Map) {
          final nested = AdminJson.map(value);
          for (final nestedKey in keys) {
            final nestedValue = nested[nestedKey];
            if (nestedValue is List) return AdminOption.listFrom(nestedValue);
          }
        }
      }
    }
    return const [];
  }

  static Object _idValue(String? id) => int.tryParse(id ?? '') ?? id ?? '';
}
