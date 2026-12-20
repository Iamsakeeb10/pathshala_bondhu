import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../models/admin_daily_work.dart';
import '../../models/admin_form_models.dart';
import '../../models/admin_json.dart';
import 'admin_api_helper.dart';

/// Sending notices and reading sent history for the admin app.
class AdminNotificationService {
  final AdminApiHelper _api;

  AdminNotificationService({
    Dio? dio,
    List<Duration> retryDelays = const [
      Duration(milliseconds: 400),
      Duration(milliseconds: 900),
    ],
    AdminApiSleep? sleep,
  }) : _api = AdminApiHelper(dio: dio, retryDelays: retryDelays, sleep: sleep);

  Future<List<AdminOption>> getClasses() async {
    final payload = await _api.get(ApiEndpoints.adminNotificationOptions);
    return adminOptionsFrom(payload, const [
      'classes',
      'class_list',
      'class_batches',
      'batches',
    ]);
  }

  Future<List<AdminNoticeRecipient>> getStudents({String? classId}) async {
    final query = <String, dynamic>{};
    if ((classId ?? '').isNotEmpty) query['class_id'] = classId;
    final payload = await _api.get(
      ApiEndpoints.adminNotificationStudents,
      queryParameters: query,
    );
    if (!adminPayloadIsReadable(payload)) {
      throw AdminApiHelper.invalidResponse();
    }
    return adminFindCollection(payload, const [
          'students',
          'student_list',
          'users',
          'recipients',
          'items',
          'data',
        ])
        .map((item) => AdminNoticeRecipient.fromJson(item, kind: 'student'))
        .where((item) => item.userId.isNotEmpty)
        .toList(growable: false);
  }

  Future<List<AdminNoticeRecipient>> getTeachers() async {
    final payload = await _api.get(ApiEndpoints.adminNotificationTeachers);
    if (!adminPayloadIsReadable(payload)) {
      throw AdminApiHelper.invalidResponse();
    }
    return adminFindCollection(payload, const [
          'teachers',
          'teacher_list',
          'users',
          'recipients',
          'items',
          'data',
        ])
        .map((item) => AdminNoticeRecipient.fromJson(item, kind: 'teacher'))
        .where((item) => item.userId.isNotEmpty)
        .toList(growable: false);
  }

  Future<AdminSentNoticePage> getHistory({int page = 1}) async {
    final payload = await _api.get(
      ApiEndpoints.adminNotificationHistory,
      queryParameters: {'page': page},
    );
    if (!adminPayloadIsReadable(payload)) {
      throw AdminApiHelper.invalidResponse();
    }
    return AdminSentNoticePage.fromPayload(payload, page: page);
  }

  Future<AdminMutationResult> send({
    required String title,
    required String message,
    required String audience,
    required String deliveryChannel,
    String? classId,
    List<String>? userIds,
    String? notificationType,
  }) async {
    final data = <String, dynamic>{
      'title': title,
      'message': message,
      'type': audience,
      'delivery_channel': deliveryChannel,
    };
    if ((notificationType ?? '').isNotEmpty) {
      data['notification_type'] = notificationType;
    }
    if (audience == 'class' && (classId ?? '').isNotEmpty) {
      data['class_id'] = int.tryParse(classId!) ?? classId;
    }
    if (audience == 'individual' && userIds != null && userIds.isNotEmpty) {
      data['user_ids'] = userIds
          .map<Object>((id) => int.tryParse(id) ?? id)
          .toList(growable: false);
    }
    final payload = await _api.postJson(
      ApiEndpoints.adminNotificationsSend,
      data: data,
    );
    if (payload is Map) {
      return AdminMutationResult.fromJson(payload);
    }
    final messageText = AdminJson.string(payload);
    return AdminMutationResult(message: messageText);
  }
}
