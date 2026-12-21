import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../../models/admin_daily_work.dart';
import '../../models/admin_form_models.dart';
import 'admin_api_helper.dart';

/// Leave requests, decisions, entry, and balances for the admin app.
class AdminLeaveService {
  final AdminApiHelper _api;

  AdminLeaveService({
    Dio? dio,
    List<Duration> retryDelays = const [
      Duration(milliseconds: 400),
      Duration(milliseconds: 900),
    ],
    AdminApiSleep? sleep,
  }) : _api = AdminApiHelper(dio: dio, retryDelays: retryDelays, sleep: sleep);

  Future<AdminLeavePage> getLeaves({
    String? status,
    String? who,
    String? studentId,
    int page = 1,
  }) async {
    final query = <String, dynamic>{'page': page};
    if ((status ?? '').isNotEmpty && status != 'all') query['status'] = status;
    if ((who ?? '').isNotEmpty && who != 'all') query['who'] = who;
    // student filtering is applied in the app because the endpoint documents only status/who.
    final payload = await _api.get(
      ApiEndpoints.adminLeaves,
      queryParameters: query,
    );
    if (!adminPayloadIsReadable(payload)) {
      throw AdminApiHelper.invalidResponse();
    }
    return AdminLeavePage.fromPayload(payload, page: page);
  }

  Future<List<AdminLeaveBalance>> getBalances() async {
    final payload = await _api.get(ApiEndpoints.adminLeaveBalances);
    if (!adminPayloadIsReadable(payload)) {
      throw AdminApiHelper.invalidResponse();
    }
    return parseAdminLeaveBalances(payload);
  }

  Future<AdminLeaveFormOptions> getCreateOptions() async {
    final payload = await _api.get(ApiEndpoints.adminLeaveCreateOptions);
    if (!adminPayloadIsReadable(payload)) {
      throw AdminApiHelper.invalidResponse();
    }
    var types = parseAdminLeaveTypes(
      adminPayloadMap(payload)['leave_types'] ??
          adminPayloadMap(payload)['types'] ??
          const [],
    );
    String? typesError;
    if (types.isEmpty) {
      try {
        types = await getTypes();
      } on ApiException catch (error) {
        types = const [];
        typesError = error.message;
      } catch (_) {
        types = const [];
        typesError = AdminApiHelper.unexpectedError().message;
      }
    }
    return AdminLeaveFormOptions(
      students: adminOptionsFrom(payload, const ['students', 'student_list']),
      teachers: adminOptionsFrom(payload, const ['teachers', 'teacher_list']),
      types: types,
      typesError: typesError,
    );
  }

  Future<List<AdminLeaveType>> getTypes() async {
    final payload = await _api.get(ApiEndpoints.adminLeaveTypes);
    return parseAdminLeaveTypes(payload);
  }

  Future<AdminMutationResult> createLeave({
    required String who,
    required String personId,
    String? leaveTypeId,
    required String startDate,
    required String endDate,
    required String reason,
    bool approve = false,
  }) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminLeaves,
      data: {
        'who': who,
        if (who == 'teacher') 'teacher_id': _idValue(personId),
        if (who == 'student') 'student_id': _idValue(personId),
        if ((leaveTypeId ?? '').isNotEmpty)
          'leave_type_id': _idValue(leaveTypeId!),
        'start_date': startDate,
        'end_date': endDate,
        'reason': reason,
        'approve': approve,
      },
    );
    return AdminMutationResult.fromJson(payload);
  }

  Future<AdminMutationResult> decide(
    String id, {
    required String action,
    String? note,
  }) async {
    final payload = await _api.postJson(
      ApiEndpoints.adminLeaveDecide(id),
      data: {
        'action': action,
        if ((note ?? '').trim().isNotEmpty) 'note': note!.trim(),
      },
    );
    return AdminMutationResult.fromJson(payload);
  }

  static Object _idValue(String id) => int.tryParse(id) ?? id;
}
