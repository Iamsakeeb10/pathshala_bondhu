import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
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

  /// Searches existing parents for sibling admission.
  ///
  /// The website searches with the `phone` query parameter, while the API
  /// reference documents `search`. Both are sent so either server contract
  /// returns matches. When that endpoint returns nothing or fails, the parent
  /// directory is used and filtered locally.
  Future<List<AdminParent>> searchParents(String query) async {
    final trimmed = query.trim();
    List<AdminParent> found = const [];
    ApiException? searchError;
    try {
      final payload = await _api.get(
        ApiEndpoints.adminStudentSearchParents,
        queryParameters: trimmed.isEmpty
            ? null
            : {'search': trimmed, 'phone': trimmed},
      );
      found = _parentsFrom(payload);
    } on ApiException catch (error) {
      searchError = error;
    }

    if (found.isNotEmpty) return found;

    try {
      final directory = await _parentsFromDirectory();
      final matches = _filterParents(directory, trimmed);
      if (matches.isNotEmpty || searchError == null) return matches;
    } on ApiException {
      if (searchError == null) return found;
    }

    throw searchError;
  }

  Future<List<AdminParent>> _parentsFromDirectory() async {
    final parents = <String, AdminParent>{};
    var page = 1;
    while (page <= 20) {
      final payload = await _api.get(
        ApiEndpoints.adminParents,
        queryParameters: {'page': page},
      );
      final result = AdminParentPage.fromPayload(payload, page: page);
      for (final parent in result.items) {
        if (parent.id.isEmpty && parent.displayName.isEmpty) continue;
        parents.putIfAbsent(
          parent.id.isNotEmpty ? parent.id : parent.displayName,
          () => parent,
        );
      }
      if (!result.hasMore || result.items.isEmpty) break;
      page = result.page + 1;
    }
    return parents.values.toList(growable: false);
  }

  static List<AdminParent> _parentsFrom(dynamic payload) {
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

  static List<AdminParent> _filterParents(
    List<AdminParent> parents,
    String query,
  ) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return parents;
    final digits = needle.replaceAll(RegExp(r'[^0-9]'), '');
    return parents
        .where((parent) {
          if (parent.searchableText.contains(needle)) return true;
          if (digits.length < 3) return false;
          final phone = (parent.phone ?? '').replaceAll(RegExp(r'[^0-9]'), '');
          return phone.contains(digits);
        })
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
