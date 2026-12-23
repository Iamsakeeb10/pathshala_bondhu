import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../models/admin_dashboard.dart';

class AdminDashboardClassService {
  final Dio _dio;

  AdminDashboardClassService({Dio? dio}) : _dio = dio ?? DioClient().dio;

  Future<List<AdminClassSummary>> getClassSummaries() async {
    final summaries = <AdminClassSummary>[];
    final seen = <String>{};
    var page = 1;
    var hasMore = true;

    while (hasMore && page <= 10) {
      final stopwatch = Stopwatch()..start();
      final response = await _dio.get(
        ApiEndpoints.adminClasses,
        queryParameters: {if (page > 1) 'page': page},
      );
      if (kDebugMode) {
        debugPrint(
          '[AdminDashboard] GET ${ApiEndpoints.adminClasses} page=$page -> '
          '${response.statusCode} in ${stopwatch.elapsedMilliseconds}ms',
        );
      }
      final data = _unwrap(response.data);
      final map = _mapValue(data);
      final containerRaw = map['classes'] ?? map['data'] ?? map;
      final container = containerRaw is Map
          ? _mapValue(containerRaw)
          : const <String, dynamic>{};
      final listRaw = containerRaw is List
          ? containerRaw
          : container['data'] ??
                container['classes'] ??
                container['items'] ??
                const <dynamic>[];
      final rows = _asList(listRaw)
          .whereType<Map>()
          .map((item) => AdminClassSummary.fromJson(_mapValue(item)))
          .where((item) => item.id.isNotEmpty || item.name.isNotEmpty)
          .toList(growable: false);

      for (final row in rows) {
        final key = row.id.isNotEmpty ? row.id : row.name;
        if (seen.add(key)) summaries.add(row);
      }

      final current =
          _asInt(container['current_page'] ?? map['current_page']) ?? page;
      final last = _asInt(container['last_page'] ?? map['last_page']);
      final next = container['next_page_url'] ?? map['next_page_url'];
      hasMore =
          rows.isNotEmpty &&
          ((last != null && current < last) ||
              (last == null && next != null && next.toString().isNotEmpty));
      page++;
    }

    return summaries;
  }

  static dynamic _unwrap(dynamic raw) {
    if (raw is! Map) return raw;
    final map = _mapValue(raw);
    final data = map['data'];
    if (data != null) return data;
    return map;
  }

  static List<dynamic> _asList(dynamic value) {
    if (value is List) return value;
    if (value is Map) {
      final map = _mapValue(value);
      for (final key in const ['data', 'items', 'records']) {
        final list = map[key];
        if (list is List) return list;
      }
    }
    return const [];
  }

  static num? _asNum(dynamic value) {
    if (value is num) return value;
    if (value is String) return num.tryParse(value.trim());
    return null;
  }

  static int? _asInt(dynamic value) => _asNum(value)?.toInt();

  static Map<String, dynamic> _mapValue(dynamic value) {
    if (value is! Map) return <String, dynamic>{};
    return value.map((key, item) => MapEntry(key.toString(), item));
  }
}
