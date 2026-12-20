import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_json.dart';
import '../../models/admin_parent.dart';
import 'admin_api_helper.dart';

class AdminParentsService {
  final AdminApiHelper _api;

  AdminParentsService({
    Dio? dio,
    List<Duration> retryDelays = const [
      Duration(milliseconds: 400),
      Duration(milliseconds: 900),
    ],
    AdminApiSleep? sleep,
  }) : _api = AdminApiHelper(dio: dio, retryDelays: retryDelays, sleep: sleep);

  Future<AdminParentPage> getParents({int page = 1}) async {
    final payload = await _api.get(
      ApiEndpoints.adminParents,
      queryParameters: {'page': page},
    );
    return AdminParentPage.fromPayload(payload, page: page);
  }

  Future<AdminParent> getParent(String id) async {
    final payload = await _api.get(ApiEndpoints.adminParent(id));
    if (payload is! Map) throw AdminApiHelper.invalidResponse();
    return AdminParent.fromJson(AdminJson.map(payload));
  }

  Future<AdminFormOptions> getParentCreateOptions() async {
    final payload = await _api.get(ApiEndpoints.adminParentCreateOptions);
    return AdminFormOptions.fromJson(payload);
  }

  Future<AdminFormOptions> getParentEditOptions(String id) async {
    final payload = await _api.get(ApiEndpoints.adminParentEditOptions(id));
    return AdminFormOptions.fromJson(payload);
  }

  Future<AdminParent> getParentForEdit(String id) async {
    final payload = await _api.get(ApiEndpoints.adminParentEditOptions(id));
    if (payload is! Map) throw AdminApiHelper.invalidResponse();
    final map = AdminJson.map(payload);
    final current = map['current'] ?? map['values'] ?? map['parent'] ?? map;
    if (current is Map) {
      final values = AdminJson.map(current);
      if (!values.containsKey('id')) values['id'] = id;
      return AdminParent.fromJson(values);
    }
    return AdminParent.fromJson(map);
  }

  Future<AdminMutationResult> createParent({
    required Map<String, dynamic> fields,
  }) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminParents,
      data: _cleanFields(fields),
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminMutationResult> updateParent(
    String id, {
    required Map<String, dynamic> fields,
  }) async {
    final payload = await _api.putJson(
      ApiEndpoints.adminParent(id),
      data: _cleanFields(fields, keepEmpty: true),
    );
    return AdminMutationResult.fromJson(payload);
  }

  static Map<String, dynamic> _cleanFields(
    Map<String, dynamic> fields, {
    bool keepEmpty = false,
  }) {
    final cleaned = <String, dynamic>{};
    fields.forEach((key, value) {
      if (value == null) return;
      if (value is String) {
        final trimmed = value.trim();
        if (trimmed.isEmpty && !keepEmpty) return;
        cleaned[key] = trimmed;
      } else {
        cleaned[key] = value;
      }
    });
    return cleaned;
  }
}
