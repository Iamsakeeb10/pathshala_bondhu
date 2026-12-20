import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../models/admin_admission.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_json.dart';
import '../../models/admin_parent.dart';
import '../../models/admin_student.dart';
import 'admin_api_helper.dart';

class AdminStudentsService {
  final AdminApiHelper _api;

  AdminStudentsService({
    Dio? dio,
    List<Duration> retryDelays = const [
      Duration(milliseconds: 400),
      Duration(milliseconds: 900),
    ],
    AdminApiSleep? sleep,
  }) : _api = AdminApiHelper(dio: dio, retryDelays: retryDelays, sleep: sleep);

  Future<AdminStudentPage> getStudents({
    String? search,
    String? classId,
    String status = 'current',
    int page = 1,
  }) async {
    final query = <String, dynamic>{'page': page};
    final trimmedSearch = search?.trim() ?? '';
    if (trimmedSearch.isNotEmpty) query['search'] = trimmedSearch;
    final trimmedClass = classId?.trim() ?? '';
    if (trimmedClass.isNotEmpty) query['class_id'] = trimmedClass;
    if (status.trim().isNotEmpty) query['status'] = status.trim();

    final payload = await _api.get(
      ApiEndpoints.adminStudents,
      queryParameters: query,
    );
    return AdminStudentPage.fromPayload(payload, page: page);
  }

  Future<AdminStudent> getStudent(String id) async {
    final payload = await _api.get(ApiEndpoints.adminStudent(id));
    final map = _expectMap(payload);
    return AdminStudent.fromJson(map);
  }

  Future<List<AdminOption>> getClasses() async {
    final payload = await _api.get(ApiEndpoints.adminClasses);
    if (payload is List) return AdminOption.listFrom(payload);
    if (payload is Map) {
      final root = AdminJson.map(payload);
      for (final key in const ['classes', 'items', 'records', 'data']) {
        final value = root[key];
        if (value is List || value is Map) {
          final options = AdminOption.listFrom(value);
          if (options.isNotEmpty || value is List) return options;
        }
      }
    }
    return const [];
  }

  Future<AdminFormOptions> getStudentCreateOptions() async {
    final payload = await _api.get(ApiEndpoints.adminStudentCreateOptions);
    return AdminFormOptions.fromJson(payload);
  }

  Future<AdminFormOptions> getStudentEditOptions(String id) async {
    final payload = await _api.get(ApiEndpoints.adminStudentEditOptions(id));
    return AdminFormOptions.fromJson(payload);
  }

  Future<AdminMutationResult> createStudent({
    required Map<String, dynamic> fields,
    MultipartFile? avatar,
  }) async {
    final payload = await _api.postForm(
      ApiEndpoints.adminStudents,
      fields: fields,
      files: avatar == null ? const {} : {'avatar': avatar},
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminMutationResult> updateStudent(
    String id, {
    required Map<String, dynamic> fields,
    MultipartFile? avatar,
  }) async {
    final payload = await _api.postForm(
      ApiEndpoints.adminStudent(id),
      fields: fields,
      files: avatar == null ? const {} : {'avatar': avatar},
      methodOverride: 'PUT',
      keepEmpty: true,
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<List<AdminParent>> searchParents(String query) async {
    final trimmed = query.trim();
    final payload = await _api.get(
      ApiEndpoints.adminStudentSearchParents,
      queryParameters: trimmed.isEmpty ? null : {'search': trimmed},
    );
    final items = _extractList(payload, const [
      'parents',
      'items',
      'records',
      'results',
      'data',
    ]);
    return items
        .map(AdminParent.fromJson)
        .where(
          (parent) => parent.id.isNotEmpty || parent.displayName.isNotEmpty,
        )
        .toList(growable: false);
  }

  Future<AdminAdmissionPage> getAdmissions({int page = 1}) async {
    final payload = await _api.get(
      ApiEndpoints.adminAdmissions,
      queryParameters: {'page': page},
    );
    return AdminAdmissionPage.fromPayload(payload, page: page);
  }

  Future<AdminAdmission> getAdmission(String id) async {
    final payload = await _api.get(ApiEndpoints.adminAdmission(id));
    final map = _expectMap(payload);
    return AdminAdmission.fromJson(map);
  }

  Future<AdminFormOptions> getAdmissionCreateOptions() async {
    final payload = await _api.get(ApiEndpoints.adminAdmissionCreateOptions);
    return AdminFormOptions.fromJson(payload);
  }

  Future<AdminFormOptions> getAdmissionEditOptions(String id) async {
    final payload = await _api.get(ApiEndpoints.adminAdmissionEditOptions(id));
    return AdminFormOptions.fromJson(payload);
  }

  Future<AdminMutationResult> createAdmission({
    required Map<String, dynamic> fields,
    required List<Map<String, dynamic>> feeItems,
    MultipartFile? avatar,
  }) async {
    final payload = await _api.postForm(
      ApiEndpoints.adminAdmissions,
      fields: fields,
      feeItems: feeItems,
      files: avatar == null ? const {} : {'avatar': avatar},
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminMutationResult> updateAdmission(
    String id, {
    required Map<String, dynamic> fields,
    required List<Map<String, dynamic>> feeItems,
  }) async {
    final payload = await _api.putJson(
      ApiEndpoints.adminAdmission(id),
      data: {...fields, 'fee_items': feeItems},
    );
    return AdminMutationResult.fromJson(payload);
  }

  static Map<String, dynamic> _expectMap(dynamic payload) {
    if (payload is Map) return AdminJson.map(payload);
    throw AdminApiHelper.invalidResponse();
  }

  static List<Map<String, dynamic>> _extractList(
    dynamic payload,
    List<String> keys,
  ) {
    if (payload is List) return AdminJson.mapList(payload);
    if (payload is Map) {
      final root = AdminJson.map(payload);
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
    }
    return const [];
  }
}
