import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../models/admin_dashboard.dart';
import '../../models/admin_json.dart';

typedef AdminDashboardSleep = Future<void> Function(Duration duration);

class AdminDashboardService {
  static const List<Duration> _defaultRetryDelays = [
    Duration(milliseconds: 400),
    Duration(milliseconds: 900),
  ];

  final Dio _dio;
  final List<Duration> _retryDelays;
  final AdminDashboardSleep _sleep;
  final DateTime Function() _now;

  AdminDashboardService({
    Dio? dio,
    List<Duration> retryDelays = _defaultRetryDelays,
    AdminDashboardSleep? sleep,
    DateTime Function()? now,
  }) : _dio = dio ?? DioClient().dio,
       _retryDelays = List.unmodifiable(retryDelays),
       _sleep = sleep ?? _defaultSleep,
       _now = now ?? DateTime.now;

  static Future<void> _defaultSleep(Duration duration) =>
      Future<void>.delayed(duration);

  static void _log(String message) {
    if (kDebugMode) debugPrint('[AdminDashboard] $message');
  }

  Future<AdminDashboard> getDashboard({bool refresh = false}) async {
    final data = await _getWithRetry(
      ApiEndpoints.adminDashboard,
      queryParameters: refresh ? const {'refresh': 1} : null,
      parse: (payload) {
        if (payload is! Map) throw _invalidResponse();
        final map = _mapValue(payload);
        if (kDebugMode) {
          final stats = map['stats'] is Map ? _mapValue(map['stats']) : map;
          final feeSummary = map['feeSummary'] is Map
              ? _mapValue(map['feeSummary'])
              : map['fee_summary'] is Map
              ? _mapValue(map['fee_summary'])
              : const <String, dynamic>{};
          final months = feeSummary['months'];
          Map<String, dynamic>? current;
          if (months is List) {
            for (final item in months.whereType<Map>()) {
              final row = _mapValue(item);
              final monthName = (row['month'] ?? row['month_name'] ?? '')
                  .toString()
                  .toLowerCase();
              final monthNumber = row['month_number'] ?? row['monthNumber'];
              if (row['is_current'] == true ||
                  row['isCurrent'] == true ||
                  monthName == 'december' ||
                  monthNumber == 12 ||
                  monthNumber == '12') {
                current = row;
                if (row['is_current'] == true || row['isCurrent'] == true) {
                  break;
                }
              }
            }
          }
          _log(
            'money refresh=$refresh keys=${map.keys.join(',')} '
            'statsKeys=${stats.keys.join(',')} '
            'income=${stats['total_income']} expense=${stats['total_expenses']} '
            'feeSummaryKeys=${feeSummary.keys.join(',')} '
            'feeTotalCollected=${feeSummary['total_collected'] ?? feeSummary['totalCollected']} '
            'feeTotalDue=${feeSummary['total_due'] ?? feeSummary['totalDue']} '
            'feeMonthly=${feeSummary['monthly_fee_collected'] ?? feeSummary['monthlyFeeCollected']} '
            'feeAdmission=${feeSummary['admission_fees'] ?? feeSummary['admissionFees']} '
            'feeOther=${feeSummary['other_fees'] ?? feeSummary['otherFees']} '
            'monthKeys=${current?.keys.join(',') ?? ''} '
            'monthCollected=${current?['total_collected'] ?? current?['collected']} '
            'monthDue=${current?['due']}',
          );
        }
        return AdminDashboard.fromJson(map);
      },
    );
    return data;
  }

  Future<int?> getStudentAttendanceCount() =>
      _getAttendanceCount(ApiEndpoints.adminStudentAttendance);

  Future<int?> getTeacherAttendanceCount() =>
      _getAttendanceCount(ApiEndpoints.adminTeacherAttendance);

  Future<int?> _getAttendanceCount(String path) async {
    final today = _dateOnly(_now());
    var total = 0;
    var foundAny = false;
    var page = 1;
    var hasMore = true;
    while (hasMore && page <= 50) {
      final data = await _getWithRetry<dynamic>(
        path,
        queryParameters: {'date': today, if (page > 1) 'page': page},
        parse: (payload) => payload,
      );
      page++;
      if (data is! Map) {
        final counted = _extractCount(data, presentOnly: true);
        if (counted != null) return counted;
        return null;
      }
      final map = _mapValue(data);
      final summary = map['summary'];
      if (summary is Map) {
        final summaryMap = _mapValue(summary);
        final present = _asInt(
          summaryMap['present'] ??
              summaryMap['present_count'] ??
              summaryMap['attended'],
        );
        if (present != null) return present;
      }
      final direct = _asInt(
        map['present'] ??
            map['present_count'] ??
            map['attended_count'] ??
            map['marked_count'],
      );
      if (direct != null && !map.containsKey('data')) return direct;
      final rows = _rowsFromAttendanceMap(map);
      if (rows.isNotEmpty) {
        foundAny = true;
        final hasStatus = rows.any(
          (row) =>
              row.containsKey('status') ||
              (row['attendance'] is Map &&
                  (row['attendance'] as Map).containsKey('status')),
        );
        if (!hasStatus) {
          total += rows.length;
        } else {
          for (final row in rows) {
            final attendance = row['attendance'] is Map
                ? _mapValue(row['attendance'])
                : const <String, dynamic>{};
            final status = (attendance['status'] ?? row['status'] ?? '')
                .toString()
                .toLowerCase()
                .trim();
            if (status == 'present' || status == 'late') total++;
          }
        }
      }
      final meta = map['meta'] is Map
          ? _mapValue(map['meta'])
          : map['pagination'] is Map
          ? _mapValue(map['pagination'])
          : AdminJson.nestedPagination(map) ?? const <String, dynamic>{};
      final current =
          _asInt(meta['current_page'] ?? map['current_page']) ?? page - 1;
      final last = _asInt(meta['last_page'] ?? map['last_page']);
      final next = meta['next_page_url'] ?? map['next_page_url'];
      hasMore =
          (last != null && current < last) ||
          (last == null && next != null && next.toString().isNotEmpty);
    }
    if (foundAny) return total;
    return null;
  }

  static List<Map<String, dynamic>> _rowsFromAttendanceMap(
    Map<String, dynamic> map,
  ) {
    dynamic collection = map['data'] ?? map['attendances'] ?? map['items'];
    if (collection is Map) {
      collection =
          collection['data'] ??
          collection['attendances'] ??
          collection['items'];
    }
    if (collection is! List) return const [];
    return collection
        .whereType<Map>()
        .map((item) => _mapValue(item))
        .toList(growable: false);
  }

  Future<int?> getPendingLeavesCount() async {
    final data = await _getWithRetry<dynamic>(
      ApiEndpoints.adminLeaves,
      queryParameters: {'status': 'pending'},
      parse: (payload) => payload,
    );
    return _extractCount(data);
  }

  Future<AdminDuesSummary> getUnpaidFeesSummary() async {
    final items = <dynamic>[];
    final seen = <String>{};
    var page = 1;
    var hasMore = true;
    int? reportedTotal;
    dynamic lastData;
    while (hasMore && page <= 50) {
      final data = await _getWithRetry<dynamic>(
        ApiEndpoints.adminUnpaidMonthlyFees,
        queryParameters: {if (page > 1) 'page': page},
        parse: (payload) => payload,
      );
      lastData = data;
      if (data is List) {
        for (final item in data) {
          if (item is Map) {
            final id = AdminJsonKey.stringId(item);
            if (id.isEmpty || seen.add(id)) items.add(item);
          } else {
            items.add(item);
          }
        }
        hasMore = false;
        page++;
        break;
      }
      if (data is! Map) break;
      final map = _mapValue(data);
      final rows = _rowsFromAttendanceMap({
        ...map,
        'data':
            map['monthly_fees'] ??
            map['unpaid_fees'] ??
            map['students'] ??
            map['data'],
      });
      for (final row in rows) {
        final id = AdminJsonKey.stringId(row);
        if (id.isEmpty || seen.add(id)) items.add(row);
      }
      final paginationSource = map['students'] is Map
          ? _mapValue(map['students'])
          : map['monthly_fees'] is Map
          ? _mapValue(map['monthly_fees'])
          : map;
      final meta = paginationSource['meta'] is Map
          ? _mapValue(paginationSource['meta'])
          : paginationSource['pagination'] is Map
          ? _mapValue(paginationSource['pagination'])
          : const <String, dynamic>{};
      final total = _asInt(
        meta['total'] ?? paginationSource['total'] ?? map['total'],
      );
      if (total != null && total > 0) reportedTotal = total;
      final current =
          _asInt(
            meta['current_page'] ??
                paginationSource['current_page'] ??
                map['current_page'],
          ) ??
          page;
      final last = _asInt(
        meta['last_page'] ?? paginationSource['last_page'] ?? map['last_page'],
      );
      final next =
          meta['next_page_url'] ??
          paginationSource['next_page_url'] ??
          map['next_page_url'];
      hasMore =
          rows.isNotEmpty &&
          ((last != null && current < last) ||
              (last == null && next != null && next.toString().isNotEmpty));
      page++;
    }
    if (items.isNotEmpty) {
      final amount = _sumAmounts(items);
      final count = reportedTotal != null && reportedTotal > items.length
          ? reportedTotal
          : items.length;
      return AdminDuesSummary(count: count, amount: amount);
    }
    final data = lastData;
    if (data is! Map) return const AdminDuesSummary();
    final map = _mapValue(data);
    final count =
        _extractCount(map) ??
        _extractCount(map['summary']) ??
        _extractCount(map['meta']);
    final summary = map['summary'];
    final amount =
        _extractAmount(map) ??
        (summary is Map ? _extractAmount(_mapValue(summary)) : null);
    return AdminDuesSummary(count: count, amount: amount);
  }

  Future<T> _getWithRetry<T>(
    String path, {
    required T Function(dynamic payload) parse,
    Map<String, dynamic>? queryParameters,
  }) async {
    var attempt = 0;

    while (true) {
      final stopwatch = Stopwatch()..start();
      final label =
          '$path${queryParameters == null ? '' : ' $queryParameters'} '
          '(attempt ${attempt + 1})';
      try {
        final response = await _dio.get(path, queryParameters: queryParameters);
        final networkMs = stopwatch.elapsedMilliseconds;
        final result = parse(_unwrapEnvelope(response.data));
        _log(
          'GET $label -> ${response.statusCode} '
          'network=${networkMs}ms parse=${stopwatch.elapsedMilliseconds - networkMs}ms',
        );
        return result;
      } on DioException catch (error) {
        final apiError = ApiException.fromDioException(error);
        final retry = _shouldRetry(apiError) && attempt < _retryDelays.length;
        _log(
          'GET $label failed in ${stopwatch.elapsedMilliseconds}ms: '
          '${error.type.name}/${apiError.kind.name} '
          '${error.response?.statusCode ?? ''} ${apiError.message} '
          '${retry ? '(will retry)' : '(giving up)'}',
        );
        if (!retry) {
          throw apiError;
        }

        final delay = _retryDelays[attempt];
        attempt++;
        await _sleep(delay);
      } on ApiException catch (error) {
        _log(
          'GET $label failed in ${stopwatch.elapsedMilliseconds}ms: '
          '${error.kind.name} ${error.message}',
        );
        rethrow;
      } catch (error) {
        _log(
          'GET $label parse error in ${stopwatch.elapsedMilliseconds}ms: $error',
        );
        throw _unexpectedError();
      }
    }
  }

  static dynamic _unwrapEnvelope(dynamic raw) {
    if (raw is List) return raw;
    if (raw is! Map) throw _invalidResponse();

    final map = _mapValue(raw);
    if (map['success'] == false) {
      throw ApiException.fromResponse(null, map);
    }

    if (map.containsKey('data')) {
      final data = map['data'];
      if (data is Map && data['success'] == false) {
        throw ApiException.fromResponse(null, _mapValue(data));
      }
      if (data is List &&
          (map.containsKey('meta') ||
              map.containsKey('links') ||
              map.containsKey('pagination') ||
              map.containsKey('current_page') ||
              map.containsKey('last_page') ||
              map.containsKey('total'))) {
        return map;
      }
      return data;
    }

    if (map['success'] == true) {
      throw _invalidResponse();
    }

    return map;
  }

  static int? _extractCount(dynamic value, {bool presentOnly = false}) {
    if (value is List) {
      if (!presentOnly) return value.length;
      final hasStatus = value.any(
        (item) => item is Map && item.containsKey('status'),
      );
      if (!hasStatus) return value.length;
      return value.where((item) {
        if (item is! Map) return false;
        final status = item['status']?.toString().trim().toLowerCase();
        return status == 'present' || status == 'late';
      }).length;
    }
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim());
    if (value is! Map) return null;
    final map = _mapValue(value);

    for (final key in const ['meta', 'pagination', 'summary']) {
      final nested = map[key];
      if (nested is Map) {
        final nestedMap = _mapValue(nested);
        for (final countKey in const [
          'total',
          'count',
          'total_count',
          'pending',
          'pending_count',
          'records_total',
        ]) {
          final count = _asInt(nestedMap[countKey]);
          if (count != null) return count;
        }
      }
    }

    for (final key in const [
      'total',
      'count',
      'total_count',
      'pending',
      'pending_count',
      'records_total',
    ]) {
      final count = _asInt(map[key]);
      if (count != null) return count;
    }

    for (final key in const [
      'data',
      'items',
      'records',
      'results',
      'attendances',
      'leaves',
      'monthly_fees',
      'unpaid_fees',
      'students',
    ]) {
      final collection = map[key];
      if (collection is List) {
        return _extractCount(collection, presentOnly: presentOnly);
      }
      if (collection is Map) {
        final nested = _extractCount(collection, presentOnly: presentOnly);
        if (nested != null) return nested;
      }
    }

    for (final key in const ['meta', 'summary']) {
      final nested = map[key];
      if (nested is Map) {
        final count = _extractCount(nested);
        if (count != null) return count;
      }
    }
    return null;
  }

  static num? _extractAmount(Map<String, dynamic> map) {
    for (final key in const [
      'total_amount',
      'total_due',
      'due_amount',
      'unpaid_amount',
      'amount',
      'total',
    ]) {
      final value = _asNum(map[key]);
      if (value != null) return value;
    }
    return null;
  }

  static num? _sumAmounts(List<dynamic> items) {
    num total = 0;
    var found = false;
    for (final item in items) {
      if (item is! Map) continue;
      final map = _mapValue(item);
      final value =
          _asNum(map['amount']) ??
          _asNum(map['due_amount']) ??
          _asNum(map['monthly_fee_amount']) ??
          _asNum(map['fee_amount']) ??
          _asNum(map['fee']);
      if (value != null) {
        total += value;
        found = true;
      }
    }
    return found ? total : null;
  }

  static num? _asNum(dynamic value) {
    if (value is num) return value;
    if (value is String) {
      final cleaned = value.replaceAll(RegExp(r'[^0-9.\-]'), '');
      if (cleaned.isEmpty || cleaned == '-' || cleaned == '.') return null;
      return num.tryParse(cleaned);
    }
    return null;
  }

  static int? _asInt(dynamic value) {
    final number = _asNum(value);
    return number?.toInt();
  }

  static String _dateOnly(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }

  static bool _shouldRetry(ApiException error) {
    return error.isNetwork || error.isTimeout || error.isServerError;
  }

  static Map<String, dynamic> _mapValue(dynamic value) {
    if (value is! Map) return <String, dynamic>{};
    return value.map((key, item) => MapEntry(key.toString(), item));
  }

  static ApiException _invalidResponse() {
    return const ApiException(
      kind: ApiErrorKind.unknown,
      message: 'The server returned an unexpected response. Please try again.',
    );
  }

  static ApiException _unexpectedError() {
    return const ApiException(
      kind: ApiErrorKind.unknown,
      message: 'Something went wrong. Please try again.',
    );
  }
}

class AdminJsonKey {
  const AdminJsonKey._();

  static String stringId(Map<dynamic, dynamic> row) {
    for (final key in const ['id', 'monthly_fee_id', 'fee_id']) {
      final value = row[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    final student = row['student_id'] ?? row['student'];
    final month = row['month'] ?? row['payment_month'];
    final year = row['payment_year'] ?? row['year'];
    if (student != null && month != null && year != null) {
      return '$student|$month|$year';
    }
    return '';
  }
}
