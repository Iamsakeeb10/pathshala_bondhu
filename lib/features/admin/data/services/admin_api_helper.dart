import 'package:dio/dio.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';

typedef AdminApiSleep = Future<void> Function(Duration duration);

class AdminApiHelper {
  static const List<Duration> _defaultRetryDelays = [
    Duration(milliseconds: 400),
    Duration(milliseconds: 900),
  ];

  final Dio dio;
  final List<Duration> retryDelays;
  final AdminApiSleep sleep;

  AdminApiHelper({
    Dio? dio,
    List<Duration> retryDelays = _defaultRetryDelays,
    AdminApiSleep? sleep,
  }) : dio = dio ?? DioClient().dio,
       retryDelays = List.unmodifiable(retryDelays),
       sleep = sleep ?? _defaultSleep;

  static Future<void> _defaultSleep(Duration duration) =>
      Future<void>.delayed(duration);

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool retry = true,
  }) async {
    var attempt = 0;
    while (true) {
      try {
        final response = await dio.get(path, queryParameters: queryParameters);
        return unwrapEnvelope(response.data);
      } on DioException catch (error) {
        final apiError = ApiException.fromDioException(error);
        if (!retry ||
            !_shouldRetry(apiError) ||
            attempt >= retryDelays.length) {
          throw apiError;
        }
        final delay = retryDelays[attempt];
        attempt++;
        await sleep(delay);
      } on ApiException {
        rethrow;
      } catch (_) {
        throw unexpectedError();
      }
    }
  }

  Future<dynamic> postJson(String path, {dynamic data}) async {
    try {
      final response = await dio.post(path, data: data);
      return unwrapEnvelope(response.data);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw unexpectedError();
    }
  }

  Future<dynamic> putJson(String path, {dynamic data}) async {
    try {
      final response = await dio.put(path, data: data);
      return unwrapEnvelope(response.data);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw unexpectedError();
    }
  }

  Future<dynamic> delete(String path, {dynamic data}) async {
    try {
      final response = await dio.delete(path, data: data);
      if (response.data == null) return null;
      return unwrapEnvelope(response.data);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw unexpectedError();
    }
  }

  Future<dynamic> postForm(
    String path, {
    Map<String, dynamic> fields = const {},
    List<Map<String, dynamic>>? feeItems,
    Map<String, MultipartFile> files = const {},
    String? methodOverride,
    bool keepEmpty = false,
  }) async {
    try {
      final response = await dio.post(
        path,
        data: buildFormData(
          fields: fields,
          feeItems: feeItems,
          files: files,
          methodOverride: methodOverride,
          keepEmpty: keepEmpty,
        ),
      );
      return unwrapEnvelope(response.data);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw unexpectedError();
    }
  }

  Future<dynamic> putForm(
    String path, {
    Map<String, dynamic> fields = const {},
    List<Map<String, dynamic>>? feeItems,
    Map<String, MultipartFile> files = const {},
  }) async {
    try {
      final response = await dio.put(
        path,
        data: buildFormData(fields: fields, feeItems: feeItems, files: files),
      );
      return unwrapEnvelope(response.data);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw unexpectedError();
    }
  }

  static FormData buildFormData({
    Map<String, dynamic> fields = const {},
    List<Map<String, dynamic>>? feeItems,
    Map<String, MultipartFile> files = const {},
    String? methodOverride,
    bool keepEmpty = false,
  }) {
    final entries = <String, dynamic>{};
    fields.forEach((key, value) {
      if (value == null) return;
      if (value is String && value.trim().isEmpty && !keepEmpty) return;
      if (value is Iterable && value is! String) {
        final list = value
            .where((item) => item != null)
            .map((item) => item.toString())
            .toList(growable: false);
        if (list.isEmpty) return;
        entries[key] = list;
      } else {
        entries[key] = value;
      }
    });

    if (feeItems != null) {
      for (var index = 0; index < feeItems.length; index++) {
        feeItems[index].forEach((key, value) {
          if (value == null) return;
          if (value is String && value.trim().isEmpty) return;
          entries['fee_items[$index][$key]'] = value;
        });
      }
    }

    files.forEach((key, file) {
      entries[key] = file;
    });
    if (methodOverride != null && methodOverride.isNotEmpty) {
      entries['_method'] = methodOverride.toUpperCase();
    }
    return FormData.fromMap(entries);
  }

  static dynamic unwrapEnvelope(dynamic raw) {
    if (raw is List) return raw;
    if (raw is! Map) throw invalidResponse();

    final map = raw.map((key, value) => MapEntry(key.toString(), value));
    if (map['success'] == false) {
      throw ApiException.fromResponse(null, map);
    }
    if (map.containsKey('data')) {
      final data = map['data'];
      if (data == null) return map;
      if (data is Map) {
        final nested = data.map(
          (key, value) => MapEntry(key.toString(), value),
        );
        if (nested['success'] == false) {
          throw ApiException.fromResponse(null, nested);
        }
        return nested;
      }
      if (data is List && _hasPagination(map)) {
        return map;
      }
      return data;
    }
    if (map['success'] == true) {
      return map;
    }
    return map;
  }

  static bool _hasPagination(Map<String, dynamic> map) {
    return map.containsKey('meta') ||
        map.containsKey('links') ||
        map.containsKey('pagination') ||
        map.containsKey('current_page') ||
        map.containsKey('last_page') ||
        map.containsKey('total');
  }

  static bool _shouldRetry(ApiException error) {
    return error.isNetwork || error.isTimeout || error.isServerError;
  }

  static ApiException invalidResponse() {
    return const ApiException(
      kind: ApiErrorKind.unknown,
      message: 'The server returned an unexpected response. Please try again.',
    );
  }

  static ApiException unexpectedError() {
    return const ApiException(
      kind: ApiErrorKind.unknown,
      message: 'Something went wrong. Please try again.',
    );
  }
}
