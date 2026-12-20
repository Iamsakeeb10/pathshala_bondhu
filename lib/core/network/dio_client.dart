// ============================================================================
// 7. lib/core/network/dio_client.dart
// ============================================================================
import 'package:dio/dio.dart';

import 'api_endpoints.dart';
import 'api_interceptor.dart';
import 'connectivity_interceptor.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();
  late Dio dio;

  factory DioClient() => _instance;

  DioClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    // Add interceptors - ORDER MATTERS!
    // 1. Check connectivity FIRST before making any request
    dio.interceptors.add(ConnectivityInterceptor());

    // 2. Add auth token and handle auth errors
    dio.interceptors.add(ApiInterceptor());
  }

  /// GET request
  Future<Response> get(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await dio.get(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  /// POST request
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await dio.post(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  /// PUT request
  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await dio.put(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  /// DELETE request
  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await dio.delete(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  /// PATCH request
  Future<Response> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await dio.patch(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  static FormData buildMultipartFormData({
    required Map<String, dynamic> fields,
    Map<String, Object> files = const {},
    String? methodOverride,
  }) {
    final entries = <String, dynamic>{};

    fields.forEach((key, value) {
      if (value == null) return;
      if (value is Iterable && value is! String) {
        entries[key] = value
            .where((item) => item != null)
            .map((item) => item.toString())
            .toList(growable: false);
      } else {
        entries[key] = value.toString();
      }
    });

    if (methodOverride != null && methodOverride.isNotEmpty) {
      entries['_method'] = methodOverride.toUpperCase();
    }

    files.forEach((key, value) {
      if (value is MultipartFile) {
        entries[key] = value;
      } else if (value is Iterable) {
        final multipartFiles = value.whereType<MultipartFile>().toList();
        if (multipartFiles.isNotEmpty) entries[key] = multipartFiles;
      }
    });

    return FormData.fromMap(entries);
  }

  Future<Response> postMultipart(
    String path, {
    required Map<String, dynamic> fields,
    Map<String, Object> files = const {},
    String? methodOverride,
    CancelToken? cancelToken,
  }) async {
    final data = buildMultipartFormData(
      fields: fields,
      files: files,
      methodOverride: methodOverride,
    );
    return await dio.post(
      path,
      data: data,
      cancelToken: cancelToken,
      options: Options(contentType: Headers.multipartFormDataContentType),
    );
  }
}
