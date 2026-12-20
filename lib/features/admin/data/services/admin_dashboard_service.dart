import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../models/admin_dashboard.dart';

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

  Future<AdminDashboard> getDashboard() async {
    final data = await _getWithRetry(
      ApiEndpoints.adminDashboard,
      parse: (payload) {
        if (payload is! Map) throw _invalidResponse();
        return AdminDashboard.fromJson(_mapValue(payload));
      },
    );
    return data;
  }

  Future<int?> getStudentAttendanceCount() async {
    final today = _dateOnly(_now());
    final data = await _getWithRetry<dynamic>(
      ApiEndpoints.adminStudentAttendance,
      queryParameters: {'date': today},
      parse: (payload) => payload,
    );
    return _extractCount(data, presentOnly: true);
  }

  Future<int?> getTeacherAttendanceCount() async {
    final today = _dateOnly(_now());
    final data = await _getWithRetry<dynamic>(
      ApiEndpoints.adminTeacherAttendance,
      queryParameters: {'date': today},
      parse: (payload) => payload,
    );
    return _extractCount(data, presentOnly: true);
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
    final data = await _getWithRetry<dynamic>(
      ApiEndpoints.adminUnpaidMonthlyFees,
      parse: (payload) => payload,
    );
    if (data is List) {
      return AdminDuesSummary(count: data.length, amount: _sumAmounts(data));
    }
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
      try {
        final response = await _dio.get(path, queryParameters: queryParameters);
        return parse(_unwrapEnvelope(response.data));
      } on DioException catch (error) {
        final apiError = ApiException.fromDioException(error);
        if (!_shouldRetry(apiError) || attempt >= _retryDelays.length) {
          throw apiError;
        }

        final delay = _retryDelays[attempt];
        attempt++;
        await _sleep(delay);
      } on ApiException {
        rethrow;
      } catch (_) {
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
